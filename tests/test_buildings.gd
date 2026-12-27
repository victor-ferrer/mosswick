extends "res://tests/test_case.gd"

const Building := preload("res://src/sim/building.gd")
const BuildingView := preload("res://src/view/building_view.gd")
const GameMap := preload("res://src/sim/game_map.gd")
const Grid := preload("res://src/view/grid.gd")
const Terrain := preload("res://src/sim/terrain.gd")
const World := preload("res://src/sim/world.gd")


func _meadow() -> GameMap:
	return GameMap.new("Meadow", Vector2i(10, 10))


func test_ground_and_door() -> void:
	var farm := Building.new(Building.Type.FARM, Vector2i(2, 3))
	check_equal(farm.area(), Rect2i(2, 3, 3, 3), "ground")
	check_equal(farm.entrance(), Vector2i(2, 6), "entrance")
	for type: Building.Type in Building.RULES:
		var corner := Building.top_left_for(type, Vector2i(5, 5))
		check_equal(Building.new(type, corner).entrance(), Vector2i(5, 5), "entrance from the mouse")


func test_placing_covers_the_ground() -> void:
	var map := _meadow()
	var mill := Building.new(Building.Type.MILL, Vector2i(4, 4))
	check_true(map.place_building(mill), "placed")
	check_equal(map.buildings.size(), 1, "buildings")
	for tile in Building.tiles_in(mill.area()):
		check_true(map.building_at(tile) == mill, "covers %s" % tile)
		check_true(not map.is_walkable(tile), "blocks walking at %s" % tile)
		check_true(not map.lay_road(tile), "blocks roads at %s" % tile)
	check_true(map.lay_road(mill.entrance()), "a road fits at the entrance")
	check_equal(map.road_links(mill.entrance()), 1, "that road reaches the door")


func test_bad_places_are_refused() -> void:
	var mill := Building.new(Building.Type.MILL, Vector2i(4, 4))
	var changes := {
		"a tree": func(map: GameMap) -> void: map.add_tree(Vector2i(5, 5)),
		"water": func(map: GameMap) -> void: map.set_terrain(Vector2i(4, 4), Terrain.Type.WATER),
		"a road": func(map: GameMap) -> void: map.lay_road(Vector2i(5, 4)),
		"a building": func(map: GameMap) -> void:
			map.place_building(Building.new(Building.Type.MILL, Vector2i(5, 5))),
		"a tree before the door": func(map: GameMap) -> void: map.add_tree(mill.entrance()),
		"another door": func(map: GameMap) -> void:
			map.place_building(Building.new(Building.Type.MILL, Vector2i(5, 2))),
	}
	for what: String in changes:
		var map := _meadow()
		changes[what].call(map)
		var count := map.buildings.size()
		check_true(not map.placement_problem(mill).is_empty(), "reason given for " + what)
		check_true(not map.place_building(mill), "refused because of " + what)
		check_equal(map.buildings.size(), count, "nothing added because of " + what)
	var edge := Building.new(Building.Type.MILL, Vector2i(0, 8))
	check_true(not _meadow().place_building(edge), "the door may not open off the map")


func test_not_on_top_of_people() -> void:
	var world := World.new(_meadow())
	world.add_villager(Vector2i(4, 4))
	check_true(not world.place_building(Building.new(Building.Type.MILL, Vector2i(4, 4))), "refused")
	check_true(world.place_building(Building.new(Building.Type.MILL, Vector2i(5, 4))), "beside them is fine")


func test_walkers_go_around_a_new_building() -> void:
	var world := World.new(_meadow())
	var villager := world.add_villager(Vector2i(0, 5))
	world.send(villager, Vector2i(9, 5))
	world.tick()
	check_true(world.place_building(Building.new(Building.Type.FARM, Vector2i(4, 4))), "placed")
	check_true(villager.tiles_ahead().all(world.map.is_walkable), "the new way is free")
	for i in 100:
		world.tick()
	check_equal(villager.tile, Vector2i(9, 5), "arrived")


func test_walkers_stop_if_their_goal_is_built_on() -> void:
	var world := World.new(_meadow())
	var villager := world.add_villager(Vector2i(0, 5))
	world.send(villager, Vector2i(5, 5))
	world.tick()
	world.place_building(Building.new(Building.Type.FARM, Vector2i(4, 4)))
	for i in 100:
		world.tick()
	check_equal(villager.tile, Vector2i(1, 5), "finished the step and stopped")


func test_images_fit_the_ground() -> void:
	for type: Building.Type in Building.RULES:
		var expected: Vector2i = (Building.RULES[type].size + Vector2i(0, 1)) * Grid.TILE_SIZE
		check_equal(Vector2i(BuildingView.TEXTURES[type].get_size()), expected, Building.RULES[type].label)
