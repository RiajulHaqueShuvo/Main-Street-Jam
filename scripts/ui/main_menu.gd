extends Control
## The first screen. Levels and Settings are switched on in later stages.

@onready var _play_button: Button = $SafeArea/Layout/PlayButton


func _ready() -> void:
	_play_button.pressed.connect(_on_play_pressed)
	SceneRouter.back_requested.connect(_on_back_requested)


func _on_play_pressed() -> void:
	SceneRouter.go_to_game(SceneRouter.current_level)


func _on_back_requested() -> void:
	get_tree().quit()
