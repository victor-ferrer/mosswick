extends RefCounted
## Knows which places are joined by road, and the way between them.

const GameMap := preload("res://src/sim/game_map.gd")
const Pathfinder := preload("res://src/sim/pathfinder.gd")

const NO_NETWORK := -1

## Goes up by one whenever a road is laid or removed.
var version := 0

var _map: GameMap
var _pathfinder: Pathfinder
# Every road tile, with the number of the network it belongs to. Two tiles are
# joined if their numbers match, which is much quicker than finding a path.
var _network_of: Dictionary[Vector2i, int] = {}
# Path lengths already worked out, by start and end.
var _distances: Dictionary[Vector4i, int] = {}
var _is_stale := true


func _init(map: GameMap) -> void:
	_map = map
	_pathfinder = Pathfinder.new(map, true)
	map.road_changed.connect(_on_road_changed)


## Whether an unbroken road joins two tiles.
func are_joined(a: Vector2i, b: Vector2i) -> bool:
	_number_networks()
	return _network_of.has(a) and _network_of.get(a) == _network_of.get(b, NO_NETWORK)


## Whether someone standing at "from" can get to "to" by road. If the road under
## their feet has gone, they may step onto a road next to them.
func can_reach(from: Vector2i, to: Vector2i) -> bool:
	if _map.has_road(from):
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
	_number_networks()
	var key := Vector4i(from.x, from.y, to.x, to.y)
	if not _distances.has(key):
		_distances[key] = find_path(from, to).size()
	return _distances[key]


func _on_road_changed(tile: Vector2i) -> void:
	version += 1
	_is_stale = true
	_pathfinder.refresh(Rect2i(tile, Vector2i.ONE))


# Starts at a road tile, gives the same number to everything it touches, and
# repeats with the next number until no road is left.
func _number_networks() -> void:
	if not _is_stale:
		return
	_is_stale = false
	_network_of.clear()
	_distances.clear()
	var number := 0
	for start in _map.road_tiles():
		if _network_of.has(start):
			continue
		_network_of[start] = number
		var to_visit: Array[Vector2i] = [start]
		while not to_visit.is_empty():
			var tile: Vector2i = to_visit.pop_back()
			for side: Vector2i in GameMap.SIDES.values():
				var next := tile + side
				if _map.has_road(next) and not _network_of.has(next):
					_network_of[next] = number
					to_visit.append(next)
		number += 1
