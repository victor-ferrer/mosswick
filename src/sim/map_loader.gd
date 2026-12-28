class_name MapLoader
extends RefCounted
## Reads map files. A bad file never gives half a map: you get either a map, or
## no map and an error that says what is wrong.

const VERSION := 1
const MAX_SIDE := 256
const OBJECT_TYPES: Array[String] = ["tree"]


class Result:
	var map: GameMap = null
	var error := ""


static func load_file(path: String) -> Result:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return _fail("Can't open %s (%s)" % [path, error_string(FileAccess.get_open_error())])
	return parse(file.get_as_text())


static func parse(text: String) -> Result:
	var json := JSON.new()
	if json.parse(text) != OK:
		return _fail("Not valid JSON, line %d: %s" % [
				json.get_error_line(), json.get_error_message()])
	if not json.data is Dictionary:
		return _fail("The file must hold one JSON object")
	var data: Dictionary = json.data

	if not _is_whole(data.get("version")) or int(data.version) != VERSION:
		return _fail("Unknown map version: %s (expected %d)" % [data.get("version"), VERSION])
	if not data.get("name") is String or data.name.strip_edges().is_empty():
		return _fail("The map needs a name")
	for side: String in ["width", "height"]:
		if not _is_whole(data.get(side)) or data[side] < 1 or data[side] > MAX_SIDE:
			return _fail("%s must be a whole number from 1 to %d" % [side, MAX_SIDE])

	var map := GameMap.new(data.name, Vector2i(int(data.width), int(data.height)))
	var error := _read_terrain(data, map)
	if error.is_empty():
		error = _read_objects(data, map)
	if not error.is_empty():
		return _fail(error)
	var result := Result.new()
	result.map = map
	return result


static func _read_terrain(data: Dictionary, map: GameMap) -> String:
	if not data.get("legend") is Dictionary:
		return "The map needs a legend"
	var types: Dictionary[String, TerrainType] = {}
	for letter: String in data.legend:
		if letter.length() != 1:
			return "Legend entry \"%s\" must be a single letter" % letter
		var id := str(data.legend[letter])
		var type := Catalog.terrain_with_id(id)
		if type == null:
			return "Legend letter \"%s\" has unknown terrain \"%s\"" % [letter, id]
		types[letter] = type

	var rows: Variant = data.get("terrain")
	if not rows is Array or rows.size() != map.size.y:
		return "terrain must have %d rows" % map.size.y
	for y in map.size.y:
		if not rows[y] is String or rows[y].length() != map.size.x:
			return "Terrain row %d must be %d letters long" % [y, map.size.x]
		for x in map.size.x:
			var letter: String = rows[y][x]
			if not types.has(letter):
				return "Unknown letter \"%s\" at column %d, row %d" % [letter, x, y]
			map.set_terrain(Vector2i(x, y), types[letter])
	return ""


static func _read_objects(data: Dictionary, map: GameMap) -> String:
	if not data.get("objects", []) is Array:
		return "objects must be a list"
	var list: Array = data.get("objects", [])
	for i in list.size():
		var item: Variant = list[i]
		if (not item is Dictionary or not _is_whole(item.get("x"))
				or not _is_whole(item.get("y"))):
			return "Object %d needs a type, x and y" % i
		if not item.get("type") is String or not item.type in OBJECT_TYPES:
			return "Object %d has unknown type \"%s\"" % [i, item.get("type")]
		var tile := Vector2i(int(item.x), int(item.y))
		if not map.contains(tile):
			return "Object %d is outside the map, at column %d, row %d" % [
					i, tile.x, tile.y]
		# Trees are the only object type so far.
		if not map.is_walkable(tile):
			return "Object %d can't stand at column %d, row %d: the tile is blocked" % [
					i, tile.x, tile.y]
		map.add_tree(tile)
	return ""


# JSON has only one kind of number, so 64 arrives as 64.0.
static func _is_whole(value: Variant) -> bool:
	return (value is float or value is int) and value == floorf(value)


static func _fail(message: String) -> Result:
	var result := Result.new()
	result.error = message
	return result
