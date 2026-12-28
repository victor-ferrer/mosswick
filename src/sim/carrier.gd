extends "res://src/sim/villager.gd"
## A villager who lives in a Storehouse and carries goods along the roads.
## Logistics tells them what to do.

const Building := preload("res://src/sim/building.gd")
const Delivery := preload("res://src/sim/delivery.gd")
const Goods := preload("res://src/sim/goods.gd")

var home: Building
## The job in hand, or null.
var delivery: Delivery = null
## What they are carrying, or Goods.NOTHING.
var carrying: int = Goods.NOTHING


func _init(home_building: Building) -> void:
	super(home_building.entrance())
	home = home_building


func is_free() -> bool:
	return delivery == null and carrying == Goods.NOTHING


## Resting at home, out of sight.
func is_inside() -> bool:
	return is_free() and not is_walking() and tile == home.entrance()


## On the way to pick something up.
func is_fetching() -> bool:
	return delivery != null and carrying == Goods.NOTHING
