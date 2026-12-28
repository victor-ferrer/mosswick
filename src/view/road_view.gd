class_name RoadView
extends TileMapLayer
## Draws the roads. The tile image is a 4x4 block holding all 16 combinations
## of links, so the links of a road say directly which picture to use.

const COLUMNS := 4

var _map: GameMap


func show_map(map: GameMap) -> void:
	_map = map
	_map.road_changed.connect(_on_road_changed)
	_map.building_placed.connect(_redraw_entrance)
	_map.building_removed.connect(_redraw_entrance)


# The neighbours change too: they gain or lose a link.
func _on_road_changed(tile: Vector2i) -> void:
	_redraw(tile)
	for side: Vector2i in GameMap.SIDES.values():
		_redraw(tile + side)


# A road at the entrance reaches up to the door, if there is one.
func _redraw_entrance(building: Building) -> void:
	_redraw(building.entrance())


func _redraw(tile: Vector2i) -> void:
	if _map.has_road(tile):
		var links := _map.road_links(tile)
		@warning_ignore("integer_division")
		set_cell(tile, 0, Vector2i(links % COLUMNS, links / COLUMNS))
	else:
		erase_cell(tile)
