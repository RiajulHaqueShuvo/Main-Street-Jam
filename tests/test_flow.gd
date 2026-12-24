extends "res://tests/test_suite.gd"
## Plays the real game with real touch events, and checks every screen.

const TEST_SAVE: String = "user://test_flow_save.json"
const MIN_TOUCH_HEIGHT: float = 144.0  # 48 dp on a 1080 pixel wide phone
const SCREENS: Array[Vector2i] = [
	Vector2i(1080, 1920),  # 16:9
	Vector2i(1080, 2400),  # 20:9
	Vector2i(1080, 2640),  # 22:9
	Vector2i(1536, 2048),  # tablet
	Vector2i(720, 1280),   # small, low-cost phone
]

var _router: Node
var _save: Node


func run() -> void:
	_router = autoload("SceneRouter")
	_save = autoload("SaveManager")
	_save.set("save_path", TEST_SAVE)
	_remove_save()
	_save.call("load_game")
	Engine.time_scale = 12.0
	_test_settings()
	await _test_menu()
	await _test_dragging()
	await _test_undo_restart_hint()
	await _test_leaving_while_thinking()
	await _play_all_levels()
	await _test_settings_screen()
	await _test_layout()
	Engine.time_scale = 1.0
	_remove_save()


func _remove_save() -> void:
	for ending: String in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(TEST_SAVE + ending)


func _scene() -> Node:
	return tree.current_scene


func _press(unique_name: String, from: Node = null) -> void:
	var owner: Node = _scene() if from == null else from
	(owner.get_node("%" + unique_name) as Button).pressed.emit()
	await wait_frames()


func _hud() -> Node:
	return _scene().get_node("UI/Hud")


func _board() -> BoardState:
	return _scene().get("_board")


func _moves_text() -> String:
	return (_hud().get_node("%MovesLabel") as Label).text


func _open(level_number: int) -> void:
	_router.call("go_to_game", level_number)
	await wait_frames(4)


func _touch(finger: int, point: Vector2, is_down: bool, canceled: bool = false) -> void:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.index = finger
	event.position = point
	event.pressed = is_down
	event.canceled = canceled
	tree.root.push_input(event, true)


func _drag(finger: int, point: Vector2) -> void:
	var event: InputEventScreenDrag = InputEventScreenDrag.new()
	event.index = finger
	event.position = point
	tree.root.push_input(event, true)


## The screen point in the middle of a vehicle's first cell, moved by some cells.
func _point(index: int, cells: Vector2 = Vector2.ZERO) -> Vector2:
	var view: Node2D = _scene().get_node("Board")
	return view.get_global_transform_with_canvas() * ((Vector2(_board().cells_of(index)[0]) + Vector2(0.5, 0.5) + cells) * BoardView.CELL_SIZE)


func _swipe(index: int, cells: Vector2) -> void:
	var from: Vector2 = _point(index)
	var to: Vector2 = _point(index, cells)
	_touch(0, from, true)
	for i: int in range(1, 5):
		_drag(0, from.lerp(to, i / 4.0))
	_touch(0, to, false)
	await wait_frames(1)


func _swipe_to(index: int, new_position: int) -> void:
	var distance: float = new_position - _board().positions[index]
	await _swipe(index, Vector2(distance, 0) if _board().vehicles[index].is_horizontal else Vector2(0, distance))


func _wait_until(condition: Callable, limit: int = 2000) -> bool:
	for i: int in limit:
		if condition.call():
			return true
		await tree.process_frame
	return false


func _test_settings() -> void:
	check(ProjectSettings.get_setting("display/window/handheld/orientation") == DisplayServer.SCREEN_PORTRAIT, "game is locked to portrait")
	check(ProjectSettings.get_setting("rendering/renderer/rendering_method") == "gl_compatibility", "Compatibility renderer is used")
	check(ProjectSettings.get_setting("application/config/quit_on_go_back") == false, "Android back does not close the game by itself")


func _test_menu() -> void:
	_router.call("go_to_main_menu")
	await wait_frames()
	check(_scene().name == &"MainMenu", "main menu opens")
	await _press("LevelsButton")
	check(_scene().name == &"LevelSelect", "Levels opens the level list")
	var buttons: Array[Node] = _scene().get_node("%Places").find_children("Level*", "Button", true, false)
	var open: int = buttons.filter(func(b: Button) -> bool: return not b.disabled).size()
	check(buttons.size() == 30 and open == 1, "30 levels are listed and only level 1 is open")
	await _press("BackButton")
	check(_scene().name == &"MainMenu", "Back returns to the menu")
	await _press("SettingsButton")
	check(_scene().name == &"Settings", "Settings opens")
	_router.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await wait_frames()
	check(_scene().name == &"MainMenu", "Android back leaves the settings")
	await _press("PlayButton")
	check(_scene().name == &"Game" and _moves_text() == "Moves 0", "Play opens level 1")
	await _open(25)
	check((_hud().get_node("%LevelLabel") as Label).text == "LEVEL 1", "a locked level cannot be opened")


func _test_dragging() -> void:
	await _open(1)
	var truck: int = _board().vehicle_at(Vector2i(3, 0))
	var start: PackedInt32Array = _board().positions.duplicate()
	_touch(0, _point(truck), true)
	_touch(0, _point(truck), false)
	await wait_frames()
	check(_board().positions == start and _moves_text() == "Moves 0", "a tap is not a move")
	await _swipe(truck, Vector2(2, 0))
	check(_board().positions == start, "a vertical truck ignores a sideways swipe")
	await _swipe(0, Vector2(3, 0))
	check(_board().positions[0] == 1, "the red car stops in front of the truck")
	await _swipe(truck, Vector2(0, 0.35))
	check(_board().positions[truck] == 1 and _moves_text() == "Moves 2", "a short flick moves one cell")
	await _swipe(truck, Vector2(0, 0.1))
	check(_board().positions[truck] == 1, "a tiny drag snaps back")
	_touch(0, _point(truck), true)
	_drag(0, _point(truck, Vector2(0, 1)))
	_touch(1, _point(0), true)
	_drag(1, _point(0, Vector2(-1, 0)))
	_touch(1, _point(0, Vector2(-1, 0)), false)
	check(_board().positions[0] == 1, "a second finger is ignored")
	_touch(0, _point(truck, Vector2(0, 1)), false, true)
	await wait_frames(12)
	check(_board().positions[truck] == 1, "a canceled touch puts the vehicle back")
	_touch(0, _point(truck), true)
	_drag(0, _point(truck, Vector2(0, 1)))
	_scene().get_node("Board").notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	_touch(0, _point(truck, Vector2(0, 1)), false)
	check(_board().positions[truck] == 1, "leaving the app during a drag is safe")
	await _swipe(truck, Vector2(0, 9))
	check(_board().positions[truck] == 3, "a wild swipe stops at the wall")


func _test_undo_restart_hint() -> void:
	await _open(1)
	var start: PackedInt32Array = _board().positions.duplicate()
	var truck: int = _board().vehicle_at(Vector2i(3, 0))
	check((_hud().get_node("%UndoButton") as Button).disabled, "Undo is off before the first move")
	await _swipe(truck, Vector2(0, 2))
	await _swipe(0, Vector2(1, 0))
	await _press("UndoButton", _hud())
	check(_moves_text() == "Moves 1" and _board().positions[0] == 0, "Undo takes back one move")
	await _press("UndoButton", _hud())
	check(_board().positions == start and _moves_text() == "Moves 0", "Undo returns to the start")
	await _swipe(truck, Vector2(0, 2))
	await _press("RestartButton", _hud())
	check(_board().positions == start and _moves_text() == "Moves 0", "Restart returns to the start")

	check((_hud().get_node("%HintBadge") as Label).text == "FREE", "the first hint is free")
	await _press("HintButton", _hud())
	await _wait_until(func() -> bool: return _scene().get("_state") == 1)
	check((_scene().get_node("Board/HintMarker") as Node2D).visible and _board().positions == start, "a hint is shown but does not move anything")
	check((_hud().get_node("%HintBadge") as Label).text == "20 coins", "the next hint costs coins")
	await _press("HintButton", _hud())
	check((_hud().get_node("%MessageLabel") as Label).text.begins_with("Not enough"), "no hint without coins")

	await _press("PauseButton", _hud())
	await _swipe(truck, Vector2(0, 2))
	check(_board().positions == start, "the board is locked while paused")
	_router.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await wait_frames()
	check(not (_scene().get_node("UI/PausePanel") as Control).visible, "Android back closes the pause window")
	await _swipe(truck, Vector2(0, 2))
	check(_board().positions != start, "the board works again after the pause")


func _test_leaving_while_thinking() -> void:
	_save.set("highest_unlocked_level", 30)
	await _open(27)
	(_hud().get_node("%HintButton") as Button).pressed.emit()
	_router.call("go_to_main_menu")
	await wait_frames(6)
	check(_scene().name == &"MainMenu", "leaving during a hint search is safe")
	check(_router.get_signal_connection_list("back_requested").size() == 1, "only the open screen reacts to the back button")
	_save.call("reset_progress")


func _play_all_levels() -> void:
	await _open(1)
	var finished: int = 0
	for number: int in range(1, LevelLoader.LEVEL_COUNT + 1):
		if (_hud().get_node("%LevelLabel") as Label).text != "LEVEL %d" % number:
			break
		var solution: PuzzleSolver.Solution = PuzzleSolver.solve(_board())
		var victories: Array[int] = [0]
		(_scene().get_node("Board") as BoardView).exit_animation_finished.connect(func() -> void: victories[0] += 1)
		for move: Vector2i in solution.moves:
			await _swipe_to(move.x, move.y)
		# Input after the win must not count.
		await _swipe(0, Vector2(-2, 0))
		var panel: Control = _scene().get_node("UI/CompletePanel")
		await _wait_until(func() -> bool: return panel.visible)
		if not panel.visible or victories[0] != 1 or not _board().is_solved():
			break
		if _save.call("stars_of", number) != 3 or _save.call("best_moves_of", number) != solution.moves.size():
			break
		finished += 1
		if number < LevelLoader.LEVEL_COUNT:
			await _press("NextButton", panel)
			await wait_frames(2)
		else:
			check(not (panel.get_node("%NextButton") as Button).visible, "the last level has no Next button")
	check(finished == 30, "all 30 levels were played to the end by touch (%d finished)" % finished)
	check(_save.get("coins") == 30 * 15, "every level paid its coins once")


func _test_settings_screen() -> void:
	_router.call("go_to_settings")
	await wait_frames()
	await _press("SoundButton")
	check(not _save.call("get_setting", "sound") and (_scene().get_node("%SoundButton") as Button).text == "Sound: Off", "sound can be switched off")
	await _press("SoundButton")
	await _press("ResetButton")
	check(_save.get("highest_unlocked_level") == 30 and (_scene().get_node("%ConfirmPanel") as Control).visible, "erasing asks first")
	await _press("KeepButton")
	check(_save.get("highest_unlocked_level") == 30, "Keep changes nothing")
	await _press("ResetButton")
	await _press("EraseButton")
	check(_save.get("highest_unlocked_level") == 1 and _save.get("coins") == 0, "Erase removes the progress")


func _test_layout() -> void:
	_save.set("highest_unlocked_level", 30)
	_save.set("coins", 999999)
	for screen: Vector2i in SCREENS:
		tree.root.size = screen
		for method: String in ["go_to_main_menu", "go_to_level_select", "go_to_settings", "go_to_game", "pause", "complete"]:
			if method == "pause":
				(_scene().get_node("UI/PausePanel") as Control).visible = true
			elif method == "complete":
				(_scene().get_node("UI/PausePanel") as Control).visible = false
				(_scene().get_node("UI/CompletePanel") as CompletePanel).prepare(30, 99, 41, 2, 15)
				(_scene().get_node("UI/CompletePanel") as Control).visible = true
			elif method == "go_to_game":
				_router.call(method, 30)
			else:
				_router.call(method)
			await wait_frames(5)
			var problems: PackedStringArray = _layout_problems()
			check(tree.root.size == screen and problems.is_empty(), "%s (%s) fits %d x %d %s" % [_scene().name, method, screen.x, screen.y, ", ".join(problems)])


func _layout_problems() -> PackedStringArray:
	var problems: PackedStringArray = []
	var view: Rect2 = tree.root.get_visible_rect()
	for node: Node in _scene().find_children("*", "Control", true, false):
		var control: Control = node as Control
		if not (control is Button or control is Label) or not control.is_visible_in_tree():
			continue
		if not view.grow(1).encloses(control.get_global_rect()) and control.get_parent().name != &"Bubble":
			problems.append("%s is outside the screen" % control.name)
		if control is Button and control.size.y < MIN_TOUCH_HEIGHT:
			problems.append("%s is too small to touch" % control.name)
	var board: Node2D = _scene().get_node_or_null("Board")
	if board != null:
		var side: float = BoardView.CELL_SIZE * BoardState.SIZE * board.scale.x
		var area: Rect2 = Rect2(board.position, Vector2(side, side))
		var free: Rect2 = (_hud() as Hud).board_area()
		if not free.encloses(area) or area.size.x < view.size.x * 0.6:
			problems.append("the board is badly placed")
	return problems
