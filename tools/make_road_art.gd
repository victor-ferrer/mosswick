extends SceneTree
## Draws the placeholder roads into art/roads.png:
##   godot --headless --path . --script res://tools/make_road_art.gd
## One 64x48 picture per combination of links. The links count 1 for up, 2 for
## right, 4 for down and 8 for left; picture n is at column n % 4, row n / 4.

const TILE := Vector2i(64, 48)
const HALF := Vector2i(18, 13) # From the middle of the road to its edge.
const EDGE := 2

const RIM := Color("7b6a50")
const FILL := Color("cdbf9b")
const PEBBLES: Array[Color] = [Color("b5a581"), Color("e0d5b6"), Color("a8987a")]

var _image := Image.create(TILE.x * 4, TILE.y * 4, false, Image.FORMAT_RGBA8)


func _initialize() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for links in 16:
		var origin := Vector2i(links % 4, links / 4) * TILE
		var parts := _parts(links)
		for part in parts:
			_image.fill_rect(_place(part.grow(EDGE), origin), RIM)
		for part in parts:
			_image.fill_rect(_place(part, origin), FILL)
		for i in 60:
			var pebble := Rect2i(rng.randi_range(0, 30) * 2, rng.randi_range(0, 23) * 2,
					rng.randi_range(1, 3) * 2, 2)
			if parts.any(func(part: Rect2i) -> bool: return part.encloses(pebble)):
				_image.fill_rect(_place(pebble, origin), PEBBLES[i % PEBBLES.size()])
	quit(_image.save_png("res://art/roads.png"))


# The middle, plus an arm towards each linked side.
func _parts(links: int) -> Array[Rect2i]:
	var middle := Rect2i(TILE / 2 - HALF, HALF * 2)
	var parts: Array[Rect2i] = [middle]
	if links & 1:
		parts.append(Rect2i(middle.position.x, 0, middle.size.x, TILE.y / 2))
	if links & 2:
		parts.append(Rect2i(TILE.x / 2, middle.position.y, TILE.x / 2, middle.size.y))
	if links & 4:
		parts.append(Rect2i(middle.position.x, TILE.y / 2, middle.size.x, TILE.y / 2))
	if links & 8:
		parts.append(Rect2i(0, middle.position.y, TILE.x / 2, middle.size.y))
	return parts


# Keeps the rim from spilling into the next picture.
func _place(rect: Rect2i, origin: Vector2i) -> Rect2i:
	var inside := rect.intersection(Rect2i(Vector2i.ZERO, TILE))
	return Rect2i(inside.position + origin, inside.size)
