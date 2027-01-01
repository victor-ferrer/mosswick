extends Node2D
## The game screen. Loads the map and connects the rules, the picture and the
## interface to each other.

const MAP_PATH := "res://maps/first_clearing.json"
const TITLE_SCREEN := "res://src/title/title_screen.tscn"
const VILLAGER_VIEW := preload("res://src/view/villager_view.tscn")
const CARRIER_TEXTURE := preload("res://art/carrier.png")

## Read from the saved file, unless someone sets them first.
var settings: GameSettings = null

var _map: GameMap
var _world: World
var _villager: Villager
var _clock := SimClock.new()
var _carrier_views: Array[VillagerView] = []

@onready var _cursor: TileCursor = $TileCursor
@onready var _camera: MapCamera = $MapCamera
@onready var _road_tool: RoadTool = $RoadTool
@onready var _building_tool: BuildingTool = $BuildingTool
@onready var _removal_tool: RemovalTool = $RemovalTool
@onready var _path_view: PathView = $PathView
@onready var _standing: Node2D = $Standing
@onready var _villager_view: VillagerView = $Standing/VillagerView
@onready var _highlight: Highlight = $Highlight
@onready var _info_panel: InfoPanel = %InfoPanel
@onready var _toolbox: Toolbox = %Toolbox
@onready var _task_panel: TaskPanel = %TaskPanel
@onready var _notice: Notice = %Notice


func _ready() -> void:
	var result := MapLoader.load_file(MAP_PATH)
	if result.map == null:
		_show_load_error(result.error)
		return
	_map = result.map
	_world = World.new(_map)
	_villager = _world.add_villager(_world.middle_tile())
	_set_up_picture()
	_set_up_interface()
	if settings == null:
		settings = SettingsFile.load_settings()
	_world.add_carriers(settings.carriers)


func _set_up_picture() -> void:
	($TerrainView as TerrainView).show_map(_map)
	($DetailView as DetailView).show_map(_map)
	($RoadView as RoadView).show_map(_map)
	($ShadowView as ShadowView).show_map(_map)
	($Standing/TreeView as TreeView).show_map(_map)
	($Standing/BuildingView as BuildingView).show_map(_map)
	_villager_view.follow(_villager)
	_world.logistics.carrier_added.connect(_add_carrier_view)
	_camera.set_bounds(Grid.rect_of_area(Rect2i(Vector2i.ZERO, _map.size)))


func _set_up_interface() -> void:
	_task_panel.use_logistics(_world.logistics)
	_task_panel.task_chosen.connect(_show_task)
	_road_tool.use_map(_map)
	_road_tool.mode_changed.connect(func(_mode: RoadTool.Mode) -> void: _update_toolbox())
	_building_tool.use_world(_world)
	_building_tool.changed.connect(_update_toolbox)
	_removal_tool.use_world(_world)
	_removal_tool.changed.connect(_update_toolbox)
	_toolbox.tool_chosen.connect(_toggle_tool)


func _show_load_error(error: String) -> void:
	_info_panel.show_text("The map could not be loaded.\n" + error)
	_cursor.hide()
	_villager_view.hide()
	_camera.set_process(false)
	_camera.set_process_unhandled_input(false)
	_toolbox.disable()
	set_process(false)


func _process(delta: float) -> void:
	for i in _clock.advance(delta):
		_world.tick()
	_villager_view.update_view(_clock.fraction())
	for view in _carrier_views:
		view.update_view(_clock.fraction())
	_path_view.update_view(_villager)
	_point_at_mouse()


# Runs every frame because the land also moves under a mouse that is still.
func _point_at_mouse() -> void:
	var tile := Grid.tile_at(get_global_mouse_position())
	if _building_tool.is_active():
		_cursor.hide()
		_info_panel.show_plan(_building_tool.type, _building_tool.obstacle())
	elif _removal_tool.is_active() and _map.contains(tile):
		var building := _map.building_at(tile)
		_cursor.point_at(tile, building != null)
		_info_panel.show_tile(_map, tile, Messages.about_removal(building))
	elif _map.contains(tile):
		var problem := _road_tool.problem_at(tile)
		_cursor.point_at(tile, problem.is_empty())
		_info_panel.show_tile(_map, tile, problem)
	else:
		_cursor.hide()
		_info_panel.show_text(_map.name)


func _add_carrier_view(carrier: Carrier) -> void:
	var view: VillagerView = VILLAGER_VIEW.instantiate()
	view.texture = CARRIER_TEXTURE
	view.show_goods()
	_standing.add_child(view)
	view.follow(carrier)
	_carrier_views.append(view)


# Looks at the carrier if there is one, and otherwise at whoever is waiting.
func _show_task(delivery: Delivery) -> void:
	var carrier := _world.logistics.carrier_of(delivery)
	var place := Vector2(delivery.to.area().get_center())
	if carrier != null:
		place = carrier.position()
	_camera.centre_on(place * Vector2(Grid.TILE_SIZE))
	_highlight.show_buildings(delivery.from, delivery.to)


# A click that no button and no tool wants sends the villager there.
func _unhandled_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:
		return
	if _world == null or _is_tool_active():
		return
	var tile := Grid.tile_at(get_canvas_transform().affine_inverse() * click.position)
	if _world.send(_villager, tile):
		_notice.hide()
	elif _map.is_walkable(tile):
		_notice.show_message(Messages.NO_WAY_THERE)
	else:
		_notice.show_message(Messages.NOBODY_CAN_STAND_THERE)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		# Esc first puts the tool away, and only then leaves the game.
		if _is_tool_active():
			_put_tools_away()
		else:
			get_tree().change_scene_to_file(TITLE_SCREEN)


func _is_tool_active() -> bool:
	return _tool_in_hand() != Toolbox.NOTHING


# The input action of the tool being used.
func _tool_in_hand() -> StringName:
	if _building_tool.is_active():
		return _building_tool.type.action
	if _removal_tool.is_active():
		return Toolbox.REMOVE_BUILDING
	match _road_tool.mode:
		RoadTool.Mode.LAY:
			return Toolbox.LAY_ROAD
		RoadTool.Mode.REMOVE:
			return Toolbox.REMOVE_ROAD
	return Toolbox.NOTHING


# Choosing the tool already in hand puts it away.
func _toggle_tool(action: StringName) -> void:
	var was_in_hand := _tool_in_hand() == action
	_put_tools_away()
	if not was_in_hand:
		_take_tool(action)
	_update_toolbox()


func _take_tool(action: StringName) -> void:
	match action:
		Toolbox.LAY_ROAD:
			_road_tool.set_mode(RoadTool.Mode.LAY)
		Toolbox.REMOVE_ROAD:
			_road_tool.set_mode(RoadTool.Mode.REMOVE)
		Toolbox.REMOVE_BUILDING:
			_removal_tool.set_active(true)
		_:
			for type in Catalog.BUILDINGS:
				if type.action == action:
					_building_tool.choose(type)


func _put_tools_away() -> void:
	_road_tool.set_mode(RoadTool.Mode.OFF)
	_building_tool.choose(null)
	_removal_tool.set_active(false)


func _update_toolbox() -> void:
	_toolbox.show_choice(_tool_in_hand())
