class_name LevelData
extends RefCounted
## A checked level, ready to play. The target car is always vehicles[0].

var id: int = 0
var optimal_moves: int = 0
var difficulty: float = 0.0
var neighbor_line: String = ""
var vehicles: Array[VehicleData] = []
