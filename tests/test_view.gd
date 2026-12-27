extends "res://tests/test_case.gd"

const Grid := preload("res://src/view/grid.gd")
const MapCamera := preload("res://src/view/map_camera.gd")
const Terrain := preload("res://src/sim/terrain.gd")
const TerrainView := preload("res://src/view/terrain_view.gd")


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
	check_equal(MapCamera.clamp_centre(Vector2(-50, 9999), view, bounds), Vector2(200, 700), "corner")
	check_equal(MapCamera.clamp_centre(Vector2(500, 400), view, bounds), Vector2(500, 400), "middle")
	check_equal(MapCamera.clamp_centre(Vector2(0, 0), Vector2(2000, 200), bounds), Vector2(500, 100), "wide view")


func test_tile_image_covers_every_terrain() -> void:
	var tiles: TileSet = load("res://art/terrain.tres")
	check_equal(tiles.tile_size, Grid.TILE_SIZE, "tile size")
	var source: TileSetAtlasSource = tiles.get_source(0)
	for type in Terrain.RULES:
		for variant in TerrainView.VARIANTS:
			check_true(source.has_tile(Vector2i(variant, type)), "tile %d of terrain %d" % [variant, type])
