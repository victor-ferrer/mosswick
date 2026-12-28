class_name MapCamera
extends Camera2D
## Moves over the map: WASD or arrow keys, dragging with the right or middle
## mouse button, and the wheel to zoom.

const ZOOM_LEVELS: Array[float] = [0.5, 0.75, 1.0, 1.5, 2.0]
const START_ZOOM := 2
## Screen pixels per second, so it feels the same at every zoom level.
const KEY_SPEED := 900.0

var _bounds := Rect2()
var _zoom_index := START_ZOOM


## Sets the area the camera must stay in, and centres on it.
func set_bounds(bounds: Rect2) -> void:
	_bounds = bounds
	position = bounds.get_center()


## Centres the camera on a place in the world, as far as the bounds allow.
func centre_on(place: Vector2) -> void:
	_move_to(place)


## The closest camera centre that shows nothing outside the bounds. If the view
## is larger than the bounds in one direction, it is centred in that direction.
static func clamp_centre(centre: Vector2, view: Vector2, bounds: Rect2) -> Vector2:
	var result := bounds.get_center()
	for axis in 2:
		if view[axis] < bounds.size[axis]:
			result[axis] = clampf(centre[axis],
					bounds.position[axis] + view[axis] / 2,
					bounds.end[axis] - view[axis] / 2)
	return result


func _process(delta: float) -> void:
	var direction := Vector2(
		_held(KEY_D, KEY_RIGHT) - _held(KEY_A, KEY_LEFT),
		_held(KEY_S, KEY_DOWN) - _held(KEY_W, KEY_UP))
	_move_to(position + direction.normalized() * KEY_SPEED * delta / zoom.x)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if event.button_mask & (MOUSE_BUTTON_MASK_RIGHT | MOUSE_BUTTON_MASK_MIDDLE):
			_move_to(position - event.relative / zoom.x)
	elif event is InputEventMouseButton and event.pressed:
		# Interface nodes pass the wheel on even when they stop clicks, so check
		# that the mouse isn't over one of them.
		if get_viewport().gui_get_hovered_control() != null:
			return
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_change_zoom(1, event.position)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_change_zoom(-1, event.position)


# Zooms while keeping the same spot of land under the mouse.
func _change_zoom(step: int, mouse: Vector2) -> void:
	var from_centre := mouse - get_viewport_rect().size / 2
	var spot := position + from_centre / zoom.x
	_zoom_index = clampi(_zoom_index + step, 0, ZOOM_LEVELS.size() - 1)
	zoom = Vector2.ONE * ZOOM_LEVELS[_zoom_index]
	_move_to(spot - from_centre / zoom.x)


func _move_to(centre: Vector2) -> void:
	position = clamp_centre(centre, get_viewport_rect().size / zoom.x, _bounds)


# Physical keys go by position, so WASD also works on an AZERTY keyboard.
func _held(letter: Key, arrow: Key) -> float:
	var is_held := Input.is_physical_key_pressed(letter) or Input.is_physical_key_pressed(arrow)
	return 1.0 if is_held else 0.0
