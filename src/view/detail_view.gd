class_name DetailView
extends TileMapLayer
## Scatters small things on the ground, such as flowers and reeds. They mean
## nothing to the rules, and make way for roads and buildings.

## In the order of the rows in art/details.png.
enum Kind { NONE = -1, FLOWERS, FOREST_PLANTS, PEBBLES, LILY_PADS, REEDS }

const VARIANTS := 4
## Out of 100 tiles, how many have each kind.
const CHANCES: Dictionary[Kind, int] = {
	Kind.FLOWERS: 14,
	Kind.FOREST_PLANTS: 16,
	Kind.PEBBLES: 12,
	Kind.LILY_PADS: 7,
	Kind.REEDS: 55,
}

var _map: GameMap


func show_map(map: GameMap) -> void:
	_map = map
	_map.road_changed.connect(_redraw)
	_map.building_placed.connect(_redraw_ground)
	_map.building_removed.connect(_redraw_ground)
	clear()
	for y in map.size.y:
		for x in map.size.x:
			_redraw(Vector2i(x, y))


## What grows or lies on this tile. It depends only on the map and the tile, so
## flowers come back where they were when a building goes.
static func detail_at(map: GameMap, tile: Vector2i) -> Kind:
	if map.has_tree(tile) or map.has_road(tile) or map.building_at(tile) != null:
		return Kind.NONE
	var kind := _kind_for(map, tile)
	if kind == Kind.NONE or posmod(hash(tile), 100) >= CHANCES[kind]:
		return Kind.NONE
	return kind


static func _kind_for(map: GameMap, tile: Vector2i) -> Kind:
	match map.terrain_at(tile):
		Catalog.GRASS:
			return Kind.FLOWERS
		Catalog.FOREST_FLOOR:
			return Kind.FOREST_PLANTS
		Catalog.DIRT:
			return Kind.PEBBLES
		Catalog.WATER:
			var below := tile + Vector2i.DOWN
			# Reeds stand in the water, with their feet against the near bank.
			if map.contains(below) and map.terrain_at(below) != Catalog.WATER:
				return Kind.REEDS
			return Kind.LILY_PADS
	return Kind.NONE


func _redraw(tile: Vector2i) -> void:
	var kind := detail_at(_map, tile)
	if kind == Kind.NONE:
		erase_cell(tile)
	else:
		@warning_ignore("integer_division")
		var variant := posmod(hash(tile) / 100, VARIANTS)
		set_cell(tile, 0, Vector2i(variant, kind))


func _redraw_ground(building: Building) -> void:
	for tile in Building.tiles_in(building.area()):
		_redraw(tile)
