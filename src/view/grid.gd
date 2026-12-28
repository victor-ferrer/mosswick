class_name Grid
extends RefCounted
## Converts between tiles and positions in the world.

## Tiles are squashed squares, which makes the land look seen from an angle.
const TILE_SIZE := Vector2i(64, 48)


## The tile that holds this position. floor() matters: just left of the map
## must give -1, while rounding towards zero would give 0.
static func tile_at(world: Vector2) -> Vector2i:
	return Vector2i((world / Vector2(TILE_SIZE)).floor())


## The tiles from one to another, both included, where each shares a side with
## the next. A fast mouse skips tiles between two events; this fills the gap.
static func line(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var tiles: Array[Vector2i] = [from]
	var distance := (to - from).abs()
	var direction := (to - from).sign()
	var done := Vector2i.ZERO
	while done != distance:
		# Step along whichever axis is further behind.
		if (1 + 2 * done.x) * distance.y < (1 + 2 * done.y) * distance.x:
			done.x += 1
		else:
			done.y += 1
		tiles.append(from + done * direction)
	return tiles


## The area a tile covers in the world.
static func rect_of(tile: Vector2i) -> Rect2:
	return Rect2(tile * TILE_SIZE, TILE_SIZE)


## The area that a block of tiles covers in the world.
static func rect_of_area(tiles: Rect2i) -> Rect2:
	return Rect2(tiles.position * TILE_SIZE, tiles.size * TILE_SIZE)
