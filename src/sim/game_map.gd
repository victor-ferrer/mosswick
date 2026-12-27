extends RefCounted
## The land: a grid where every tile has exactly one terrain type.

const Terrain := preload("res://src/sim/terrain.gd")

var name := ""
var size := Vector2i.ZERO
## Things standing on the land, as { "type": String, "tile": Vector2i }.
var objects: Array[Dictionary] = []

# One number per tile, row after row. Tile (x, y) is at y * width + x.
var _terrain := PackedByteArray()


func _init(map_name: String, map_size: Vector2i) -> void:
	name = map_name
	size = map_size
	_terrain.resize(size.x * size.y)


func contains(tile: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, size).has_point(tile)


## The tile must be on the map.
func terrain_at(tile: Vector2i) -> int:
	return _terrain[tile.y * size.x + tile.x]


## The tile must be on the map.
func set_terrain(tile: Vector2i, type: int) -> void:
	_terrain[tile.y * size.x + tile.x] = type


func is_walkable(tile: Vector2i) -> bool:
	return contains(tile) and Terrain.RULES[terrain_at(tile)].walkable


func is_buildable(tile: Vector2i) -> bool:
	return contains(tile) and Terrain.RULES[terrain_at(tile)].buildable
