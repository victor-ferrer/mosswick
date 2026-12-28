class_name Toolbox
extends PanelContainer
## The player's tools: one for each building in the Catalog, and those for roads
## and for removing things. It only says which tool was chosen, by the name of
## its input action. The game decides what that means.

signal tool_chosen(action: StringName)

const TOOL_BUTTON := preload("res://src/ui/tool_button.tscn")
const LAY_ROAD := &"lay_road"
const REMOVE_ROAD := &"remove_road"
const REMOVE_BUILDING := &"remove_building"
## No tool in hand.
const NOTHING := &""

var _buttons: Dictionary[StringName, ToolButton] = {}
var _in_hand := NOTHING
var _pointed_at := NOTHING

@onready var _title: Label = $Margin/Rows/Title
@onready var _buildings: HBoxContainer = $Margin/Rows/Groups/Buildings/Buttons
@onready var _roads: HBoxContainer = $Margin/Rows/Groups/Roads/Buttons


func _ready() -> void:
	for type in Catalog.BUILDINGS:
		_add_button(_buildings, type.action, type.label, Messages.HOW_TO_PLACE, type.icon)
	_add_button(_buildings, REMOVE_BUILDING, "Remove building", Messages.HOW_TO_REMOVE_BUILDING,
			preload("res://art/icons/remove_building.png"))
	_add_button(_roads, LAY_ROAD, "Lay road", Messages.HOW_TO_DRAG,
			preload("res://art/icons/lay_road.png"))
	_add_button(_roads, REMOVE_ROAD, "Remove road", Messages.HOW_TO_DRAG,
			preload("res://art/icons/remove_road.png"))
	_update_title()


## Shows which tool is in hand, or NOTHING.
func show_choice(action: StringName) -> void:
	_in_hand = action
	for other in _buttons:
		_buttons[other].set_pressed_no_signal(other == action)
	_update_title()


func button_for(action: StringName) -> ToolButton:
	return _buttons.get(action)


func disable() -> void:
	for button: ToolButton in _buttons.values():
		button.disabled = true


func _add_button(group: HBoxContainer, action: StringName, label: String, advice: String,
		icon: Texture2D) -> void:
	var button: ToolButton = TOOL_BUTTON.instantiate()
	button.set_up(action, label, advice, icon)
	button.pressed.connect(func() -> void: tool_chosen.emit(action))
	button.mouse_entered.connect(_point_at.bind(action))
	button.mouse_exited.connect(_point_at.bind(NOTHING))
	group.add_child(button)
	_buttons[action] = button


func _point_at(action: StringName) -> void:
	_pointed_at = action
	_update_title()


# Icons need words too. The title names the tool under the mouse, or else the
# one in hand.
func _update_title() -> void:
	var button := button_for(_in_hand if _pointed_at == NOTHING else _pointed_at)
	_title.text = "Toolbox" if button == null else "%s: %s" % [button.label, button.advice]
