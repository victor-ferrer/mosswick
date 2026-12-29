class_name World
extends RefCounted
## Everything in the game that follows rules: the land and who lives on it.

var map: GameMap
var villagers: Array[Villager] = []
var logistics: Logistics

var _ground: WalkNetwork


func _init(world_map: GameMap) -> void:
	map = world_map
	# First, so that it is up to date when the others hear of a change.
	_ground = WalkNetwork.new(map, false)
	logistics = Logistics.new(map, _ground)
	map.building_placed.connect(_on_building_placed)


func add_villager(tile: Vector2i) -> Villager:
	var villager := Villager.new(tile)
	villagers.append(villager)
	return villager


## Adds carriers around the middle of the map, a little apart.
func add_carriers(count: int) -> void:
	var middle := middle_tile()
	if not map.contains(middle):
		return
	var is_good := func(tile: Vector2i) -> bool:
		return (tile.x + tile.y - middle.x - middle.y) % 2 == 0 and not _is_occupied(tile)
	for i in count:
		var tile := logistics.nearest_tile(middle, is_good)
		logistics.add_carrier(middle if tile == Logistics.NOWHERE else tile)


func _is_occupied(tile: Vector2i) -> bool:
	return (villagers + (logistics.carriers as Array)).any(
			func(villager: Villager) -> bool: return villager.tile == tile)


## Sends a villager to a tile. If there is no way, returns false and the
## villager carries on as before.
func send(villager: Villager, to: Vector2i) -> bool:
	var path := _ground.find_path(villager.next_tile, to)
	if path.is_empty():
		return false
	villager.follow(path)
	return true


## What stops this building from going here, or null. Carriers don't: they step
## out of the way.
func obstacle_to(building: Building) -> Obstacle:
	for villager in villagers:
		if (building.area().has_point(villager.tile)
				or building.area().has_point(villager.next_tile)):
			return Obstacle.new(Obstacle.Kind.PERSON)
	return map.obstacle_to(building)


## Places a building if it fits. Returns whether it did.
func place_building(building: Building) -> bool:
	return obstacle_to(building) == null and map.place_building(building)


# Anyone on the move may have planned to walk where the building now stands.
func _on_building_placed(_building: Building) -> void:
	for villager in villagers:
		if villager.is_walking() and not send(villager, villager.destination()):
			# There is no way left, so they stop at the end of this step.
			villager.follow([villager.next_tile])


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
	for building in map.buildings:
		building.tick()
	logistics.tick()
