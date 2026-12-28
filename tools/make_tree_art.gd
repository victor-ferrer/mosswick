extends SceneTree
## Draws the placeholder trees into art/trees.png:
##   godot --headless --path . --script res://tools/make_tree_art.gd
## 4 variants side by side, 64x96 each. The bottom 48 pixels cover the tree's
## own tile and the top 48 rise over the tile behind it.

const CELL := Vector2i(64, 96)
const PIXEL := 2

const TRUNK := Color("6a4a34")
const TRUNK_SHADE := Color("523827")
const SHADOW := Color(0.08, 0.13, 0.1, 0.35)
# Shade, base and light leaf colours.
const LEAVES := [
	[Color("2f5a3a"), Color("3f7446"), Color("5b9355")],
	[Color("3a6136"), Color("4f7f40"), Color("73a152")],
	[Color("2a5145"), Color("376a56"), Color("4f8a6c")],
	[Color("566433"), Color("74833d"), Color("99a552")],
]

var _image := Image.create(CELL.x * 4, CELL.y, false, Image.FORMAT_RGBA8)
var _rng := RandomNumberGenerator.new()


func _initialize() -> void:
	_rng.seed = 9
	for variant in 4:
		var x := variant * CELL.x
		var colours: Array = LEAVES[variant]
		var top := 34 + variant % 2 * 6
		_blob(x, Vector2(32, 86), Vector2(20, 6), SHADOW)
		_image.fill_rect(Rect2i(x + 28, top + 14, 8, 72 - top), TRUNK)
		_image.fill_rect(Rect2i(x + 34, top + 14, 2, 72 - top), TRUNK_SHADE)
		# Three clumps of leaves, each lit from the upper left.
		var clumps: Array[Vector3] = [
			Vector3(20, top + 14, 15), Vector3(45, top + 12, 16), Vector3(32, top, 21),
		]
		for clump in clumps:
			var centre := Vector2(clump.x, clump.y)
			var radius := Vector2(clump.z, clump.z * 0.9)
			_blob(x, centre, radius, colours[0])
			_blob(x, centre - Vector2(2, 3), radius * 0.85, colours[1])
			for i in 9:
				var direction := Vector2.from_angle(_rng.randf_range(PI, PI * 1.7))
				var at := centre + direction * radius * _rng.randf_range(0.2, 0.7)
				_blob(x, at, Vector2(3, 2), colours[2])
	quit(_image.save_png("res://art/trees.png"))


# An oval made of 2x2 blocks.
func _blob(x: int, centre: Vector2, radius: Vector2, colour: Color) -> void:
	for by in CELL.y / PIXEL:
		for bx in CELL.x / PIXEL:
			var at := Vector2(bx, by) * PIXEL + Vector2.ONE
			if ((at - centre) / radius).length_squared() <= 1.0:
				_image.fill_rect(Rect2i(x + bx * PIXEL, by * PIXEL, PIXEL, PIXEL), colour)
