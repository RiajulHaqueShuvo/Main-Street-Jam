extends SceneTree
## Automatic checks. Run from the project folder with:
##   godot --headless --path . --script res://tests/run_tests.gd
## The program ends with code 0 when everything passed, and 1 when not.

const MIN_TOUCH_HEIGHT: float = 144.0  # 48 dp on a 1080 pixel wide phone
const SCREENS: Array[Vector2i] = [
	Vector2i(1080, 1920),  # 16:9
	Vector2i(1080, 2400),  # 20:9
	Vector2i(1536, 2048),  # tablet
	Vector2i(720, 1280),   # small, low-cost phone
]

var _passed: int = 0
var _failed: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_test_settings()
	_test_scripts_load()
	_test_safe_area()
	await _test_navigation()
	await _test_layout()
	print("\n%d passed, %d failed" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func _check(condition: bool, description: String) -> void:
	if condition:
		_passed += 1
		print("PASS  ", description)
	else:
		_failed += 1
		printerr("FAIL  ", description)


func _test_settings() -> void:
	_check(ProjectSettings.get_setting("display/window/handheld/orientation") == DisplayServer.SCREEN_PORTRAIT, "game is locked to portrait")
	_check(ProjectSettings.get_setting("display/window/size/viewport_width") == 1080, "base width is 1080")
	_check(ProjectSettings.get_setting("display/window/size/viewport_height") == 1920, "base height is 1920")
	_check(ProjectSettings.get_setting("rendering/renderer/rendering_method") == "gl_compatibility", "Compatibility renderer is used")
	_check(ProjectSettings.get_setting("application/config/quit_on_go_back") == false, "Android back does not close the game by itself")


func _test_scripts_load() -> void:
	for folder: String in ["core", "gameplay", "levels", "ui"]:
		var path: String = "res://scripts/%s" % folder
		for file: String in DirAccess.get_files_at(path):
			if file.ends_with(".gd"):
				var script: GDScript = load(path.path_join(file)) as GDScript
				_check(script != null and script.can_instantiate(), "%s/%s has no errors" % [folder, file])


func _test_safe_area() -> void:
	var window: Vector2i = Vector2i(720, 1600)
	var view: Vector2 = Vector2(1080, 2400)
	_check(SafeAreaContainer.calculate_insets(Rect2i(0, 0, 720, 1600), window, view) == Vector4.ZERO, "phone without a cutout needs no extra space")
	_check(SafeAreaContainer.calculate_insets(Rect2i(0, 80, 720, 1480), window, view).is_equal_approx(Vector4(0, 120, 0, 60)), "cutout and gesture bar are converted to game units")
	_check(SafeAreaContainer.calculate_insets(Rect2i(), window, view) == Vector4.ZERO, "missing safe area information is ignored")


func _test_navigation() -> void:
	var router: Node = root.get_node("SceneRouter")
	router.call("go_to_main_menu")
	await _wait_frames()
	_check(current_scene.name == &"MainMenu", "main menu opens")

	(current_scene.get_node("SafeArea/Layout/PlayButton") as Button).pressed.emit()
	await _wait_frames()
	_check(current_scene.name == &"Game", "Play opens the game screen")
	_check(_level_text() == "LEVEL 1", "game screen shows level 1")

	(current_scene.get_node("UI/Hud/Rows/TopBar/MenuButton") as Button).pressed.emit()
	await _wait_frames()
	_check(current_scene.name == &"MainMenu", "Menu button returns to the main menu")

	router.call("go_to_game", 7)
	await _wait_frames()
	_check(_level_text() == "LEVEL 7", "chosen level number reaches the game screen")

	router.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _wait_frames()
	_check(current_scene.name == &"MainMenu", "Android back returns from the game to the menu")

	_check(router.get_signal_connection_list("back_requested").size() == 1, "only the open screen reacts to the back button")

	router.call("go_to_game", 0)
	await _wait_frames()
	_check(_level_text() == "LEVEL 1", "level 0 is corrected to 1")
	router.call("go_to_game", 999)
	await _wait_frames()
	_check(_level_text() == "LEVEL 20", "level 999 is corrected to 20")


func _test_layout() -> void:
	var router: Node = root.get_node("SceneRouter")
	for screen: Vector2i in SCREENS:
		root.size = screen
		for method: String in ["go_to_main_menu", "go_to_game"]:
			if method == "go_to_game":
				router.call(method, 20)
			else:
				router.call(method)
			await _wait_frames()
			var view: Rect2 = root.get_visible_rect()
			var problems: PackedStringArray = []
			for node: Node in current_scene.find_children("*", "Control", true, false):
				var control: Control = node as Control
				var is_button: bool = control is Button
				if not (is_button or control is Label):
					continue
				if not view.encloses(control.get_global_rect()):
					problems.append("%s is outside the screen" % control.name)
				if is_button and control.size.y < MIN_TOUCH_HEIGHT:
					problems.append("%s is too small to touch" % control.name)
			_check(root.size == screen and problems.is_empty(), "%s fits %d x %d %s" % [current_scene.name, screen.x, screen.y, ", ".join(problems)])


func _level_text() -> String:
	return (current_scene.get_node("UI/Hud/Rows/TopBar/LevelLabel") as Label).text


func _wait_frames() -> void:
	for i: int in 3:
		await process_frame
