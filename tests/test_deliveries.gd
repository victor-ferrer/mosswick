extends "res://tests/test_case.gd"

const GRAIN := Catalog.GRAIN
const FLOUR := Catalog.FLOUR
const ROW := 5 # All doors open onto this row.

var world: World
var storehouse: Building
var farm: Building
var mill: Building


func _place(type: BuildingType, door_column: int) -> Building:
	var building := Building.new(type, Building.top_left_for(type, Vector2i(door_column, ROW)))
	check_true(world.place_building(building), "placed %s" % building.label())
	return building


# Storehouse, Farm and Mill side by side, without roads.
func _village() -> void:
	world = World.new(GameMap.new("Village", Vector2i(20, 10)))
	storehouse = _place(Catalog.STOREHOUSE, 2)
	farm = _place(Catalog.FARM, 7)
	mill = _place(Catalog.MILL, 14)
	world.add_carriers(3)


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
		if building.type == Catalog.MILL and building.is_working():
			total += 1
	for carrier in world.logistics.carriers:
		total += 1 if carrier.carrying != null else 0
	return total


func _check_nothing_lost(when: String) -> void:
	check_equal(_all_grain(), 10 + farm.total_made, "grain made and grain found " + when)


func _requests(building: Building) -> Array:
	return world.logistics.deliveries.filter(
			func(delivery: Delivery) -> bool: return delivery.to == building)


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
	check_equal(_statuses(mill)[0], Delivery.Status.ON_ITS_WAY, "the oldest goes first")
	check_equal(_statuses(mill)[9], Delivery.Status.WAITING, "the newest waits")


func test_no_carrier_can_get_there() -> void:
	_village()
	_lay(2, 14)
	world.logistics.carriers.clear()
	_run(1)
	check_equal(_statuses(mill)[0], Delivery.Status.NO_CARRIER, "nobody at all")
	# A carrier in a corner, shut in by trees.
	world.map.add_tree(Vector2i(18, 9))
	world.map.add_tree(Vector2i(19, 8))
	world = World.new(world.map)
	world.logistics.add_carrier(Vector2i(19, 9))
	_run(1)
	check_equal(_statuses(mill)[0], Delivery.Status.NO_CARRIER, "shut in")


func test_no_goods() -> void:
	world = World.new(GameMap.new("Village", Vector2i(20, 10)))
	storehouse = _place(Catalog.STOREHOUSE, 2)
	mill = _place(Catalog.MILL, 14)
	_lay(2, 14)
	_run(1)
	check_equal(_statuses(mill).count(Delivery.Status.NO_GOODS), 10, "nobody has grain")


func test_requests_stop_growing_when_grain_is_short() -> void:
	_village()
	var second := _place(Catalog.MILL, 17)
	_lay(2, 17)
	for i in 6000:
		world.tick()
		check_true(_requests(mill).size() <= Building.LIMIT, "first Mill at tick %d" % i)
		check_true(_requests(second).size() <= Building.LIMIT, "second Mill at tick %d" % i)
	check_true(_statuses(mill).has(Delivery.Status.NO_GOODS), "grain is short")


func test_requests_come_before_collections() -> void:
	_village()
	_lay(2, 14)
	_run(20)
	for carrier in world.logistics.carriers:
		var is_for_mill := carrier.delivery != null and carrier.delivery.to == mill
		check_true(is_for_mill, "working for the Mill")


func test_collecting_when_nobody_needs_it() -> void:
	world = World.new(GameMap.new("Village", Vector2i(20, 10)))
	storehouse = _place(Catalog.STOREHOUSE, 2)
	farm = _place(Catalog.FARM, 7)
	world.add_carriers(3)
	_lay(2, 7)
	_run(1200)
	check_true(storehouse.amount_of(GRAIN) > 10, "grain is collected")
	_check_nothing_lost("at the end")


func test_carriers_with_goods_walk_apart() -> void:
	_village()
	_lay(2, 14)
	for i in 600:
		world.tick()
		var places := {}
		var busy := 0
		for carrier in world.logistics.carriers:
			# At a door they may have to queue.
			if carrier.carrying == GRAIN and carrier.is_walking():
				places[carrier.position()] = true
				busy += 1
		check_equal(places.size(), busy, "different places at tick %d" % i)


func test_carriers_with_goods_keep_to_the_road() -> void:
	_village()
	_lay(2, 14)
	var walked_on_grass := false
	for i in 600:
		world.tick()
		for carrier in world.logistics.carriers:
			if carrier.carrying != null:
				check_true(world.map.has_road(carrier.tile), "on the road")
			elif not world.map.has_road(carrier.tile):
				walked_on_grass = true
	check_true(walked_on_grass, "with empty hands they take short cuts")


func test_goods_reach_the_mill_without_a_storehouse() -> void:
	world = World.new(GameMap.new("Village", Vector2i(20, 10)))
	farm = _place(Catalog.FARM, 7)
	mill = _place(Catalog.MILL, 14)
	world.add_carriers(5)
	_lay(7, 14)
	_run(600)
	check_true(mill.total_made > 0, "the Mill works")


# Runs until the only carrier has just brought grain to the Mill.
func _bring_grain_to_the_mill() -> Carrier:
	var carrier := world.logistics.carriers[0]
	while not _is_carrying_grain(carrier):
		world.tick()
	while _is_carrying_grain(carrier):
		world.tick()
	return carrier


func test_carriers_take_something_back() -> void:
	_village()
	world.logistics.carriers.resize(1)
	_lay(2, 14)
	mill.change_amount(FLOUR, 2)
	var carrier := _bring_grain_to_the_mill()
	check_equal(carrier.carrying, FLOUR, "leaves with flour")
	check_equal(carrier.delivery.to, storehouse, "for the Storehouse")
	check_equal(mill.amount_of(FLOUR), 1, "flour left at the Mill")
	_run(1)
	check_equal(_statuses(storehouse).count(Delivery.Status.ON_ITS_WAY), 1, "one delivery")


func test_nothing_to_take_back() -> void:
	_village()
	world.logistics.carriers.resize(1)
	_lay(2, 14)
	check_equal(_bring_grain_to_the_mill().carrying, null, "the Mill has made nothing yet")


func test_flour_stays_if_it_has_nowhere_to_go() -> void:
	_village()
	world.logistics.carriers.resize(1)
	_lay(7, 14)
	mill.change_amount(FLOUR, 2)
	check_equal(_bring_grain_to_the_mill().carrying, null, "no road to the Storehouse")
	check_equal(mill.amount_of(FLOUR), 2, "flour at the Mill")


func test_a_storehouse_can_give_something_back_too() -> void:
	_village()
	world.logistics.carriers.resize(1)
	_lay(2, 14)
	farm.change_amount(GRAIN, -10)
	storehouse.change_amount(GRAIN, 3)
	mill.change_amount(FLOUR, 1)
	var carrier := world.logistics.carriers[0]
	while carrier.carrying != FLOUR:
		world.tick()
	while carrier.carrying == FLOUR:
		world.tick()
	check_equal(carrier.carrying, GRAIN, "leaves with grain")
	check_equal(carrier.delivery.to, mill, "for the Mill")


func test_idle_carriers_wait_out_of_the_way() -> void:
	world = World.new(GameMap.new("Village", Vector2i(20, 10)))
	world.add_carriers(5)
	for y in 10:
		for x in range(8, 13):
			if y == ROW or x == 10:
				world.map.lay_road(Vector2i(x, y))
	_run(100)
	var places := {}
	for carrier in world.logistics.carriers:
		check_true(not carrier.is_walking(), "standing still")
		check_true(not world.map.has_road(carrier.tile), "off the road")
		places[carrier.tile] = true
	check_equal(places.size(), 5, "each in their own place")


func test_carriers_come_out_by_the_door_of_a_new_building() -> void:
	world = World.new(GameMap.new("Village", Vector2i(20, 10)))
	var carrier := world.logistics.add_carrier(Vector2i(6, 4))
	farm = _place(Catalog.FARM, 5)
	check_equal(carrier.tile, farm.entrance(), "at the door")
	_run(50)
	check_true(world.map.door_at(carrier.tile) == null, "and then out of the way")


func test_broken_road_sends_goods_to_the_storehouse() -> void:
	_village()
	_lay(2, 14)
	while not world.logistics.carriers.any(_is_carrying_grain):
		world.tick()
	world.map.remove_road(Vector2i(13, ROW))
	_run(200)
	check_true(storehouse.amount_of(GRAIN) > 0, "grain came back to the Storehouse")
	_check_nothing_lost("after the break")
	var pending := _statuses(mill).count(Delivery.Status.NO_ROAD)
	check_equal(pending, 10, "all requests are pending again")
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
	var is_held := world.logistics.carriers.any(
			func(c: Carrier) -> bool: return c.carrying == GRAIN)
	check_true(is_held, "still holding it")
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
			for item in Catalog.ITEMS:
				check_true(building.amount_of(item) >= 0, "no debts at tick %d" % i)
				if building != storehouse:
					var fits := building.amount_of(item) <= Building.LIMIT
					check_true(fits, "within the limit at tick %d" % i)
		var expected := mill.amount_of(GRAIN) + _requests(mill).size()
		check_equal(expected, 10, "requests match what is missing")
	_lay(2, 14)
	var made := mill.total_made
	_run(1500)
	check_true(mill.total_made > made + 5, "working again in the end")
