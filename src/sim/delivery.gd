class_name Delivery
extends RefCounted
## One request for one item. Usually the building that needs the item asks for
## it. In a collection, a Storehouse takes away what another building has made.

enum Status { NO_GOODS, NO_ROAD, NO_CARRIER, WAITING, ON_ITS_WAY }

var item: ItemType
var to: Building
## Where the item comes from, or null while that isn't known.
var from: Building = null
## In a collection, the building to take the item from. Otherwise null.
var collects_from: Building = null
var status := Status.NO_GOODS
var ticks_waited := 0


func _init(wanted: ItemType, destination: Building) -> void:
	item = wanted
	to = destination


func is_collection() -> bool:
	return collects_from != null


## Whether a building is asking for something that isn't anywhere yet, so that
## there is nothing for a carrier to do.
func is_shortage() -> bool:
	return status == Status.NO_GOODS and not is_collection()


## Whether the player has to do something before this can go on.
func is_stuck() -> bool:
	return status < Status.WAITING
