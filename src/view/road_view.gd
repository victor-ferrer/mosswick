extends TileMapLayer
## Draws the roads. The tile image is a 4x4 block holding all 16 combinations
## of links, so the links of a road say directly which picture to use.

const GameMap := preload("res://src/sim/game_map.gd")

const COLUMNS := 4

var _map: GameMap


func show_map(map: GameMap) -> void:
	_map = map
	_map.road_changed.connect(_on_road_changed)
	_map.building_placed.connect(_on_building_placed)


# The neighbours change too: they gain or lose a link.
func _on_road_changed(tile: Vector2i) -> void:
	_redraw(tile)
	for side: Vector2i in GameMap.SIDES.values():
		_redraw(tile + side)


# A road at the entrance now reaches up to the door.
func _on_building_placed(building: GameMap.Building) -> void:
	_redraw(building.entrance())


func _redraw(tile: Vector2i) -> void:
	if _map.has_road(tile):
		var links := _map.road_links(tile)
		set_cell(tile, 0, Vector2i(links % COLUMNS, links / COLUMNS))
	else:
		erase_cell(tile)
