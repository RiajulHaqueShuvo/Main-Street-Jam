extends Node2D
## Runs one level. In Stage 1 it only shows the level number and leads back to
## the menu. The board, moves and victory are added in later stages.

@onready var _menu_button: Button = $UI/Hud/Rows/TopBar/MenuButton
@onready var _level_label: Label = $UI/Hud/Rows/TopBar/LevelLabel


func _ready() -> void:
	_level_label.text = "LEVEL %d" % SceneRouter.current_level
	_menu_button.pressed.connect(_leave_level)
	SceneRouter.back_requested.connect(_leave_level)


## This must be a function of this screen, not a direct link to SceneRouter.
## Godot then removes the connection by itself when the screen closes.
func _leave_level() -> void:
	SceneRouter.go_to_main_menu()
