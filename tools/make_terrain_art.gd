extends SceneTree
## Draws the placeholder terrain into art/terrain.png:
##   godot --headless --path . --script res://tools/make_terrain_art.gd
## Paint over the image, or replace it, and the game uses your version.
##
## Each 64x48 picture goes where four tiles meet, and shows a quarter of each.
## Its column says which of the four have this terrain: 1 for the top left, 2
## for the top right, 4 for the bottom left and 8 for the bottom right. The rows
## are 4 variants of each terrain, lowest layer first. Water is the lowest, so it
## only needs the picture where all four are water.

const BLOCKS := Vector2i(32, 24) # The size of a picture, in blocks.
const PIXEL := 2 # Everything is drawn in 2x2 blocks for a chunky look.
const VARIANTS := 4
const COLUMNS := 16
const ALL := 15

enum { WATER, DIRT, GRASS, FOREST, ROCK }

# Base, dark and light colour, by layer in data/terrains.
const PALETTE := [
	[Color("3f7f8c"), Color("37717f"), Color("6fb0b5")],
	[Color("a3835a"), Color("8d6f4b"), Color("b89a70")],
	[Color("6f9a4f"), Color("5f8944"), Color("86ae5e")],
	[Color("55703f"), Color("465f36"), Color("8a7446")],
	[Color("7d8280"), Color("5b605f"), Color("a0a5a0")],
]
const SHALLOWS := Color("5d9ca2")
const WET_DIRT := Color("7a6045")
const GRASS_RIM := Color("537a3c")
const FOREST_RIM := Color("627f47")
const ROCK_FRONT := Color("4a4f4f")
const ROCK_SHADOW := Color(0.08, 0.13, 0.1, 0.3)

# How far each terrain reaches, as a level of _height(). Dirt reaches a little
# further than the others. It lies under all of them, so it shows as a bank
# wherever land meets water.
const SHORE := 0.36
const BORDER := 0.5
## Details such as tufts keep this far away from a border.
const MARGIN := 0.1

var _image := Image.create(BLOCKS.x * PIXEL * COLUMNS,
		BLOCKS.y * PIXEL * PALETTE.size() * VARIANTS, false, Image.FORMAT_RGBA8)
var _rng := RandomNumberGenerator.new()
# The picture being drawn: its place in the image, and its corners.
var _origin := Vector2i.ZERO
var _corners := 0


func _initialize() -> void:
	for layer in PALETTE.size():
		for variant in VARIANTS:
			for corners in range(1, COLUMNS):
				if layer == WATER and corners != ALL:
					continue
				_origin = Vector2i(corners, layer * VARIANTS + variant) * BLOCKS
				_corners = corners
				# The same details in every column, so only the border differs.
				_rng.seed = 11 + layer * VARIANTS + variant
				_draw_ground(layer)
				_draw_details(layer)
	quit(_image.save_png("res://art/terrain.png"))


# Like the height of a hill: 1 at the corners that have this terrain, and 0 at
# the others. A border is a line of equal height.
#
# Pictures must join without a step. Along one side, the height depends only on
# the two corners of that side, which the next picture has too. The wobble
# repeats with every picture, so it also agrees.
func _height(at: Vector2) -> float:
	var part := at / Vector2(BLOCKS)
	var across := smoothstep(0.0, 1.0, part.x)
	var down := smoothstep(0.0, 1.0, part.y)
	var top := lerpf(_corner(1), _corner(2), across)
	var bottom := lerpf(_corner(4), _corner(8), across)
	var turn := part * TAU
	var wobble := (sin(turn.x * 2 + 1.0) + sin(turn.y * 2 + 2.0)
			+ sin(turn.x * 3 - turn.y * 2) * 0.8 + sin(turn.x + turn.y * 3 + 4.0) * 0.8)
	return lerpf(top, bottom, down) + wobble * 0.03


func _corner(number: int) -> float:
	return 1.0 if _corners & number else 0.0


func _draw_ground(layer: int) -> void:
	for y in BLOCKS.y:
		for x in BLOCKS.x:
			var at := Vector2(x, y) + Vector2(0.5, 0.5)
			var colour := _ground_colour(layer, at)
			if colour.a > 0.0:
				_block(Vector2i(x, y), Vector2i.ONE, colour)


func _ground_colour(layer: int, at: Vector2) -> Color:
	var base: Color = PALETTE[layer][0]
	if _corners == ALL:
		return base
	var height := _height(at)
	match layer:
		DIRT:
			if height < SHORE - 0.09:
				return Color.TRANSPARENT
			if height < SHORE:
				return SHALLOWS
			return WET_DIRT if height < SHORE + 0.05 else base
		GRASS:
			if height < BORDER:
				return Color.TRANSPARENT
			return GRASS_RIM if height < BORDER + 0.05 else base
		FOREST:
			if height < BORDER:
				return Color.TRANSPARENT
			return FOREST_RIM if height < BORDER + 0.06 else base
		ROCK:
			var slope := Vector2(
					_height(at + Vector2(1, 0)) - _height(at - Vector2(1, 0)),
					_height(at + Vector2(0, 1)) - _height(at - Vector2(0, 1)))
			# 1 where the rock ends towards the viewer, -1 where it ends away.
			var front := -slope.normalized().y
			if height < BORDER:
				var shadow := height > BORDER - 0.1 * maxf(front, 0.0)
				return ROCK_SHADOW if shadow else Color.TRANSPARENT
			if height < BORDER + 0.06 + 0.24 * maxf(front, 0.0):
				return ROCK_FRONT if front > -0.3 else PALETTE[ROCK][2]
	return base


func _draw_details(layer: int) -> void:
	var base: Color = PALETTE[layer][0]
	var dark: Color = PALETTE[layer][1]
	var light: Color = PALETTE[layer][2]
	match layer:
		WATER: # Ripples
			for i in 5:
				_detail(_spot(9, 1), Vector2i(_rng.randi_range(5, 9), 1), dark)
			for i in 2:
				_detail(_spot(6, 1), Vector2i(_rng.randi_range(3, 6), 1), light)
		DIRT: # Ruts and pebbles
			for i in 6:
				_detail(_spot(7, 1), Vector2i(_rng.randi_range(3, 7), 1), dark)
			for i in 6:
				_detail(_spot(2, 1), Vector2i(_rng.randi_range(1, 2), 1), light)
		GRASS: # Small tufts
			for i in 9:
				var at := _spot(3, 4)
				if _has_room(at, Vector2i(3, 3)):
					_block(at + Vector2i(0, 1), Vector2i(1, 2), dark)
					_block(at + Vector2i(1, 0), Vector2i(1, 3), light if i % 3 == 0 else dark)
					_block(at + Vector2i(2, 1), Vector2i(1, 2), dark)
		FOREST: # Moss patches and fallen leaves
			for i in 6:
				_detail(_spot(6, 2), Vector2i(_rng.randi_range(3, 6), 2), dark)
			for i in 7:
				_detail(_spot(2, 1), Vector2i(2, 1), light)
		ROCK: # Boulders with a lit top and a shaded front
			for boulder in _boulders():
				if _has_room(boulder.position, boulder.size):
					var at := boulder.position
					var width := boulder.size.x
					_block(at + Vector2i(0, 3), Vector2i(width, 4), dark)
					_block(at + Vector2i(0, 1), Vector2i(width, 3), base.lightened(0.08))
					_block(at + Vector2i(1, 0), Vector2i(width - 2, 2), light)


# Up to three places for boulders that don't touch each other.
func _boulders() -> Array[Rect2i]:
	var boulders: Array[Rect2i] = []
	for attempt in 30:
		var size := Vector2i(_rng.randi_range(7, 12), 7)
		var boulder := Rect2i(_spot(size.x, size.y), size)
		var is_free := not boulders.any(
				func(other: Rect2i) -> bool: return other.grow(2).intersects(boulder))
		if is_free and boulders.size() < 3:
			boulders.append(boulder)
	return boulders


# A random place where something this size stays in the picture.
func _spot(width: int, height: int) -> Vector2i:
	var room := BLOCKS - Vector2i(width, height)
	return Vector2i(_rng.randi_range(0, room.x), _rng.randi_range(0, room.y))


func _detail(at: Vector2i, size: Vector2i, colour: Color) -> void:
	if _has_room(at, size):
		_block(at, size, colour)


# Whether all of it is well inside the terrain, so no border cuts through it.
func _has_room(at: Vector2i, size: Vector2i) -> bool:
	if _corners == ALL:
		return true
	for y in size.y:
		for x in size.x:
			if _height(Vector2(at) + Vector2(x + 0.5, y + 0.5)) < BORDER + MARGIN:
				return false
	return true


func _block(at: Vector2i, size: Vector2i, colour: Color) -> void:
	_image.fill_rect(Rect2i((_origin + at) * PIXEL, size * PIXEL), colour)
