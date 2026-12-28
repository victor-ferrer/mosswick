extends RefCounted
## A building on the map, and the rules shared by each type.

const Goods := preload("res://src/sim/goods.gd")

enum Type { STOREHOUSE, FARM, MILL }

## The most a building holds of an item it uses or makes. Storehouses have no
## limit.
const LIMIT := 10

## "size" is the ground it covers. "door" is the column of the door, counted
## from the left. The door is always on the bottom edge. "starts_with" is what
## is inside when it is built. A building that makes something turns one of what
## it "uses" into one of what it "makes", and that takes "ticks".
const RULES := {
	Type.STOREHOUSE: { "label": "Storehouse", "size": Vector2i(3, 2), "door": 1,
			"starts_with": {}, "uses": Goods.NOTHING, "makes": Goods.NOTHING, "ticks": 0 },
	Type.FARM: { "label": "Farm", "size": Vector2i(3, 3), "door": 0,
			"starts_with": { Goods.Type.GRAIN: 10 },
			"uses": Goods.NOTHING, "makes": Goods.Type.GRAIN, "ticks": 80 },
	Type.MILL: { "label": "Mill", "size": Vector2i(2, 2), "door": 0,
			"starts_with": {},
			"uses": Goods.Type.GRAIN, "makes": Goods.Type.FLOUR, "ticks": 60 },
}

var type: Type
## The top left tile.
var tile: Vector2i
## How many items it has made since it was built.
var total_made := 0

# How many of each item are inside.
var _stock := {}
# Until the item being made is ready. 0 when not working.
var _ticks_left := 0


func _init(building_type: Type, top_left: Vector2i) -> void:
	type = building_type
	tile = top_left
	_stock = RULES[type].starts_with.duplicate()


func label() -> String:
	return RULES[type].label


## The item it needs for its work, or Goods.NOTHING.
func uses() -> int:
	return RULES[type].uses


## The item it makes, or Goods.NOTHING.
func makes() -> int:
	return RULES[type].makes


func is_working() -> bool:
	return _ticks_left > 0


## How far along the item being made is, from 0 to 1.
func progress() -> float:
	return 1.0 - float(_ticks_left) / RULES[type].ticks if is_working() else 0.0


## Why it can't start on the next item, in words for the player. Empty if it can.
func work_problem() -> String:
	if makes() != Goods.NOTHING and amount_of(makes()) >= LIMIT:
		return "Stopped: no room for more %s" % Goods.LABELS[makes()].to_lower()
	if uses() != Goods.NOTHING and amount_of(uses()) == 0:
		return "Waiting for %s" % Goods.LABELS[uses()].to_lower()
	return ""


func tick() -> void:
	if makes() == Goods.NOTHING:
		return
	if not is_working():
		if not work_problem().is_empty():
			return
		if uses() != Goods.NOTHING:
			change_amount(uses(), -1)
		_ticks_left = RULES[type].ticks
	_ticks_left -= 1
	if _ticks_left == 0:
		change_amount(makes(), 1)
		total_made += 1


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
