extends "res://tests/test_case.gd"
## Removing buildings, also in the middle of everything.

const GRAIN := Catalog.GRAIN
const ROW := 5

var world: World


func _place(type: BuildingType, door_column: int) -> Building:
	var building := Building.new(type, Building.top_left_for(type, Vector2i(door_column, ROW)))
	check_true(world.place_building(building), "placed %s" % building.label())
	return building


func _open_world() -> void:
	world = World.new(GameMap.new("Village", Vector2i(30, 10)))
	for x in range(1, 28):
		world.map.lay_road(Vector2i(x, ROW))


func _run(ticks: int) -> void:
	for i in ticks:
		world.tick()


func _run_until_carried(item: ItemType) -> void:
	for i in 2000:
		if world.logistics.carriers.any(func(c: Carrier) -> bool: return c.carrying == item):
			return
		world.tick()
	check_true(false, "nobody ever carried %s" % item.label)


# Nothing may still refer to a building that is gone.
func _check_no_ghosts(when: String) -> void:
	var here := world.map.buildings
	for delivery in world.logistics.deliveries:
		check_true(here.has(delivery.to), "goes to a real building " + when)
		check_true(delivery.from == null or here.has(delivery.from), "real origin " + when)
		if delivery.status != Delivery.Status.ON_ITS_WAY and delivery.is_collection():
			check_true(here.has(delivery.collects_from), "collects from a real building " + when)
	for carrier in world.logistics.carriers:
		check_true(here.has(carrier.home), "has a real home " + when)
		if carrier.delivery != null:
			check_true(world.logistics.deliveries.has(carrier.delivery), "real job " + when)


func test_the_ground_is_free_again() -> void:
	_open_world()
	var mill := _place(Catalog.MILL, 5)
	check_true(world.map.remove_building(mill), "removed")
	check_true(not world.map.remove_building(mill), "only once")
	for tile in Building.tiles_in(mill.area()):
		check_true(world.map.is_walkable(tile) and world.map.is_buildable(tile), "free %s" % tile)
	check_equal(world.map.road_links(mill.entrance()) & 1, 0, "the road no longer has a door")
	var villager := world.add_villager(Vector2i(2, 2))
	check_true(world.send(villager, mill.tile), "a villager can walk there")
	_place(Catalog.MILL, 5)


func test_requests_disappear_with_the_mill() -> void:
	_open_world()
	_place(Catalog.STOREHOUSE, 2)
	_place(Catalog.FARM, 7)
	var mill := _place(Catalog.MILL, 14)
	_run_until_carried(GRAIN)
	world.map.remove_building(mill)
	_check_no_ghosts("right away")
	_run(600)
	_check_no_ghosts("later")
	var storehouse := world.map.buildings[0]
	check_true(storehouse.amount_of(GRAIN) > 0, "the grain went to the Storehouse")


func test_a_delivery_goes_on_without_the_farm() -> void:
	_open_world()
	_place(Catalog.STOREHOUSE, 2)
	var farm := _place(Catalog.FARM, 7)
	var mill := _place(Catalog.MILL, 14)
	_run_until_carried(GRAIN)
	world.map.remove_building(farm)
	_check_no_ghosts("right away")
	_run(300)
	check_true(mill.total_made + mill.amount_of(GRAIN) > 0, "the grain still arrives")
	_check_no_ghosts("later")


func test_carriers_leave_with_the_storehouse() -> void:
	_open_world()
	var storehouse := _place(Catalog.STOREHOUSE, 2)
	_place(Catalog.FARM, 7)
	_place(Catalog.MILL, 14)
	var gone: Array[Carrier] = []
	world.logistics.carrier_removed.connect(func(c: Carrier) -> void: gone.append(c))
	_run_until_carried(GRAIN)
	world.map.remove_building(storehouse)
	check_equal(gone.size(), 3, "carriers that left")
	check_true(world.logistics.carriers.is_empty(), "nobody is left")
	_check_no_ghosts("right away")
	_run(50)
	_check_no_ghosts("later")
	_place(Catalog.STOREHOUSE, 20)
	_run(600)
	check_true(world.map.buildings[1].total_made > 0, "a new Storehouse takes over")


func test_another_storehouse_collects_instead() -> void:
	_open_world()
	var near := _place(Catalog.STOREHOUSE, 6)
	var far := _place(Catalog.STOREHOUSE, 20)
	_place(Catalog.FARM, 10)
	_run_until_carried(GRAIN)
	world.map.remove_building(near)
	_check_no_ghosts("right away")
	_run(900)
	check_true(far.amount_of(GRAIN) > 0, "the other Storehouse gets the grain")


func test_removing_and_placing_at_random() -> void:
	_open_world()
	var rng := RandomNumberGenerator.new()
	rng.seed = 6
	var removed := 0
	for i in 4000:
		if i % 25 == 0:
			var type := Catalog.BUILDINGS[rng.randi() % Catalog.BUILDINGS.size()]
			var door := Vector2i(rng.randi_range(1, 26), ROW)
			world.place_building(Building.new(type, Building.top_left_for(type, door)))
		if i % 60 == 0 and not world.map.buildings.is_empty():
			var index := rng.randi() % world.map.buildings.size()
			world.map.remove_building(world.map.buildings[index])
			removed += 1
			_check_no_ghosts("just after tick %d" % i)
		world.tick()
		_check_no_ghosts("at tick %d" % i)
		for building in world.map.buildings:
			for item in Catalog.ITEMS:
				check_true(building.amount_of(item) >= 0, "no debts at tick %d" % i)
	check_true(removed > 30, "buildings removed")
