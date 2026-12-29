class_name Carrier
extends Villager
## A villager who carries goods. They belong to no building. With empty hands
## they walk anywhere, but with goods they keep to the roads. Logistics tells
## them what to do.

## The job in hand, or null.
var delivery: Delivery = null
## What they are carrying, or null.
var carrying: ItemType = null


func is_free() -> bool:
	return delivery == null and carrying == null


## On the way to pick something up.
func is_fetching() -> bool:
	return delivery != null and carrying == null
