class_name VehicleCatalog
extends RefCounted
## The list of vehicle types. A type fixes the length and the picture.

const TARGET_TYPE: String = "target_car"
const LENGTHS: Dictionary[String, int] = {
	"target_car": 2,
	"car_blue": 2,
	"car_purple": 2,
	"car_white": 2,
	"car_pink": 2,
	"taxi": 2,
	"pickup": 2,
	"school_bus": 3,
	"delivery_truck": 3,
	"moving_truck": 3,
}


static func has_type(type: String) -> bool:
	return LENGTHS.has(type)


static func length_of(type: String) -> int:
	return LENGTHS.get(type, 0)


static func texture_of(type: String) -> Texture2D:
	return load("res://assets/vehicles/%s.png" % type) as Texture2D
