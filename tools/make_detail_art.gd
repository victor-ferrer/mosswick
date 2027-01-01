extends SceneTree
## Draws the placeholder ground details into art/details.png:
##   godot --headless --path . --script res://tools/make_detail_art.gd
## Flat things that only decorate. Each picture is 64x48, like a tile. The rows
## are in the order of DetailView.Kind, with 4 variants across. They are small
## and keep to the middle of the tile, so that nobody takes them for obstacles.

const BLOCKS := Vector2i(32, 24) # The size of a picture, in blocks.
const PIXEL := 2
const VARIANTS := 4

const STEM := Color("4c7a3a")
const LEAF := Color("5f9a48")
const PETALS: Array[Color] = [
	Color("f0e6d0"), Color("e8c860"), Color("d98a9a"), Color("a9a0d8"),
]
const POLLEN := Color("c98f35")
const CAPS: Array[Color] = [Color("b8553a"), Color("c98a4a")]
const CAP_LIGHT := Color("e0a070")
const STALK := Color("e2d6ba")
const FERN := Color("6c9150")
const FERN_DARK := Color("3d5a34")
const PEBBLE := Color("8f8878")
const PEBBLE_LIGHT := Color("b9b2a0")
const PEBBLE_SHADE := Color("6d5238")
const PAD := Color("5c9660")
const PAD_LIGHT := Color("7cb573")
const PAD_SHADE := Color("2f6670")
const REED := Color("7f9a4c")
const REED_DARK := Color("54733c")
const CATTAIL := Color("6b452c")

var _image := Image.create(BLOCKS.x * PIXEL * VARIANTS, BLOCKS.y * PIXEL * 5,
		false, Image.FORMAT_RGBA8)
var _rng := RandomNumberGenerator.new()
var _origin := Vector2i.ZERO


func _initialize() -> void:
	_rng.seed = 21
	var drawings: Array[Callable] = [_flowers, _forest_plants, _pebbles, _lily_pads, _reeds]
	for row in drawings.size():
		for variant in VARIANTS:
			_origin = Vector2i(variant, row) * BLOCKS
			drawings[row].call(variant)
	quit(_image.save_png("res://art/details.png"))


func _flowers(variant: int) -> void:
	for at in _spots(3 + variant % 3, Vector2i(5, 5)):
		_block(at + Vector2i(1, 3), Vector2i(1, 2), STEM)
		_block(at + Vector2i(2, 4), Vector2i(1, 1), LEAF)
		_block(at + Vector2i(0, 1), Vector2i(3, 1), PETALS[variant])
		_block(at + Vector2i(1, 0), Vector2i(1, 3), PETALS[variant])
		_block(at + Vector2i(1, 1), Vector2i(1, 1), POLLEN)


# Mushrooms or ferns.
func _forest_plants(variant: int) -> void:
	if variant < 2:
		for at in _spots(2 + variant, Vector2i(6, 5)):
			_block(at + Vector2i(1, 2), Vector2i(2, 2), STALK)
			_block(at + Vector2i(0, 1), Vector2i(4, 1), CAPS[variant])
			_block(at + Vector2i(1, 0), Vector2i(2, 1), CAPS[variant])
			_block(at + Vector2i(1, 0), Vector2i(1, 1), CAP_LIGHT)
			_block(at + Vector2i(0, 4), Vector2i(4, 1), FERN_DARK)
		return
	for at in _spots(variant - 1, Vector2i(10, 7)):
		_block(at + Vector2i(2, 5), Vector2i(5, 1), FERN_DARK)
		for i in 4:
			_block(at + Vector2i(3 - i, 4 - i + maxi(i - 2, 0) * 2), Vector2i(1, 2), FERN)
			_block(at + Vector2i(5 + i, 4 - i + maxi(i - 2, 0) * 2), Vector2i(1, 2), FERN)
		_block(at + Vector2i(4, 0), Vector2i(1, 5), FERN)


func _pebbles(variant: int) -> void:
	for at in _spots(2 + variant % 3, Vector2i(6, 4)):
		var width := _rng.randi_range(2, 4)
		_block(at + Vector2i(0, 2), Vector2i(width + 1, 1), PEBBLE_SHADE)
		_block(at + Vector2i(0, 1), Vector2i(width, 1), PEBBLE)
		_block(at, Vector2i(width - 1, 1), PEBBLE_LIGHT)


func _lily_pads(variant: int) -> void:
	var spots := _spots(2 + variant % 2, Vector2i(8, 5))
	for at in spots:
		_block(at + Vector2i(1, 3), Vector2i(5, 1), PAD_SHADE)
		_block(at + Vector2i(0, 1), Vector2i(6, 2), PAD)
		_block(at + Vector2i(1, 0), Vector2i(4, 1), PAD_LIGHT)
		# The notch every lily pad has.
		_block(at + Vector2i(4, 2), Vector2i(2, 1), Color.TRANSPARENT)
	if variant % 2 == 0:
		_block(spots[0] + Vector2i(1, 0), Vector2i(3, 1), PETALS[2])
		_block(spots[0] + Vector2i(2, -1), Vector2i(1, 2), PETALS[0])


# Along the bottom edge, where the land begins.
func _reeds(variant: int) -> void:
	var x := 3 + variant
	while x < BLOCKS.x - 4:
		var height := _rng.randi_range(6, 11)
		_block(Vector2i(x, 21 - height), Vector2i(1, height), REED if x % 2 else REED_DARK)
		if height > 8:
			_block(Vector2i(x, 20 - height), Vector2i(1, 3), CATTAIL)
		x += _rng.randi_range(1, 4) if x % 11 < 7 else 6


# Places that don't touch each other, in the middle part of the tile.
func _spots(count: int, size: Vector2i) -> Array[Vector2i]:
	var middle := Rect2i(Vector2i.ZERO, BLOCKS).grow(-4)
	var taken: Array[Rect2i] = []
	for attempt in 100:
		if taken.size() == count:
			break
		var spot := Rect2i(
				_rng.randi_range(middle.position.x, middle.end.x - size.x),
				_rng.randi_range(middle.position.y, middle.end.y - size.y), size.x, size.y)
		if not taken.any(func(other: Rect2i) -> bool: return other.intersects(spot)):
			taken.append(spot)
	var spots: Array[Vector2i] = []
	for spot in taken:
		spots.append(spot.position)
	return spots


func _block(at: Vector2i, size: Vector2i, colour: Color) -> void:
	_image.fill_rect(Rect2i((_origin + at) * PIXEL, size * PIXEL), colour)
