extends "res://tests/test_case.gd"
## Plays the real game screen with a pretend mouse and keyboard.

const SCREEN := Vector2i(1280, 720)

var _game: Node2D
var _map: GameMap
var _villager: Villager
var _camera: Camera2D


func _open_game() -> void:
	tree.root.size = SCREEN
	# Never the settings of whoever runs the tests.
	_game = add_scene("res://src/game/game.tscn",
			func(game: Node) -> void: game.settings = GameSettings.new())
	_map = _game._map
	_villager = _game._villager
	_camera = _game.get_node("MapCamera")
	await wait_frames(2)


# --- Mouse and keyboard ---

# Through Input, like the real thing, so that code asking for the state of the
# mouse gets the right answer too.
func _send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _press_key(key: Key) -> void:
	for is_pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = is_pressed
		_send(event)
	await wait_frames(1)


func _move_mouse(to: Vector2, held: MouseButtonMask = 0) -> void:
	var event := InputEventMouseMotion.new()
	event.position = to
	event.global_position = to
	event.button_mask = held
	_send(event)
	await wait_frames(1)


func _mouse_button(at: Vector2, button: MouseButton, is_pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.position = at
	event.global_position = at
	event.button_index = button
	event.pressed = is_pressed
	_send(event)
	await wait_frames(1)


func _click(at: Vector2) -> void:
	await _move_mouse(at)
	await _mouse_button(at, MOUSE_BUTTON_LEFT, true)
	await _mouse_button(at, MOUSE_BUTTON_LEFT, false)


func _turn_wheel(at: Vector2, button: MouseButton) -> void:
	await _move_mouse(at)
	await _mouse_button(at, button, true)
	await _mouse_button(at, button, false)


# Where the middle of a tile is on the screen.
func _on_screen(tile: Vector2i) -> Vector2:
	return _game.get_canvas_transform() * ((Vector2(tile) + Vector2(0.5, 0.5)) * Vector2(64, 48))


# A Mill without a Farm fills the task list.
func _fill_task_list() -> Button:
	await _press_key(KEY_3)
	await _click(_on_screen(_villager.tile + Vector2i(-4, 3)))
	check_equal(_map.buildings.size(), 1, "Mills placed")
	await tree.create_timer(0.5).timeout
	var row: Button = _game.get_node("%TaskPanel/Scroll/Rows").get_child(0)
	check_true(row.is_visible_in_tree(), "the list has a task")
	return row


# Places buildings with their doors on one row, four tiles apart.
func _build_in_a_row(types: Array[BuildingType], with_road := true) -> void:
	var start := _villager.tile + Vector2i(-6, 4)
	for i in types.size():
		var door := start + Vector2i(i * 4, 0)
		var building := Building.new(types[i], Building.top_left_for(types[i], door))
		check_true(_game._world.place_building(building), "placed %s" % building.label())
	if with_road:
		for x in (types.size() - 1) * 4 + 1:
			_map.lay_road(start + Vector2i(x, 0))


# The rows of the task list as it would be drawn now.
func _task_rows() -> Array[Button]:
	var panel: TaskPanel = _game.get_node("%TaskPanel")
	panel._update()
	var rows: Array[Button] = []
	for row: Button in panel.get_node("Scroll/Rows").get_children():
		if row.visible:
			rows.append(row)
	return rows


func _task_title() -> String:
	return (_game.get_node("%TaskPanel/Toggle") as Button).text


# --- Tests ---

func test_shortages_are_not_tasks() -> void:
	await _open_game()
	_build_in_a_row([Catalog.STOREHOUSE, Catalog.FARM, Catalog.MILL, Catalog.MILL])
	var most_short := 0
	for i in 6000:
		_game._world.tick()
		if i < 3000:
			continue
		var tasks := 0
		var short := 0
		for row in _task_rows():
			if row.text.contains(" short"):
				short += 1
				check_true(row.text.begins_with("Mill: "), "only Mills are short: " + row.text)
				check_true(row.text.ends_with("Used faster than it is made"), row.text)
				check_equal(row.get_theme_color("font_color"), TaskPanel.WAITING, "colour")
			else:
				tasks += 1
				check_equal(short, 0, "tasks come first")
		most_short = maxi(most_short, short)
		check_equal(_task_title(), "Tasks: %d (T)" % tasks, "title at tick %d" % i)
		check_true(tasks <= 5, "a handful of tasks at tick %d" % i)
	check_equal(most_short, 2, "one row per Mill")


func test_the_task_list_says_when_nobody_makes_something() -> void:
	await _open_game()
	_build_in_a_row([Catalog.STOREHOUSE, Catalog.MILL])
	_game._world.tick()
	var rows := _task_rows()
	check_equal(rows.size(), 1, "rows")
	check_equal(rows[0].text, "Mill: 10 grain short\nNobody makes grain", "text")
	check_equal(rows[0].get_theme_color("font_color"), TaskPanel.STUCK, "colour")
	check_equal(_task_title(), "Tasks: 0 (T)", "title")


func test_missing_roads_and_carriers_are_tasks() -> void:
	await _open_game()
	_build_in_a_row([Catalog.FARM, Catalog.MILL], false)
	_game._world.tick()
	var rows := _task_rows()
	check_true(rows[0].text.contains("No road between the doors"), rows[0].text)
	check_equal(rows[0].get_theme_color("font_color"), TaskPanel.STUCK, "no road")
	check_equal(_task_title(), "Tasks: 10 (T)", "title without a road")
	_game._world.logistics.carriers.clear()
	for x in 5:
		_map.lay_road(_villager.tile + Vector2i(x - 6, 4))
	_game._world.tick()
	rows = _task_rows()
	check_true(rows[0].text.contains("No carrier can get there"), rows[0].text)
	check_equal(rows[0].get_theme_color("font_color"), TaskPanel.STUCK, "no carrier")
	check_equal(_task_title(), "Tasks: 10 (T)", "title without carriers")


func test_click_sends_the_villager() -> void:
	await _open_game()
	var goal := _villager.tile + Vector2i(3, 0)
	await _click(_on_screen(goal))
	check_equal(_villager.destination(), goal, "destination")


func test_placing_a_building() -> void:
	await _open_game()
	var before := _villager.destination()
	var entrance := _villager.tile + Vector2i(-4, 0)
	await _press_key(KEY_1)
	await _click(_on_screen(entrance))
	check_equal(_map.buildings.size(), 1, "buildings")
	check_equal(_map.buildings[0].type, Catalog.STOREHOUSE, "type")
	check_equal(_map.buildings[0].entrance(), entrance, "entrance")
	check_equal(_villager.destination(), before, "the same click doesn't send the villager")


func test_dragging_a_road() -> void:
	await _open_game()
	var start := _villager.tile + Vector2i(-3, 2)
	await _press_key(KEY_R)
	await _move_mouse(_on_screen(start))
	await _mouse_button(_on_screen(start), MOUSE_BUTTON_LEFT, true)
	await _mouse_button(_on_screen(start + Vector2i(5, 0)), MOUSE_BUTTON_LEFT, false)
	for x in 6:
		check_true(_map.has_road(start + Vector2i(x, 0)), "road at step %d" % x)
	await _press_key(KEY_X)
	await _click(_on_screen(start))
	check_true(not _map.has_road(start), "removed")


func test_choosing_a_task_does_not_send_the_villager() -> void:
	await _open_game()
	var row := await _fill_task_list()
	var goal := _villager.destination()
	var camera_before := _camera.position
	await _click(row.get_global_rect().get_center())
	check_equal(_villager.destination(), goal, "the villager stays")
	check_true(_camera.position != camera_before, "the camera goes to the Mill")


func test_wheel_over_the_task_list_does_not_zoom() -> void:
	await _open_game()
	var row := await _fill_task_list()
	await _turn_wheel(row.get_global_rect().get_center(), MOUSE_BUTTON_WHEEL_DOWN)
	check_equal(_camera.zoom, Vector2.ONE, "over the list")
	await _turn_wheel(_on_screen(_villager.tile), MOUSE_BUTTON_WHEEL_DOWN)
	check_true(_camera.zoom.x < 1.0, "over the map")


func test_escape_puts_the_tool_away() -> void:
	await _open_game()
	var button: Button = _game.get_node("%Toolbox").button_for(&"lay_road")
	await _press_key(KEY_R)
	check_true(button.button_pressed, "tool in hand")
	await _press_key(KEY_ESCAPE)
	check_true(not button.button_pressed, "tool away")


func test_panel_describes_the_tile_under_the_mouse() -> void:
	await _open_game()
	await _move_mouse(_on_screen(_villager.tile))
	await wait_frames(2)
	var info: Label = _game.get_node("%InfoPanel/Margin/Label")
	var expected := "Column %d, row %d" % [_villager.tile.x, _villager.tile.y]
	check_true(info.text.contains(expected), info.text)


func test_title_screen_opens() -> void:
	var title := add_scene("res://src/title/title_screen.tscn")
	await wait_frames(2)
	var play: Button = title.get_node("%Play")
	check_true(play.is_visible_in_tree(), "Play button")


func test_keys_move_the_camera() -> void:
	await _open_game()
	var before := _camera.position
	for is_pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = KEY_D
		event.keycode = KEY_D
		event.pressed = is_pressed
		_send(event)
		await wait_frames(5)
	check_true(_camera.position.x > before.x, "D moves it to the right")


func test_every_tool_has_an_icon_a_name_and_a_key() -> void:
	await _open_game()
	var toolbox: Toolbox = _game.get_node("%Toolbox")
	var actions: Array[StringName] = [
		Toolbox.LAY_ROAD, Toolbox.REMOVE_ROAD, Toolbox.REMOVE_BUILDING,
	]
	for type in Catalog.BUILDINGS:
		actions.append(type.action)
	for action in actions:
		var button := toolbox.button_for(action)
		check_true(button != null and button.icon != null, "icon for %s" % action)
		check_true(not button.label.is_empty(), "name for %s" % action)
		check_true(not Messages.key_for(action).is_empty(), "key for %s" % action)


func test_the_title_names_the_tool_under_the_mouse() -> void:
	await _open_game()
	var toolbox: Toolbox = _game.get_node("%Toolbox")
	var title: Label = toolbox.get_node("Margin/Rows/Title")
	await _move_mouse(toolbox.button_for(&"place_mill").get_global_rect().get_center())
	check_true(title.text.begins_with("Mill"), title.text)
	await _move_mouse(_on_screen(_villager.tile))
	check_equal(title.text, "Toolbox", "title with nothing chosen")


func test_clicking_an_icon_takes_the_tool() -> void:
	await _open_game()
	var before := _villager.destination()
	var button: ToolButton = _game.get_node("%Toolbox").button_for(&"place_farm")
	await _click(button.get_global_rect().get_center())
	check_true(button.button_pressed, "in hand")
	check_equal(_villager.destination(), before, "the villager stays")
	await _click(button.get_global_rect().get_center())
	check_true(not button.button_pressed, "put away by a second click")


func test_removing_a_building() -> void:
	await _open_game()
	var before := _villager.destination()
	var entrance := _villager.tile + Vector2i(-4, 1)
	await _press_key(KEY_1)
	await _click(_on_screen(entrance))
	check_equal(_map.buildings.size(), 1, "placed")
	await _press_key(KEY_B)
	await _click(_on_screen(entrance))
	check_equal(_map.buildings.size(), 1, "a click beside it does nothing")
	await _click(_on_screen(entrance + Vector2i.UP))
	check_equal(_map.buildings.size(), 0, "removed")
	check_equal(_villager.destination(), before, "the villager stays")
	await wait_frames(2)
	check_equal(_game.get_node("Standing/BuildingView").get_child_count(), 0, "sprites left")


func test_the_game_starts_with_the_carriers_from_the_settings() -> void:
	await _open_game()
	check_equal(_game._world.logistics.carriers.size(), 5, "carriers by default")
	var settings := GameSettings.new()
	settings.carriers = 2
	var other := add_scene("res://src/game/game.tscn",
			func(game: Node) -> void: game.settings = settings)
	check_equal(other._world.logistics.carriers.size(), 2, "carriers after a change")
	check_equal(other._carrier_views.size(), 2, "pictures")


func test_a_building_can_be_placed_on_a_carrier() -> void:
	await _open_game()
	# One to the left of the villager, who does block building.
	var beside: Array = _game._world.logistics.carriers.filter(
			func(other: Carrier) -> bool: return other.tile.x < _villager.tile.x)
	var carrier: Carrier = beside[0]
	await _press_key(KEY_3)
	await _click(_on_screen(carrier.tile + Vector2i(-1, 1)))
	check_equal(_map.buildings.size(), 1, "placed")
	check_true(_map.is_walkable(carrier.tile), "the carrier is out of the way")
