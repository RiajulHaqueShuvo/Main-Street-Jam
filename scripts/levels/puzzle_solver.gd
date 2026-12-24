class_name PuzzleSolver
extends RefCounted
## Finds a shortest solution with a breadth-first search: all boards one move
## away, then two moves away, and so on. The first win found is the shortest.
##
## For speed a board is packed into whole numbers. The 36 cells are the bits of
## a "mask", and the positions of all vehicles are packed into a "key", 3 bits each.


class Solution:
	var is_solvable: bool = false
	## Each move is (vehicle index, new position).
	var moves: Array[Vector2i] = []
	## How many different boards can be reached in fewer moves than the solution.
	var boards_considered: int = 0

	## Moves multiplied by the bits needed to tell those boards apart.
	func difficulty() -> float:
		return moves.size() * log(boards_considered + 1.0) / log(2.0)


static func solve(board: BoardState) -> Solution:
	var solution: Solution = Solution.new()
	var count: int = board.vehicles.size()
	var goal: int = BoardState.SIZE - board.vehicles[BoardState.TARGET].length
	var masks: Array[PackedInt64Array] = _build_masks(board)
	var start_key: int = 0
	for i: int in count:
		start_key |= board.positions[i] << (3 * i)
	if board.is_solved():
		solution.is_solvable = true
		return solution

	var came_from: Dictionary[int, int] = {start_key: -1}
	var layer: PackedInt64Array = [start_key]
	while not layer.is_empty():
		solution.boards_considered = came_from.size()
		var next_layer: PackedInt64Array = []
		for key: int in layer:
			var occupied: int = 0
			for i: int in count:
				occupied |= masks[i][(key >> (3 * i)) & 7]
			for i: int in count:
				var shift: int = 3 * i
				var own_masks: PackedInt64Array = masks[i]
				var here: int = (key >> shift) & 7
				var others: int = occupied & ~own_masks[here]
				var base: int = key & ~(7 << shift)
				var there: int = here - 1
				while there >= 0 and not (others & own_masks[there]):
					var new_key: int = base | (there << shift)
					if not came_from.has(new_key):
						came_from[new_key] = key
						next_layer.append(new_key)
					there -= 1
				there = here + 1
				while there < own_masks.size() and not (others & own_masks[there]):
					var new_key: int = base | (there << shift)
					if not came_from.has(new_key):
						came_from[new_key] = key
						if i == BoardState.TARGET and there == goal:
							solution.is_solvable = true
							solution.moves = _trace(came_from, new_key, count)
							return solution
						next_layer.append(new_key)
					there += 1
		layer = next_layer
	return solution


static func _build_masks(board: BoardState) -> Array[PackedInt64Array]:
	var all_masks: Array[PackedInt64Array] = []
	for vehicle: VehicleData in board.vehicles:
		var own: PackedInt64Array = []
		for first: int in BoardState.SIZE - vehicle.length + 1:
			var mask: int = 0
			for i: int in vehicle.length:
				var column: int = first + i if vehicle.is_horizontal else vehicle.lane
				var row: int = vehicle.lane if vehicle.is_horizontal else first + i
				mask |= 1 << (row * BoardState.SIZE + column)
			own.append(mask)
		all_masks.append(own)
	return all_masks


static func _trace(came_from: Dictionary[int, int], last_key: int, count: int) -> Array[Vector2i]:
	var moves: Array[Vector2i] = []
	var key: int = last_key
	while came_from[key] != -1:
		var previous: int = came_from[key]
		for i: int in count:
			var new_position: int = (key >> (3 * i)) & 7
			if new_position != (previous >> (3 * i)) & 7:
				moves.push_front(Vector2i(i, new_position))
		key = previous
	return moves
