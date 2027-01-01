class_name ShadowView
extends Node2D
## Draws the shadows of the buildings on the ground. The light comes from the
## upper left, as in all the pictures.

const COLOUR := Color(0.08, 0.13, 0.1, 0.3)
## How far a shadow reaches for each pixel of height.
const SLANT := Vector2(0.3, 0.1)
## Narrow buildings, such as the Mill, are not as deep as the ground they cover.
const MOST_DEPTH := 0.6

var _map: GameMap


func show_map(map: GameMap) -> void:
	_map = map
	_map.building_placed.connect(_on_building_changed)
	_map.building_removed.connect(_on_building_changed)
	queue_redraw()


func _on_building_changed(_building: Building) -> void:
	queue_redraw()


func _draw() -> void:
	if _map == null:
		return
	for building in _map.buildings:
		draw_colored_polygon(shape_of(building), COLOUR)


## The ground under a building, stretched away from the light. The building's own
## picture hides most of it.
static func shape_of(building: Building) -> PackedVector2Array:
	var ground := Grid.rect_of_area(building.area())
	var left := ground.position.x + building.type.footing.x
	var right := ground.position.x + building.type.footing.y
	var near := ground.end.y - 2.0
	var far := near - minf(ground.size.y - 8.0, (right - left) * MOST_DEPTH)
	var reach := building.type.height * SLANT
	return PackedVector2Array([
		Vector2(left, near),
		Vector2(left, far),
		Vector2(right, far),
		Vector2(right, far) + reach,
		Vector2(right, near) + reach,
		Vector2(left, near) + reach,
	])
