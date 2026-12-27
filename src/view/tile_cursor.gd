extends Node2D
## Outlines the tile under the mouse.

const Grid := preload("res://src/view/grid.gd")

const NORMAL := Color("ffe9a8")
const REFUSED := Color("ff8a70")

var _tile := Vector2i.ZERO
var _colour := NORMAL


func point_at(tile: Vector2i, allowed := true) -> void:
	show()
	var colour := NORMAL if allowed else REFUSED
	if tile != _tile or colour != _colour:
		_tile = tile
		_colour = colour
		queue_redraw()


func _draw() -> void:
	var rect := Grid.rect_of(_tile)
	draw_rect(rect, Color(_colour, 0.18))
	draw_rect(rect.grow(-1.5), _colour, false, 3.0)
