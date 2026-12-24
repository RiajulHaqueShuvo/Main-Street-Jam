extends Node2D
## Shows where a vehicle should go: a bright outline, and in level 1 a moving hand.

const COLOR: Color = Color("ffd23f")

var _target_area: Rect2 = Rect2()
var _hand_tween: Tween

@onready var _hand: Sprite2D = $Hand


func show_move(from_area: Rect2, to_area: Rect2, with_hand: bool) -> void:
	hide_move()
	_target_area = to_area
	visible = true
	queue_redraw()
	_hand.visible = with_hand
	if with_hand:
		_hand_tween = create_tween().set_loops()
		_hand_tween.tween_callback(_hand.set_position.bind(from_area.get_center()))
		_hand_tween.tween_interval(0.3)
		_hand_tween.tween_property(_hand, "position", to_area.get_center(), 0.9).set_trans(Tween.TRANS_SINE)
		_hand_tween.tween_interval(0.4)


func hide_move() -> void:
	if _hand_tween != null:
		_hand_tween.kill()
	visible = false


func _draw() -> void:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color(COLOR, 0.22)
	box.border_color = COLOR
	box.set_border_width_all(9)
	box.set_corner_radius_all(30)
	draw_style_box(box, _target_area.grow(-6))
