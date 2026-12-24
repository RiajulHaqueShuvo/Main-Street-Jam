class_name BoardState
extends RefCounted
## The rules of the puzzle, without any picture or input.
## Everything that moves a vehicle must go through this class.

const SIZE: int = 6
const EXIT_ROW: int = 2
const TARGET: int = 0
const NO_VEHICLE: int = -1

var vehicles: Array[VehicleData] = []
## Current first cell of each vehicle along its lane.
var positions: PackedInt32Array = []


func _init(level: LevelData) -> void:
	vehicles = level.vehicles
	reset()


func reset() -> void:
	positions.resize(vehicles.size())
	for i: int in vehicles.size():
		positions[i] = vehicles[i].start


## A separate board with the same vehicles. Used by the solver's thread.
func duplicate_board() -> BoardState:
	var level: LevelData = LevelData.new()
	level.vehicles = vehicles
	var copy: BoardState = BoardState.new(level)
	copy.positions = positions.duplicate()
	return copy


func cells_of(index: int) -> Array[Vector2i]:
	var vehicle: VehicleData = vehicles[index]
	var cells: Array[Vector2i] = []
	for i: int in vehicle.length:
		cells.append(_cell(vehicle, positions[index] + i))
	return cells


func vehicle_at(cell: Vector2i) -> int:
	for i: int in vehicles.size():
		var vehicle: VehicleData = vehicles[i]
		var lane: int = cell.y if vehicle.is_horizontal else cell.x
		var along: int = cell.x if vehicle.is_horizontal else cell.y
		if lane == vehicle.lane and along >= positions[i] and along < positions[i] + vehicle.length:
			return i
	return NO_VEHICLE


## Lowest and highest position the vehicle can slide to. Every cell on the way
## is checked, so a vehicle can never jump over another one.
func range_of(index: int) -> Vector2i:
	var vehicle: VehicleData = vehicles[index]
	var lowest: int = positions[index]
	while lowest > 0 and vehicle_at(_cell(vehicle, lowest - 1)) == NO_VEHICLE:
		lowest -= 1
	var highest: int = positions[index]
	while highest + vehicle.length < SIZE and vehicle_at(_cell(vehicle, highest + vehicle.length)) == NO_VEHICLE:
		highest += 1
	return Vector2i(lowest, highest)


## Moves a vehicle if the rules allow it. Returns false and changes nothing if not.
func move(index: int, new_position: int) -> bool:
	if index < 0 or index >= vehicles.size() or new_position == positions[index]:
		return false
	var allowed: Vector2i = range_of(index)
	if new_position < allowed.x or new_position > allowed.y:
		return false
	positions[index] = new_position
	return true


func is_solved() -> bool:
	return positions[TARGET] + vehicles[TARGET].length == SIZE


static func _cell(vehicle: VehicleData, along: int) -> Vector2i:
	return Vector2i(along, vehicle.lane) if vehicle.is_horizontal else Vector2i(vehicle.lane, along)
