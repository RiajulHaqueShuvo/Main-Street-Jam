extends "res://tests/test_suite.gd"
## The rules, undo, level checks, scores and saving. No screen is needed.

const TEST_SAVE: String = "user://test_logic_save.json"


func run() -> void:
	_test_movement()
	_test_undo()
	_test_solver()
	_test_validator()
	_test_scores()
	_test_saving()
	_test_safe_area()


func _index(board: BoardState, id: String) -> int:
	for i: int in board.vehicles.size():
		if board.vehicles[i].id == id:
			return i
	return -1


func _test_movement() -> void:
	var board: BoardState = board_from(["...A..", "...A..", "XX.A..", "......", "......", "..BB.."])
	var a: int = _index(board, "A")
	var b: int = _index(board, "B")
	check(board.range_of(0) == Vector2i(0, 1), "a vehicle stops before another vehicle")
	check(board.range_of(a) == Vector2i(0, 2), "a long vehicle stops one cell before a blocker")
	check(board.range_of(b) == Vector2i(0, 4), "a free vehicle can reach both walls")
	check(not board.move(0, 4) and board.positions[0] == 0, "a vehicle cannot jump over another one")
	check(not board.move(b, 5) and not board.move(b, -1), "a vehicle cannot leave the grid")
	check(not board.move(b, 2), "staying in place is not a move")
	check(not board.move(99, 0) and not board.move(-1, 0), "an unknown vehicle is refused")
	check(board.move(b, 0) and board.cells_of(b) == ([Vector2i(0, 5), Vector2i(1, 5)] as Array[Vector2i]), "a vehicle can move several cells at once")
	check(board.move(a, 3) and board.range_of(0) == Vector2i(0, 4), "the path opens after the blocker leaves")
	check(board.vehicle_at(Vector2i(3, 5)) == a and board.vehicle_at(Vector2i(3, 0)) == BoardState.NO_VEHICLE, "cells follow the vehicle")
	board.move(0, 3)
	check(not board.is_solved(), "one cell before the exit is not a win")
	board.move(0, 4)
	check(board.is_solved(), "the last two cells are a win")
	var copy: BoardState = board.duplicate_board()
	copy.move(0, 0)
	check(board.positions[0] == 4, "a copied board does not change the original")
	board.reset()
	check(board.positions[0] == 0 and board.positions[a] == 0, "reset restores the start")


func _test_undo() -> void:
	var board: BoardState = board_from(["...A..", "...A..", "XX.A..", "......", "......", "..BB.."])
	var history: MoveHistory = MoveHistory.new()
	check(history.undo_on(board) == BoardState.NO_VEHICLE, "undo without moves does nothing")
	var start: PackedInt32Array = board.positions.duplicate()
	for step: Vector2i in [Vector2i(2, 0), Vector2i(1, 3), Vector2i(0, 2), Vector2i(2, 1)]:
		var from: int = board.positions[step.x]
		if board.move(step.x, step.y):
			history.add(step.x, from, step.y)
	var count: int = history.size()
	for i: int in count:
		history.undo_on(board)
	check(count >= 3 and board.positions == start and history.size() == 0, "several undos return to the start")


func _test_solver() -> void:
	var easy: PuzzleSolver.Solution = PuzzleSolver.solve(board_from(["...A..", "...A..", "XX.A..", "......", "......", "......"]))
	check(easy.is_solvable and easy.moves.size() == 2, "solver finds the 2 move solution")
	var stuck: PuzzleSolver.Solution = PuzzleSolver.solve(board_from(["...A..", "...A..", "XX.B..", "...B..", "...C..", "...C.."]))
	check(not stuck.is_solvable, "solver recognizes an impossible puzzle")
	var done: PuzzleSolver.Solution = PuzzleSolver.solve(board_from(["......", "......", "....XX", "......", "......", "......"]))
	check(done.is_solvable and done.moves.is_empty(), "a solved board needs no moves")


func _level() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(LevelLoader.path_of(1)))


func _test_validator() -> void:
	check(LevelValidator.find_problems(_level()).is_empty(), "a good level has no problems")
	check(not LevelValidator.find_problems(null).is_empty(), "broken JSON is refused")
	check(not LevelValidator.find_problems({}).is_empty(), "an empty level is refused")
	var changes: Dictionary[String, Callable] = {
		"overlapping vehicles": func(l: Dictionary) -> void: l["vehicles"].append({"id": "x", "type": "taxi", "column": 0, "row": 2, "orientation": "vertical"}),
		"a vehicle outside the grid": func(l: Dictionary) -> void: l["vehicles"][1]["column"] = 6,
		"a half cell": func(l: Dictionary) -> void: l["vehicles"][1]["column"] = 1.5,
		"an unknown type": func(l: Dictionary) -> void: l["vehicles"][1]["type"] = "spaceship",
		"an unknown orientation": func(l: Dictionary) -> void: l["vehicles"][1]["orientation"] = "diagonal",
		"a repeated id": func(l: Dictionary) -> void: l["vehicles"][1]["id"] = "target",
		"a missing target car": func(l: Dictionary) -> void: l["vehicles"].remove_at(0),
		"a target car at the exit": func(l: Dictionary) -> void: l["vehicles"][0]["column"] = 4,
		"a target car in the wrong row": func(l: Dictionary) -> void: l["vehicles"][0]["row"] = 5,
		"another grid size": func(l: Dictionary) -> void: l["grid"]["rows"] = 7,
		"an unknown version": func(l: Dictionary) -> void: l["schema_version"] = 2,
		"vehicles that are not a list": func(l: Dictionary) -> void: l["vehicles"] = "none",
	}
	for description: String in changes:
		var level: Dictionary = _level()
		changes[description].call(level)
		check(not LevelValidator.find_problems(level).is_empty(), "%s: refused" % description)


func _test_scores() -> void:
	check(ScoreRules.stars_for(5, 5) == 3 and ScoreRules.stars_for(6, 5) == 3, "best or one more gives 3 stars")
	check(ScoreRules.stars_for(7, 5) == 2 and ScoreRules.stars_for(8, 5) == 2, "a few more moves give 2 stars")
	check(ScoreRules.stars_for(9, 5) == 1, "any finish gives 1 star")
	check(ScoreRules.stars_for(45, 41) == 3 and ScoreRules.stars_for(62, 41) == 2 and ScoreRules.stars_for(63, 41) == 1, "long levels are more generous")


func _write(path: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _test_saving() -> void:
	var save: Node = load("res://scripts/core/save_manager.gd").new()
	save.save_path = TEST_SAVE
	for ending: String in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(TEST_SAVE + ending)
	save.load_game()
	check(save.coins == 0 and save.highest_unlocked_level == 1 and save.get_setting("sound"), "no save file: a fresh start")
	check(save.complete_level(1, 2, 3) == 15 and save.coins == 15, "first finish with 3 stars earns 15 coins")
	check(save.complete_level(1, 9, 1) == 0 and save.stars_of(1) == 3 and save.best_moves_of(1) == 2, "a worse replay keeps the best result")
	check(save.complete_level(2, 9, 1) == 10 and save.complete_level(2, 3, 3) == 5, "reaching 3 stars later earns the extra 5 coins")
	check(save.highest_unlocked_level == 3 and save.is_unlocked(3) and not save.is_unlocked(4), "finishing a level unlocks the next")
	check(save.hint_price(3) == 0 and save.pay_for_hint(3) and save.coins == 30, "the first hint of a level is free")
	check(save.pay_for_hint(3) and save.coins == 10, "the next hint costs 20 coins")
	check(not save.pay_for_hint(3) and save.coins == 10, "no hint without enough coins")
	save.set_setting("music", false)
	save.load_game()
	check(save.coins == 10 and save.best_moves_of(2) == 3 and not save.get_setting("music") and save.hint_price(3) == 20, "everything is still there after a restart")

	_write(TEST_SAVE, "{ broken")
	save.load_game()
	check(save.highest_unlocked_level == 3, "a damaged file: the backup is used")
	save.complete_level(3, 9, 1)
	_write(TEST_SAVE, "")
	save.load_game()
	check(save.highest_unlocked_level >= 3, "an empty file: the backup is used")
	_write(TEST_SAVE, "[]")
	_write(TEST_SAVE + ".bak", "nonsense")
	save.load_game()
	check(save.highest_unlocked_level == 1 and save.coins == 0, "both files damaged: a fresh start, no crash")
	_write(TEST_SAVE, '{"save_version": 1, "coins": -50, "highest_unlocked_level": 999, "levels": {"1": {"stars": 77}, "abc": 5, "2": null}, "settings": {"sound": "yes"}, "future": 1}')
	save.load_game()
	check(save.coins == 0 and save.highest_unlocked_level == LevelLoader.LEVEL_COUNT and save.stars_of(1) == 3 and save.get_setting("sound"), "impossible values are corrected")
	save.complete_level(LevelLoader.LEVEL_COUNT, 41, 3)
	check(save.highest_unlocked_level == LevelLoader.LEVEL_COUNT, "nothing is unlocked after the last level")
	save.set_setting("sound", false)
	save.reset_progress()
	_write(TEST_SAVE, "{ broken")
	save.load_game()
	check(save.highest_unlocked_level == 1 and save.coins == 0 and not save.get_setting("sound"), "erased progress cannot come back from the backup")
	for ending: String in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(TEST_SAVE + ending)
	save.free()


func _test_safe_area() -> void:
	var window: Vector2i = Vector2i(720, 1600)
	var view: Vector2 = Vector2(1080, 2400)
	check(SafeAreaContainer.calculate_insets(Rect2i(0, 0, 720, 1600), window, view) == Vector4.ZERO, "phone without a cutout needs no extra space")
	check(SafeAreaContainer.calculate_insets(Rect2i(0, 80, 720, 1480), window, view).is_equal_approx(Vector4(0, 120, 0, 60)), "cutout and gesture bar are converted to game units")
	check(SafeAreaContainer.calculate_insets(Rect2i(), window, view) == Vector4.ZERO, "missing safe area information is ignored")
