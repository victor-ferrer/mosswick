class_name TerrainView
extends Node2D
## Draws the terrain of a map, with soft borders.
##
## The pictures are not placed on the tiles, but where four tiles meet, half a
## tile up and to the left. A picture shows a quarter of each of the four, so a
## border can curve between them. This is called a dual grid.
##
## Each terrain has a layer of its own. Higher ones cover the edges of lower ones.

const VARIANTS := 4
## The four tiles that meet in a cell, from the tile with the same number. A
## picture's column is the sum of those that have its terrain, or a higher one.
const CORNERS: Dictionary[int, Vector2i] = {
	1: Vector2i(-1, -1),
	2: Vector2i(0, -1),
	4: Vector2i(-1, 0),
	8: Vector2i(0, 0),
}
const ALL_CORNERS := 15

@export var tile_set: TileSet
## Draws the ripples on the lowest layer.
@export var water: ShaderMaterial

# The lowest first.
var _layers: Array[TileMapLayer] = []


func show_map(map: GameMap) -> void:
	_make_layers()
	# One more than the map in each direction, for the far edges.
	for y in map.size.y + 1:
		for x in map.size.x + 1:
			_draw_cell(map, Vector2i(x, y))


## Which corners of a cell have terrain of this layer or higher. Lower layers
## continue below higher ones, so there is never a hole between two.
static func corners_of(map: GameMap, cell: Vector2i, layer: int) -> int:
	var corners := 0
	for corner in CORNERS:
		# Past the edge of the map, the land goes on as it was.
		var tile := (cell + CORNERS[corner]).clamp(Vector2i.ZERO, map.size - Vector2i.ONE)
		if map.terrain_at(tile).layer >= layer:
			corners += corner
	return corners


func _make_layers() -> void:
	for layer in _layers:
		layer.queue_free()
	_layers.clear()
	for i in Catalog.TERRAINS.size():
		var layer := TileMapLayer.new()
		layer.tile_set = tile_set
		layer.position = -Vector2(Grid.TILE_SIZE) / 2
		add_child(layer)
		_layers.append(layer)
	_layers[Catalog.WATER.layer].material = water


func _draw_cell(map: GameMap, cell: Vector2i) -> void:
	# The variant depends only on the cell, so it never changes.
	var variant := posmod(hash(cell), VARIANTS)
	for layer in range(_layers.size() - 1, -1, -1):
		var corners := corners_of(map, cell, layer)
		if corners > 0:
			_layers[layer].set_cell(cell, 0, Vector2i(corners, layer * VARIANTS + variant))
		# Nothing below this can be seen.
		if corners == ALL_CORNERS:
			return
