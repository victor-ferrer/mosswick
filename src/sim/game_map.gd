class_name GameMap
extends RefCounted
## The land: a grid where every tile has exactly one terrain type, and can also
## hold a tree, a road or part of a building.

## Sent after a road is laid or removed.
signal road_changed(tile: Vector2i)
## Sent after a building is placed.
signal building_placed(building: Building)
## Sent after a building is removed.
signal building_removed(building: Building)

## The four sides of a tile. A road's links are the sum of the sides where
## another road or a door touches it, so every combination is a number from 0 to
## 15.
const SIDES: Dictionary[int, Vector2i] = {
	1: Vector2i.UP,
	2: Vector2i.RIGHT,
	4: Vector2i.DOWN,
	8: Vector2i.LEFT,
}

var name := ""
var size := Vector2i.ZERO
var buildings: Array[Building] = []

# One per tile, row after row. Tile (x, y) is at y * width + x.
var _terrain: Array[TerrainType] = []
# Used as sets: only the keys matter.
var _trees: Dictionary[Vector2i, bool] = {}
var _roads: Dictionary[Vector2i, bool] = {}
# Every covered tile, with the building that covers it.
var _covered: Dictionary[Vector2i, Building] = {}


func _init(map_name: String, map_size: Vector2i) -> void:
	name = map_name
	size = map_size
	_terrain.resize(size.x * size.y)
	_terrain.fill(Catalog.GRASS)


func contains(tile: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, size).has_point(tile)


## The tile must be on the map.
func terrain_at(tile: Vector2i) -> TerrainType:
	return _terrain[tile.y * size.x + tile.x]


## The tile must be on the map.
func set_terrain(tile: Vector2i, type: TerrainType) -> void:
	_terrain[tile.y * size.x + tile.x] = type


func add_tree(tile: Vector2i) -> void:
	_trees[tile] = true


func has_tree(tile: Vector2i) -> bool:
	return _trees.has(tile)


func tree_tiles() -> Array[Vector2i]:
	return _trees.keys()


func is_walkable(tile: Vector2i) -> bool:
	return (contains(tile) and terrain_at(tile).is_walkable
			and not has_tree(tile) and building_at(tile) == null)


func is_buildable(tile: Vector2i) -> bool:
	return obstacle_at(tile) == null


## What stops anything from being built on this tile, or null.
func obstacle_at(tile: Vector2i) -> Obstacle:
	if not contains(tile):
		return Obstacle.new(Obstacle.Kind.OUTSIDE)
	if not terrain_at(tile).is_buildable:
		return Obstacle.of_terrain(terrain_at(tile))
	if has_tree(tile):
		return Obstacle.new(Obstacle.Kind.TREE)
	if building_at(tile) != null:
		return Obstacle.of_building(Obstacle.Kind.BUILDING, building_at(tile).type)
	if has_road(tile):
		return Obstacle.new(Obstacle.Kind.ROAD)
	return null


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


## What stops this building from going here, or null.
func obstacle_to(building: Building) -> Obstacle:
	for tile in Building.tiles_in(building.area()):
		var obstacle := obstacle_at(tile)
		if obstacle != null:
			return obstacle
		if door_at(tile) != null:
			return Obstacle.of_building(Obstacle.Kind.DOOR, door_at(tile).type)
	if not is_walkable(building.entrance()):
		return Obstacle.new(Obstacle.Kind.NO_ROOM_AT_DOOR)
	return null


## Places a building if the ground allows it. Returns whether it did.
func place_building(building: Building) -> bool:
	if obstacle_to(building) != null:
		return false
	buildings.append(building)
	for tile in Building.tiles_in(building.area()):
		_covered[tile] = building
	building_placed.emit(building)
	return true


## Removes a building and everything inside. Returns whether it was there.
func remove_building(building: Building) -> bool:
	if not buildings.has(building):
		return false
	buildings.erase(building)
	for tile in Building.tiles_in(building.area()):
		_covered.erase(tile)
	building_removed.emit(building)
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
