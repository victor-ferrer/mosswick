class_name Toolbar
extends HBoxContainer
## The buttons along the bottom: one for each building in the Catalog, and two
## for roads. It only says what was chosen. The game decides what that means.

signal building_chosen(type: BuildingType)
signal road_mode_chosen(mode: RoadTool.Mode)

const TOOL_BUTTON := preload("res://src/ui/tool_button.tscn")

var _building_buttons: Dictionary[BuildingType, Button] = {}
var _road_buttons: Dictionary[RoadTool.Mode, Button] = {}


func _ready() -> void:
	for type in Catalog.BUILDINGS:
		var button := _add_button(type.label, type.action, "Click to place it")
		button.pressed.connect(func() -> void: building_chosen.emit(type))
		_building_buttons[type] = button
	_add_road_button(RoadTool.Mode.LAY, "Lay road", &"lay_road")
	_add_road_button(RoadTool.Mode.REMOVE, "Remove road", &"remove_road")


## Shows which tool is in hand. A null type or the mode OFF means none.
func show_choice(type: BuildingType, mode: RoadTool.Mode) -> void:
	for other in _building_buttons:
		_building_buttons[other].set_pressed_no_signal(other == type)
	for other in _road_buttons:
		_road_buttons[other].set_pressed_no_signal(other == mode)


func disable() -> void:
	for button: Button in get_children():
		button.disabled = true


func _add_road_button(mode: RoadTool.Mode, label: String, action: StringName) -> void:
	var button := _add_button(label, action, "Hold the left button and drag")
	button.pressed.connect(func() -> void: road_mode_chosen.emit(mode))
	_road_buttons[mode] = button


# The button is named after its action, such as "lay_road".
func _add_button(label: String, action: StringName, tooltip: String) -> Button:
	var button: Button = TOOL_BUTTON.instantiate()
	button.name = action
	button.text = "%s (%s)" % [label, Messages.key_for(action)]
	button.tooltip_text = tooltip
	var event := InputEventAction.new()
	event.action = action
	button.shortcut = Shortcut.new()
	button.shortcut.events = [event]
	add_child(button)
	return button
