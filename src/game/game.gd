extends Node2D
## The game screen. Loads the map and connects the rules to what you see.

const Building := preload("res://src/sim/building.gd")
const BuildingTool := preload("res://src/game/building_tool.gd")
const Carrier := preload("res://src/sim/carrier.gd")
const Delivery := preload("res://src/sim/delivery.gd")
const GameMap := preload("res://src/sim/game_map.gd")
const Goods := preload("res://src/sim/goods.gd")
const Grid := preload("res://src/view/grid.gd")
const MapLoader := preload("res://src/sim/map_loader.gd")
const RoadTool := preload("res://src/game/road_tool.gd")
const SimClock := preload("res://src/sim/sim_clock.gd")
const TaskPanel := preload("res://src/game/task_panel.gd")
const Terrain := preload("res://src/sim/terrain.gd")
const Villager := preload("res://src/sim/villager.gd")
const VillagerView := preload("res://src/view/villager_view.gd")
const World := preload("res://src/sim/world.gd")

const MAP_PATH := "res://maps/first_clearing.json"
const NOTICE_SECONDS := 2.5
const VILLAGER_VIEW := preload("res://src/view/villager_view.tscn")
const CARRIER_TEXTURE := preload("res://art/carrier.png")
const GOODS_TEXTURE := preload("res://art/goods.png")

var _map: GameMap
var _world: World
var _villager: Villager
var _clock := SimClock.new()
var _notice_left := 0.0
var _carrier_views: Array[VillagerView] = []

@onready var _cursor: Node2D = $TileCursor
@onready var _camera: Camera2D = $MapCamera
@onready var _road_tool: RoadTool = $RoadTool
@onready var _building_tool: BuildingTool = $BuildingTool
@onready var _path_view: Node2D = $PathView
@onready var _villager_view: Sprite2D = $Standing/VillagerView
@onready var _highlight: Node2D = $Highlight
@onready var _task_panel: TaskPanel = %TaskPanel
@onready var _tile_info: Label = %TileInfo
@onready var _notice: Label = %Notice
@onready var _road_buttons: Dictionary[int, Button] = {
	RoadTool.Mode.LAY: %LayRoad,
	RoadTool.Mode.REMOVE: %RemoveRoad,
}
@onready var _building_buttons: Dictionary[int, Button] = {
	Building.Type.STOREHOUSE: %PlaceStorehouse,
	Building.Type.FARM: %PlaceFarm,
	Building.Type.MILL: %PlaceMill,
}


func _ready() -> void:
	var result := MapLoader.load_file(MAP_PATH)
	if result.map == null:
		_show_load_error(result.error)
		return
	_map = result.map
	$TerrainView.show_map(_map)
	$RoadView.show_map(_map)
	$Standing/TreeView.show_map(_map)
	$Standing/BuildingView.show_map(_map)
	_world = World.new(_map)
	_villager = _world.add_villager(_world.middle_tile())
	_villager_view.follow(_villager)
	_world.logistics.carrier_added.connect(_add_carrier_view)
	_task_panel.use_logistics(_world.logistics)
	_task_panel.task_chosen.connect(_show_task)
	_camera.set_bounds(Rect2(Vector2.ZERO, _map.size * Grid.TILE_SIZE))
	_road_tool.use_map(_map)
	_road_tool.mode_changed.connect(func(_mode: RoadTool.Mode) -> void: _update_buttons())
	_building_tool.use_world(_world)
	_building_tool.changed.connect(_update_buttons)
	for mode in _road_buttons:
		_road_buttons[mode].pressed.connect(_toggle_road_tool.bind(mode))
	for type in _building_buttons:
		_building_buttons[type].pressed.connect(_toggle_building_tool.bind(type))


func _show_load_error(error: String) -> void:
	_tile_info.text = "The map could not be loaded.\n" + error
	_cursor.hide()
	_villager_view.hide()
	_camera.set_process(false)
	_camera.set_process_unhandled_input(false)
	for button: Button in _road_buttons.values() + _building_buttons.values():
		button.disabled = true
	set_process(false)


func _process(delta: float) -> void:
	for i in _clock.advance(delta):
		_world.tick()
	_villager_view.update_view(_clock.fraction())
	for view in _carrier_views:
		view.update_view(_clock.fraction())
	_path_view.update_view(_villager)
	_notice_left -= delta
	_notice.visible = _notice_left > 0.0
	_update_tile_info()


func _add_carrier_view(carrier: Carrier) -> void:
	var view: VillagerView = VILLAGER_VIEW.instantiate()
	view.texture = CARRIER_TEXTURE
	view.show_goods(GOODS_TEXTURE)
	$Standing.add_child(view)
	view.follow(carrier)
	_carrier_views.append(view)


# Looks at the carrier if there is one, and otherwise at whoever is waiting.
func _show_task(delivery: Delivery) -> void:
	var carrier := _world.logistics.carrier_of(delivery)
	var place := Vector2(delivery.to.area().get_center()) if carrier == null else carrier.position()
	_camera.centre_on(place * Vector2(Grid.TILE_SIZE))
	_highlight.show_buildings(delivery.from, delivery.to)


# Runs every frame because the land also moves under a mouse that is still.
func _update_tile_info() -> void:
	var tile := Grid.tile_at(get_global_mouse_position())
	if _building_tool.is_active():
		_cursor.hide()
		var problem := _building_tool.problem()
		_tile_info.text = "%s\nPoint at the tile in front of the door\n%s" % [
			Building.RULES[_building_tool.type].label,
			"Click to build" if problem.is_empty() else problem]
	elif _map.contains(tile):
		var problem := _road_tool.problem_at(tile)
		_cursor.point_at(tile, problem.is_empty())
		_tile_info.text = _describe(tile)
		if not problem.is_empty():
			_tile_info.text += "\n" + problem
	else:
		_cursor.hide()
		_tile_info.text = _map.name


# A click that no button and no tool wants sends the villager there.
func _unhandled_input(event: InputEvent) -> void:
	if _world == null or _is_tool_active():
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var tile := Grid.tile_at(get_canvas_transform().affine_inverse() * event.position)
		if _world.send(_villager, tile):
			_notice_left = 0.0
		elif not _map.is_walkable(tile):
			_show_notice("Nobody can stand there")
		else:
			_show_notice("There is no way to get there")


func _show_notice(text: String) -> void:
	_notice.text = text
	_notice_left = NOTICE_SECONDS


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		# Esc first puts the tool away, and only then leaves the game.
		if _is_tool_active():
			_put_tools_away()
		else:
			get_tree().change_scene_to_file("res://src/title/title_screen.tscn")


func _is_tool_active() -> bool:
	return _road_tool.mode != RoadTool.Mode.OFF or _building_tool.is_active()


func _put_tools_away() -> void:
	_road_tool.set_mode(RoadTool.Mode.OFF)
	_building_tool.choose(BuildingTool.NOTHING)


# Choosing the tool already in hand puts it away.
func _toggle_road_tool(mode: RoadTool.Mode) -> void:
	var was_active := _road_tool.mode == mode
	_put_tools_away()
	if not was_active:
		_road_tool.set_mode(mode)
	_update_buttons()


func _toggle_building_tool(type: Building.Type) -> void:
	var was_active := _building_tool.type == type
	_put_tools_away()
	if not was_active:
		_building_tool.choose(type)
	_update_buttons()


func _update_buttons() -> void:
	for mode in _road_buttons:
		_road_buttons[mode].set_pressed_no_signal(_road_tool.mode == mode)
	for type in _building_buttons:
		_building_buttons[type].set_pressed_no_signal(_building_tool.type == type)


func _describe_building(building: Building) -> String:
	var text := building.label()
	if building.is_working():
		text += "\nWorking: %d%%" % int(building.progress() * 100)
	elif not building.work_problem().is_empty():
		text += "\n" + building.work_problem()
	for goods: int in Goods.LABELS:
		if goods == building.uses() or goods == building.makes():
			text += "\n%s: %d of %d" % [Goods.LABELS[goods], building.amount_of(goods), Building.LIMIT]
		elif building.type == Building.Type.STOREHOUSE:
			text += "\n%s: %d" % [Goods.LABELS[goods], building.amount_of(goods)]
	return text


func _describe(tile: Vector2i) -> String:
	var title: String = Terrain.RULES[_map.terrain_at(tile)].label
	if _map.building_at(tile) != null:
		title = _describe_building(_map.building_at(tile))
	elif _map.has_tree(tile):
		title += ", tree"
	elif _map.has_road(tile):
		title += ", road"
	if _map.door_at(tile) != null:
		title += "\nDoor of the %s" % _map.door_at(tile).label()
	return "%s\nColumn %d, row %d\nWalk: %s   Build: %s" % [
		title, tile.x, tile.y,
		"yes" if _map.is_walkable(tile) else "no",
		"yes" if _map.is_buildable(tile) else "no",
	]
