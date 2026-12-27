extends "res://tests/test_case.gd"

const GameMap := preload("res://src/sim/game_map.gd")
const MapLoader := preload("res://src/sim/map_loader.gd")
const Pathfinder := preload("res://src/sim/pathfinder.gd")
const Villager := preload("res://src/sim/villager.gd")
const World := preload("res://src/sim/world.gd")


# Builds a map from a picture: "." is free and "T" is a tree.
func _map(rows: Array[String]) -> GameMap:
	var map := GameMap.new("Test", Vector2i(rows[0].length(), rows.size()))
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] == "T":
				map.add_tree(Vector2i(x, y))
	return map


func test_path_goes_around() -> void:
	var map := _map([".T.", ".T.", "..."])
	var path := Pathfinder.new(map).find_path(Vector2i(0, 0), Vector2i(2, 0))
	check_equal(path[0], Vector2i(0, 0), "start")
	check_equal(path[-1], Vector2i(2, 0), "end")
	check_true(path.all(map.is_walkable), "every tile is walkable")


func test_diagonals_never_cut_corners() -> void:
	var open := Pathfinder.new(_map(["..", ".."])).find_path(Vector2i(0, 0), Vector2i(1, 1))
	check_equal(open.size(), 2, "one diagonal step on open ground")
	var corner := Pathfinder.new(_map([".T", ".."])).find_path(Vector2i(0, 0), Vector2i(1, 1))
	check_equal(corner.size(), 3, "two steps around a tree")


func test_no_way() -> void:
	var finder := Pathfinder.new(_map([".T.", ".T."]))
	check_true(finder.find_path(Vector2i(0, 0), Vector2i(2, 0)).is_empty(), "cut off")
	check_true(finder.find_path(Vector2i(0, 0), Vector2i(1, 0)).is_empty(), "onto a tree")
	check_true(finder.find_path(Vector2i(0, 0), Vector2i(9, 9)).is_empty(), "off the map")


func test_walking_takes_the_right_time() -> void:
	var world := World.new(_map(["....", "...."]))
	var villager := world.add_villager(Vector2i(0, 0))
	check_true(world.send(villager, Vector2i(3, 0)), "sent")
	for i in Villager.TICKS_PER_STEP * 3 - 1:
		world.tick()
	check_true(villager.is_walking(), "one tick before the end")
	world.tick()
	check_true(not villager.is_walking(), "arrived")
	check_equal(villager.tile, Vector2i(3, 0), "tile")


func test_new_order_in_the_middle_of_a_step() -> void:
	var world := World.new(_map(["....."]))
	var villager := world.add_villager(Vector2i(2, 0))
	world.send(villager, Vector2i(4, 0))
	world.tick()
	var before := villager.position()
	world.send(villager, Vector2i(0, 0))
	check_equal(villager.position(), before, "no jump")
	check_equal(villager.destination(), Vector2i(0, 0), "new destination")
	for i in 100:
		var last := villager.position()
		world.tick()
		check_true(villager.position().distance_to(last) < 0.3, "small moves only")
	check_equal(villager.tile, Vector2i(0, 0), "arrived")


func test_refused_order_changes_nothing() -> void:
	var world := World.new(_map(["...T."]))
	var villager := world.add_villager(Vector2i(0, 0))
	world.send(villager, Vector2i(2, 0))
	check_true(not world.send(villager, Vector2i(4, 0)), "no way past the tree")
	check_equal(villager.destination(), Vector2i(2, 0), "keeps the old journey")


func test_first_map_can_be_crossed() -> void:
	var world := World.new(MapLoader.load_file("res://maps/first_clearing.json").map)
	var villager := world.add_villager(world.middle_tile())
	check_true(world.map.is_walkable(villager.tile), "starts on free ground")
	check_true(world.send(villager, Vector2i(12, 30)), "over the western ford")
	check_true(world.send(villager, Vector2i(29, 50)), "over the southern ford")
