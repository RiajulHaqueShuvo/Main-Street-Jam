extends Control
## The first screen.

const SIDEWALK_SHARE: float = 0.86

@onready var _background: StreetBackground = $Background
@onready var _play_button: Button = %PlayButton


func _ready() -> void:
	_play_button.pressed.connect(_on_play_pressed)
	(%LevelsButton as Button).pressed.connect(_on_levels_pressed)
	(%SettingsButton as Button).pressed.connect(_on_settings_pressed)
	SceneRouter.back_requested.connect(_on_back_requested)
	_background.set_place(PlaceCatalog.place_of(SaveManager.highest_unlocked_level))
	resized.connect(_update_street)
	_update_street()


func _update_street() -> void:
	_background.set_street(size.y * SIDEWALK_SHARE, 1.0)


func _on_play_pressed() -> void:
	AudioManager.play("button")
	SceneRouter.go_to_game(SaveManager.highest_unlocked_level)


func _on_levels_pressed() -> void:
	AudioManager.play("button")
	SceneRouter.go_to_level_select()


func _on_settings_pressed() -> void:
	AudioManager.play("button")
	SceneRouter.go_to_settings()


func _on_back_requested() -> void:
	get_tree().quit()
