extends Control
## Sound, music, vibration, and starting over.

@onready var _confirm_panel: Control = %ConfirmPanel
@onready var _buttons: Dictionary[String, Button] = {
	"sound": %SoundButton, "music": %MusicButton, "vibration": %VibrationButton,
}


func _ready() -> void:
	($Background as StreetBackground).set_street(0.0, 1.0)
	(%BackButton as Button).pressed.connect(_go_back)
	SceneRouter.back_requested.connect(_on_back_requested)
	for setting: String in _buttons:
		_buttons[setting].pressed.connect(_toggle.bind(setting))
	(%ResetButton as Button).pressed.connect(_confirm_panel.show)
	(%KeepButton as Button).pressed.connect(_confirm_panel.hide)
	(%EraseButton as Button).pressed.connect(_erase)
	_refresh()


func _toggle(setting: String) -> void:
	SaveManager.set_setting(setting, not SaveManager.get_setting(setting))
	AudioManager.play("button")
	if setting == "vibration":
		AudioManager.vibrate(40)
	_refresh()


func _refresh() -> void:
	for setting: String in _buttons:
		_buttons[setting].text = "%s: %s" % [setting.capitalize(), "On" if SaveManager.get_setting(setting) else "Off"]


func _erase() -> void:
	SaveManager.reset_progress()
	_confirm_panel.hide()
	(%ResetButton as Button).text = "Progress erased"
	(%ResetButton as Button).disabled = true


func _on_back_requested() -> void:
	if _confirm_panel.visible:
		_confirm_panel.hide()
	else:
		_go_back()


func _go_back() -> void:
	AudioManager.play("button")
	SceneRouter.go_to_main_menu()
