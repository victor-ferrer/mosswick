extends "res://tests/test_case.gd"
## These tests are broken on purpose. They prove that the runner notices, so
## GitHub checks that running this folder fails. See publish.yml.


func test_crash_after_a_check() -> void:
	check_true(true, "this one is fine")
	var nothing: Node = null
	nothing.get_name()


func test_crash_after_waiting() -> void:
	check_true(true, "this one is fine")
	await wait_frames(2)
	var nothing: Node = null
	nothing.get_name()


func test_wrong_answer() -> void:
	check_equal(1 + 1, 3, "sum")


func test_no_checks() -> void:
	pass
