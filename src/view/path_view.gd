extends Node2D
## Shows the way a villager is about to walk: a dot per tile, and a ring at the
## end.

const Grid := preload("res://src/view/grid.gd")
const Villager := preload("res://src/sim/villager.gd")

const COLOUR := Color("fff3cf")

var _shown: Array[Vector2i] = []


func update_view(villager: Villager) -> void:
	var ahead := villager.tiles_ahead()
	if ahead != _shown:
		_shown = ahead
		queue_redraw()


func _draw() -> void:
	if _shown.is_empty():
		return
	for i in _shown.size() - 1:
		draw_circle(Grid.rect_of(_shown[i]).get_center(), 4.0, Color(COLOUR, 0.75))
	# Squashed like the tiles, so the ring lies flat on the ground.
	draw_set_transform(Grid.rect_of(_shown[-1]).get_center(), 0.0, Vector2(1.0, 0.75))
	draw_arc(Vector2.ZERO, 20.0, 0.0, TAU, 32, COLOUR, 4.0)
