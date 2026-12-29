class_name GameSettings
extends Resource
## Everything the player can adjust before a game starts.
##
## To add a setting, add a line here with its range and starting value, and its
## name in Messages.SETTINGS. The settings screen and the saved file follow by
## themselves.

@export_range(1, 20) var carriers := 5


## What the settings screen needs to know about one setting.
class Entry:
	var property: StringName
	var lowest: int
	var highest: int


## Every setting above, in the same order.
static func entries() -> Array[Entry]:
	var found: Array[Entry] = []
	for property in GameSettings.new().get_property_list():
		if (property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE
				and property.hint == PROPERTY_HINT_RANGE):
			var limits: PackedStringArray = property.hint_string.split(",")
			var entry := Entry.new()
			entry.property = property.name
			entry.lowest = int(limits[0])
			entry.highest = int(limits[1])
			found.append(entry)
	return found
