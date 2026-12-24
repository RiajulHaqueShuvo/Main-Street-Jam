class_name MoveHistory
extends RefCounted
## Remembers the moves of this attempt, so they can be undone.

## Each move is (vehicle index, old position, new position).
var _moves: Array[Vector3i] = []


func add(vehicle_index: int, from_position: int, to_position: int) -> void:
	_moves.append(Vector3i(vehicle_index, from_position, to_position))


func size() -> int:
	return _moves.size()


func clear() -> void:
	_moves.clear()


## Takes the last move back. Returns the vehicle index, or -1 when nothing was undone.
func undo_on(board: BoardState) -> int:
	if _moves.is_empty():
		return BoardState.NO_VEHICLE
	var last: Vector3i = _moves.pop_back()
	if not board.move(last.x, last.y):
		push_error("Undo failed. The move history does not match the board.")
		return BoardState.NO_VEHICLE
	return last.x
