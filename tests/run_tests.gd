extends SceneTree
## Runs every test_*.gd file in a folder and exits with 1 if anything fails:
##   godot --headless --path . --script res://tests/run_tests.gd
## To run another folder, add its path at the end, after two dashes:
##   ... --script res://tests/run_tests.gd -- res://tests/must_fail

const TestCase := preload("res://tests/test_case.gd")

const DEFAULT_FOLDER := "res://tests"
## A test that waits longer than this has got stuck.
const MAX_SECONDS := 20.0


## Notices every error that Godot reports. An error ends a test early without
## telling anyone, so the test would otherwise look as if it had passed.
class ErrorCatcher:
	extends Logger

	var errors: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String,
			rationale: String, _editor_notify: bool, error_type: int,
			_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type != ERROR_TYPE_WARNING:
			var text := code if rationale.is_empty() else rationale
			errors.append("%s (%s:%d)" % [text, file, line])


var _catcher := ErrorCatcher.new()


func _initialize() -> void:
	OS.add_logger(_catcher)
	var arguments := OS.get_cmdline_user_args()
	_run_folder(DEFAULT_FOLDER if arguments.is_empty() else arguments[0])


func _run_folder(folder: String) -> void:
	# Nodes can only be added once the first frame has started.
	await process_frame
	var passed := 0
	var failed := 0
	for file in DirAccess.get_files_at(folder):
		if not (file.begins_with("test_") and file.ends_with(".gd")) or file == "test_case.gd":
			continue
		var script: GDScript = load(folder.path_join(file))
		if script == null or not script.can_instantiate():
			print("FAIL  %s could not be loaded" % file)
			failed += 1
			continue
		for method in script.get_script_method_list():
			var test: String = method.name
			if not test.begins_with("test_"):
				continue
			var failures: Array[String] = await _run_test(script, test)
			if failures.is_empty():
				passed += 1
				print("ok    %s %s" % [file, test])
			else:
				failed += 1
				for failure in failures:
					print("FAIL  %s %s: %s" % [file, test, failure])
	print("%d passed, %d failed" % [passed, failed])
	OS.remove_logger(_catcher)
	quit(1 if failed > 0 or passed == 0 else 0)


func _run_test(script: GDScript, test: String) -> Array[String]:
	_catcher.errors.clear()
	var case: TestCase = script.new()
	case.tree = self
	# Not awaited here: a test that crashes while waiting never comes back.
	_call_test(case, test)
	var give_up_at := Time.get_ticks_msec() + int(MAX_SECONDS * 1000)
	while not case.is_done and _catcher.errors.is_empty():
		if Time.get_ticks_msec() > give_up_at:
			case.failures.append("did not finish in %d seconds" % int(MAX_SECONDS))
			break
		await process_frame
	case.clean_up()
	for error in _catcher.errors:
		case.failures.append("error: " + error)
	if case.checks == 0:
		case.failures.append("made no checks")
	return case.failures


func _call_test(case: TestCase, test: String) -> void:
	await case.call(test)
	case.is_done = true
