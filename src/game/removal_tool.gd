class_name RemovalTool
extends Node2D
## Removes the building you click. The building under the mouse turns red first.

signal changed

const COLOUR := Color("ff7a60")

var _is_active := false
var _world: World
var _target: Building = null


func use_world(world: World) -> void:
	_world = world


func set_active(is_wanted: bool) -> void:
	if is_wanted == _is_active:
		return
	_is_active = is_wanted
	_target = null
	changed.emit()
	queue_redraw()


func is_active() -> bool:
	return _is_active


func _unhandled_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if not _is_active or click == null or click.button_index != MOUSE_BUTTON_LEFT:
		return
	if click.pressed:
		var tile := Grid.tile_at(get_canvas_transform().affine_inverse() * click.position)
		var building := _world.map.building_at(tile)
		if building != null:
			_world.map.remove_building(building)


# Every frame, because the camera can move the land under a mouse that is still.
func _process(_delta: float) -> void:
	if not _is_active:
		return
	var target := _world.map.building_at(Grid.tile_at(get_global_mouse_position()))
	if target != _target:
		_target = target
		queue_redraw()


func _draw() -> void:
	if _target == null:
		return
	var ground := Grid.rect_of_area(_target.area())
	var picture := _target.type.picture
	draw_texture(picture, Vector2(ground.position.x, ground.end.y - picture.get_height()),
			Color(COLOUR, 0.75))
	draw_rect(ground.grow(2), COLOUR, false, 4.0)
