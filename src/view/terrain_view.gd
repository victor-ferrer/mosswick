class_name TerrainView
extends TileMapLayer
## Draws the terrain of a map. In the tile image each row is a terrain type and
## each column is a variant of it.

const VARIANTS := 4


func show_map(map: GameMap) -> void:
	clear()
	for y in map.size.y:
		for x in map.size.x:
			var tile := Vector2i(x, y)
			# The variant depends only on the tile, so it never changes.
			var variant := posmod(hash(tile), VARIANTS)
			set_cell(tile, 0, Vector2i(variant, map.terrain_at(tile).image_row))
