class_name BuildingTool
extends Node2D
## Places one building. A see-through picture shows where it would go: the mouse
## holds the tile in front of the door, because that is where the road will be.

signal changed

const GOOD := Color("b8f0a0")
const BAD := Color("ff7a60")

## What is being placed, or null.
var type: BuildingType = null

var _world: World
var _entrance := Vector2i.ZERO


func use_world(world: World) -> void:
	_world = world


func choose(new_type: BuildingType) -> void:
	if new_type == type:
		return
	type = new_type
	changed.emit()
	queue_redraw()


func is_active() -> bool:
	return type != null


## Why the building can't go where the mouse is. Empty if it can.
func problem() -> String:
	return _world.placement_problem(_planned())


func _planned() -> Building:
	return Building.new(type, Building.top_left_for(type, _entrance))


func _unhandled_input(event: InputEvent) -> void:
	if not is_active() or not event is InputEventMouseButton:
		return
	if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_entrance = Grid.tile_at(get_canvas_transform().affine_inverse() * event.position)
		if _world.place_building(_planned()):
			choose(null)
		# Otherwise the same click would also send the villager.
		get_viewport().set_input_as_handled()


# Redrawn every frame, because a villager may walk in or out of the way.
func _process(_delta: float) -> void:
	if is_active():
		_entrance = Grid.tile_at(get_global_mouse_position())
		queue_redraw()


func _draw() -> void:
	if not is_active():
		return
	var building := _planned()
	var colour := GOOD if problem().is_empty() else BAD
	var ground := Grid.rect_of_area(building.area())
	draw_rect(ground, Color(colour, 0.35))
	var corner := Vector2(ground.position.x, ground.end.y - type.picture.get_height())
	draw_texture(type.picture, corner, Color(colour, 0.7))
	# Red squares show exactly which tiles are the trouble.
	for tile in Building.tiles_in(building.area()):
		if not _world.map.build_problem(tile).is_empty():
			draw_rect(Grid.rect_of(tile).grow(-2), Color(BAD, 0.6))
	var step := Grid.rect_of(building.entrance())
	draw_rect(step.grow(-1.5), colour, false, 3.0)
	var middle := step.get_center()
	var arrow := PackedVector2Array([Vector2(-10, 6), Vector2(10, 6), Vector2(0, -9)])
	draw_colored_polygon(Transform2D(0.0, middle) * arrow, colour)
