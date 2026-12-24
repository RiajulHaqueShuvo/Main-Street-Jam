class_name LevelValidator
extends RefCounted
## Finds every problem in the raw content of a level file. It never repairs anything.

const SCHEMA_VERSION: int = 1


## Returns a list of problems. An empty list means the level is valid.
static func find_problems(raw: Variant) -> PackedStringArray:
	var problems: PackedStringArray = []
	if not raw is Dictionary:
		problems.append("the file is not a JSON object")
		return problems
	var level: Dictionary = raw
	if not is_whole(level.get("schema_version")) or int(level["schema_version"]) != SCHEMA_VERSION:
		problems.append("unknown schema_version")
	if not is_whole(level.get("id")) or int(level["id"]) < 1:
		problems.append("id must be a whole number from 1")
	if not is_whole(level.get("optimal_moves")) or int(level["optimal_moves"]) < 1:
		problems.append("optimal_moves must be a whole number from 1")
	if not (level.get("difficulty") is float or level.get("difficulty") is int):
		problems.append("difficulty must be a number")
	if not level.get("neighbor_line") is String:
		problems.append("neighbor_line must be text")
	_check_board(level, problems)
	if level.get("vehicles") is Array:
		_check_vehicles(level["vehicles"], str(level.get("target_id", "")), problems)
	else:
		problems.append("vehicles must be a list")
	return problems


## JSON numbers always arrive as decimals, so 3 is read as 3.0.
static func is_whole(value: Variant) -> bool:
	if value is int:
		return true
	return value is float and is_finite(value) and value == floorf(value)


static func _check_board(level: Dictionary, problems: PackedStringArray) -> void:
	var grid: Variant = level.get("grid")
	if not grid is Dictionary or not is_whole(grid.get("columns")) or not is_whole(grid.get("rows")) \
			or int(grid["columns"]) != BoardState.SIZE or int(grid["rows"]) != BoardState.SIZE:
		problems.append("grid must be 6 x 6")
	var exit: Variant = level.get("exit")
	if not exit is Dictionary or not exit.get("side") is String or exit["side"] != "right" \
			or not is_whole(exit.get("row")) or int(exit["row"]) != BoardState.EXIT_ROW:
		problems.append("exit must be on the right of row 2")


static func _check_vehicles(list: Array, target_id: String, problems: PackedStringArray) -> void:
	var seen_ids: Dictionary[String, bool] = {}
	var owners: Dictionary[Vector2i, String] = {}
	var target_count: int = 0
	for item: Variant in list:
		if not item is Dictionary:
			problems.append("a vehicle is not a JSON object")
			continue
		var vehicle: Dictionary = item
		if not vehicle.get("id") is String or vehicle["id"] == "":
			problems.append("a vehicle has no id")
			continue
		var id: String = vehicle["id"]
		if seen_ids.has(id):
			problems.append("%s: the id is used twice" % id)
		seen_ids[id] = true
		if not vehicle.get("type") is String or not VehicleCatalog.has_type(vehicle["type"]):
			problems.append("%s: unknown type" % id)
			continue
		if not is_whole(vehicle.get("column")) or not is_whole(vehicle.get("row")):
			problems.append("%s: column and row must be whole numbers" % id)
			continue
		if not vehicle.get("orientation") is String or not vehicle["orientation"] in ["horizontal", "vertical"]:
			problems.append("%s: unknown orientation" % id)
			continue
		var is_horizontal: bool = vehicle["orientation"] == "horizontal"
		var first: Vector2i = Vector2i(int(vehicle["column"]), int(vehicle["row"]))
		var step: Vector2i = Vector2i.RIGHT if is_horizontal else Vector2i.DOWN
		for i: int in VehicleCatalog.length_of(vehicle["type"]):
			var cell: Vector2i = first + step * i
			if cell.x < 0 or cell.y < 0 or cell.x >= BoardState.SIZE or cell.y >= BoardState.SIZE:
				problems.append("%s: is outside the grid" % id)
				break
			if owners.has(cell):
				problems.append("%s: overlaps %s" % [id, owners[cell]])
				break
			owners[cell] = id
		if (id == target_id) != (vehicle["type"] == VehicleCatalog.TARGET_TYPE):
			problems.append("%s: target_id and the target_car type do not match" % id)
		if vehicle["type"] == VehicleCatalog.TARGET_TYPE:
			target_count += 1
			if not is_horizontal or first.y != BoardState.EXIT_ROW:
				problems.append("the target car must be horizontal in the exit row")
			elif first.x >= BoardState.SIZE - 2:
				problems.append("the target car already stands at the exit")
	if target_count != 1:
		problems.append("there must be exactly one target car")
