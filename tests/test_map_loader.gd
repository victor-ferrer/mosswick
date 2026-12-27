extends "res://tests/test_case.gd"

const MapLoader := preload("res://src/sim/map_loader.gd")
const Terrain := preload("res://src/sim/terrain.gd")


# A small valid map. Each test changes only the part it is about.
func _data(changes := {}) -> Dictionary:
	var data := {
		"version": 1, "name": "Test", "width": 3, "height": 2,
		"legend": { "g": "grass", "w": "water", "r": "rock" },
		"terrain": ["ggw", "rgg"],
		"objects": [{ "type": "tree", "x": 1, "y": 0 }],
	}
	data.merge(changes, true)
	return data


func _check_refused(changes: Dictionary, expected: String) -> void:
	var result := MapLoader.parse(JSON.stringify(_data(changes)))
	check_true(result.map == null, "no map for: " + expected)
	check_true(result.error.contains(expected), "\"%s\" mentions \"%s\"" % [result.error, expected])


func test_valid_map() -> void:
	var result := MapLoader.parse(JSON.stringify(_data()))
	check_equal(result.error, "", "error")
	check_equal(result.map.size, Vector2i(3, 2), "size")
	check_equal(result.map.terrain_at(Vector2i(2, 0)), Terrain.Type.WATER, "top right")
	check_equal(result.map.terrain_at(Vector2i(0, 1)), Terrain.Type.ROCK, "bottom left")
	check_equal(result.map.tree_tiles(), [Vector2i(1, 0)] as Array[Vector2i], "tree tiles")


func test_terrain_rules() -> void:
	var map := MapLoader.parse(JSON.stringify(_data())).map
	check_true(map.is_walkable(Vector2i(0, 0)), "grass is walkable")
	check_true(map.is_buildable(Vector2i(0, 0)), "grass is buildable")
	check_true(not map.is_walkable(Vector2i(2, 0)), "water is not walkable")
	check_true(not map.is_buildable(Vector2i(0, 1)), "rock is not buildable")
	check_true(not map.is_walkable(Vector2i(-1, 0)), "outside is not walkable")


func test_bad_files_are_refused() -> void:
	check_true(MapLoader.parse("{ oops").error.contains("Not valid JSON"), "broken JSON")
	check_true(MapLoader.load_file("res://maps/none.json").error.contains("Can't open"), "missing file")
	_check_refused({ "version": 2 }, "version")
	_check_refused({ "version": null }, "version")
	_check_refused({ "name": " " }, "name")
	_check_refused({ "width": 2.5 }, "width")
	_check_refused({ "height": 100000 }, "height")
	_check_refused({ "legend": { "g": "lava" } }, "unknown terrain")
	_check_refused({ "terrain": ["ggw"] }, "2 rows")
	_check_refused({ "terrain": ["ggw", "rg"] }, "row 1")
	_check_refused({ "terrain": ["ggw", "rgz"] }, "column 2, row 1")
	_check_refused({ "objects": [{ "type": "tree", "x": 3, "y": 0 }] }, "outside")
	_check_refused({ "objects": [{ "type": "tree", "x": 2, "y": 0 }] }, "blocked")
	var twice := { "type": "tree", "x": 0, "y": 0 }
	_check_refused({ "objects": [twice, twice] }, "blocked")
	_check_refused({ "objects": [{ "type": "dragon", "x": 0, "y": 0 }] }, "unknown type")


func test_every_shipped_map_loads() -> void:
	for file in DirAccess.get_files_at("res://maps"):
		if file.ends_with(".json"):
			check_equal(MapLoader.load_file("res://maps/" + file).error, "", file)
