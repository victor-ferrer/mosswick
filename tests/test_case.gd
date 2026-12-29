extends RefCounted
## Base for test files. Every method whose name starts with "test_" is run, each
## with a new object. A test may use await.

var tree: SceneTree
var checks := 0
var failures: Array[String] = []
## Set by the runner when the test has reached its end.
var is_done := false

var _nodes: Array[Node] = []


func check_equal(actual: Variant, expected: Variant, what: String) -> void:
	checks += 1
	if actual != expected:
		failures.append("%s: expected %s, got %s" % [what, expected, actual])


func check_true(condition: bool, what: String) -> void:
	check_equal(condition, true, what)


## Puts a scene on the screen until the test ends. "prepare" gets the scene
## before it starts.
func add_scene(path: String, prepare := Callable()) -> Node:
	var scene: PackedScene = load(path)
	var node := scene.instantiate()
	_nodes.append(node)
	if prepare.is_valid():
		prepare.call(node)
	tree.root.add_child(node)
	return node


func wait_frames(count: int) -> void:
	for i in count:
		await tree.process_frame


## Called by the runner, even after a failure.
func clean_up() -> void:
	for node in _nodes:
		if is_instance_valid(node):
			node.queue_free()
	_nodes.clear()
