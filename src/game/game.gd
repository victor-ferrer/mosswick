extends Node2D
## The game screen. Loads the map and connects the rules to what you see.

const GameMap := preload("res://src/sim/game_map.gd")
const Grid := preload("res://src/view/grid.gd")
const MapLoader := preload("res://src/sim/map_loader.gd")
const Terrain := preload("res://src/sim/terrain.gd")

const MAP_PATH := "res://maps/first_clearing.json"

var _map: GameMap

@onready var _terrain_view: TileMapLayer = $TerrainView
@onready var _cursor: Node2D = $TileCursor
@onready var _camera: Camera2D = $MapCamera
@onready var _tile_info: Label = %TileInfo


func _ready() -> void:
	var result := MapLoader.load_file(MAP_PATH)
	if result.map == null:
		_tile_info.text = "The map could not be loaded.\n" + result.error
		_cursor.hide()
		_camera.set_process(false)
		_camera.set_process_unhandled_input(false)
		set_process(false)
		return
	_map = result.map
	_terrain_view.show_map(_map)
	_camera.set_bounds(Rect2(Vector2.ZERO, _map.size * Grid.TILE_SIZE))


# Checked every frame because the land also moves under a mouse that is still.
func _process(_delta: float) -> void:
	var tile := Grid.tile_at(get_global_mouse_position())
	if _map.contains(tile):
		_cursor.point_at(tile)
		_tile_info.text = _describe(tile)
	else:
		_cursor.hide()
		_tile_info.text = _map.name


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://src/title/title_screen.tscn")


func _describe(tile: Vector2i) -> String:
	return "%s\nColumn %d, row %d\nWalk: %s   Build: %s" % [
		Terrain.RULES[_map.terrain_at(tile)].label, tile.x, tile.y,
		"yes" if _map.is_walkable(tile) else "no",
		"yes" if _map.is_buildable(tile) else "no",
	]
