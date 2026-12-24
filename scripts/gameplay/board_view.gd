class_name BoardView
extends Node2D
## Draws the vehicles and turns dragging into moves. It asks BoardState what is
## allowed and never decides that itself.

signal move_finished(vehicle_index: int, from_position: int, to_position: int)
## The player tried to push a vehicle that cannot move in that direction.
signal move_blocked
signal vehicle_touched
signal exit_animation_finished

const CELL_SIZE: float = 156.0
const VEHICLE_SCENE: PackedScene = preload("res://scenes/vehicles/vehicle.tscn")
const NO_FINGER: int = -1
## Movement below this distance is a tap, not a drag.
const TAP_DISTANCE: float = 14.0
## Dragging this part of a cell is enough to move one cell.
const FLICK_PART: float = 0.25
const SNAP_SECONDS: float = 0.12

var is_input_enabled: bool = false

var _board: BoardState
var _views: Array[VehicleView] = []
var _finger: int = NO_FINGER
var _dragged: int = BoardState.NO_VEHICLE
var _drag_start: float = 0.0
var _drag_range: Vector2i = Vector2i.ZERO
var _is_dragging: bool = false
var _was_blocked: bool = false

@onready var _vehicles: Node2D = $Vehicles
@onready var _hint_marker: Node2D = $HintMarker


func show_board(board: BoardState) -> void:
	cancel_drag()
	hide_hint()
	_board = board
	for view: VehicleView in _views:
		view.queue_free()
	_views.clear()
	for i: int in board.vehicles.size():
		var view: VehicleView = VEHICLE_SCENE.instantiate() as VehicleView
		_vehicles.add_child(view)
		view.setup(board.vehicles[i], board.positions[i])
		_views.append(view)


## Slides one vehicle to where the board says it is.
func refresh_vehicle(index: int) -> void:
	_views[index].slide_to(_board.positions[index], 0.2)


func play_exit_animation() -> void:
	var tween: Tween = _views[BoardState.TARGET].drive_off(BoardState.SIZE + 2.0)
	tween.finished.connect(exit_animation_finished.emit)


func show_hint(vehicle_index: int, new_position: int, with_hand: bool) -> void:
	hide_hint()
	_views[vehicle_index].set_highlight(true)
	_hint_marker.show_move(
		area_of(vehicle_index, _board.positions[vehicle_index]),
		area_of(vehicle_index, new_position), with_hand)


func hide_hint() -> void:
	_hint_marker.hide_move()
	for view: VehicleView in _views:
		view.set_highlight(false)


## The rectangle a vehicle covers when it stands at the given position.
func area_of(vehicle_index: int, at_position: int) -> Rect2:
	var vehicle: VehicleData = _board.vehicles[vehicle_index]
	if vehicle.is_horizontal:
		return Rect2(at_position * CELL_SIZE, vehicle.lane * CELL_SIZE, vehicle.length * CELL_SIZE, CELL_SIZE)
	return Rect2(vehicle.lane * CELL_SIZE, at_position * CELL_SIZE, CELL_SIZE, vehicle.length * CELL_SIZE)


## Puts a half-dragged vehicle back, for example when the app is interrupted.
func cancel_drag() -> void:
	if _dragged != BoardState.NO_VEHICLE:
		_views[_dragged].slide_to(_board.positions[_dragged], SNAP_SECONDS)
	_finger = NO_FINGER
	_dragged = BoardState.NO_VEHICLE


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		cancel_drag()


func _unhandled_input(event: InputEvent) -> void:
	if not is_input_enabled or _board == null:
		return
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		if touch.pressed and _finger == NO_FINGER:
			_start_drag(touch.index, _to_board(touch.position))
		elif not touch.pressed and touch.index == _finger:
			if touch.canceled:
				cancel_drag()
			else:
				_finish_drag(_to_board(touch.position))
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event
		if drag.index == _finger:
			_update_drag(_to_board(drag.position))


func _to_board(screen_position: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * screen_position


func _start_drag(finger: int, point: Vector2) -> void:
	var cell: Vector2i = Vector2i((point / CELL_SIZE).floor())
	var index: int = _board.vehicle_at(cell)
	if index == BoardState.NO_VEHICLE:
		return
	_finger = finger
	_dragged = index
	_drag_start = _along_lane(point)
	_drag_range = _board.range_of(index)
	_is_dragging = false
	_was_blocked = false
	_views[index].stop_motion()
	_views[index].place_at(_board.positions[index])
	vehicle_touched.emit()


func _update_drag(point: Vector2) -> void:
	var distance: float = _along_lane(point) - _drag_start
	if absf(distance) > TAP_DISTANCE:
		_is_dragging = true
	if not _is_dragging:
		return
	var wanted: float = _board.positions[_dragged] + distance / CELL_SIZE
	var allowed: float = clampf(wanted, _drag_range.x, _drag_range.y)
	_views[_dragged].place_at(allowed)
	if absf(wanted - allowed) > 0.4 and is_equal_approx(allowed, _board.positions[_dragged]) and not _was_blocked:
		_was_blocked = true
		move_blocked.emit()


func _finish_drag(point: Vector2) -> void:
	_update_drag(point)
	var index: int = _dragged
	var from_position: int = _board.positions[index]
	var offset: float = _views[index].along() - from_position
	var to_position: int = from_position + roundi(offset)
	if to_position == from_position and absf(offset) >= FLICK_PART:
		to_position += int(signf(offset))
	_finger = NO_FINGER
	_dragged = BoardState.NO_VEHICLE
	var has_moved: bool = _is_dragging and _board.move(index, to_position)
	_views[index].slide_to(_board.positions[index], SNAP_SECONDS)
	if has_moved:
		move_finished.emit(index, from_position, to_position)


func _along_lane(point: Vector2) -> float:
	return point.x if _board.vehicles[_dragged].is_horizontal else point.y
