extends SceneTree
## Draws the placeholder goods into art/goods.png:
##   godot --headless --path . --script res://tools/make_goods_art.gd
## One 20x20 picture per item, cut out by the icons in data/items.

const SIZE := 10 # In blocks.
const PIXEL := 2

var _image := Image.create(SIZE * PIXEL * 2, SIZE * PIXEL, false, Image.FORMAT_RGBA8)


func _initialize() -> void:
	# Grain: a sheaf, tied in the middle and open at both ends
	_box(0, 1, 1, 8, 3, Color("e8c35c"))
	_box(0, 2, 0, 2, 1, Color("f3d98a"))
	_box(0, 5, 0, 3, 1, Color("f3d98a"))
	_box(0, 2, 4, 6, 1, Color("cfa648"))
	_box(0, 3, 5, 4, 1, Color("8c3f2c"))
	_box(0, 2, 6, 6, 2, Color("b98f3a"))
	_box(0, 1, 8, 8, 2, Color("a67d31"))
	for stalk in 3:
		_box(0, 2 + stalk * 2 + stalk / 2, 1, 1, 3, Color("b98f3a"))
		_box(0, 3 + stalk * 2, 7, 1, 3, Color("cfa648"))
	# Flour: a round sack with a leaf mark
	_box(1, 3, 1, 4, 2, Color("d8cbb0"))
	_box(1, 2, 3, 6, 1, Color("8f7a5a"))
	_box(1, 1, 4, 8, 5, Color("efe6d2"))
	_box(1, 1, 8, 8, 1, Color("c9bb9c"))
	_box(1, 4, 5, 2, 2, Color("7fac5c"))
	quit(_image.save_png("res://art/goods.png"))


func _box(item: int, x: int, y: int, width: int, height: int, colour: Color) -> void:
	var box := Rect2i(item * SIZE + x, y, width, height)
	_image.fill_rect(Rect2i(box.position * PIXEL, box.size * PIXEL), colour)
