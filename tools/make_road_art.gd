extends SceneTree
## Draws the placeholder roads into art/roads.png:
##   godot --headless --path . --script res://tools/make_road_art.gd
## One 64x48 picture per combination of links. The links count 1 for up, 2 for
## right, 4 for down and 8 for left, and the sum is the column. Each row is a
## variant of the same 16 shapes.

const BLOCKS := Vector2i(32, 24) # The size of a picture, in blocks.
const PIXEL := 2
const COLUMNS := 16
const VARIANTS := 4

const FILL := Color("cdbf9b")
const WORN := Color("d8ccab")
const RIM := Color("a08c69")
const RIM_DARK := Color("7b6a50")
const SOIL := Color(0.36, 0.28, 0.18, 0.45)
const STONE := Color("b5a581")
const STONE_LIGHT := Color("e6dcc0")
const STONE_SHADE := Color("98875f")

# Distances from the middle of the road. They are measured on the ground, where
# a tile is a square with sides of 32, before the view squashes it.
const MIDDLE := 3.5
const EDGE := 7.6
const OUTER := 9.2
const DUST := 10.8
## How much the inside of a bend is filled.
const FILLET := 9.0

var _image := Image.create(BLOCKS.x * PIXEL * COLUMNS, BLOCKS.y * PIXEL * VARIANTS,
		false, Image.FORMAT_RGBA8)
var _rng := RandomNumberGenerator.new()
# The picture being drawn.
var _links := 0
var _variant := 0


func _initialize() -> void:
	for variant in VARIANTS:
		for links in COLUMNS:
			_links = links
			_variant = variant
			_rng.seed = 5 + variant
			_draw_surface()
			_draw_stones()
	quit(_image.save_png("res://art/roads.png"))


func _draw_surface() -> void:
	for y in BLOCKS.y:
		for x in BLOCKS.x:
			# The same for every shape, so that only the links differ.
			var speck := _rng.randf()
			var colour := _colour_at(_distance(Vector2(x + 0.5, y + 0.5)), speck)
			if colour.a > 0.0:
				_block(Vector2i(x, y), Vector2i.ONE, colour)


func _colour_at(distance: float, speck: float) -> Color:
	if distance < MIDDLE + speck * 2.0:
		return WORN
	if distance < EDGE:
		return FILL
	if distance < OUTER:
		return RIM_DARK if speck < 0.35 else RIM
	# Loose soil, thinner further out.
	if distance < DUST and speck > (distance - OUTER) / (DUST - OUTER):
		return SOIL
	return Color.TRANSPARENT


# Flat stones, lit from above.
func _draw_stones() -> void:
	for i in 26:
		var size := Vector2i(_rng.randi_range(1, 3), 1)
		var at := Vector2i(_rng.randi_range(1, BLOCKS.x - 5), _rng.randi_range(1, BLOCKS.y - 3))
		var is_raised := i % 3 == 0
		if _distance(Vector2(at) + Vector2(size) / 2) > EDGE - 1.5:
			continue
		if is_raised:
			_block(at, size, STONE_LIGHT)
			_block(at + Vector2i(0, 1), size, STONE_SHADE)
		else:
			_block(at, size, STONE)


# How far a block is from the middle of the road, with a little wobble.
func _distance(block: Vector2) -> float:
	var at := Vector2(block.x, block.y * BLOCKS.x / BLOCKS.y)
	var centre := Vector2.ONE * BLOCKS.x / 2
	var upright := at.distance_to(centre)
	var level := upright
	if _links & 1:
		upright = minf(upright, _distance_to_arm(at, centre, Vector2.UP))
	if _links & 4:
		upright = minf(upright, _distance_to_arm(at, centre, Vector2.DOWN))
	if _links & 2:
		level = minf(level, _distance_to_arm(at, centre, Vector2.RIGHT))
	if _links & 8:
		level = minf(level, _distance_to_arm(at, centre, Vector2.LEFT))
	var distance := minf(upright, level)
	if _links & 5 and _links & 10:
		distance = _join(upright, level)
	return distance + _wobble(at / BLOCKS.x)


func _distance_to_arm(at: Vector2, centre: Vector2, side: Vector2) -> float:
	return at.distance_to(Geometry2D.get_closest_point_to_segment(at, centre,
			centre + side * BLOCKS.x))


# The smaller of the two, but rounded off where they are nearly the same. That
# is what turns the sharp corner inside a bend into a curve.
func _join(a: float, b: float) -> float:
	var closeness := maxf(FILLET - absf(a - b), 0.0) / FILLET
	return minf(a, b) - closeness * closeness * FILLET / 4


# Where two pictures meet, the wobble is the same in all of them. Further in,
# each variant has its own.
func _wobble(part: Vector2) -> float:
	var turn := part * TAU
	var shared := sin(turn.x * 2 + 1.0) + sin(turn.y * 2 + 2.0)
	var own := (sin(turn.x * 3 + _variant * 1.7) + sin(turn.y * 3 + _variant * 2.3)
			+ sin(turn.x * 5 + turn.y * 4 + _variant * 4.1))
	var inside := sin(part.x * PI) * sin(part.y * PI)
	return shared * 0.3 + own * inside * 0.45


func _block(at: Vector2i, size: Vector2i, colour: Color) -> void:
	var origin := Vector2i(_links, _variant) * BLOCKS
	_image.fill_rect(Rect2i((origin + at) * PIXEL, size * PIXEL), colour)
