extends RefCounted
## Converts between tiles and positions in the world.

## Tiles are squashed squares, which makes the land look seen from an angle.
const TILE_SIZE := Vector2i(64, 48)


## The tile that holds this position. floor() matters: just left of the map
## must give -1, while rounding towards zero would give 0.
static func tile_at(world: Vector2) -> Vector2i:
	return Vector2i((world / Vector2(TILE_SIZE)).floor())


## The area a tile covers in the world.
static func rect_of(tile: Vector2i) -> Rect2:
	return Rect2(tile * TILE_SIZE, TILE_SIZE)
