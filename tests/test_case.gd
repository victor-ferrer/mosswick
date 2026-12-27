extends RefCounted
## Base for test files. Every method whose name starts with "test_" is run.

var checks := 0
var failures: Array[String] = []


func check_equal(actual: Variant, expected: Variant, what: String) -> void:
	checks += 1
	if actual != expected:
		failures.append("%s: expected %s, got %s" % [what, expected, actual])


func check_true(condition: bool, what: String) -> void:
	check_equal(condition, true, what)
