class_name SettingsFile
extends RefCounted
## Keeps the settings between visits. In a browser, Godot stores "user://" in the
## browser itself.

const PATH := "user://settings.cfg"
const SECTION := "game"


## Always gives usable settings. Whatever is missing or makes no sense in the
## file keeps its starting value.
static func load_settings(path := PATH) -> GameSettings:
	var settings := GameSettings.new()
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return settings
	for entry in GameSettings.entries():
		var value: Variant = file.get_value(SECTION, entry.property, null)
		if value is int:
			settings.set(entry.property, clampi(value, entry.lowest, entry.highest))
	return settings


## Returns whether it could be saved.
static func save_settings(settings: GameSettings, path := PATH) -> bool:
	var file := ConfigFile.new()
	for entry in GameSettings.entries():
		file.set_value(SECTION, entry.property, settings.get(entry.property))
	return file.save(path) == OK
