extends "res://tests/test_suite.gd"
## Proves that every level is valid, can be solved, and is about 15% harder than
## the one before. Also writes docs/LEVEL_REPORT.md.

const LOWEST_STEP: float = 1.12
const HIGHEST_STEP: float = 1.19


func run() -> void:
	var report: String = "# Level report\n\nWritten by `tests/test_levels.gd`. Do not edit by hand.\n\n"
	report += "Difficulty = shortest solution x log2(boards that can be reached in fewer moves + 1).\n\n"
	report += "| Level | Place | Vehicles | Shortest solution | Boards | Difficulty | Harder than the level before |\n|---|---|---|---|---|---|---|\n"
	var previous: float = 0.0
	var slowest: int = 0
	var layouts: Dictionary[String, int] = {}
	for number: int in range(1, LevelLoader.LEVEL_COUNT + 1):
		var level: LevelData = LevelLoader.load_level(number)
		check(level != null, "level %d is valid" % number)
		if level == null:
			continue
		var board: BoardState = BoardState.new(level)
		var began: int = Time.get_ticks_msec()
		var solution: PuzzleSolver.Solution = PuzzleSolver.solve(board)
		slowest = maxi(slowest, Time.get_ticks_msec() - began)
		check(solution.is_solvable and solution.moves.size() == level.optimal_moves, "level %d: shortest solution is %d moves" % [number, level.optimal_moves])
		check(absf(solution.difficulty() - level.difficulty) < 0.02, "level %d: difficulty in the file is right" % number)
		var follows_rules: bool = true
		for move: Vector2i in solution.moves:
			follows_rules = follows_rules and board.move(move.x, move.y)
		check(follows_rules and board.is_solved(), "level %d: the solution follows the rules and wins" % number)
		var step: float = solution.difficulty() / previous if previous > 0.0 else 0.0
		if previous > 0.0:
			check(step >= LOWEST_STEP and step <= HIGHEST_STEP, "level %d is %.1f%% harder than level %d" % [number, (step - 1.0) * 100.0, number - 1])
		previous = solution.difficulty()
		var layout: String = ""
		for vehicle: VehicleData in level.vehicles:
			layout += "%d%d%d%d " % [vehicle.lane, vehicle.start, vehicle.length, int(vehicle.is_horizontal)]
		check(not layouts.has(layout), "level %d is not a copy of another level" % number)
		layouts[layout] = number
		report += "| %d | %s | %d | %d | %d | %.1f | %s |\n" % [
			number, PlaceCatalog.NAMES[PlaceCatalog.place_of(number)], level.vehicles.size(), level.optimal_moves,
			solution.boards_considered, solution.difficulty(), "-" if step == 0.0 else "+%.1f%%" % ((step - 1.0) * 100.0)]
	report += "\nEvery level above was solved, and its solution was replayed move by move with the game's own rules.\n"
	print("slowest hint search: %d ms on this computer" % slowest)
	var file: FileAccess = FileAccess.open("res://docs/LEVEL_REPORT.md", FileAccess.WRITE)
	if file != null:
		file.store_string(report)
