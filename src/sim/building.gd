extends RefCounted
## A building on the map, and the rules shared by each type.

enum Type { STOREHOUSE, FARM, MILL }

## "size" is the ground it covers. "door" is the column of the door, counted
## from the left. The door is always on the bottom edge.
const RULES := {
	Type.STOREHOUSE: { "label": "Storehouse", "size": Vector2i(3, 2), "door": 1 },
	Type.FARM: { "label": "Farm", "size": Vector2i(3, 3), "door": 0 },
	Type.MILL: { "label": "Mill", "size": Vector2i(2, 2), "door": 0 },
}

var type: Type
## The top left tile.
var tile: Vector2i


func _init(building_type: Type, top_left: Vector2i) -> void:
	type = building_type
	tile = top_left


func label() -> String:
	return RULES[type].label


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
