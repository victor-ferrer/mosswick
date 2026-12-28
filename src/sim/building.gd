extends RefCounted
## A building on the map, and the rules shared by each type.

const Goods := preload("res://src/sim/goods.gd")

enum Type { STOREHOUSE, FARM, MILL }

## "size" is the ground it covers. "door" is the column of the door, counted
## from the left. The door is always on the bottom edge. "starts_with" is what
## is inside when it is built, and "wants" is how much it tries to keep.
const RULES := {
	Type.STOREHOUSE: { "label": "Storehouse", "size": Vector2i(3, 2), "door": 1,
			"starts_with": {}, "wants": {} },
	Type.FARM: { "label": "Farm", "size": Vector2i(3, 3), "door": 0,
			"starts_with": { Goods.Type.GRAIN: 10 }, "wants": {} },
	Type.MILL: { "label": "Mill", "size": Vector2i(2, 2), "door": 0,
			"starts_with": {}, "wants": { Goods.Type.GRAIN: 6 } },
}

var type: Type
## The top left tile.
var tile: Vector2i

# How many of each item are inside.
var _stock := {}


func _init(building_type: Type, top_left: Vector2i) -> void:
	type = building_type
	tile = top_left
	_stock = RULES[type].starts_with.duplicate()


func label() -> String:
	return RULES[type].label


## How many of each item it tries to keep.
func wanted() -> Dictionary:
	return RULES[type].wants


func amount_of(goods: int) -> int:
	return _stock.get(goods, 0)


func change_amount(goods: int, by: int) -> void:
	_stock[goods] = amount_of(goods) + by


## The ground it covers.
func area() -> Rect2i:
	return Rect2i(tile, RULES[type].size)


## The tile in front of the door, just outside the building. Its road starts
## here.
func entrance() -> Vector2i:
	return tile + Vector2i(RULES[type].door, RULES[type].size.y)


## Where the top left tile must be for the entrance to be on this tile.
static func top_left_for(building_type: Type, entrance_tile: Vector2i) -> Vector2i:
	return entrance_tile - Vector2i(RULES[building_type].door, RULES[building_type].size.y)


static func tiles_in(rect: Rect2i) -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			tiles.append(Vector2i(x, y))
	return tiles
