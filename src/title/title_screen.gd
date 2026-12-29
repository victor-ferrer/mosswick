extends Control
## The title screen. Draws a small forest from plain shapes, with fireflies
## that move on simulation ticks.

const GUIDE_URL := "https://victor-ferrer.github.io/mosswick/learn/"
const TREE_COUNT := 26
const FIREFLY_COUNT := 18
const LEAF_COLOURS: Array[Color] = [
	Color("2f5a43"), Color("3f7048"), Color("56864c"), Color("6f9a55"),
]

var _clock := SimClock.new()
var _trees: Array[Dictionary] = []
var _fireflies: Array[Dictionary] = []

@onready var _version: Label = %Version


func _ready() -> void:
	_version.text = "v%s" % ProjectSettings.get_setting("application/config/version")
	%Play.pressed.connect(_on_play_pressed)
	%Play.grab_focus()
	%Settings.pressed.connect(_on_settings_pressed)
	%Guide.pressed.connect(func() -> void: OS.shell_open(GUIDE_URL))
	# A fixed seed gives the same forest on every visit.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in TREE_COUNT:
		_trees.append({
			"x": (i + rng.randf_range(0.1, 0.9)) / TREE_COUNT,
			"depth": rng.randf(),
			"size": rng.randf_range(0.8, 1.25),
			"colour": LEAF_COLOURS[rng.randi() % LEAF_COLOURS.size()],
		})
	# Far trees first, so near ones are drawn over them.
	_trees.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.depth < b.depth)
	for i in FIREFLY_COUNT:
		_fireflies.append({
			"x": rng.randf(),
			"y": rng.randf_range(0.5, 0.92),
			"phase": rng.randf_range(0.0, TAU),
		})


func _process(delta: float) -> void:
	_clock.advance(delta)
	queue_redraw()


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://src/game/game.tscn")


func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://src/settings/settings_screen.tscn")


func _draw() -> void:
	var ground := size.y * 0.7
	draw_rect(Rect2(0, ground, size.x, size.y - ground), Color("24483a"))
	for tree in _trees:
		var foot := Vector2(tree.x * size.x, ground + tree.depth * size.y * 0.2)
		_draw_tree(foot, tree.size * lerpf(0.7, 1.3, tree.depth), tree.colour)
	# Whole ticks plus the fraction gives smooth motion from a 10 Hz clock.
	var time := (_clock.total_ticks + _clock.fraction()) * SimClock.TICK_LENGTH
	for fly in _fireflies:
		var drift := Vector2(sin(time * 0.5 + fly.phase), cos(time * 0.7 + fly.phase)) * 18.0
		var glow := 0.55 + 0.45 * sin(time * 1.6 + fly.phase)
		var at := Vector2(fly.x * size.x, fly.y * size.y) + drift
		draw_circle(at, 9.0, Color(0.95, 0.78, 0.4, 0.16 * glow))
		draw_circle(at, 2.5, Color(1.0, 0.88, 0.55, glow))


func _draw_tree(foot: Vector2, tree_scale: float, colour: Color) -> void:
	var height := 110.0 * tree_scale
	draw_rect(Rect2(foot.x - 5 * tree_scale, foot.y - height * 0.5,
			10 * tree_scale, height * 0.5), Color("5a4232"))
	var crown := foot - Vector2(0, height * 0.75)
	draw_circle(crown + Vector2(-20, 14) * tree_scale, 24 * tree_scale, colour.darkened(0.15))
	draw_circle(crown + Vector2(21, 12) * tree_scale, 25 * tree_scale, colour.darkened(0.08))
	draw_circle(crown, 32 * tree_scale, colour)
