extends Node2D
## Outlines the buildings of a task for a few seconds.

const Building := preload("res://src/sim/building.gd")
const Grid := preload("res://src/view/grid.gd")

const COLOUR := Color("ffe9a8")
const SECONDS := 3.0

var _buildings: Array[Building] = []
var _seconds_left := 0.0


## Either building may be null.
func show_buildings(from: Building, to: Building) -> void:
	_buildings.clear()
	for building: Building in [from, to]:
		if building != null:
			_buildings.append(building)
	_seconds_left = SECONDS
	queue_redraw()


func _process(delta: float) -> void:
	if _seconds_left > 0.0:
		_seconds_left -= delta
		queue_redraw()


func _draw() -> void:
	if _seconds_left <= 0.0:
		return
	# Fades out during the last second.
	var colour := Color(COLOUR, minf(_seconds_left, 1.0))
	for building in _buildings:
		var ground := Rect2(building.area().position * Grid.TILE_SIZE, building.area().size * Grid.TILE_SIZE)
		draw_rect(ground.grow(4), colour, false, 5.0)
