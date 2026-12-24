class_name CompletePanel
extends Control
## The window shown after a level is finished.

signal next_pressed
signal replay_pressed
signal levels_pressed

const STAR: Texture2D = preload("res://assets/ui/star.png")
const EMPTY_STAR: Texture2D = preload("res://assets/ui/star_empty.png")

var _stars: int = 0

@onready var _title_label: Label = %TitleLabel
@onready var _result_label: Label = %ResultLabel
@onready var _earned_row: Control = %EarnedRow
@onready var _earned_label: Label = %EarnedLabel
@onready var _next_button: Button = %NextButton
@onready var _star_row: Control = %StarRow
@onready var _window: Control = %Window


func _ready() -> void:
	visible = false
	_next_button.pressed.connect(next_pressed.emit)
	(%ReplayButton as Button).pressed.connect(replay_pressed.emit)
	(%LevelsButton as Button).pressed.connect(levels_pressed.emit)


func prepare(level_number: int, moves: int, best_moves: int, stars: int, coins_earned: int) -> void:
	_stars = stars
	var is_last: bool = level_number >= LevelLoader.LEVEL_COUNT
	_title_label.text = "Main Street is clear!" if is_last else "Level %d clear!" % level_number
	_result_label.text = "Moves %d   |   Best %d" % [moves, best_moves]
	_earned_row.visible = coins_earned > 0
	_earned_label.text = "+%d" % coins_earned
	_next_button.visible = not is_last
	for i: int in _star_row.get_child_count():
		(_star_row.get_child(i) as TextureRect).texture = STAR if i < stars else EMPTY_STAR


func open() -> void:
	visible = true
	modulate.a = 0.0
	_window.pivot_offset = _window.size / 2.0
	_window.scale = Vector2.ONE * 0.85
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(self, "modulate:a", 1.0, 0.2)
	tween.tween_property(_window, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _earned_row.visible:
		tween.chain().tween_callback(AudioManager.play.bind("coin"))
