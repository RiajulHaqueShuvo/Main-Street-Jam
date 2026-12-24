extends Node
## Changes screens and remembers which level was chosen.
##
## This is an autoload: Godot creates it once at start, and every script can use
## it by the name SceneRouter. No other script should change scenes directly.

## Sent when the player presses the Android back button, or Escape on a PC.
## Each screen decides what "back" means for it.
signal back_requested

const MAIN_MENU_SCENE: String = "res://scenes/main_menu/main_menu.tscn"
const GAME_SCENE: String = "res://scenes/gameplay/game.tscn"
const FIRST_LEVEL: int = 1
const LAST_LEVEL: int = 20

var current_level: int = FIRST_LEVEL


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		back_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		back_requested.emit()


func go_to_main_menu() -> void:
	_change_scene(MAIN_MENU_SCENE)


func go_to_game(level_number: int) -> void:
	current_level = clampi(level_number, FIRST_LEVEL, LAST_LEVEL)
	_change_scene(GAME_SCENE)


func _change_scene(scene_path: String) -> void:
	var error: Error = get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("Could not open %s: %s" % [scene_path, error_string(error)])
