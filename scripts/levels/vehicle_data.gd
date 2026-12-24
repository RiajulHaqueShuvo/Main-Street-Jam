class_name VehicleData
extends RefCounted
## One vehicle as it stands at the start of a level.

var id: String = ""
var type: String = ""
var length: int = 0
var is_horizontal: bool = false
## The row of a horizontal vehicle, or the column of a vertical one. Never changes.
var lane: int = 0
## Its first cell along the lane: the leftmost column, or the topmost row.
var start: int = 0
