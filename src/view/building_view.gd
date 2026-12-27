extends Node2D
## Draws the buildings, one sprite each. Their images are as wide as the ground
## they cover, and one tile taller, for the roof.

const Building := preload("res://src/sim/building.gd")
const GameMap := preload("res://src/sim/game_map.gd")
const Grid := preload("res://src/view/grid.gd")

## Kept here for good. Godot frees a picture that nobody holds on to, even if it
## was only just drawn.
const TEXTURES := {
	Building.Type.STOREHOUSE: preload("res://art/storehouse.png"),
	Building.Type.FARM: preload("res://art/farm.png"),
	Building.Type.MILL: preload("res://art/mill.png"),
}


func show_map(map: GameMap) -> void:
	for building in map.buildings:
		_add_sprite(building)
	map.building_placed.connect(_add_sprite)


# The sprite's position is its bottom left corner, because y-sorting compares
# the place where things touch the ground.
func _add_sprite(building: Building) -> void:
	var area := building.area()
	var sprite := Sprite2D.new()
	sprite.texture = TEXTURES[building.type]
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = false
	sprite.offset = Vector2(0, -sprite.texture.get_height())
	sprite.position = Vector2(Vector2i(area.position.x, area.end.y) * Grid.TILE_SIZE)
	add_child(sprite)
