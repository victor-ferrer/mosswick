class_name BuildingView
extends Node2D
## Draws the buildings, one sprite each. Their images are as wide as the ground
## they cover, and one tile taller, for the roof. A Mill's sails turn while it
## works.

const MILL_BODY := preload("res://art/mill_body.png")
const MILL_SAILS := preload("res://art/mill_sails.png")
## The middle of the sails, from the bottom left corner of the Mill.
const SAILS_AT := Vector2(76, -80)
const TURNS_PER_SECOND := 0.12

var _sprites: Dictionary[Building, Sprite2D] = {}
# Each Mill, with its sails.
var _sails: Dictionary[Building, Sprite2D] = {}


func show_map(map: GameMap) -> void:
	for building in map.buildings:
		_add_sprite(building)
	map.building_placed.connect(_add_sprite)
	map.building_removed.connect(_remove_sprite)


func _process(delta: float) -> void:
	for mill in _sails:
		if mill.is_working():
			_sails[mill].rotation += TAU * TURNS_PER_SECOND * delta


# The sprite's position is its bottom left corner, because y-sorting compares
# the place where things touch the ground.
func _add_sprite(building: Building) -> void:
	var area := building.area()
	var sprite := Sprite2D.new()
	sprite.texture = building.type.picture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = false
	sprite.offset = Vector2(0, -sprite.texture.get_height())
	sprite.position = Vector2(Vector2i(area.position.x, area.end.y) * Grid.TILE_SIZE)
	add_child(sprite)
	_sprites[building] = sprite
	if building.type == Catalog.MILL:
		sprite.texture = MILL_BODY
		var sails := Sprite2D.new()
		sails.texture = MILL_SAILS
		sails.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sails.position = SAILS_AT
		sprite.add_child(sails)
		_sails[building] = sails


func _remove_sprite(building: Building) -> void:
	_sprites[building].queue_free()
	_sprites.erase(building)
	_sails.erase(building)
