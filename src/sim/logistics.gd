class_name Logistics
extends RefCounted
## Runs the deliveries. Buildings ask for the goods they use, and Storehouses
## collect the goods that others make. Free carriers take the oldest request that
## can be served, and collect only when nobody is waiting for something.

signal carrier_added(carrier: Carrier)
signal carrier_removed(carrier: Carrier)

## Ticks between two carriers leaving the same home, so they don't walk on top
## of each other.
const TICKS_BETWEEN_LEAVING := 6

## Everything not yet delivered, oldest first.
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
	map.building_removed.connect(_on_building_removed)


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
	for i in building.type.carriers:
		var carrier := Carrier.new(building)
		carriers.append(carrier)
		carrier_added.emit(carrier)


# Its carriers leave, and nobody keeps a job that has to do with it.
func _on_building_removed(building: Building) -> void:
	_next_leaving.erase(building)
	for carrier: Carrier in carriers.duplicate():
		if carrier.home == building:
			_give_up(carrier)
			carriers.erase(carrier)
			carrier_removed.emit(carrier)
	for carrier in carriers:
		if carrier.delivery == null:
			continue
		if carrier.delivery.to == building or (
				carrier.is_fetching() and carrier.delivery.from == building):
			_give_up(carrier)
			if carrier.is_walking():
				_send_to_target(carrier)
		elif carrier.delivery.from == building:
			# Already picked up, so the delivery goes on without its origin.
			carrier.delivery.from = null
	_forget_requests(building)


# Drops the pending deliveries that made sense only with this building.
func _forget_requests(building: Building) -> void:
	for delivery: Delivery in deliveries.duplicate():
		if delivery.status == Delivery.Status.ON_ITS_WAY:
			continue
		if delivery.from == building:
			delivery.from = null
		if delivery.collects_from == building:
			deliveries.erase(delivery)
		elif delivery.to == building:
			# Another Storehouse can collect instead, if there is one.
			var other: Building = null
			if delivery.is_collection():
				other = _storehouse_for(delivery.collects_from)
			if other == null:
				deliveries.erase(delivery)
			else:
				delivery.to = other


# --- Requests ---

func _post_requests() -> void:
	# Go through the long list once and sort it by building.
	var asked: Dictionary[Building, int] = {}
	var offered: Dictionary[Building, Array] = {}
	for delivery in deliveries:
		if not delivery.is_collection():
			asked[delivery.to] = asked.get(delivery.to, 0) + 1
		elif delivery.status != Delivery.Status.ON_ITS_WAY:
			offered.get_or_add(delivery.collects_from, []).append(delivery)
	for building in _map.buildings:
		if building.type.uses != null:
			_ask_for_missing(building, asked.get(building, 0))
		if building.type.makes != null:
			_offer_for_collection(building, offered.get(building, []))


# One request per missing item, counting those already asked for.
func _ask_for_missing(building: Building, asked: int) -> void:
	for i in Building.LIMIT - building.amount_of(building.type.uses) - asked:
		deliveries.append(Delivery.new(building.type.uses, building))


# One collection per item that no carrier is coming for yet. If someone else got
# an item first, the newest collection is dropped.
func _offer_for_collection(building: Building, waiting: Array) -> void:
	var items := _unpromised(building, building.type.makes)
	if items == waiting.size():
		return
	var storehouse := _storehouse_for(building)
	if storehouse == null:
		return
	for i in items - waiting.size():
		var delivery := Delivery.new(building.type.makes, storehouse)
		delivery.collects_from = building
		deliveries.append(delivery)
	for i in waiting.size() - items:
		deliveries.erase(waiting.pop_back())


# Requests come before collections.
func _give_out_work() -> void:
	# If one delivery can't start, others just like it can't either. Copying the
	# answer saves most of the work in a large village.
	var held_up: Dictionary[Array, Delivery] = {}
	for is_collection: bool in [false, true]:
		for delivery in deliveries:
			if (delivery.is_collection() != is_collection
					or delivery.status == Delivery.Status.ON_ITS_WAY):
				continue
			var kind: Building = delivery.collects_from if is_collection else delivery.to
			var key := [is_collection, kind]
			if held_up.has(key):
				var same := held_up[key]
				delivery.status = same.status
				delivery.from = same.from
				delivery.to = same.to
				continue
			_try_to_start(delivery)
			if delivery.status != Delivery.Status.ON_ITS_WAY:
				held_up[key] = delivery


func _try_to_start(delivery: Delivery) -> void:
	if delivery.is_collection():
		if _unpromised(delivery.collects_from, delivery.item) == 0:
			return # Just promised to someone else.
		delivery.from = delivery.collects_from
		delivery.to = _storehouse_for(delivery.from)
		if not _roads.are_joined(delivery.from.entrance(), delivery.to.entrance()):
			delivery.status = Delivery.Status.NO_ROAD
			return
	else:
		delivery.from = _nearest_joined(delivery.to, _can_supply.bind(delivery))
		if delivery.from == null:
			var is_somewhere := _map.buildings.any(_can_supply.bind(delivery))
			delivery.status = (Delivery.Status.NO_ROAD if is_somewhere
					else Delivery.Status.NO_GOODS)
			return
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


# The nearest building by road for which "is_right" is true, or null.
func _nearest_joined(building: Building, is_right: Callable) -> Building:
	var best: Building = null
	var best_distance := 0
	for other in _map.buildings:
		if (not is_right.call(other)
				or not _roads.are_joined(other.entrance(), building.entrance())):
			continue
		var distance := _roads.distance(other.entrance(), building.entrance())
		if best == null or distance < best_distance:
			best = other
			best_distance = distance
	return best


func _is_storehouse(building: Building) -> bool:
	return building.type.is_storehouse


# The nearest one by road. If none is joined, the first one built, so that the
# task list can say which road is missing. Null if there are none at all.
func _storehouse_for(building: Building) -> Building:
	var nearest := _nearest_joined(building, _is_storehouse)
	if nearest != null:
		return nearest
	var all := _map.buildings.filter(_is_storehouse)
	return null if all.is_empty() else all[0]


# A building never gives away what it needs itself.
func _can_supply(building: Building, delivery: Delivery) -> bool:
	return (building.type.uses != delivery.item
			and _unpromised(building, delivery.item) > 0)


# How many of an item are inside that no carrier is coming for.
func _unpromised(building: Building, item: ItemType) -> int:
	var left := building.amount_of(item)
	for carrier in carriers:
		if (carrier.is_fetching() and carrier.delivery.from == building
				and carrier.delivery.item == item):
			left -= 1
	return left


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
	if carrier.carrying != null:
		return _nearest_storehouse(carrier)
	return carrier.home


func _nearest_storehouse(carrier: Carrier) -> Building:
	var best: Building = null
	var best_distance := 0
	for building in _map.buildings:
		if not _is_storehouse(building) or not _can_reach(carrier, building):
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


# The job can't be done. The request goes back in the list for someone else. A
# carrier with full hands keeps the goods until a Storehouse can be reached.
func _give_up(carrier: Carrier) -> void:
	if carrier.delivery == null:
		return
	if carrier.delivery.is_collection() and not carrier.is_fetching():
		# Already picked up, and any Storehouse will do, so nothing is pending.
		deliveries.erase(carrier.delivery)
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
		building.change_amount(carrier.delivery.item, -1)
		carrier.carrying = carrier.delivery.item
	elif carrier.carrying != null:
		building.change_amount(carrier.carrying, 1)
		carrier.carrying = null
		deliveries.erase(carrier.delivery)
		carrier.delivery = null
