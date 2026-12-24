class_name Hud
extends Control
## The buttons and numbers around the board. It only sends signals.

signal pause_pressed
signal undo_pressed
signal restart_pressed
signal hint_pressed

var _message_tween: Tween

@onready var _level_label: Label = %LevelLabel
@onready var _moves_label: Label = %MovesLabel
@onready var _coins_label: Label = %CoinsLabel
@onready var _message_label: Label = %MessageLabel
@onready var _hint_badge: Label = %HintBadge
@onready var _undo_button: Button = %UndoButton
@onready var _restart_button: Button = %RestartButton
@onready var _hint_button: Button = %HintButton
@onready var _top_rows: Control = %TopRows
@onready var _bottom_bar: Control = %BottomBar


func _ready() -> void:
	(%PauseButton as Button).pressed.connect(pause_pressed.emit)
	_undo_button.pressed.connect(undo_pressed.emit)
	_restart_button.pressed.connect(restart_pressed.emit)
	_hint_button.pressed.connect(hint_pressed.emit)
	SaveManager.coins_changed.connect(_show_coins)
	_show_coins(SaveManager.coins)


func show_level(level_number: int) -> void:
	_level_label.text = "LEVEL %d" % level_number


func show_moves(moves: int, best_moves: int) -> void:
	_moves_label.text = "Moves %d" % moves
	if best_moves > 0:
		_moves_label.text += "   |   Best %d" % best_moves


func show_hint_price(price: int) -> void:
	_hint_badge.text = "FREE" if price == 0 else "%d coins" % price


## Switches the three bottom buttons. Undo also needs a move to undo.
func set_buttons(are_enabled: bool, can_undo: bool) -> void:
	_undo_button.disabled = not (are_enabled and can_undo)
	_restart_button.disabled = not (are_enabled and can_undo)
	_hint_button.disabled = not are_enabled


## Shows a short message in place of the move counter. Empty text removes it.
func show_message(text: String, seconds: float = 0.0) -> void:
	if _message_tween != null:
		_message_tween.kill()
	_message_label.text = text
	_message_label.visible = not text.is_empty()
	_moves_label.visible = text.is_empty()
	if seconds > 0.0:
		_message_tween = create_tween()
		_message_tween.tween_interval(seconds)
		_message_tween.tween_callback(show_message.bind(""))


## The free space between the top rows and the bottom buttons.
func board_area() -> Rect2:
	var top: float = _top_rows.get_global_rect().end.y
	var bottom: float = _bottom_bar.get_global_rect().position.y
	return Rect2(0, top, size.x, bottom - top)


func _show_coins(coins: int) -> void:
	_coins_label.text = str(coins)
