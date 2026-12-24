class_name VehicleView
extends Node2D
## Shows one vehicle. It knows nothing about the rules or other vehicles.

const PICTURE_SCALE: float = 1.5  # The pictures are drawn 1.5 times larger, to stay sharp.

var _data: VehicleData
var _tween: Tween
var _pulse: Tween
## Where it stands along its lane, in cells. Can be between two cells while moving.
var _along: float = 0.0

@onready var _body: Sprite2D = $Body


func setup(data: VehicleData, cell_position: int) -> void:
	_data = data
	_body.texture = VehicleCatalog.texture_of(data.type)
	_body.scale = Vector2.ONE / PICTURE_SCALE
	# Pictures face right. Vertical vehicles are turned a quarter, and face down.
	rotation = 0.0 if data.is_horizontal else PI / 2.0
	place_at(cell_position)


func place_at(along: float) -> void:
	_along = along
	if _data.is_horizontal:
		position = Vector2(along, _data.lane) * BoardView.CELL_SIZE
	else:
		# Turning around the top-left corner moves the picture one cell to the left.
		position = Vector2(_data.lane + 1.0, along) * BoardView.CELL_SIZE


func slide_to(along: float, seconds: float) -> Tween:
	stop_motion()
	_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_method(place_at, _along, along, seconds)
	return _tween


func drive_off(distance: float) -> Tween:
	stop_motion()
	_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_method(place_at, _along, _along + distance, 0.8)
	return _tween


func stop_motion() -> void:
	if _tween != null:
		_tween.kill()


func along() -> float:
	return _along


func set_highlight(is_on: bool) -> void:
	if _pulse != null:
		_pulse.kill()
	_body.modulate = Color.WHITE
	if is_on:
		_pulse = create_tween().set_loops()
		_pulse.tween_property(_body, "modulate", Color(1.35, 1.35, 1.35), 0.4)
		_pulse.tween_property(_body, "modulate", Color.WHITE, 0.4)
