extends RefCounted
## Everything in the game that follows rules: the land and who lives on it.

const GameMap := preload("res://src/sim/game_map.gd")
const Pathfinder := preload("res://src/sim/pathfinder.gd")
const Villager := preload("res://src/sim/villager.gd")

var map: GameMap
var villagers: Array[Villager] = []

var _pathfinder: Pathfinder


func _init(world_map: GameMap) -> void:
	map = world_map
	_pathfinder = Pathfinder.new(map)


func add_villager(tile: Vector2i) -> Villager:
	var villager := Villager.new(tile)
	villagers.append(villager)
	return villager


## Sends a villager to a tile. If there is no way, returns false and the
## villager carries on as before.
func send(villager: Villager, to: Vector2i) -> bool:
	var path := _pathfinder.find_path(villager.next_tile, to)
	if path.is_empty():
		return false
	villager.follow(path)
	return true


## The walkable tile closest to the middle of the map, or (-1, -1) if the whole
## map is blocked.
func middle_tile() -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_distance := INF
	for y in map.size.y:
		for x in map.size.x:
			var tile := Vector2i(x, y)
			var distance := Vector2(tile).distance_squared_to(Vector2(map.size) / 2)
			if distance < best_distance and map.is_walkable(tile):
				best = tile
				best_distance = distance
	return best


## Moves the whole world on by one tick.
func tick() -> void:
	for villager in villagers:
		villager.tick()
