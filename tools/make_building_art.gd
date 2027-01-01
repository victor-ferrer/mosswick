extends SceneTree
## Draws the placeholder buildings into art/storehouse.png, farm.png, mill.png.
## The Mill is also saved in two parts, mill_body.png and mill_sails.png:
##   godot --headless --path . --script res://tools/make_building_art.gd
## Each image is as wide as the ground the building covers and one tile (48
## pixels) taller. The door is at the bottom, in the column set in data/buildings.
## The light comes from the upper left.

const PIXEL := 2
const TILE := Vector2i(32, 24) # In blocks.

const TURF := Color("5c8a48")
const TURF_LIGHT := Color("7fac5c")
const TURF_BRIGHT := Color("9cc26a")
const TURF_DARK := Color("436a3a")
const TURF_DEEP := Color("2f4f2f")
const LOG := Color("8a6443")
const LOG_LIGHT := Color("a57c55")
const LOG_BRIGHT := Color("bd9468")
const LOG_DARK := Color("62452f")
const LOG_DEEP := Color("442e20")
const STONE := Color("8b8d86")
const STONE_LIGHT := Color("aaaca2")
const STONE_DARK := Color("62655f")
const DOOR := Color("3a4f5c")
const DOOR_LIGHT := Color("4c6674")
const DOOR_DARK := Color("2a3a45")
const DOOR_FRAME := Color("d8c08a")
const DOOR_FRAME_DARK := Color("ab9260")
const GLOW := Color("f4cf73")
const GLOW_LIGHT := Color("fdeaa8")
const SOIL := Color("7a5a3c")
const SOIL_LIGHT := Color("8f6c49")
const SOIL_DARK := Color("634730")
const GRAIN := Color("e0bb58")
const GRAIN_LIGHT := Color("f5dc8c")
const GRAIN_DARK := Color("b98f3a")
const GRAIN_DEEP := Color("8a6a2c")
const SACK := Color("d9c7a0")
const SACK_DARK := Color("b39e74")
const CLOTH := Color("a4502f")
const FLOWERS: Array[Color] = [Color("f0e6d0"), Color("d98a9a"), Color("e8c860")]

# One pixel per block. _finish() enlarges it.
var _image: Image
var _rng := RandomNumberGenerator.new()


func _initialize() -> void:
	_rng.seed = 4
	_storehouse()
	_farm()
	_mill()
	quit()


# --- Storehouse ---

# A long log hall under a roof of living turf.
func _storehouse() -> void:
	_start(Vector2i(3, 2))
	_log_wall(Rect2i(7, 41, 82, 26))
	_foundation(Rect2i(5, 66, 86, 6))
	for x: int in [30, 63]:
		_post(x, 41, 26)
	# The roof keeps the top of the wall in the shade.
	_tint(Rect2i(7, 43, 82, 4), LOG_DEEP, 0.55)
	_tint(Rect2i(7, 47, 82, 2), LOG_DEEP, 0.25)
	_turf_roof()
	_door(48, 71, 12, 19)
	_window(19, 55)
	_window(77, 55)
	_lantern(38, 52)
	# Goods waiting by the wall
	_barrel(66, 61)
	_barrel(75, 61)
	_sack(20, 64)
	_sack(25, 65)
	_finish("storehouse")


func _log_wall(wall: Rect2i) -> void:
	for y in range(wall.position.y, wall.end.y):
		var shades: Array[Color] = [LOG_LIGHT, LOG, LOG, LOG_DARK]
		_box(wall.position.x, y, wall.size.x, 1, shades[(y - wall.position.y) % 4])
	# Grain in the wood
	for i in 46:
		var y := wall.position.y + _rng.randi_range(0, 5) * 4
		_box(_rng.randi_range(wall.position.x + 3, wall.end.x - 8), y + _rng.randi_range(0, 2),
				_rng.randi_range(2, 5), 1, LOG_BRIGHT if i % 3 == 0 else LOG_DARK)
	# The round ends of the logs at both corners
	for y in range(wall.position.y, wall.end.y - 2, 4):
		for x: int in [wall.position.x - 2, wall.end.x - 2]:
			_box(x, y, 4, 3, LOG_BRIGHT)
			_box(x, y + 3, 4, 1, LOG_DEEP)
			_box(x + 1, y + 1, 2, 1, LOG_DARK)
	_tint(Rect2i(wall.end.x - 20, wall.position.y, 22, wall.size.y), LOG_DEEP, 0.18)


func _post(x: int, y: int, height: int) -> void:
	_box(x, y, 1, height, LOG_LIGHT)
	_box(x + 1, y, 2, height, LOG_DARK)
	_box(x + 3, y, 1, height, LOG_DEEP)


func _foundation(wall: Rect2i) -> void:
	_box(wall.position.x, wall.position.y, wall.size.x, wall.size.y, STONE_DARK)
	for row in 2:
		var x := wall.position.x + row * 2
		while x < wall.end.x - 1:
			var width := mini(_rng.randi_range(4, 8), wall.end.x - x)
			var y := wall.position.y + row * 3
			_box(x, y, width - 1, 2, STONE)
			_box(x, y, width - 1, 1, STONE_LIGHT)
			x += width


func _turf_roof() -> void:
	for y in range(7, 45):
		var inset := int((44 - y) * 0.28)
		for x in range(3 + inset, 93 - inset):
			# Lighter towards the ridge and the left. The random part hides the
			# lines between one shade and the next.
			var light := (44.0 - y) / 38.0 * 0.7 + (96.0 - x) / 96.0 * 0.4
			light += _rng.randf_range(-0.16, 0.16)
			var colour := TURF
			if light > 0.88:
				colour = TURF_LIGHT
			elif light < 0.3:
				colour = TURF_DARK
			_box(x, y, 1, 1, colour)
	# Blades of grass, in rows like scales
	for y in range(12, 42, 5):
		var x := 5 + int((44 - y) * 0.28) + _rng.randi_range(0, 3)
		while x < 90 - int((44 - y) * 0.28):
			_box(x, y, 1, 3, TURF_DARK)
			_box(x + 1, y + 1, 1, 2, TURF_LIGHT)
			x += _rng.randi_range(4, 8)
	# The ridge, and grass hanging over the edge
	_box(13, 6, 70, 1, TURF_BRIGHT)
	_box(13, 7, 70, 1, TURF_LIGHT)
	for x in range(3, 93):
		var length := _rng.randi_range(0, 2)
		_box(x, 44, 1, length + 1, TURF_DARK)
		_box(x, 44 + length, 1, 1, TURF_DEEP)
	for i in 14:
		var at := Vector2i(_rng.randi_range(17, 78), _rng.randi_range(12, 38))
		_box(at.x, at.y, 1, 1, FLOWERS[i % 3])
		_box(at.x, at.y + 1, 1, 1, TURF_DEEP)


# --- Farm ---

# A burrow under a mound, with rows of grain beside and behind it.
func _farm() -> void:
	_start(Vector2i(3, 3))
	_field(Rect2i(3, 30, 90, 64))
	_fence(28, 1, 92)
	for row in 6:
		_grain_row(40 + row * 10, 6 if row < 2 else 38, 90)
	_scarecrow(70, 62)
	_mound()
	_door(16, 95, 10, 16)
	# A chimney pot of clay
	_box(23, 50, 5, 9, CLOTH.darkened(0.2))
	_box(23, 50, 2, 9, CLOTH)
	_box(22, 48, 7, 2, CLOTH.lightened(0.15))
	_box(24, 48, 3, 1, LOG_DEEP)
	_finish("farm")


func _field(field: Rect2i) -> void:
	for y in range(field.position.y, field.end.y):
		# Uneven edges, so it looks dug and not painted.
		var left := field.position.x - _rng.randi_range(0, 1)
		var right := field.end.x + _rng.randi_range(0, 1)
		var furrow := (y - field.position.y) % 10
		var colour := SOIL_LIGHT if furrow == 1 else (SOIL_DARK if furrow > 7 else SOIL)
		_box(left, y, right - left, 1, colour)
	for i in 90:
		_box(_rng.randi_range(field.position.x + 1, field.end.x - 3),
				_rng.randi_range(field.position.y + 1, field.end.y - 2), 2, 1,
				SOIL_DARK if i % 2 else SOIL_LIGHT)


func _grain_row(bottom: int, from: int, to: int) -> void:
	for x in range(from, to, 2):
		var height := _rng.randi_range(7, 9)
		_box(x, bottom - height + 3, 1, height - 3, GRAIN_DARK)
		_box(x + 1, bottom - 4, 1, 4, GRAIN_DEEP)
		# The ear, bent a little by its weight
		_box(x, bottom - height, 1, 4, GRAIN)
		_box(x + 1, bottom - height + 1, 1, 3, GRAIN_DARK if x % 4 else GRAIN)
		_box(x, bottom - height, 1, 1, GRAIN_LIGHT)
	_box(from, bottom, to - from, 1, SOIL_DARK)


func _fence(y: int, from: int, to: int) -> void:
	_box(from, y + 1, to - from, 1, LOG_LIGHT)
	_box(from, y + 2, to - from, 1, LOG_DARK)
	for x in range(from, to + 1, 13):
		_box(x, y - 2, 2, 7, LOG_LIGHT)
		_box(x + 2, y - 2, 1, 7, LOG_DARK)


func _scarecrow(x: int, y: int) -> void:
	_box(x, y - 10, 2, 16, LOG_DARK)
	_box(x - 8, y - 7, 18, 2, LOG_DEEP)
	_box(x - 6, y - 8, 14, 3, CLOTH)
	_box(x - 3, y - 8, 8, 8, CLOTH)
	_box(x + 3, y - 8, 2, 8, CLOTH.darkened(0.25))
	_box(x - 1, y - 5, 2, 2, GRAIN)
	_box(x - 2, y - 14, 6, 6, SACK)
	_box(x + 3, y - 14, 1, 6, SACK_DARK)
	_box(x - 1, y - 12, 1, 1, LOG_DEEP)
	_box(x + 2, y - 12, 1, 1, LOG_DEEP)
	_box(x - 4, y - 15, 10, 1, LOG_DEEP)
	_box(x - 2, y - 18, 6, 3, LOG_DARK)
	_box(x - 2, y - 16, 6, 1, CLOTH)


func _mound() -> void:
	_ball(Vector2(17, 78), Vector2(16.5, 25), [TURF_DEEP, TURF_DARK, TURF, TURF_LIGHT], 95)
	for i in 16:
		var at := Vector2i(_rng.randi_range(5, 28), _rng.randi_range(58, 90))
		if ((Vector2(at) - Vector2(17, 78)) / Vector2(13, 21)).length() < 1.0:
			_box(at.x, at.y, 1, 2, TURF_DARK if i % 2 else TURF_BRIGHT)
	for at: Vector2i in [Vector2i(9, 66), Vector2i(27, 72), Vector2i(14, 59)]:
		_box(at.x, at.y, 1, 1, FLOWERS[at.x % 3])
	# The front is shored up with wood.
	_oval(Vector2(16, 87), Vector2(11.5, 16), LOG_DEEP, 95)
	_oval(Vector2(16, 88), Vector2(10.5, 15.5), LOG, 95)
	_oval(Vector2(15, 88), Vector2(9.5, 14.5), LOG_LIGHT, 95)


# --- Mill ---

# The stump of a giant tree, with four leaves for sails.
func _mill() -> void:
	_start(Vector2i(2, 2))
	_trunk()
	# A flat top with a crown of leaves
	_ball(Vector2(33, 23), Vector2(22, 10), [TURF_DEEP, TURF_DARK, TURF, TURF_LIGHT])
	for i in 26:
		var at := Vector2(33, 22) + Vector2.from_angle(_rng.randf() * TAU) * Vector2(17, 7)
		_oval(at, Vector2(3, 2), TURF_DARK if at.x > 38 or at.y > 26 else TURF_LIGHT)
	for x in range(14, 53):
		_box(x, 29 + absi(x - 33) / -6, 1, _rng.randi_range(3, 7), TURF_DEEP if x % 3 else TURF)
	# Shelves of fungus on the bark
	for at: Vector2i in [Vector2i(13, 44), Vector2i(15, 50), Vector2i(46, 46)]:
		_box(at.x, at.y, 6, 1, SACK)
		_box(at.x + 1, at.y + 1, 4, 1, SACK_DARK)
	_door(16, 71, 10, 17)
	_window(41, 58)
	_sack(27, 64)
	_finish("mill_body")
	_sails(Vector2(38, 32))
	_finish("mill")
	_image = Image.create(56, 56, false, Image.FORMAT_RGBA8)
	_sails(Vector2(28, 28))
	_finish("mill_sails")


func _trunk() -> void:
	for y in range(24, 72):
		# The roots spread out near the ground, in separate toes.
		var spread := pow(maxf(y - 48, 0) / 23.0, 2.0) * 9.0
		var left := int(13 - spread)
		var right := int(53 + spread)
		for x in range(left, right):
			var across := float(x - left) / (right - left)
			var shade := across + sin(x * 1.1 + sin(y * 0.16) * 1.6) * 0.13
			var colour := LOG
			if shade < 0.2:
				colour = LOG_BRIGHT
			elif shade < 0.4:
				colour = LOG_LIGHT
			elif shade > 0.86:
				colour = LOG_DEEP
			elif shade > 0.66:
				colour = LOG_DARK
			if y > 66 and (x + 2) % 11 < (y - 65) / 2 and absi(x - 16) > 8:
				continue
			_box(x, y, 1, 1, colour)
	_tint(Rect2i(8, 30, 48, 6), LOG_DEEP, 0.35)


func _sails(hub: Vector2) -> void:
	for i in 4:
		var angle := PI * 0.25 + i * PI * 0.5
		var along := Vector2.from_angle(angle)
		var side := along.orthogonal()
		_oval(hub + along * 15, Vector2(12.5, 5.5), TURF_DEEP, 999, angle)
		_oval(hub + along * 15, Vector2(11.5, 4.5), TURF, 999, angle)
		_oval(hub + along * 15 + side * 1.6, Vector2(9.5, 2.4), TURF_LIGHT, 999, angle)
		for vein in 4:
			var at := hub + along * (8 + vein * 4.5)
			_line(at, at + along * 3 + side * 3, TURF_DARK)
			_line(at, at + along * 3 - side * 3, TURF_DARK)
		_line(hub, hub + along * 26, LOG_LIGHT)
	_oval(hub, Vector2(4, 4), LOG_DEEP)
	_oval(hub, Vector2(3, 3), DOOR_FRAME)
	_oval(hub - Vector2(0.5, 0.5), Vector2(1.5, 1.5), GLOW_LIGHT)


# --- Parts ---

# A round-topped door standing on the line "bottom".
func _door(x: int, bottom: int, width: int, height: int) -> void:
	var half := width / 2
	var top := bottom - height + half
	_oval(Vector2(x, top), Vector2(half + 3, half + 3), LOG_DEEP)
	_box(x - half - 3, top, width + 6, height - half, LOG_DEEP)
	_oval(Vector2(x, top), Vector2(half + 2, half + 2), DOOR_FRAME)
	_box(x - half - 2, top, width + 4, height - half, DOOR_FRAME)
	_box(x + half + 1, top, 1, height - half, DOOR_FRAME_DARK)
	_oval(Vector2(x, top), Vector2(half, half), DOOR)
	_box(x - half, top, width, height - half, DOOR)
	for plank in range(x - half, x + half, 3):
		_box(plank, top - 1, 1, height - half + 1, DOOR_DARK)
		_box(plank + 1, top, 1, height - half, DOOR_LIGHT)
	for y: int in [top + 1, bottom - 4]:
		_box(x - half, y, half, 1, STONE_DARK)
	_box(x + half - 3, bottom - 7, 1, 2, GLOW)
	# A worn step
	_box(x - half - 2, bottom, width + 4, 1, STONE_LIGHT)


func _window(x: int, y: int) -> void:
	_oval(Vector2(x, y), Vector2(6, 6), LOG_DEEP)
	_oval(Vector2(x, y), Vector2(5, 5), DOOR_FRAME)
	_oval(Vector2(x, y), Vector2(4, 4), GLOW)
	_oval(Vector2(x - 1, y - 1), Vector2(2, 2), GLOW_LIGHT)
	_box(x, y - 4, 1, 8, LOG_DARK)
	_box(x - 4, y, 8, 1, LOG_DARK)
	# A box of flowers below it
	_box(x - 5, y + 6, 10, 2, LOG_DARK)
	_box(x - 5, y + 6, 10, 1, LOG_LIGHT)
	for i in 5:
		_box(x - 4 + i * 2, y + 5, 1, 1, FLOWERS[i % 3] if i % 2 == 0 else TURF_LIGHT)


func _lantern(x: int, y: int) -> void:
	_box(x - 1, y - 2, 4, 1, LOG_DEEP)
	_box(x, y - 1, 3, 4, GLOW)
	_box(x + 1, y, 1, 2, GLOW_LIGHT)
	_box(x, y + 3, 3, 1, LOG_DEEP)


func _barrel(x: int, y: int) -> void:
	_box(x - 2, y + 1, 10, 7, LOG_DEEP)
	_box(x - 1, y - 1, 8, 11, LOG_DEEP)
	_box(x, y, 6, 9, LOG)
	_box(x - 1, y + 2, 8, 5, LOG)
	_box(x - 1, y + 2, 2, 5, LOG_LIGHT)
	_box(x + 5, y + 1, 2, 7, LOG_DARK)
	_box(x, y, 6, 1, LOG_BRIGHT)
	for hoop: int in [2, 6]:
		_box(x - 1, y + hoop, 8, 1, STONE_DARK)


func _sack(x: int, y: int) -> void:
	_box(x, y + 1, 5, 6, SACK)
	_box(x - 1, y + 3, 7, 4, SACK)
	_box(x + 4, y + 2, 2, 5, SACK_DARK)
	_box(x + 1, y, 3, 1, SACK_DARK)
	_box(x + 1, y - 1, 3, 1, SACK)


# --- Drawing ---

func _start(tiles: Vector2i) -> void:
	_image = Image.create(tiles.x * TILE.x, (tiles.y + 1) * TILE.y, false, Image.FORMAT_RGBA8)


func _finish(name: String) -> void:
	var large: Image = _image.duplicate()
	large.resize(_image.get_width() * PIXEL, _image.get_height() * PIXEL,
			Image.INTERPOLATE_NEAREST)
	large.save_png("res://art/%s.png" % name)


func _box(x: int, y: int, width: int, height: int, colour: Color) -> void:
	_image.fill_rect(Rect2i(x, y, width, height), colour)


# Mixes a colour into what is already there.
func _tint(area: Rect2i, colour: Color, amount: float) -> void:
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var old := _image.get_pixel(x, y)
			if old.a > 0.0:
				_image.set_pixel(x, y, old.lerp(colour, amount))


func _line(from: Vector2, to: Vector2, colour: Color) -> void:
	var steps := ceili(from.distance_to(to))
	for i in steps + 1:
		var at := Vector2i(from.lerp(to, float(i) / steps).floor())
		if Rect2i(Vector2i.ZERO, _image.get_size()).has_point(at):
			_image.set_pixelv(at, colour)


# An oval of blocks, optionally turned, and cut off below the line "bottom".
func _oval(centre: Vector2, radius: Vector2, colour: Color, bottom := 999, angle := 0.0) -> void:
	for y in mini(_image.get_height(), bottom):
		for x in _image.get_width():
			var from_centre := (Vector2(x, y) + Vector2(0.5, 0.5) - centre).rotated(-angle)
			if (from_centre / radius).length_squared() <= 1.0:
				_image.set_pixel(x, y, colour)


# An oval with shades from dark to light, as if it were round.
func _ball(centre: Vector2, radius: Vector2, shades: Array[Color], bottom := 999) -> void:
	for y in mini(_image.get_height(), bottom):
		for x in _image.get_width():
			var part := (Vector2(x, y) + Vector2(0.5, 0.5) - centre) / radius
			if part.length_squared() > 1.0:
				continue
			var light := 1.0 - part.distance_to(Vector2(-0.35, -0.45)) / 1.5
			light += _rng.randf_range(-0.06, 0.06)
			_image.set_pixel(x, y, shades[clampi(int(light * shades.size()), 0, shades.size() - 1)])
