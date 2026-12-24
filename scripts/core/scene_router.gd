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
const LEVEL_SELECT_SCENE: String = "res://scenes/ui/level_select.tscn"
const SETTINGS_SCENE: String = "res://scenes/ui/settings.tscn"
const FADE_SECONDS: float = 0.2

var current_level: int = 1

var _cover: ColorRect = ColorRect.new()
var _fade: Tween


func _ready() -> void:
	# A cover in front of everything, used to fade each new screen in.
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_cover.color = Color("26323f")
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cover.modulate.a = 0.0
	layer.add_child(_cover)
	_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		back_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		back_requested.emit()


func go_to_main_menu() -> void:
	_change_scene(MAIN_MENU_SCENE)


func go_to_level_select() -> void:
	_change_scene(LEVEL_SELECT_SCENE)


func go_to_settings() -> void:
	_change_scene(SETTINGS_SCENE)


## Opens a level. A locked level is replaced by the last unlocked one.
func go_to_game(level_number: int) -> void:
	current_level = clampi(level_number, 1, SaveManager.highest_unlocked_level)
	_change_scene(GAME_SCENE)


func _change_scene(scene_path: String) -> void:
	var error: Error = get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("Could not open %s: %s" % [scene_path, error_string(error)])
		return
	if _fade != null:
		_fade.kill()
	_cover.modulate.a = 1.0
	_fade = create_tween()
	_fade.tween_property(_cover, "modulate:a", 0.0, FADE_SECONDS)
