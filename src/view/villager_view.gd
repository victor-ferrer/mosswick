extends Sprite2D
## Draws one villager. The image has a row for each direction (down, up, side)
## and a column for each frame of the walk.

const Grid := preload("res://src/view/grid.gd")
const Villager := preload("res://src/sim/villager.gd")

const FRAMES := 4
const FRAMES_PER_TILE := 4.0

enum Row { DOWN, UP, SIDE }

var _villager: Villager
var _row := Row.DOWN
var _walked := 0.0


func follow(villager: Villager) -> void:
	_villager = villager
	update_view(0.0)


func update_view(fraction: float) -> void:
	# The node sits at the feet, which is also the point y-sorting compares.
	var before := position
	position = (_villager.position(fraction) + Vector2(0.5, 0.75)) * Vector2(Grid.TILE_SIZE)
	if not _villager.is_walking():
		_walked = 0.0
		frame_coords = Vector2i(0, _row)
		return
	var step := _villager.next_tile - _villager.tile
	if step.x != 0:
		_row = Row.SIDE
		flip_h = step.x < 0
	else:
		_row = Row.DOWN if step.y > 0 else Row.UP
		flip_h = false
	# The legs follow the distance covered, so the feet don't slide.
	_walked += ((position - before) / Vector2(Grid.TILE_SIZE)).length()
	frame_coords = Vector2i(int(_walked * FRAMES_PER_TILE) % FRAMES, _row)
