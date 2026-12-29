class_name WalkNetwork
extends RefCounted
## Knows which places are joined, and the way between them. There are two of
## these: one for roads, and one for all the ground that can be walked on.

const NO_AREA := -1

## Goes up by one whenever something changes.
var version := 0

var _map: GameMap
var _roads_only: bool
var _pathfinder: Pathfinder
# Every tile, with the number of the area it belongs to. Two tiles are joined if
# their numbers match, which is much quicker than finding a path.
var _area_of: Dictionary[Vector2i, int] = {}
# Path lengths already worked out, by start and end.
var _distances: Dictionary[Vector4i, int] = {}
var _is_stale := true


func _init(map: GameMap, roads_only: bool) -> void:
	_map = map
	_roads_only = roads_only
	_pathfinder = Pathfinder.new(map, roads_only)
	if roads_only:
		map.road_changed.connect(
				func(tile: Vector2i) -> void: _refresh(Rect2i(tile, Vector2i.ONE)))
	else:
		map.building_placed.connect(
				func(building: Building) -> void: _refresh(building.area()))
		map.building_removed.connect(
				func(building: Building) -> void: _refresh(building.area()))


## Whether two tiles are joined without a break.
func are_joined(a: Vector2i, b: Vector2i) -> bool:
	_number_areas()
	return _area_of.has(a) and _area_of.get(a) == _area_of.get(b, NO_AREA)


## Whether someone standing at "from" can get to "to". If the ground under their
## feet no longer counts, they may step onto a tile next to them that does.
func can_reach(from: Vector2i, to: Vector2i) -> bool:
	if _includes(from):
		return are_joined(from, to)
	return GameMap.SIDES.values().any(
			func(side: Vector2i) -> bool: return are_joined(from + side, to))


## The tiles to walk, with both ends included. Empty if there is no way.
func find_path(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	if not can_reach(from, to):
		return []
	return _pathfinder.find_path(from, to)


## The number of tiles on the way. Only for places that can be reached.
func distance(from: Vector2i, to: Vector2i) -> int:
	_number_areas()
	var key := Vector4i(from.x, from.y, to.x, to.y)
	if not _distances.has(key):
		_distances[key] = find_path(from, to).size()
	return _distances[key]


func _includes(tile: Vector2i) -> bool:
	return _map.has_road(tile) if _roads_only else _map.is_walkable(tile)


func _refresh(area: Rect2i) -> void:
	version += 1
	_is_stale = true
	_pathfinder.refresh(area)


# Starts at a tile, gives the same number to everything it touches, and repeats
# with the next number until no tile is left.
func _number_areas() -> void:
	if not _is_stale:
		return
	_is_stale = false
	_area_of.clear()
	_distances.clear()
	var number := 0
	for start in _all_tiles():
		if _area_of.has(start):
			continue
		_area_of[start] = number
		var to_visit: Array[Vector2i] = [start]
		while not to_visit.is_empty():
			var tile: Vector2i = to_visit.pop_back()
			for side: Vector2i in GameMap.SIDES.values():
				var next := tile + side
				if not _area_of.has(next) and _includes(next):
					_area_of[next] = number
					to_visit.append(next)
		number += 1


func _all_tiles() -> Array[Vector2i]:
	if _roads_only:
		return _map.road_tiles()
	return Building.tiles_in(Rect2i(Vector2i.ZERO, _map.size)).filter(_includes)
