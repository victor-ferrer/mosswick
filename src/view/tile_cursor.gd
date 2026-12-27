extends Node2D
## Outlines the tile under the mouse.

const Grid := preload("res://src/view/grid.gd")

const COLOUR := Color("ffe9a8")

var _tile := Vector2i.ZERO


func point_at(tile: Vector2i) -> void:
	show()
	if tile != _tile:
		_tile = tile
		queue_redraw()


func _draw() -> void:
	var rect := Grid.rect_of(_tile)
	draw_rect(rect, Color(COLOUR, 0.18))
	draw_rect(rect.grow(-1.5), COLOUR, false, 3.0)
