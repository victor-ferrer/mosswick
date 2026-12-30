class_name Messages
extends RefCounted
## What the game tells the player, all in one place. A translation would start
## here and with the labels in data.

const NOBODY_CAN_STAND_THERE := "Nobody can stand there"
const NO_WAY_THERE := "There is no way to get there"
const NO_ROAD_TO_REMOVE := "No road to remove"
const NO_BUILDING_TO_REMOVE := "No building to remove"

const HOW_TO_PLACE := "click where its door should open"
const HOW_TO_REMOVE_BUILDING := "click a building"
const HOW_TO_DRAG := "hold the left button and drag"

## What the task list says about a task. NO_GOODS is not here because it is a
## shortage: see about_shortage().
const DELIVERY_STATUS: Dictionary[Delivery.Status, String] = {
	Delivery.Status.NO_ROAD: "No road between the doors",
	Delivery.Status.NO_CARRIER: "No carrier can get there",
	Delivery.Status.WAITING: "Waiting for a carrier",
	Delivery.Status.ON_ITS_WAY: "On its way",
}
## The name of each setting in GameSettings.
const SETTINGS: Dictionary[StringName, String] = {
	&"carriers": "Carriers at the start",
}
const SETTINGS_APPLY_LATER := "Saved. It applies to the next game you start."
const SETTINGS_NOT_SAVED := "This could not be saved. It will be lost when you leave."


## Why something can't be built. Empty if there is no obstacle.
static func about_obstacle(obstacle: Obstacle) -> String:
	if obstacle == null:
		return ""
	match obstacle.kind:
		Obstacle.Kind.OUTSIDE:
			return "Outside the map"
		Obstacle.Kind.TERRAIN:
			return "Can't build on %s" % obstacle.terrain.label.to_lower()
		Obstacle.Kind.TREE:
			return "A tree is in the way"
		Obstacle.Kind.BUILDING:
			return "The %s is in the way" % obstacle.building.label
		Obstacle.Kind.ROAD:
			return "There is a road here"
		Obstacle.Kind.DOOR:
			return "That would block the door of the %s" % obstacle.building.label
		Obstacle.Kind.NO_ROOM_AT_DOOR:
			return "The door needs free ground in front of it"
		Obstacle.Kind.PERSON:
			return "Someone is standing there"
	return ""


## What will happen if this building is removed. It may be null.
static func about_removal(building: Building) -> String:
	if building == null:
		return NO_BUILDING_TO_REMOVE
	var lines := PackedStringArray(["Click to remove it"])
	if not building.is_empty():
		lines.append("What is inside will be lost")
	return "\n".join(lines)


## How the work in a building is going. Empty if there is nothing to say.
static func about_work(building: Building) -> String:
	match building.state():
		Building.State.WORKING:
			return "Working: %d%%" % int(building.progress() * 100)
		Building.State.FULL:
			return "Stopped: no room for more %s" % building.type.makes.label.to_lower()
		Building.State.WAITING:
			return "Waiting for %s" % building.type.uses.label.to_lower()
	return ""


## Why a building has to go without an item.
static func about_shortage(item: ItemType, is_made: bool) -> String:
	if is_made:
		return "Used faster than it is made"
	return "Nobody makes %s" % item.label.to_lower()


## The key for an action, such as "R". Empty if it has none.
static func key_for(action: StringName) -> String:
	for event in InputMap.action_get_events(action):
		var key := event as InputEventKey
		if key != null:
			return key.as_text_keycode()
	return ""
