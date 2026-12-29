class_name Villager
extends RefCounted
## Someone who walks from tile to tile, a little further on every tick.

const TICKS_PER_STEP := 4
## A diagonal is about 1.4 times as long, so it takes longer.
const TICKS_PER_DIAGONAL := 6

## The last tile reached.
var tile: Vector2i
## The tile being walked to. The same as "tile" when standing still.
var next_tile: Vector2i

# Tiles still to visit after next_tile.
var _path: Array[Vector2i] = []
var _ticks_done := 0
var _ticks_needed := 0


func _init(start: Vector2i) -> void:
	tile = start
	next_tile = start


func is_walking() -> bool:
	return next_tile != tile


## Where the journey ends.
func destination() -> Vector2i:
	return next_tile if _path.is_empty() else _path[-1]


## Every tile still ahead, starting with the one being walked to.
func tiles_ahead() -> Array[Vector2i]:
	var ahead: Array[Vector2i] = []
	if is_walking():
		ahead.append(next_tile)
		ahead.append_array(_path)
	return ahead


## Starts a new journey. The path must begin at next_tile: a step already under
## way is finished first, so nobody ever stops between two tiles.
func follow(path: Array[Vector2i]) -> void:
	_path = path.slice(1)
	if not is_walking():
		_start_next_step()


## Puts them somewhere else at once, standing still.
func move_to(new_tile: Vector2i) -> void:
	tile = new_tile
	next_tile = new_tile
	_path.clear()
	_ticks_done = 0


func tick() -> void:
	if not is_walking():
		return
	_ticks_done += 1
	if _ticks_done == _ticks_needed:
		tile = next_tile
		_start_next_step()


## Where they are, counted in tiles. "fraction" is how far we are between two
## ticks, from 0 to 1, so that drawing can be smoother than the rules.
func position(fraction := 0.0) -> Vector2:
	if not is_walking():
		return Vector2(tile)
	return Vector2(tile).lerp(Vector2(next_tile), (_ticks_done + fraction) / _ticks_needed)


func _start_next_step() -> void:
	_ticks_done = 0
	if _path.is_empty():
		return
	next_tile = _path.pop_front()
	var step := next_tile - tile
	_ticks_needed = TICKS_PER_DIAGONAL if step.x != 0 and step.y != 0 else TICKS_PER_STEP
