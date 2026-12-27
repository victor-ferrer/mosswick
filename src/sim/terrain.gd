extends RefCounted
## The terrain types and what each one allows.

enum Type { GRASS, FOREST_FLOOR, DIRT, WATER, ROCK }

## "id" is the name used in map files. "label" is shown to the player.
const RULES := {
	Type.GRASS: { "id": "grass", "label": "Grass", "walkable": true, "buildable": true },
	Type.FOREST_FLOOR: { "id": "forest_floor", "label": "Forest floor", "walkable": true, "buildable": true },
	Type.DIRT: { "id": "dirt", "label": "Dirt", "walkable": true, "buildable": true },
	Type.WATER: { "id": "water", "label": "Water", "walkable": false, "buildable": false },
	Type.ROCK: { "id": "rock", "label": "Rock", "walkable": false, "buildable": false },
}


## Returns the type with this map-file name, or -1 if there is none.
static func from_id(id: String) -> int:
	for type in RULES:
		if RULES[type].id == id:
			return type
	return -1
