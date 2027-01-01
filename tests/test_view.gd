extends "res://tests/test_case.gd"


func test_tile_picking_at_edges() -> void:
	check_equal(Grid.tile_at(Vector2(0, 0)), Vector2i(0, 0), "top left corner")
	check_equal(Grid.tile_at(Vector2(63.9, 47.9)), Vector2i(0, 0), "just inside")
	check_equal(Grid.tile_at(Vector2(64, 48)), Vector2i(1, 1), "next tile")
	check_equal(Grid.tile_at(Vector2(-0.1, 5)), Vector2i(-1, 0), "just left of the map")


func test_picking_undoes_placing() -> void:
	var tile := Vector2i(12, 34)
	check_equal(Grid.tile_at(Grid.rect_of(tile).get_center()), tile, "centre of a tile")


func test_camera_stays_on_the_map() -> void:
	var bounds := Rect2(0, 0, 1000, 800)
	var view := Vector2(400, 200)
	var corner := MapCamera.clamp_centre(Vector2(-50, 9999), view, bounds)
	check_equal(corner, Vector2(200, 700), "corner")
	var middle := MapCamera.clamp_centre(Vector2(500, 400), view, bounds)
	check_equal(middle, Vector2(500, 400), "middle")
	var wide := MapCamera.clamp_centre(Vector2(0, 0), Vector2(2000, 200), bounds)
	check_equal(wide, Vector2(500, 100), "wide view")


func test_terrain_layers_have_no_gaps() -> void:
	var layers: Array[int] = []
	for type in Catalog.TERRAINS:
		layers.append(type.layer)
	layers.sort()
	check_equal(layers, Array(range(Catalog.TERRAINS.size()), TYPE_INT, &"", null), "layers")


func test_tile_image_covers_every_terrain() -> void:
	var tiles: TileSet = load("res://art/terrain.tres")
	check_equal(tiles.tile_size, Grid.TILE_SIZE, "tile size")
	var source: TileSetAtlasSource = tiles.get_source(0)
	for type in Catalog.TERRAINS:
		for variant in TerrainView.VARIANTS:
			for corners in range(1, TerrainView.ALL_CORNERS + 1):
				# Nothing is lower than layer 0, so it always fills the whole cell.
				if type.layer == 0 and corners != TerrainView.ALL_CORNERS:
					continue
				var row := type.layer * TerrainView.VARIANTS + variant
				check_true(source.has_tile(Vector2i(corners, row)),
						"corners %d, variant %d of %s" % [corners, variant, type.id])


func test_corners_count_the_tiles_around_a_cell() -> void:
	var map := GameMap.new("Test", Vector2i(3, 3))
	map.set_terrain(Vector2i(1, 1), Catalog.ROCK)
	var rock := Catalog.ROCK.layer
	check_equal(TerrainView.corners_of(map, Vector2i(1, 1), rock), 8, "rock at the bottom right")
	check_equal(TerrainView.corners_of(map, Vector2i(2, 1), rock), 4, "rock at the bottom left")
	check_equal(TerrainView.corners_of(map, Vector2i(1, 2), rock), 2, "rock at the top right")
	check_equal(TerrainView.corners_of(map, Vector2i(2, 2), rock), 1, "rock at the top left")
	check_equal(TerrainView.corners_of(map, Vector2i(0, 0), rock), 0, "no rock near")
	var grass := Catalog.GRASS.layer
	check_equal(TerrainView.corners_of(map, Vector2i(1, 1), grass), 15, "grass goes on below rock")
	check_equal(TerrainView.corners_of(map, Vector2i(3, 3), grass), 15, "past the far edge")


# However much a border curves, the middle of a tile must show what the rules say.
# That point is a corner of the picture, and "corners" says what belongs there.
func test_middle_of_a_tile_shows_its_own_terrain() -> void:
	var image := Image.new()
	image.load_png_from_buffer(FileAccess.get_file_as_bytes("res://art/terrain.png"))
	var size := Grid.TILE_SIZE
	check_equal(image.get_size(), Vector2i(size.x * 16, size.y * 4 * Catalog.TERRAINS.size()),
			"image size")
	var wrong: Array[String] = []
	for row in range(TerrainView.VARIANTS, image.get_height() / size.y):
		for corners in range(1, TerrainView.ALL_CORNERS + 1):
			for corner in TerrainView.CORNERS:
				# (-1, -1) is the top left of the picture, (0, 0) the bottom right.
				var inside := (TerrainView.CORNERS[corner] + Vector2i.ONE) * (size - Vector2i.ONE)
				var is_filled := image.get_pixelv(Vector2i(corners, row) * size + inside).a == 1.0
				if is_filled != (corners & corner != 0):
					wrong.append("row %d, corners %d, corner %d" % [row, corners, corner])
	check_equal(wrong, [] as Array[String], "pictures with a wrong corner")


func test_every_part_of_the_map_is_drawn() -> void:
	var map := MapLoader.load_file("res://maps/first_clearing.json").map
	var view := TerrainView.new()
	view.tile_set = load("res://art/terrain.tres")
	view.show_map(map)
	var bare := 0
	for y in map.size.y + 1:
		for x in map.size.x + 1:
			var is_full := view.get_children().any(func(layer: TileMapLayer) -> bool:
				return layer.get_cell_atlas_coords(Vector2i(x, y)).x == TerrainView.ALL_CORNERS)
			if not is_full:
				bare += 1
	view.free()
	check_equal(bare, 0, "cells with a hole")


# The trees' shader reads up to one block to the side. Without this margin, a
# swaying tree would show a strip of the next picture.
func test_tree_pictures_leave_room_to_sway() -> void:
	var image := Image.new()
	image.load_png_from_buffer(FileAccess.get_file_as_bytes("res://art/trees.png"))
	@warning_ignore("integer_division")
	var width := image.get_width() / TreeView.VARIANTS
	for variant in TreeView.VARIANTS:
		var used := image.get_region(
				Rect2i(variant * width, 0, width, image.get_height())).get_used_rect()
		check_true(used.position.x >= 2 and used.end.x <= width - 2, "tree %d" % variant)


func test_only_the_water_moves() -> void:
	var view := TerrainView.new()
	view.tile_set = load("res://art/terrain.tres")
	view.water = ShaderMaterial.new()
	view.show_map(GameMap.new("Meadow", Vector2i(2, 2)))
	for layer in view.get_child_count():
		var has_ripples: bool = (view.get_child(layer) as TileMapLayer).material != null
		check_equal(has_ripples, layer == Catalog.WATER.layer, "ripples on layer %d" % layer)
	view.free()


func test_detail_pictures_are_complete() -> void:
	var source: TileSetAtlasSource = load("res://art/details.tres").get_source(0)
	for kind: DetailView.Kind in DetailView.CHANCES:
		for variant in DetailView.VARIANTS:
			check_true(source.has_tile(Vector2i(variant, kind)), "%d, variant %d" % [kind, variant])


func test_details_make_way_and_come_back() -> void:
	var map := GameMap.new("Meadow", Vector2i(20, 20))
	var view := DetailView.new()
	view.tile_set = load("res://art/details.tres")
	view.show_map(map)
	var before := view.get_used_cells()
	check_true(before.size() > 20, "flowers in the meadow")
	var flowers: Vector2i = before[0]
	map.lay_road(flowers)
	check_equal(view.get_cell_source_id(flowers), -1, "under a road")
	map.remove_road(flowers)
	var farm := Building.new(Catalog.FARM, Vector2i(8, 8))
	check_true(map.place_building(farm), "farm placed")
	for tile in Building.tiles_in(farm.area()):
		check_equal(view.get_cell_source_id(tile), -1, "under the farm at %s" % tile)
	map.remove_building(farm)
	var after := view.get_used_cells()
	before.sort()
	after.sort()
	check_equal(after, before, "the same flowers as before")
	view.free()


func test_first_map_has_every_kind_of_detail() -> void:
	var map := MapLoader.load_file("res://maps/first_clearing.json").map
	var found: Dictionary[DetailView.Kind, bool] = {}
	for y in map.size.y:
		for x in map.size.x:
			found[DetailView.detail_at(map, Vector2i(x, y))] = true
	for kind: DetailView.Kind in DetailView.CHANCES:
		check_true(found.has(kind), "kind %d" % kind)


func test_shadows_fall_away_from_the_light() -> void:
	for type in Catalog.BUILDINGS:
		var building := Building.new(type, Vector2i(3, 3))
		var ground := Grid.rect_of_area(building.area())
		var shape := ShadowView.shape_of(building)
		var right := 0.0
		for point in shape:
			check_true(point.x >= ground.position.x, "%s: nothing on the lit side" % type.label)
			right = maxf(right, point.x)
		var expected := ground.position.x + type.footing.y + type.height * ShadowView.SLANT.x
		check_true(absf(right - expected) < 0.01, "%s: how far it reaches" % type.label)
