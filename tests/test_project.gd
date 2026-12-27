extends "res://tests/test_case.gd"


func test_main_scene_loads() -> void:
	var path: String = ProjectSettings.get_setting("application/run/main_scene")
	var scene: PackedScene = load(path)
	check_true(scene != null and scene.can_instantiate(), "main scene can be created")


func test_web_build_needs_no_special_headers() -> void:
	# GitHub Pages can't send the headers a threaded build needs.
	var presets := ConfigFile.new()
	check_equal(presets.load("res://export_presets.cfg"), OK, "export presets load")
	check_equal(presets.get_value("preset.0.options", "variant/thread_support"), false, "threads")
