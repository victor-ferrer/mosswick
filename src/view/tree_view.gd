extends TileMapLayer
## Draws the trees. They are taller than their tile, so y-sorting is on: things
## further down the screen are drawn over things further up.

const GameMap := preload("res://src/sim/game_map.gd")

const VARIANTS := 4


func show_map(map: GameMap) -> void:
	clear()
	for tile in map.tree_tiles():
		set_cell(tile, 0, Vector2i(posmod(hash(tile), VARIANTS), 0))
