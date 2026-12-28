class_name MapCamera
extends Camera2D
## Moves over the map: with the move and zoom actions of the Input Map, or by
## dragging with the right or middle mouse button.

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
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	_move_to(position + direction * KEY_SPEED * delta / zoom.x)


func _unhandled_input(event: InputEvent) -> void:
	var motion := event as InputEventMouseMotion
	if motion != null:
		if motion.button_mask & (MOUSE_BUTTON_MASK_RIGHT | MOUSE_BUTTON_MASK_MIDDLE):
			_move_to(position - motion.relative / zoom.x)
		return
	var step := 0
	if event.is_action_pressed(&"zoom_in"):
		step = 1
	elif event.is_action_pressed(&"zoom_out"):
		step = -1
	# Interface nodes pass the wheel on even when they stop clicks, so check that
	# the mouse isn't over one of them.
	if step != 0 and get_viewport().gui_get_hovered_control() == null:
		_change_zoom(step, get_viewport().get_mouse_position())


# Zooms while keeping the same spot of land under the mouse.
func _change_zoom(step: int, mouse: Vector2) -> void:
	var from_centre := mouse - get_viewport_rect().size / 2
	var spot := position + from_centre / zoom.x
	_zoom_index = clampi(_zoom_index + step, 0, ZOOM_LEVELS.size() - 1)
	zoom = Vector2.ONE * ZOOM_LEVELS[_zoom_index]
	_move_to(spot - from_centre / zoom.x)


func _move_to(centre: Vector2) -> void:
	position = clamp_centre(centre, get_viewport_rect().size / zoom.x, _bounds)
