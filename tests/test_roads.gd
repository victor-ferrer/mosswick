extends "res://tests/test_case.gd"

const GameMap := preload("res://src/sim/game_map.gd")
const Grid := preload("res://src/view/grid.gd")
const Terrain := preload("res://src/sim/terrain.gd")


func _meadow() -> GameMap:
	return GameMap.new("Meadow", Vector2i(5, 5))


func test_lay_and_remove() -> void:
	var map := _meadow()
	var tile := Vector2i(2, 2)
	check_true(map.lay_road(tile), "road laid")
	check_true(map.has_road(tile), "road is there")
	check_true(map.is_walkable(tile), "roads are walkable")
	check_true(not map.is_buildable(tile), "nothing else fits on a road")
	check_true(not map.lay_road(tile), "a second road is refused")
	check_true(map.remove_road(tile), "road removed")
	check_true(not map.remove_road(tile), "nothing left to remove")


func test_blocked_tiles_are_refused() -> void:
	var map := _meadow()
	map.set_terrain(Vector2i(0, 0), Terrain.Type.WATER)
	map.set_terrain(Vector2i(1, 0), Terrain.Type.ROCK)
	map.add_tree(Vector2i(2, 0))
	for tile in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(-1, 0), Vector2i(5, 5)]:
		check_true(not map.lay_road(tile), "no road at %s" % tile)
		check_true(not map.build_problem(tile).is_empty(), "a reason is given at %s" % tile)
	check_true(not map.is_walkable(Vector2i(2, 0)), "trees block walking")


func test_links() -> void:
	var map := _meadow()
	var centre := Vector2i(2, 2)
	map.lay_road(centre)
	check_equal(map.road_links(centre), 0, "alone")
	map.lay_road(centre + Vector2i.UP)
	map.lay_road(centre + Vector2i.LEFT)
	check_equal(map.road_links(centre), 1 + 8, "up and left")
	map.lay_road(centre + Vector2i(1, 1))
	check_equal(map.road_links(centre), 1 + 8, "diagonals don't link")
	map.remove_road(centre + Vector2i.UP)
	check_equal(map.road_links(centre), 8, "after removing one")


func test_signal_only_on_real_changes() -> void:
	var map := _meadow()
	var heard: Array[Vector2i] = []
	map.road_changed.connect(func(tile: Vector2i) -> void: heard.append(tile))
	map.lay_road(Vector2i(1, 1))
	map.lay_road(Vector2i(1, 1))
	map.remove_road(Vector2i(4, 4))
	map.remove_road(Vector2i(1, 1))
	check_equal(heard.size(), 2, "signals")


func test_line_has_no_gaps() -> void:
	for end in [Vector2i(0, 0), Vector2i(7, 0), Vector2i(0, -4), Vector2i(5, 5), Vector2i(-9, 2), Vector2i(3, -8)]:
		var line := Grid.line(Vector2i.ZERO, end)
		check_equal(line[0], Vector2i.ZERO, "first tile")
		check_equal(line[-1], end, "last tile")
		check_equal(line.size(), absi(end.x) + absi(end.y) + 1, "length to %s" % end)
		for i in range(1, line.size()):
			var step := (line[i] - line[i - 1]).abs()
			check_equal(step.x + step.y, 1, "step %d to %s shares a side" % [i, end])


func test_road_and_tree_images_are_complete() -> void:
	var roads: TileSetAtlasSource = load("res://art/roads.tres").get_source(0)
	for links in 16:
		check_true(roads.has_tile(Vector2i(links % 4, links / 4)), "road picture %d" % links)
	var trees: TileSetAtlasSource = load("res://art/trees.tres").get_source(0)
	for variant in 4:
		check_true(trees.has_tile(Vector2i(variant, 0)), "tree picture %d" % variant)
