extends SceneTree
## Draws the placeholder villager and carrier into art/villager.png and
## art/carrier.png:
##   godot --headless --path . --script res://tools/make_villager_art.gd
## 4 walking frames across; facing down, up and right from top to bottom. Each
## picture is 32x48, with the feet at the middle of the bottom edge.

const CELL := Vector2i(16, 24) # In blocks.
const PIXEL := 2

# Cloak, shaded cloak and hood.
const CLOTHES := {
	"villager": [Color("a4502f"), Color("7f3b25"), Color("c26a3c")],
	"carrier": [Color("3d6a78"), Color("2b4c5a"), Color("5891a0")],
}
const LEAF := Color("9cc26a")
const FACE := Color("e6b98d")
const EYES := Color("33241c")
const BOOTS := Color("40302a")
const SATCHEL := Color("d9bd7c")
const SHADOW := Color(0.08, 0.13, 0.1, 0.35)

var _image := Image.create(CELL.x * PIXEL * 4, CELL.y * PIXEL * 3, false, Image.FORMAT_RGBA8)
var _origin := Vector2i.ZERO
var _cloak: Color
var _cloak_shade: Color
var _hood: Color


func _initialize() -> void:
	for who: String in CLOTHES:
		_cloak = CLOTHES[who][0]
		_cloak_shade = CLOTHES[who][1]
		_hood = CLOTHES[who][2]
		_image.fill(Color.TRANSPARENT)
		for row in 3:
			for column in 4:
				_origin = Vector2i(column, row) * CELL
				_draw_villager(row, column)
		_image.save_png("res://art/%s.png" % who)
	quit()


func _draw_villager(row: int, column: int) -> void:
	# Frames 1 and 3 are strides: the body rises and one boot lifts.
	var stride := column % 2 == 1
	var left_up := 1 if column == 1 else 0
	var right_up := 1 if column == 3 else 0
	var top := 3 if stride else 4
	_box(3, 22, 10, 2, SHADOW)
	if row == 2:
		var reach := 2 if stride else 0
		_box(6 - reach, 21 - right_up, 3, 2, BOOTS)
		_box(8 + reach, 21 - left_up, 3, 2, BOOTS)
	else:
		_box(5, 21 - left_up, 2, 2, BOOTS)
		_box(9, 21 - right_up, 2, 2, BOOTS)
	# Cloak, wider towards the ground
	_box(5, top + 8, 6, 4, _cloak)
	_box(4, top + 11, 8, 6, _cloak)
	_box(4, top + 15, 8, 2, _cloak_shade)
	# Hood
	_box(5, top, 6, 1, _hood)
	_box(4, top + 1, 8, 7, _hood)
	_box(4, top + 7, 8, 1, _cloak_shade)
	match row:
		0:
			_box(5, top + 3, 6, 4, FACE)
			_box(6, top + 4, 1, 1, EYES)
			_box(9, top + 4, 1, 1, EYES)
			_box(9, top + 11, 3, 3, SATCHEL)
		1:
			_box(5, top + 10, 5, 4, SATCHEL)
			_box(5, top + 11, 5, 1, _cloak_shade)
		2:
			_box(9, top + 3, 3, 4, FACE)
			_box(10, top + 4, 1, 1, EYES)
			_box(3, top + 10, 3, 4, SATCHEL)
	# A sprig of leaves on the hood
	_box(7, top - 2, 1, 2, LEAF)
	_box(8, top - 3, 2, 1, LEAF)
	_box(5, top - 2, 2, 1, LEAF)


func _box(x: int, y: int, width: int, height: int, colour: Color) -> void:
	var corner := (_origin + Vector2i(x, y)) * PIXEL
	_image.fill_rect(Rect2i(corner, Vector2i(width, height) * PIXEL), colour)
