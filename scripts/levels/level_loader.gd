class_name LevelLoader
extends RefCounted
## Turns a level file into LevelData. Returns null, with an error message, when
## the file is missing or wrong.

const LEVEL_COUNT: int = 30


static func path_of(level_number: int) -> String:
	return "res://data/levels/level_%03d.json" % level_number


static func load_level(level_number: int) -> LevelData:
	var path: String = path_of(level_number)
	var text: String = FileAccess.get_file_as_string(path)
	if text.is_empty():
		push_error("Level file is missing or empty: %s" % path)
		return null
	var raw: Variant = JSON.parse_string(text)
	var problems: PackedStringArray = LevelValidator.find_problems(raw)
	if problems.is_empty() and int(raw["id"]) != level_number:
		problems.append("id does not match the file name")
	if not problems.is_empty():
		push_error("%s: %s" % [path, "; ".join(problems)])
		return null
	return build(raw)


## Only call this with content that passed the validator.
static func build(raw: Dictionary) -> LevelData:
	var level: LevelData = LevelData.new()
	level.id = int(raw["id"])
	level.optimal_moves = int(raw["optimal_moves"])
	level.difficulty = float(raw["difficulty"])
	level.neighbor_line = raw["neighbor_line"]
	for item: Dictionary in raw["vehicles"]:
		var vehicle: VehicleData = VehicleData.new()
		vehicle.id = item["id"]
		vehicle.type = item["type"]
		vehicle.length = VehicleCatalog.length_of(vehicle.type)
		vehicle.is_horizontal = item["orientation"] == "horizontal"
		vehicle.lane = int(item["row"] if vehicle.is_horizontal else item["column"])
		vehicle.start = int(item["column"] if vehicle.is_horizontal else item["row"])
		if vehicle.type == VehicleCatalog.TARGET_TYPE:
			level.vehicles.push_front(vehicle)
		else:
			level.vehicles.append(vehicle)
	return level
