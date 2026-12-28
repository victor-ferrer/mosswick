extends Sprite2D
## Draws one villager. The image has a row for each direction (down, up, side)
## and a column for each frame of the walk. Carriers have their own image, show
## what they carry, and disappear while they are inside.

const Carrier := preload("res://src/sim/carrier.gd")
const Goods := preload("res://src/sim/goods.gd")
const Grid := preload("res://src/view/grid.gd")
const Villager := preload("res://src/sim/villager.gd")

const FRAMES := 4
const FRAMES_PER_TILE := 4.0

enum Row { DOWN, UP, SIDE }

var _villager: Villager
var _row := Row.DOWN
var _walked := 0.0
var _load: Sprite2D = null


func follow(villager: Villager) -> void:
	_villager = villager
	update_view(0.0)


## Adds a small picture of the goods in the carrier's arms.
func show_goods(goods_texture: Texture2D) -> void:
	_load = Sprite2D.new()
	_load.texture = goods_texture
	_load.hframes = Goods.LABELS.size()
	add_child(_load)


func update_view(fraction: float) -> void:
	if _villager is Carrier:
		visible = not _villager.is_inside()
		_load.visible = _villager.carrying != Goods.NOTHING
		_load.frame = maxi(_villager.carrying, 0)
		_hold_goods()
	# The node sits at the feet, which is also the point y-sorting compares.
	var before := position
	position = (_villager.position(fraction) + Vector2(0.5, 0.75)) * Vector2(Grid.TILE_SIZE)
	if not _villager.is_walking():
		_walked = 0.0
		frame_coords = Vector2i(0, _row)
		return
	_face(_villager.next_tile - _villager.tile)
	# The legs follow the distance covered, so the feet don't slide.
	_walked += ((position - before) / Vector2(Grid.TILE_SIZE)).length()
	frame_coords = Vector2i(int(_walked * FRAMES_PER_TILE) % FRAMES, _row)


func _face(step: Vector2i) -> void:
	if step.x != 0:
		_row = Row.SIDE
		flip_h = step.x < 0
	else:
		_row = Row.DOWN if step.y > 0 else Row.UP
		flip_h = false


# The arms are in front of the body, so from behind the goods are half hidden.
func _hold_goods() -> void:
	_load.show_behind_parent = _row == Row.UP
	match _row:
		Row.DOWN:
			_load.position = Vector2(0, -15)
		Row.UP:
			_load.position = Vector2(8, -17)
		Row.SIDE:
			_load.position = Vector2(-9 if flip_h else 9, -16)
