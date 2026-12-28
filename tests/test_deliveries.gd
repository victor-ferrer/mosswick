extends "res://tests/test_case.gd"

const Building := preload("res://src/sim/building.gd")
const Carrier := preload("res://src/sim/carrier.gd")
const Delivery := preload("res://src/sim/delivery.gd")
const GameMap := preload("res://src/sim/game_map.gd")
const Goods := preload("res://src/sim/goods.gd")
const World := preload("res://src/sim/world.gd")

const GRAIN := Goods.Type.GRAIN
const FLOUR := Goods.Type.FLOUR
const ROW := 5 # All doors open onto this row.

var world: World
var storehouse: Building
var farm: Building
var mill: Building


func _place(type: Building.Type, door_column: int) -> Building:
	var building := Building.new(type, Building.top_left_for(type, Vector2i(door_column, ROW)))
	check_true(world.place_building(building), "placed %s" % building.label())
	return building


# Storehouse, Farm and Mill side by side, without roads.
func _village() -> void:
	world = World.new(GameMap.new("Village", Vector2i(20, 10)))
	storehouse = _place(Building.Type.STOREHOUSE, 2)
	farm = _place(Building.Type.FARM, 7)
	mill = _place(Building.Type.MILL, 14)


func _lay(from: int, to: int) -> void:
	for x in range(from, to + 1):
		world.map.lay_road(Vector2i(x, ROW))


func _run(ticks: int) -> void:
	for i in ticks:
		world.tick()


# Every grain ever made, whether it is inside, in someone's hands, being ground
# or already flour.
func _all_grain() -> int:
	var total := 0
	for building in world.map.buildings:
		total += building.amount_of(GRAIN) + building.amount_of(FLOUR)
		if building.type == Building.Type.MILL and building.is_working():
			total += 1
	for carrier in world.logistics.carriers:
		total += 1 if carrier.carrying != Goods.NOTHING else 0
	return total


func _check_nothing_lost(when: String) -> void:
	check_equal(_all_grain(), 10 + farm.total_made, "grain made and grain found " + when)


func _requests(building: Building) -> Array:
	return world.logistics.deliveries.filter(func(delivery: Delivery) -> bool: return delivery.to == building)


func _statuses(building: Building) -> Array:
	return _requests(building).map(func(delivery: Delivery) -> int: return delivery.status)


func _is_carrying_grain(carrier: Carrier) -> bool:
	return carrier.carrying == GRAIN and carrier.delivery != null and carrier.delivery.to == mill


func test_grain_becomes_flour_by_itself() -> void:
	_village()
	_lay(2, 14)
	_run(3000)
	check_true(farm.total_made > 5, "the Farm keeps growing grain")
	check_true(mill.total_made > 10, "the Mill keeps grinding")
	check_true(storehouse.amount_of(FLOUR) > 10, "flour piles up past 10 in the Storehouse")
	_check_nothing_lost("at the end")


func test_reasons_for_waiting() -> void:
	_village()
	_run(1)
	check_equal(_requests(mill).size(), 10, "one request per missing grain")
	check_equal(_statuses(mill)[0], Delivery.Status.NO_ROAD, "no road at all")
	check_equal(_statuses(storehouse)[0], Delivery.Status.NO_ROAD, "no road for collecting either")
	_lay(7, 14)
	_run(1)
	check_equal(_statuses(mill)[0], Delivery.Status.NO_CARRIER, "the Storehouse isn't joined")
	_lay(2, 6)
	_run(1)
	check_equal(_statuses(mill)[0], Delivery.Status.ON_ITS_WAY, "the oldest goes first")
	check_equal(_statuses(mill)[9], Delivery.Status.WAITING, "the newest waits")


func test_no_goods() -> void:
	world = World.new(GameMap.new("Village", Vector2i(20, 10)))
	storehouse = _place(Building.Type.STOREHOUSE, 2)
	mill = _place(Building.Type.MILL, 14)
	_lay(2, 14)
	_run(1)
	check_equal(_statuses(mill).count(Delivery.Status.NO_GOODS), 10, "nobody has grain")


func test_requests_come_before_collections() -> void:
	_village()
	_lay(2, 14)
	_run(20)
	for carrier in world.logistics.carriers:
		check_true(carrier.delivery != null and carrier.delivery.to == mill, "working for the Mill")


func test_collecting_when_nobody_needs_it() -> void:
	world = World.new(GameMap.new("Village", Vector2i(20, 10)))
	storehouse = _place(Building.Type.STOREHOUSE, 2)
	farm = _place(Building.Type.FARM, 7)
	_lay(2, 7)
	_run(1200)
	check_true(storehouse.amount_of(GRAIN) > 10, "grain is collected")
	_check_nothing_lost("at the end")


func test_carriers_leave_one_by_one() -> void:
	_village()
	_lay(2, 14)
	_run(30)
	var places := {}
	for carrier in world.logistics.carriers:
		places[carrier.position()] = true
	check_equal(places.size(), 3, "three different places")


func test_carriers_keep_to_the_road() -> void:
	_village()
	_lay(2, 14)
	for i in 600:
		world.tick()
		for carrier in world.logistics.carriers:
			check_true(world.map.has_road(carrier.tile), "on the road")


func test_broken_road_sends_goods_to_the_storehouse() -> void:
	_village()
	_lay(2, 14)
	while not world.logistics.carriers.any(_is_carrying_grain):
		world.tick()
	world.map.remove_road(Vector2i(13, ROW))
	_run(200)
	check_true(storehouse.amount_of(GRAIN) > 0, "grain came back to the Storehouse")
	_check_nothing_lost("after the break")
	check_equal(_statuses(mill).count(Delivery.Status.NO_ROAD), 10, "all requests are pending again")
	_lay(13, 13)
	_run(900)
	check_true(mill.total_made > 0, "working after the repair")


func test_cut_off_carrier_waits_with_the_goods() -> void:
	_village()
	_lay(2, 14)
	while not world.logistics.carriers.any(
			func(c: Carrier) -> bool: return _is_carrying_grain(c) and c.tile.x == 10):
		world.tick()
	world.map.remove_road(Vector2i(8, ROW))
	world.map.remove_road(Vector2i(13, ROW))
	_run(200)
	check_true(world.logistics.carriers.any(func(c: Carrier) -> bool: return c.carrying == GRAIN), "still holding it")
	_check_nothing_lost("while waiting")


func test_nothing_is_lost_when_roads_keep_changing() -> void:
	_village()
	_lay(2, 14)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	for i in 3000:
		var tile := Vector2i(rng.randi_range(2, 14), ROW + rng.randi_range(0, 1))
		if i % 7 == 0:
			if world.map.has_road(tile):
				world.map.remove_road(tile)
			else:
				world.map.lay_road(tile)
		world.tick()
		_check_nothing_lost("at tick %d" % i)
		for building in world.map.buildings:
			for goods: int in Goods.LABELS:
				check_true(building.amount_of(goods) >= 0, "no debts at tick %d" % i)
				if building != storehouse:
					check_true(building.amount_of(goods) <= Building.LIMIT, "within the limit at tick %d" % i)
		check_equal(mill.amount_of(GRAIN) + _requests(mill).size(), 10, "requests match what is missing")
	_lay(2, 14)
	var made := mill.total_made
	_run(1500)
	check_true(mill.total_made > made + 5, "working again in the end")
