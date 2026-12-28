extends SceneTree
## Draws the toolbox icons into art/icons:
##   godot --headless --path . --script res://tools/make_icon_art.gd
## Each is 40x40 and named after its input action.

const SIZE := 20 # In blocks.
const PIXEL := 2

const TURF := Color("5c8a48")
const TURF_LIGHT := Color("86b562")
const WOOD := Color("9a7049")
const WOOD_DARK := Color("62452f")
const DOOR := Color("2f4350")
const GLOW := Color("f4cf73")
const GRAIN_DARK := Color("b98f3a")
const ROAD := Color("d8cba8")
const ROAD_RIM := Color("8a785b")
const STONE := Color("b3a47f")
const CROSS := Color("f0694a")
const CROSS_RIM := Color("4a1a12")

var _image: Image


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://art/icons")
	_draw_icon("place_storehouse", _storehouse)
	_draw_icon("place_farm", _farm)
	_draw_icon("place_mill", _mill)
	_draw_icon("lay_road", _road)
	_draw_icon("remove_road", func() -> void: _road(); _cross())
	_draw_icon("remove_building", func() -> void: _house(); _cross())
	quit()


func _draw_icon(name: String, draw: Callable) -> void:
	_image = Image.create(SIZE * PIXEL, SIZE * PIXEL, false, Image.FORMAT_RGBA8)
	draw.call()
	_image.save_png("res://art/icons/%s.png" % name)


# A wide hall under a turf roof.
func _storehouse() -> void:
	_box(2, 10, 16, 7, WOOD)
	_box(2, 13, 16, 1, WOOD_DARK)
	_box(2, 16, 16, 1, WOOD_DARK)
	for y in 7:
		_box(4 - mini(y / 2, 3), 4 + y, 12 + mini(y / 2, 3) * 2, 1, TURF)
	_box(4, 4, 12, 1, TURF_LIGHT)
	_box(8, 12, 4, 5, DOOR)
	_box(4, 12, 2, 2, GLOW)
	_box(14, 12, 2, 2, GLOW)


# Three ears of grain.
func _farm() -> void:
	for ear: Vector2i in [Vector2i(4, 5), Vector2i(9, 2), Vector2i(14, 5)]:
		_box(ear.x, ear.y + 7, 1, 17 - ear.y - 7, GRAIN_DARK)
		for y in 4:
			_box(ear.x - 1, ear.y + y * 2, 1, 1, GLOW)
			_box(ear.x + 1, ear.y + y * 2, 1, 1, GLOW)
			_box(ear.x, ear.y + y * 2, 1, 2, GRAIN_DARK)
		_box(ear.x, ear.y - 1, 1, 1, GLOW)
	_box(1, 17, 18, 1, WOOD_DARK)


# A stump with four leaves for sails.
func _mill() -> void:
	_box(6, 9, 8, 8, WOOD)
	_box(5, 15, 10, 2, WOOD)
	_box(12, 9, 2, 8, WOOD_DARK)
	_box(8, 13, 3, 4, DOOR)
	for side: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
		for step in range(1, 6):
			var at := Vector2i(10, 7) + side * step
			_box(at.x - 1, at.y - 1, 2, 2, TURF if step % 2 else TURF_LIGHT)
	_box(9, 6, 2, 2, GLOW)


# A paved path that runs into the distance.
func _road() -> void:
	for y in range(2, 18):
		var half := 2 + (y - 2) / 3
		_box(9 - half, y, half * 2 + 2, 1, ROAD_RIM)
		_box(10 - half, y, half * 2, 1, ROAD)
	for stone: Vector2i in [Vector2i(9, 4), Vector2i(8, 8), Vector2i(11, 10), Vector2i(6, 13),
			Vector2i(10, 15), Vector2i(12, 13)]:
		_box(stone.x, stone.y, 2, 1, STONE)


func _house() -> void:
	_box(4, 9, 11, 8, WOOD)
	_box(4, 16, 11, 1, WOOD_DARK)
	for y in 6:
		_box(8 - y, 3 + y, 3 + y * 2, 1, TURF)
	_box(8, 3, 3, 1, TURF_LIGHT)
	_box(6, 11, 3, 6, DOOR)


# The mark for taking something away.
func _cross() -> void:
	for i in 7:
		_box(11 + i, 11 + i, 3, 3, CROSS_RIM)
		_box(17 - i, 11 + i, 3, 3, CROSS_RIM)
	for i in 7:
		_box(12 + i, 12 + i, 1, 1, CROSS)
		_box(12 + i, 11 + i, 1, 1, CROSS)
		_box(18 - i, 12 + i, 1, 1, CROSS)
		_box(18 - i, 11 + i, 1, 1, CROSS)


func _box(x: int, y: int, width: int, height: int, colour: Color) -> void:
	_image.fill_rect(Rect2i(x * PIXEL, y * PIXEL, width * PIXEL, height * PIXEL), colour)
