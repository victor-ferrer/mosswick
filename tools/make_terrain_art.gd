extends SceneTree
## Draws the placeholder terrain tiles into art/terrain.png:
##   godot --headless --path . --script res://tools/make_terrain_art.gd
## Paint over the image, or replace it, and the game uses your version. Keep the
## layout: 4 variants across, one terrain type per row, 64x48 pixels each.

const TILE := Vector2i(64, 48)
const VARIANTS := 4
const PIXEL := 2 # Everything is drawn in 2x2 blocks for a chunky look.

# Base, dark and light colour, by image_row in data/terrains.
const PALETTE := [
	[Color("6f9a4f"), Color("5f8944"), Color("86ae5e")],
	[Color("55703f"), Color("465f36"), Color("8a7446")],
	[Color("a3835a"), Color("8d6f4b"), Color("b89a70")],
	[Color("3f7f8c"), Color("37717f"), Color("6fb0b5")],
	[Color("7d8280"), Color("5b605f"), Color("a0a5a0")],
]

var _image := Image.create(TILE.x * VARIANTS, TILE.y * PALETTE.size(), false, Image.FORMAT_RGBA8)
var _rng := RandomNumberGenerator.new()


func _initialize() -> void:
	_rng.seed = 11
	for row in PALETTE.size():
		for column in VARIANTS:
			_draw_tile(row, Vector2i(column, row) * TILE)
	quit(_image.save_png("res://art/terrain.png"))


func _draw_tile(row: int, origin: Vector2i) -> void:
	var base: Color = PALETTE[row][0]
	var dark: Color = PALETTE[row][1]
	var light: Color = PALETTE[row][2]
	_image.fill_rect(Rect2i(origin, TILE), base)
	match row:
		0: # Grass: small tufts
			for i in 9:
				var at := _spot(3, 4)
				_block(origin, at + Vector2i(0, 1), Vector2i(1, 2), dark)
				_block(origin, at + Vector2i(1, 0), Vector2i(1, 3), light if i % 3 == 0 else dark)
				_block(origin, at + Vector2i(2, 1), Vector2i(1, 2), dark)
		1: # Forest floor: moss patches and fallen leaves
			for i in 6:
				_block(origin, _spot(6, 2), Vector2i(_rng.randi_range(3, 6), 2), dark)
			for i in 7:
				_block(origin, _spot(2, 1), Vector2i(2, 1), light)
		2: # Dirt: ruts and pebbles
			for i in 6:
				_block(origin, _spot(7, 1), Vector2i(_rng.randi_range(3, 7), 1), dark)
			for i in 6:
				_block(origin, _spot(2, 1), Vector2i(_rng.randi_range(1, 2), 1), light)
		3: # Water: ripples
			for i in 5:
				_block(origin, _spot(9, 1), Vector2i(_rng.randi_range(5, 9), 1), dark)
			for i in 2:
				_block(origin, _spot(6, 1), Vector2i(_rng.randi_range(3, 6), 1), light)
		4: # Rock: boulders with a lit top and a shaded front
			for i in 5:
				var width := _rng.randi_range(6, 11)
				var at := _spot(width, 7)
				_block(origin, at + Vector2i(0, 3), Vector2i(width, 4), dark)
				_block(origin, at + Vector2i(0, 1), Vector2i(width, 3), base.lightened(0.08))
				_block(origin, at + Vector2i(1, 0), Vector2i(width - 2, 2), light)


# A random place, counted in blocks, where something this size stays in the tile.
func _spot(width: int, height: int) -> Vector2i:
	var room := TILE / PIXEL - Vector2i(width, height)
	return Vector2i(_rng.randi_range(0, room.x), _rng.randi_range(0, room.y))


func _block(origin: Vector2i, at: Vector2i, size: Vector2i, colour: Color) -> void:
	_image.fill_rect(Rect2i(origin + at * PIXEL, size * PIXEL), colour)
