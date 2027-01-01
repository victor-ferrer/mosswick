extends SceneTree
## Draws the placeholder villager and carrier into art/villager.png and
## art/carrier.png:
##   godot --headless --path . --script res://tools/make_villager_art.gd
## 4 walking frames across; facing down, up and right from top to bottom. Each
## picture is 32x48, with the feet at the middle of the bottom edge.

const CELL := Vector2i(16, 24) # In blocks.
const PIXEL := 2

# Cloak, shaded cloak, lit cloak and hood.
const CLOTHES := {
	"villager": [Color("a4502f"), Color("7a3522"), Color("bf6a41"), Color("c97443")],
	"carrier": [Color("3d6a78"), Color("284652"), Color("538694"), Color("6299a8")],
}
const LEAF := Color("9cc26a")
const LEAF_DARK := Color("4f7a38")
const FACE := Color("e6b98d")
const FACE_SHADE := Color("c4906a")
const EYES := Color("33241c")
const HAIR := Color("6b432a")
const SKIN := Color("dca97e")
const BOOTS := Color("40302a")
const BELT := Color("4a3324")
const SATCHEL := Color("d9bd7c")
const SATCHEL_DARK := Color("a98b50")
const SHADOW := Color(0.08, 0.13, 0.1, 0.35)

var _image := Image.create(CELL.x * PIXEL * 4, CELL.y * PIXEL * 3, false, Image.FORMAT_RGBA8)
var _origin := Vector2i.ZERO
var _cloak: Color
var _cloak_shade: Color
var _cloak_light: Color
var _hood: Color


func _initialize() -> void:
	for who: String in CLOTHES:
		_cloak = CLOTHES[who][0]
		_cloak_shade = CLOTHES[who][1]
		_cloak_light = CLOTHES[who][2]
		_hood = CLOTHES[who][3]
		_image.fill(Color.TRANSPARENT)
		for row in 3:
			for column in 4:
				_origin = Vector2i(column, row) * CELL
				_draw_villager(row, column)
		_image.save_png("res://art/%s.png" % who)
	quit()


func _draw_villager(row: int, column: int) -> void:
	# Frames 1 and 3 are strides: the body rises and one boot lifts. The arms
	# swing against the legs.
	var swing: int = [0, 1, 0, -1][column]
	var top := 4 - absi(swing)
	_box(3, 22, 10, 2, SHADOW)
	_boots(row, swing)
	_cloak_body(top)
	_hood_back(top)
	match row:
		0:
			_front(top, swing)
		1:
			_back(top, swing)
		2:
			_side(top, swing)
	# A sprig of leaves on the hood
	_box(7, top - 2, 1, 2, LEAF_DARK)
	_box(8, top - 3, 2, 1, LEAF)
	_box(5, top - 2, 2, 1, LEAF)


func _boots(row: int, swing: int) -> void:
	if row == 2:
		_box(6 - absi(swing) * 2, 21 - (1 if swing < 0 else 0), 3, 2, BOOTS)
		_box(8 + absi(swing) * 2, 21 - (1 if swing > 0 else 0), 3, 2, BOOTS)
	else:
		_box(5, 21 - maxi(swing, 0), 2, 2, BOOTS)
		_box(9, 21 - maxi(-swing, 0), 2, 2, BOOTS)


# Wider towards the ground, lit on the left and shaded on the right.
func _cloak_body(top: int) -> void:
	_box(5, top + 8, 6, 4, _cloak)
	_box(4, top + 11, 8, 6, _cloak)
	_box(4, top + 11, 1, 5, _cloak_light)
	_box(5, top + 8, 1, 3, _cloak_light)
	_box(10, top + 8, 1, 3, _cloak_shade)
	_box(11, top + 11, 1, 6, _cloak_shade)
	# Folds and hem
	_box(6, top + 14, 1, 3, _cloak_shade)
	_box(9, top + 14, 1, 3, _cloak_shade)
	_box(4, top + 16, 8, 1, _cloak_shade)
	_box(4, top + 12, 8, 1, BELT)


func _hood_back(top: int) -> void:
	_box(5, top, 6, 1, _hood)
	_box(4, top + 1, 8, 7, _hood)
	_box(5, top, 3, 1, _hood.lightened(0.2))
	_box(4, top + 1, 1, 4, _hood.lightened(0.2))
	_box(11, top + 1, 1, 7, _cloak_shade)
	_box(4, top + 7, 8, 1, _cloak_shade)


func _front(top: int, swing: int) -> void:
	_box(5, top + 2, 6, 5, FACE)
	_box(5, top + 2, 6, 1, HAIR)
	_box(10, top + 3, 1, 4, FACE_SHADE)
	_box(6, top + 4, 1, 1, EYES)
	_box(9, top + 4, 1, 1, EYES)
	_box(7, top + 5, 2, 1, FACE_SHADE)
	# The buckle, and the satchel on its strap
	_box(7, top + 12, 2, 1, SATCHEL)
	_box(6, top + 9, 1, 1, SATCHEL_DARK)
	_box(8, top + 10, 1, 1, SATCHEL_DARK)
	_satchel(9, top + 12, 3)
	_arm(3, top + 9 - swing)
	_arm(12, top + 9 + swing)


func _back(top: int, swing: int) -> void:
	_box(7, top + 1, 2, 6, _hood.darkened(0.1))
	_satchel(5, top + 9, 5)
	_arm(3, top + 9 + swing)
	_arm(12, top + 9 - swing)


func _side(top: int, swing: int) -> void:
	_box(8, top + 2, 4, 5, FACE)
	_box(8, top + 2, 4, 1, HAIR)
	_box(12, top + 4, 1, 1, FACE)
	_box(8, top + 3, 1, 4, FACE_SHADE)
	_box(10, top + 4, 1, 1, EYES)
	_satchel(3, top + 10, 3)
	# One arm is enough from the side. It swings forwards and back.
	_box(7 + swing, top + 9, 2, 4, _cloak_shade)
	_box(7 + swing * 2, top + 13, 2, 1, SKIN)


func _arm(x: int, y: int) -> void:
	_box(x, y, 1, 4, _cloak_light if x < 8 else _cloak_shade)
	_box(x, y + 4, 1, 1, SKIN)


func _satchel(x: int, y: int, width: int) -> void:
	_box(x, y, width, 4, SATCHEL)
	_box(x, y + 1, width, 1, SATCHEL_DARK)
	_box(x, y + 3, width, 1, SATCHEL_DARK)


func _box(x: int, y: int, width: int, height: int, colour: Color) -> void:
	var corner := (_origin + Vector2i(x, y)) * PIXEL
	_image.fill_rect(Rect2i(corner, Vector2i(width, height) * PIXEL), colour)
