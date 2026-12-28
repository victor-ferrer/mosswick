class_name Catalog
extends RefCounted
## Everything that exists in the game, by name. The details are in the files.

const GRAIN: ItemType = preload("res://data/items/grain.tres")
const FLOUR: ItemType = preload("res://data/items/flour.tres")

const GRASS: TerrainType = preload("res://data/terrains/grass.tres")
const FOREST_FLOOR: TerrainType = preload("res://data/terrains/forest_floor.tres")
const DIRT: TerrainType = preload("res://data/terrains/dirt.tres")
const WATER: TerrainType = preload("res://data/terrains/water.tres")
const ROCK: TerrainType = preload("res://data/terrains/rock.tres")

const STOREHOUSE: BuildingType = preload("res://data/buildings/storehouse.tres")
const FARM: BuildingType = preload("res://data/buildings/farm.tres")
const MILL: BuildingType = preload("res://data/buildings/mill.tres")

const ITEMS: Array[ItemType] = [GRAIN, FLOUR]
const TERRAINS: Array[TerrainType] = [GRASS, FOREST_FLOOR, DIRT, WATER, ROCK]
const BUILDINGS: Array[BuildingType] = [STOREHOUSE, FARM, MILL]


## The terrain with this map-file name, or null.
static func terrain_with_id(id: String) -> TerrainType:
	for terrain in TERRAINS:
		if terrain.id == id:
			return terrain
	return null
