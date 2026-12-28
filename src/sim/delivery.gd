extends RefCounted
## One request for one item. Usually the building that needs the item asks for
## it. In a collection, a Storehouse takes away what another building has made.

const Building := preload("res://src/sim/building.gd")

enum Status { NO_GOODS, NO_ROAD, NO_CARRIER, WAITING, ON_ITS_WAY }

## What the player reads.
const LABELS := {
	Status.NO_GOODS: "Nothing to deliver",
	Status.NO_ROAD: "No road between the doors",
	Status.NO_CARRIER: "No carrier on this road",
	Status.WAITING: "Waiting for a carrier",
	Status.ON_ITS_WAY: "On its way",
}

var goods: int
var to: Building
## Where the item comes from, or null while that isn't known.
var from: Building = null
## In a collection, the building to take the item from. Otherwise null.
var collects_from: Building = null
var status := Status.NO_GOODS
var ticks_waited := 0


func _init(item: int, destination: Building) -> void:
	goods = item
	to = destination


func is_collection() -> bool:
	return collects_from != null


## Whether the player has to do something before this can go on.
func is_stuck() -> bool:
	return status < Status.WAITING
