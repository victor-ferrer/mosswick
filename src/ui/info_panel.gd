class_name InfoPanel
extends PanelContainer
## Describes what is under the mouse.

@onready var _label: Label = $Margin/Label


func show_text(text: String) -> void:
	_label.text = text


## "problem" is added at the end, unless it is empty.
func show_tile(map: GameMap, tile: Vector2i, problem := "") -> void:
	var lines := _describe_contents(map, tile)
	lines.append("Column %d, row %d" % [tile.x, tile.y])
	lines.append("Walk: %s   Build: %s" % [
			_yes_or_no(map.is_walkable(tile)), _yes_or_no(map.is_buildable(tile))])
	if not problem.is_empty():
		lines.append(problem)
	show_text("\n".join(lines))


## A building in hand, not yet placed.
func show_plan(type: BuildingType, obstacle: Obstacle) -> void:
	var advice := "Click to build" if obstacle == null else Messages.about_obstacle(obstacle)
	show_text("%s\nPoint at the tile in front of the door\n%s" % [type.label, advice])


func _describe_contents(map: GameMap, tile: Vector2i) -> PackedStringArray:
	var building := map.building_at(tile)
	if building != null:
		return _describe_building(building)
	var title := map.terrain_at(tile).label
	if map.has_tree(tile):
		title += ", tree"
	elif map.has_road(tile):
		title += ", road"
	var lines := PackedStringArray([title])
	if map.door_at(tile) != null:
		lines.append("Door of the %s" % map.door_at(tile).label())
	return lines


func _describe_building(building: Building) -> PackedStringArray:
	var lines := PackedStringArray([building.label()])
	var work := Messages.about_work(building)
	if not work.is_empty():
		lines.append(work)
	for item in Catalog.ITEMS:
		var amount := building.amount_of(item)
		if item == building.type.uses or item == building.type.makes:
			lines.append("%s: %d of %d" % [item.label, amount, Building.LIMIT])
		elif building.type.is_storehouse:
			lines.append("%s: %d" % [item.label, amount])
	return lines


func _yes_or_no(value: bool) -> String:
	return "yes" if value else "no"
