class_name ToolButton
extends Button
## A square button in the toolbox: an icon, and its key in the corner. It is
## pressed by its input action too.

var action: StringName
var label := ""
## What to do once the tool is in hand.
var advice := ""

@onready var _key: Label = $Key


func set_up(tool_action: StringName, tool_label: String, tool_advice: String,
		tool_icon: Texture2D) -> void:
	name = tool_action
	action = tool_action
	label = tool_label
	advice = tool_advice
	icon = tool_icon
	var event := InputEventAction.new()
	event.action = action
	shortcut = Shortcut.new()
	shortcut.events = [event]


func _ready() -> void:
	_key.text = Messages.key_for(action)
