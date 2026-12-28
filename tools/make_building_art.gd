extends SceneTree
## Draws the placeholder buildings into art/storehouse.png, farm.png, mill.png.
## The Mill is also saved in two parts, mill_body.png and mill_sails.png:
##   godot --headless --path . --script res://tools/make_building_art.gd
## Each image is as wide as the ground the building covers and one tile (48
## pixels) taller. The door is at the bottom, in the column set in building.gd.

const PIXEL := 2
const TILE := Vector2i(32, 24) # In blocks.

const TURF := Color("5c8a48")
const TURF_LIGHT := Color("7fac5c")
const TURF_DARK := Color("436a3a")
const LOG := Color("8a6443")
const LOG_LIGHT := Color("a57c55")
const LOG_DARK := Color("62452f")
const DOOR := Color("3a4f5c")
const DOOR_FRAME := Color("d8c08a")
const GLOW := Color("f4cf73")
const SOIL := Color("7a5a3c")
const SOIL_DARK := Color("634730")
const GRAIN := Color("e0bb58")
const GRAIN_DARK := Color("b98f3a")
const FLOWERS: Array[Color] = [Color("f0e6d0"), Color("d98a9a"), Color("e8c860")]

var _image: Image
var _rng := RandomNumberGenerator.new()


func _initialize() -> void:
	_rng.seed = 4
	_storehouse()
	_farm()
	_mill()
	quit()


# A long log hall under a roof of living turf.
func _storehouse() -> void:
	_start(Vector2i(3, 2))
	for y in range(40, 70):
		_box(7, y, 82, 1, LOG_DARK if y % 5 == 0 else (LOG_LIGHT if y % 5 == 1 else LOG))
	for x: int in [7, 31, 62, 86]:
		_box(x, 40, 3, 30, LOG_DARK)
	_box(5, 70, 86, 2, SOIL_DARK)
	for y in range(8, 44):
		var inset := int((44 - y) * 0.28)
		_box(3 + inset, y, 90 - inset * 2, 1, TURF)
	_box(12, 7, 72, 2, TURF_LIGHT)
	_box(3, 42, 90, 3, TURF_DARK)
	for i in 70:
		var y := _rng.randi_range(10, 39)
		_box(_rng.randi_range(14, 80), y, 2, 1, TURF_LIGHT if i % 2 == 0 else TURF_DARK)
	for i in 9:
		_box(_rng.randi_range(16, 78), _rng.randi_range(12, 38), 1, 1, FLOWERS[i % 3])
	_door(48, 71, 12, 18)
	_window(20, 54)
	_window(76, 54)
	# Baskets waiting by the wall
	for x: int in [66, 73]:
		_box(x, 64, 6, 6, DOOR_FRAME)
		_box(x, 66, 6, 1, LOG_DARK)


# A burrow under a mound, with rows of grain beside and behind it.
func _farm() -> void:
	_start(Vector2i(3, 3))
	_box(2, 28, 92, 66, SOIL_DARK)
	_box(3, 29, 90, 64, SOIL)
	for row in 6:
		var y := 38 + row * 10
		_box(4, y, 88, 1, SOIL_DARK)
		for x in range(5 if row < 2 else 37, 91, 3):
			var height := _rng.randi_range(6, 9)
			_box(x, y - height, 1, height, GRAIN_DARK)
			_box(x, y - height - 1, 2, 4, GRAIN)
	_oval(Vector2(17, 78), Vector2(16, 24), TURF_DARK, 94)
	_oval(Vector2(16, 76), Vector2(14, 22), TURF, 94)
	_oval(Vector2(12, 66), Vector2(6, 6), TURF_LIGHT, 94)
	_oval(Vector2(16, 86), Vector2(11, 16), LOG_DARK, 94)
	_oval(Vector2(16, 87), Vector2(10, 15), LOG, 94)
	_door(16, 95, 10, 15)
	_box(23, 50, 4, 10, LOG_DARK)
	_box(22, 49, 6, 2, LOG_LIGHT)


# The stump of a giant tree, with four leaves for sails.
func _mill() -> void:
	_start(Vector2i(2, 2))
	for y in range(24, 71):
		var spread := int(pow(maxf(y - 50, 0) / 20.0, 2.0) * 8)
		_box(14 - spread, y, 38 + spread * 2, 1, LOG)
		_box(14 - spread, y, 3, 1, LOG_LIGHT)
		_box(46 + spread, y, 6, 1, LOG_DARK)
	for i in 26:
		var y := _rng.randi_range(28, 60)
		_box(_rng.randi_range(17, 45), y, 1, _rng.randi_range(4, 9),
				LOG_DARK if i % 3 else LOG_LIGHT)
	_oval(Vector2(33, 24), Vector2(21, 9), TURF_DARK)
	_oval(Vector2(33, 22), Vector2(19, 8), TURF)
	_oval(Vector2(29, 19), Vector2(9, 3), TURF_LIGHT)
	_door(16, 71, 10, 16)
	_window(42, 58)
	_finish("mill_body")
	_draw_sails(Vector2(38, 32))
	_finish("mill")
	_image = Image.create(56 * PIXEL, 56 * PIXEL, false, Image.FORMAT_RGBA8)
	_draw_sails(Vector2(28, 28))
	_finish("mill_sails")


func _draw_sails(hub: Vector2) -> void:
	for i in 4:
		var angle := PI * 0.25 + i * PI * 0.5
		var direction := Vector2.from_angle(angle)
		_oval(hub + direction * 14, Vector2(12, 5), TURF_DARK, 999, angle)
		_oval(hub + direction * 14, Vector2(11, 4), TURF_LIGHT, 999, angle)
		_oval(hub + direction * 12, Vector2(12, 0.8), TURF_DARK, 999, angle)
	_oval(hub, Vector2(3, 3), DOOR_FRAME)


func _start(tiles: Vector2i) -> void:
	if _image != null:
		_finish("storehouse" if tiles.y == 3 else "farm")
	_image = Image.create(tiles.x * TILE.x * PIXEL, (tiles.y + 1) * TILE.y * PIXEL,
			false, Image.FORMAT_RGBA8)


func _finish(name: String) -> void:
	_image.save_png("res://art/%s.png" % name)


# A round-topped door standing on the line "bottom".
func _door(x: int, bottom: int, width: int, height: int) -> void:
	var half := width / 2
	_oval(Vector2(x, bottom - height + half), Vector2(half + 2, half + 2), DOOR_FRAME)
	_box(x - half - 2, bottom - height + half, width + 4, height - half, DOOR_FRAME)
	_oval(Vector2(x, bottom - height + half), Vector2(half, half), DOOR)
	_box(x - half, bottom - height + half, width, height - half, DOOR)
	_box(x + half - 3, bottom - 7, 1, 2, GLOW)


func _window(x: int, y: int) -> void:
	_oval(Vector2(x, y), Vector2(5, 5), LOG_DARK)
	_oval(Vector2(x, y), Vector2(4, 4), GLOW)
	_box(x, y - 4, 1, 8, LOG_DARK)
	_box(x - 4, y, 8, 1, LOG_DARK)


func _box(x: int, y: int, width: int, height: int, colour: Color) -> void:
	_image.fill_rect(Rect2i(x * PIXEL, y * PIXEL, width * PIXEL, height * PIXEL), colour)


# An oval of blocks, optionally turned, and cut off below the line "bottom".
func _oval(centre: Vector2, radius: Vector2, colour: Color, bottom := 999, angle := 0.0) -> void:
	for y in mini(_image.get_height() / PIXEL, bottom):
		for x in _image.get_width() / PIXEL:
			var from_centre := (Vector2(x, y) + Vector2(0.5, 0.5) - centre).rotated(-angle)
			if (from_centre / radius).length_squared() <= 1.0:
				_box(x, y, 1, 1, colour)
