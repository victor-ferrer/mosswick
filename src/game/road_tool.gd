extends Node2D
## Lays or removes roads while the left button is held and dragged.

signal mode_changed(mode: Mode)

enum Mode { OFF, LAY, REMOVE }

const GameMap := preload("res://src/sim/game_map.gd")
const Grid := preload("res://src/view/grid.gd")

var mode := Mode.OFF

var _map: GameMap
var _dragging := false
var _last_tile := Vector2i.ZERO


func use_map(map: GameMap) -> void:
	_map = map


func set_mode(new_mode: Mode) -> void:
	if new_mode == mode:
		return
	mode = new_mode
	_dragging = false
	mode_changed.emit(mode)


## Why the tool can't do anything on this tile. Empty if it can.
func problem_at(tile: Vector2i) -> String:
	match mode:
		Mode.LAY:
			# Drawing over an existing road is harmless, so it is no problem.
			return "" if _map.has_road(tile) else _map.build_problem(tile)
		Mode.REMOVE:
			return "" if _map.has_road(tile) else "No road to remove"
	return ""


func _unhandled_input(event: InputEvent) -> void:
	if mode == Mode.OFF or _map == null or not event is InputEventMouse:
		return
	var tile := Grid.tile_at(get_canvas_transform().affine_inverse() * event.position)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragging = true
			_last_tile = tile
			_apply(tile)
		elif _dragging:
			_drag_to(tile)
			_dragging = false


# Every frame, because the camera can move the land under a mouse that is still.
func _process(_delta: float) -> void:
	if not _dragging:
		return
	# The button may have been released over the interface or outside the page.
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_dragging = false
		return
	_drag_to(Grid.tile_at(get_global_mouse_position()))


func _drag_to(tile: Vector2i) -> void:
	for step in Grid.line(_last_tile, tile):
		_apply(step)
	_last_tile = tile


# Tiles that can't take the change are skipped, and the drag goes on.
func _apply(tile: Vector2i) -> void:
	if mode == Mode.LAY:
		_map.lay_road(tile)
	else:
		_map.remove_road(tile)
