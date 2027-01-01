extends "res://tests/test_case.gd"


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
	map.set_terrain(Vector2i(0, 0), Catalog.WATER)
	map.set_terrain(Vector2i(1, 0), Catalog.ROCK)
	map.add_tree(Vector2i(2, 0))
	var blocked: Array[Vector2i] = [
		Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(-1, 0), Vector2i(5, 5),
	]
	for tile in blocked:
		check_true(not map.lay_road(tile), "no road at %s" % tile)
		check_true(map.obstacle_at(tile) != null, "a reason is given at %s" % tile)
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
	var ends: Array[Vector2i] = [
		Vector2i(0, 0), Vector2i(7, 0), Vector2i(0, -4),
		Vector2i(5, 5), Vector2i(-9, 2), Vector2i(3, -8),
	]
	for end in ends:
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
		for variant in RoadView.VARIANTS:
			check_true(roads.has_tile(Vector2i(links, variant)),
					"road picture %d, variant %d" % [links, variant])
	var trees: TileSetAtlasSource = load("res://art/trees.tres").get_source(0)
	for variant in 4:
		check_true(trees.has_tile(Vector2i(variant, 0)), "tree picture %d" % variant)


# A road must reach the sides where it has a link, always equally wide, and no
# other side.
func test_road_pictures_join() -> void:
	var size := Grid.TILE_SIZE
	var wrong: Array[String] = []
	for side in GameMap.SIDES:
		var narrowest := 999
		var widest := 0
		for links in 16:
			for variant in RoadView.VARIANTS:
				var picture := _road_picture(links, variant)
				var width := 0
				var is_upright := GameMap.SIDES[side].x == 0
				for i in size.x if is_upright else size.y:
					var far := size - Vector2i.ONE
					var at := Vector2i(i, 0 if side == 1 else far.y)
					if not is_upright:
						at = Vector2i(far.x if side == 2 else 0, i)
					if picture.get_pixelv(at).a == 1.0:
						width += 1
				if links & side:
					narrowest = mini(narrowest, width)
					widest = maxi(widest, width)
				elif width > 0:
					wrong.append("links %d, variant %d, side %d" % [links, variant, side])
		check_true(narrowest > 0, "side %d is reached" % side)
		check_true(widest - narrowest <= 2, "side %d: %d to %d wide" % [side, narrowest, widest])
	check_equal(wrong, [] as Array[String], "roads that reach a side without a link")


# Walkers stand a little below the middle of their tile. See VillagerView.
func test_feet_are_on_the_road() -> void:
	var feet := Vector2i(Vector2(Grid.TILE_SIZE) * Vector2(0.5, 0.75))
	for links in 16:
		for variant in RoadView.VARIANTS:
			check_equal(_road_picture(links, variant).get_pixelv(feet).a, 1.0,
					"links %d, variant %d" % [links, variant])


func _road_picture(links: int, variant: int) -> Image:
	var image := Image.new()
	image.load_png_from_buffer(FileAccess.get_file_as_bytes("res://art/roads.png"))
	return image.get_region(Rect2i(Vector2i(links, variant) * Grid.TILE_SIZE, Grid.TILE_SIZE))
