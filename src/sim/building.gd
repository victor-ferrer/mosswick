class_name Building
extends RefCounted
## A building on the map: where it is, what is inside and how its work is going.
## What is the same for all buildings of a kind is in BuildingType.

## IDLE means that nothing is stopping it, or that it is not a kind that works.
enum State { IDLE, WORKING, FULL, WAITING }

## The most a building holds of an item it uses or makes. Storehouses have no
## limit.
const LIMIT := 10

var type: BuildingType
## The top left tile.
var tile: Vector2i
## How many items it has made since it was built.
var total_made := 0

# How many of each item are inside.
var _stock: Dictionary[ItemType, int] = {}
# Until the item being made is ready. 0 when not working.
var _ticks_left := 0


func _init(building_type: BuildingType, top_left: Vector2i) -> void:
	type = building_type
	tile = top_left
	_stock = type.starts_with.duplicate()


func label() -> String:
	return type.label


func is_working() -> bool:
	return _ticks_left > 0


## How far along the item being made is, from 0 to 1.
func progress() -> float:
	return 1.0 - float(_ticks_left) / type.ticks if is_working() else 0.0


## How its work is going. FULL is for lack of room, WAITING for lack of what it
## uses.
func state() -> State:
	if is_working():
		return State.WORKING
	if type.makes != null and amount_of(type.makes) >= LIMIT:
		return State.FULL
	if type.uses != null and amount_of(type.uses) == 0:
		return State.WAITING
	return State.IDLE


func tick() -> void:
	if type.makes == null:
		return
	if not is_working():
		if state() != State.IDLE:
			return
		if type.uses != null:
			change_amount(type.uses, -1)
		_ticks_left = type.ticks
	_ticks_left -= 1
	if _ticks_left == 0:
		change_amount(type.makes, 1)
		total_made += 1


## Whether nothing is stored inside.
func is_empty() -> bool:
	return _stock.values().all(func(amount: int) -> bool: return amount == 0)


func amount_of(item: ItemType) -> int:
	return _stock.get(item, 0)


func change_amount(item: ItemType, by: int) -> void:
	_stock[item] = amount_of(item) + by


## The ground it covers.
func area() -> Rect2i:
	return Rect2i(tile, type.size)


## The tile in front of the door, just outside the building. Its road starts
## here.
func entrance() -> Vector2i:
	return tile + Vector2i(type.door, type.size.y)


## Where the top left tile must be for the entrance to be on this tile.
static func top_left_for(building_type: BuildingType, entrance_tile: Vector2i) -> Vector2i:
	return entrance_tile - Vector2i(building_type.door, building_type.size.y)


static func tiles_in(rect: Rect2i) -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			tiles.append(Vector2i(x, y))
	return tiles
