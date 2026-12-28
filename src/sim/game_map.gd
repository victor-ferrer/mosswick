extends RefCounted
## The land: a grid where every tile has exactly one terrain type, and can also
## hold a tree, a road or part of a building.

## Sent after a road is laid or removed.
signal road_changed(tile: Vector2i)
## Sent after a building is placed.
signal building_placed(building: Building)

const Building := preload("res://src/sim/building.gd")
const Terrain := preload("res://src/sim/terrain.gd")

## The four sides of a tile. A road's links are the sum of the sides where
## another road or a door touches it, so every combination is a number from 0 to 15.
const SIDES := {
	1: Vector2i.UP,
	2: Vector2i.RIGHT,
	4: Vector2i.DOWN,
	8: Vector2i.LEFT,
}

var name := ""
var size := Vector2i.ZERO
var buildings: Array[Building] = []

# One number per tile, row after row. Tile (x, y) is at y * width + x.
var _terrain := PackedByteArray()
# Used as sets: only the keys matter.
var _trees: Dictionary[Vector2i, bool] = {}
var _roads: Dictionary[Vector2i, bool] = {}
# Every covered tile, with the building that covers it.
var _covered: Dictionary[Vector2i, Building] = {}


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


func add_tree(tile: Vector2i) -> void:
	_trees[tile] = true


func has_tree(tile: Vector2i) -> bool:
	return _trees.has(tile)


func tree_tiles() -> Array[Vector2i]:
	return _trees.keys()


func is_walkable(tile: Vector2i) -> bool:
	return (contains(tile) and Terrain.RULES[terrain_at(tile)].walkable
			and not has_tree(tile) and building_at(tile) == null)


func is_buildable(tile: Vector2i) -> bool:
	return build_problem(tile).is_empty()


## Why nothing can be built here, in words for the player. Empty if it can.
func build_problem(tile: Vector2i) -> String:
	if not contains(tile):
		return "Outside the map"
	var rules: Dictionary = Terrain.RULES[terrain_at(tile)]
	if not rules.buildable:
		return "Can't build on %s" % rules.label.to_lower()
	if has_tree(tile):
		return "A tree is in the way"
	if building_at(tile) != null:
		return "The %s is in the way" % building_at(tile).label()
	if has_road(tile):
		return "There is a road here"
	return ""


func has_road(tile: Vector2i) -> bool:
	return _roads.has(tile)


func road_tiles() -> Array[Vector2i]:
	return _roads.keys()


## Lays a road if the tile allows it. Returns whether it did.
func lay_road(tile: Vector2i) -> bool:
	if not is_buildable(tile):
		return false
	_roads[tile] = true
	road_changed.emit(tile)
	return true


## Removes the road, if there is one. Returns whether it did.
func remove_road(tile: Vector2i) -> bool:
	if not _roads.erase(tile):
		return false
	road_changed.emit(tile)
	return true


## The building that covers this tile, or null.
func building_at(tile: Vector2i) -> Building:
	return _covered.get(tile)


## The building whose door opens onto this tile, or null.
func door_at(tile: Vector2i) -> Building:
	for building in buildings:
		if building.entrance() == tile:
			return building
	return null


## Why this building can't go here, in words for the player. Empty if it can.
func placement_problem(building: Building) -> String:
	for tile in Building.tiles_in(building.area()):
		var problem := build_problem(tile)
		if not problem.is_empty():
			return problem
		if door_at(tile) != null:
			return "That would block the door of the %s" % door_at(tile).label()
	if not is_walkable(building.entrance()):
		return "The door needs free ground in front of it"
	return ""


## Places a building if the ground allows it. Returns whether it did.
func place_building(building: Building) -> bool:
	if not placement_problem(building).is_empty():
		return false
	buildings.append(building)
	for tile in Building.tiles_in(building.area()):
		_covered[tile] = building
	building_placed.emit(building)
	return true


## Which sides of this tile touch another road or a door. See SIDES.
func road_links(tile: Vector2i) -> int:
	var links := 0
	for side: int in SIDES:
		if has_road(tile + SIDES[side]):
			links += side
	# Doors are always above their entrance.
	if door_at(tile) != null:
		links |= 1
	return links
