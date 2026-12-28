class_name Obstacle
extends RefCounted
## What stops something from being built. The rules only say what it is. Messages
## puts it into words for the player.

enum Kind { OUTSIDE, TERRAIN, TREE, BUILDING, ROAD, DOOR, NO_ROOM_AT_DOOR, PERSON }

var kind: Kind
## The kind of ground, for TERRAIN. Otherwise null.
var terrain: TerrainType = null
## The kind of building, for BUILDING and DOOR. Otherwise null.
var building: BuildingType = null


func _init(what: Kind) -> void:
	kind = what


static func of_terrain(type: TerrainType) -> Obstacle:
	var obstacle := Obstacle.new(Kind.TERRAIN)
	obstacle.terrain = type
	return obstacle


## The building itself, or its door.
static func of_building(what: Kind, type: BuildingType) -> Obstacle:
	var obstacle := Obstacle.new(what)
	obstacle.building = type
	return obstacle
