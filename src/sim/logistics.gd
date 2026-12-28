extends RefCounted
## Runs the deliveries. Buildings ask for goods, and free carriers take the
## oldest request that can be served.

signal carrier_added(carrier: Carrier)

const Building := preload("res://src/sim/building.gd")
const Carrier := preload("res://src/sim/carrier.gd")
const Delivery := preload("res://src/sim/delivery.gd")
const GameMap := preload("res://src/sim/game_map.gd")
const Goods := preload("res://src/sim/goods.gd")
const RoadNetwork := preload("res://src/sim/road_network.gd")

const CARRIERS_PER_STOREHOUSE := 3
## Ticks between two carriers leaving the same home, so they don't walk on top
## of each other.
const TICKS_BETWEEN_LEAVING := 6

## Every request not yet delivered, oldest first.
var deliveries: Array[Delivery] = []
var carriers: Array[Carrier] = []

var _map: GameMap
var _roads: RoadNetwork
var _roads_seen := 0
var _now := 0
# When the next carrier may leave each home.
var _next_leaving: Dictionary[Building, int] = {}


func _init(map: GameMap) -> void:
	_map = map
	_roads = RoadNetwork.new(map)
	map.building_placed.connect(_on_building_placed)


func tick() -> void:
	_now += 1
	for delivery in deliveries:
		delivery.ticks_waited += 1
	for carrier in carriers:
		carrier.tick()
	if _roads.version != _roads_seen:
		_roads_seen = _roads.version
		for carrier in carriers:
			if carrier.is_walking():
				_send_to_target(carrier)
	for carrier in carriers:
		if not carrier.is_walking():
			_carry_on(carrier)
	_post_requests()
	_give_out_work()


## The carrier doing this delivery, or null.
func carrier_of(delivery: Delivery) -> Carrier:
	for carrier in carriers:
		if carrier.delivery == delivery:
			return carrier
	return null


func _on_building_placed(building: Building) -> void:
	if building.type != Building.Type.STOREHOUSE:
		return
	for i in CARRIERS_PER_STOREHOUSE:
		var carrier := Carrier.new(building)
		carriers.append(carrier)
		carrier_added.emit(carrier)


# --- Requests ---

# One request per missing item, counting those already asked for.
func _post_requests() -> void:
	for building in _map.buildings:
		for goods: int in building.wanted():
			var expected := building.amount_of(goods)
			for delivery in deliveries:
				if delivery.to == building and delivery.goods == goods:
					expected += 1
			for i in building.wanted()[goods] - expected:
				deliveries.append(Delivery.new(goods, building))


func _give_out_work() -> void:
	for delivery in deliveries:
		if delivery.status == Delivery.Status.ON_ITS_WAY:
			continue
		delivery.from = _nearest_source(delivery)
		if delivery.from == null:
			delivery.status = (Delivery.Status.NO_ROAD if _has_any_source(delivery)
					else Delivery.Status.NO_GOODS)
			continue
		var carrier := _nearest_free_carrier(delivery.from)
		if carrier != null:
			_assign(carrier, delivery)
		elif carriers.any(_can_reach.bind(delivery.from)):
			delivery.status = Delivery.Status.WAITING
		else:
			delivery.status = Delivery.Status.NO_CARRIER


func _assign(carrier: Carrier, delivery: Delivery) -> void:
	if carrier.is_inside():
		_next_leaving[carrier.home] = _now + TICKS_BETWEEN_LEAVING
	delivery.status = Delivery.Status.ON_ITS_WAY
	carrier.delivery = delivery
	_send_to_target(carrier)


func _nearest_source(delivery: Delivery) -> Building:
	var best: Building = null
	var best_distance := 0
	for building in _map.buildings:
		if not _can_supply(building, delivery):
			continue
		if not _roads.are_joined(building.entrance(), delivery.to.entrance()):
			continue
		var distance := _roads.distance(building.entrance(), delivery.to.entrance())
		if best == null or distance < best_distance:
			best = building
			best_distance = distance
	return best


func _has_any_source(delivery: Delivery) -> bool:
	return _map.buildings.any(_can_supply.bind(delivery))


# A building never gives away what it needs itself. Items that a carrier is
# already coming for don't count either.
func _can_supply(building: Building, delivery: Delivery) -> bool:
	if building.wanted().has(delivery.goods):
		return false
	var left := building.amount_of(delivery.goods)
	for carrier in carriers:
		if (carrier.is_fetching() and carrier.delivery.from == building
				and carrier.delivery.goods == delivery.goods):
			left -= 1
	return left > 0


func _nearest_free_carrier(building: Building) -> Carrier:
	var best: Carrier = null
	var best_distance := 0
	for carrier in carriers:
		if not carrier.is_free() or not _can_reach(carrier, building):
			continue
		if carrier.is_inside() and _next_leaving.get(carrier.home, 0) > _now:
			continue
		var distance := _roads.distance(carrier.next_tile, building.entrance())
		if best == null or distance < best_distance:
			best = carrier
			best_distance = distance
	return best


# --- Carriers ---

# From inside, the only way out is a road at the door.
func _can_reach(carrier: Carrier, building: Building) -> bool:
	if carrier.is_inside():
		return _roads.are_joined(carrier.tile, building.entrance())
	return _roads.can_reach(carrier.next_tile, building.entrance())


# Where a carrier should be going, or null if there is nowhere to go.
func _target_of(carrier: Carrier) -> Building:
	if carrier.is_fetching():
		return carrier.delivery.from
	if carrier.delivery != null:
		return carrier.delivery.to
	if carrier.carrying != Goods.NOTHING:
		return _nearest_storehouse(carrier)
	return carrier.home


func _nearest_storehouse(carrier: Carrier) -> Building:
	var best: Building = null
	var best_distance := 0
	for building in _map.buildings:
		if building.type != Building.Type.STOREHOUSE or not _can_reach(carrier, building):
			continue
		var distance := _roads.distance(carrier.next_tile, building.entrance())
		if best == null or distance < best_distance:
			best = building
			best_distance = distance
	return best


func _send_to_target(carrier: Carrier) -> void:
	var path: Array[Vector2i] = []
	var target := _target_of(carrier)
	if target != null:
		path = _roads.find_path(carrier.next_tile, target.entrance())
	if path.is_empty():
		_give_up(carrier)
		# They finish the step they are on, and wait there.
		path = [carrier.next_tile]
	carrier.follow(path)


# The road is broken. The request goes back in the list for someone else. A
# carrier with full hands keeps the goods until a Storehouse can be reached.
func _give_up(carrier: Carrier) -> void:
	if carrier.delivery == null:
		return
	carrier.delivery.status = Delivery.Status.NO_ROAD
	carrier.delivery.from = null
	carrier.delivery = null


func _carry_on(carrier: Carrier) -> void:
	var target := _target_of(carrier)
	if target == null:
		return
	if carrier.tile == target.entrance():
		_arrive(carrier, target)
		target = _target_of(carrier)
	if target != null and carrier.tile != target.entrance():
		_send_to_target(carrier)


func _arrive(carrier: Carrier, building: Building) -> void:
	if carrier.is_fetching():
		building.change_amount(carrier.delivery.goods, -1)
		carrier.carrying = carrier.delivery.goods
	elif carrier.carrying != Goods.NOTHING:
		building.change_amount(carrier.carrying, 1)
		carrier.carrying = Goods.NOTHING
		deliveries.erase(carrier.delivery)
		carrier.delivery = null
