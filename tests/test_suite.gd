extends RefCounted
## Shared helpers for all test files.

var tree: SceneTree
var passed: int = 0
var failed: int = 0


func run() -> void:
	pass


func check(condition: bool, description: String) -> void:
	if condition:
		passed += 1
		print("PASS  ", description)
	else:
		failed += 1
		printerr("FAIL  ", description)


func wait_frames(count: int = 3) -> void:
	for i: int in count:
		await tree.process_frame


func autoload(autoload_name: String) -> Node:
	return tree.root.get_node(autoload_name)


## Builds a board from a small drawing. X is the target car, "." is empty.
func board_from(rows: Array[String]) -> BoardState:
	var cells: Dictionary[String, Array] = {}
	for y: int in rows.size():
		for x: int in rows[y].length():
			if rows[y][x] != ".":
				cells.get_or_add(rows[y][x], []).append(Vector2i(x, y))
	var level: LevelData = LevelData.new()
	for letter: String in cells:
		var vehicle: VehicleData = VehicleData.new()
		vehicle.id = letter
		vehicle.length = cells[letter].size()
		vehicle.is_horizontal = cells[letter][0].y == cells[letter][1].y
		var first: Vector2i = cells[letter][0]
		vehicle.lane = first.y if vehicle.is_horizontal else first.x
		vehicle.start = first.x if vehicle.is_horizontal else first.y
		if letter == "X":
			level.vehicles.push_front(vehicle)
		else:
			level.vehicles.append(vehicle)
	return BoardState.new(level)
