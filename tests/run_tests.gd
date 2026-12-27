extends SceneTree
## Runs every tests/test_*.gd file and exits with 1 if anything fails:
##   godot --headless --path . --script res://tests/run_tests.gd

const TestCase := preload("res://tests/test_case.gd")


func _initialize() -> void:
	var passed := 0
	var failed := 0
	for file in DirAccess.get_files_at("res://tests"):
		if not (file.begins_with("test_") and file.ends_with(".gd")) or file == "test_case.gd":
			continue
		var script: GDScript = load("res://tests/" + file)
		if script == null or not script.can_instantiate():
			print("FAIL  %s could not be loaded" % file)
			failed += 1
			continue
		for method in script.get_script_method_list():
			if not method.name.begins_with("test_"):
				continue
			var case: TestCase = script.new()
			case.call(method.name)
			# A script error stops a test early, so a test with no checks fails.
			if case.checks == 0:
				case.failures.append("made no checks")
			if case.failures.is_empty():
				passed += 1
				print("ok    %s %s" % [file, method.name])
			else:
				failed += 1
				for failure in case.failures:
					print("FAIL  %s %s: %s" % [file, method.name, failure])
	print("%d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 or passed == 0 else 0)
