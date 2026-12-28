extends RefCounted
## Finds the shortest way across a map, using Godot's built-in AStarGrid2D.

const GameMap := preload("res://src/sim/game_map.gd")

var _map: GameMap
var _roads_only: bool
var _grid := AStarGrid2D.new()


## With "roads_only", nobody leaves the road, and there are no diagonal steps
## because roads don't join that way.
func _init(map: GameMap, roads_only := false) -> void:
	_map = map
	_roads_only = roads_only
	_grid.region = Rect2i(Vector2i.ZERO, map.size)
	# Diagonal steps are allowed only if both tiles beside them are free, so
	# nobody squeezes past the corner of a tree or a lake.
	_grid.diagonal_mode = (AStarGrid2D.DIAGONAL_MODE_NEVER if roads_only
			else AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES)
	_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_grid.update()
	refresh(_grid.region)


## Looks again at which tiles in this area can be walked on.
func refresh(area: Rect2i) -> void:
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var tile := Vector2i(x, y)
			var is_free := _map.has_road(tile) if _roads_only else _map.is_walkable(tile)
			_grid.set_point_solid(tile, not is_free)


## The tiles to walk, with both ends included. Empty if there is no way.
func find_path(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	if not _grid.is_in_boundsv(from) or not _grid.is_in_boundsv(to):
		return []
	if _grid.is_point_solid(to):
		return []
	# The ground may have changed under someone's feet. They can still walk away.
	var was_solid := _grid.is_point_solid(from)
	_grid.set_point_solid(from, false)
	var path := _grid.get_id_path(from, to)
	_grid.set_point_solid(from, was_solid)
	return path
