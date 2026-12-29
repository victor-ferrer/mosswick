extends "res://tests/test_case.gd"

# Not the real file, so that running the tests never changes your settings.
const PATH := "user://test_settings.cfg"


func clean_up() -> void:
	super()
	DirAccess.remove_absolute(PATH)


func _write(text: String) -> void:
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func test_starting_values_are_within_their_limits() -> void:
	var settings := GameSettings.new()
	check_true(not GameSettings.entries().is_empty(), "there are settings")
	for entry in GameSettings.entries():
		var value: int = settings.get(entry.property)
		check_true(value >= entry.lowest and value <= entry.highest, entry.property)
	check_equal(settings.carriers, 5, "carriers")


func test_settings_are_remembered() -> void:
	check_equal(SettingsFile.load_settings(PATH).carriers, 5, "without a file")
	var settings := GameSettings.new()
	settings.carriers = 12
	check_true(SettingsFile.save_settings(settings, PATH), "saved")
	check_equal(SettingsFile.load_settings(PATH).carriers, 12, "loaded")


func test_nonsense_in_the_file_does_no_harm() -> void:
	_write("[game]\ncarriers=900\n")
	check_equal(SettingsFile.load_settings(PATH).carriers, 20, "too many")
	_write("[game]\ncarriers=-3\n")
	check_equal(SettingsFile.load_settings(PATH).carriers, 1, "too few")
	_write("[game]\ncarriers=\"lots\"\ndragons=7\n")
	check_equal(SettingsFile.load_settings(PATH).carriers, 5, "not a number")


func test_the_screen_saves_changes() -> void:
	var screen := add_scene("res://src/settings/settings_screen.tscn",
			func(node: Node) -> void: node.path = PATH)
	await wait_frames(1)
	var slider: HSlider = screen.slider_for(&"carriers")
	check_equal(int(slider.value), 5, "starts at the default")
	slider.value = 9
	check_equal(SettingsFile.load_settings(PATH).carriers, 9, "saved")
	(screen.get_node("%Defaults") as Button).pressed.emit()
	check_equal(int(slider.value), 5, "back to the default")
	check_equal(SettingsFile.load_settings(PATH).carriers, 5, "saved too")
