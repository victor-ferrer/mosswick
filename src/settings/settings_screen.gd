extends Control
## Lets the player adjust the settings. Makes one row for each, and saves every
## change at once.

const TITLE_SCREEN := "res://src/title/title_screen.tscn"

## Where the settings are kept. Tests use another file.
var path := SettingsFile.PATH

var _settings: GameSettings
var _sliders: Dictionary[StringName, HSlider] = {}

@onready var _rows: GridContainer = %Rows
@onready var _note: Label = %Note


func _ready() -> void:
	_settings = SettingsFile.load_settings(path)
	for entry in GameSettings.entries():
		_add_row(entry)
	(%Defaults as Button).pressed.connect(_restore_defaults)
	(%Back as Button).pressed.connect(_go_back)


func slider_for(property: StringName) -> HSlider:
	return _sliders.get(property)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_go_back()


func _add_row(entry: GameSettings.Entry) -> void:
	var label := Label.new()
	label.text = Messages.SETTINGS.get(entry.property, entry.property)
	_rows.add_child(label)

	var slider := HSlider.new()
	slider.min_value = entry.lowest
	slider.max_value = entry.highest
	slider.value = _settings.get(entry.property)
	slider.custom_minimum_size = Vector2(260, 44)
	_rows.add_child(slider)
	_sliders[entry.property] = slider

	var number := Label.new()
	number.text = str(int(slider.value))
	number.custom_minimum_size = Vector2(40, 0)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_rows.add_child(number)

	slider.value_changed.connect(func(value: float) -> void:
		number.text = str(int(value))
		_change(entry.property, int(value)))


func _change(property: StringName, value: int) -> void:
	_settings.set(property, value)
	var is_saved := SettingsFile.save_settings(_settings, path)
	_note.text = Messages.SETTINGS_APPLY_LATER if is_saved else Messages.SETTINGS_NOT_SAVED


func _restore_defaults() -> void:
	var defaults := GameSettings.new()
	for property in _sliders:
		_sliders[property].value = defaults.get(property)


func _go_back() -> void:
	get_tree().change_scene_to_file(TITLE_SCREEN)
