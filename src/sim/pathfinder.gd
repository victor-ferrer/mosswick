extends RefCounted
## Finds the shortest way across a map, using Godot's built-in AStarGrid2D.

const GameMap := preload("res://src/sim/game_map.gd")

var _map: GameMap
var _grid := AStarGrid2D.new()


func _init(map: GameMap) -> void:
	_map = map
	_grid.region = Rect2i(Vector2i.ZERO, map.size)
	# Diagonal steps are allowed only if both tiles beside them are free, so
	# nobody squeezes past the corner of a tree or a lake.
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_grid.update()
	refresh(_grid.region)


## Looks again at which tiles in this area can be walked on.
func refresh(area: Rect2i) -> void:
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var tile := Vector2i(x, y)
			_grid.set_point_solid(tile, not _map.is_walkable(tile))


## The tiles to walk, with both ends included. Empty if there is no way.
func find_path(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	if not _grid.is_in_boundsv(from) or not _grid.is_in_boundsv(to):
		return []
	if _grid.is_point_solid(from) or _grid.is_point_solid(to):
		return []
	return _grid.get_id_path(from, to)
