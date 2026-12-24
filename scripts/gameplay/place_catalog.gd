class_name PlaceCatalog
extends RefCounted
## The six places of the town. Each one is used for five levels.

const LEVELS_PER_PLACE: int = 5
const NAMES: Array[String] = [
	"Diner Corner", "Farmers Market", "Town Square", "Fall Festival", "Winter Lights", "Parade Day",
]
const _PICTURES: Array[String] = ["diner", "market", "square", "fall", "winter", "parade"]
const _SKIES: Array[Color] = [
	Color("a9dcf2"), Color("bfe6e4"), Color("a9d3f5"), Color("fbd9a5"), Color("b9c9e8"), Color("9fd8f7"),
]
const _GROUNDS: Array[Color] = [
	Color("e9dcc3"), Color("e3dcb8"), Color("e6dfd0"), Color("e2c79a"), Color("eef3f8"), Color("ecdcc6"),
]


static func place_of(level_number: int) -> int:
	return clampi(floori((level_number - 1) / float(LEVELS_PER_PLACE)), 0, NAMES.size() - 1)


static func picture_of(place: int) -> Texture2D:
	return load("res://assets/backgrounds/%s.png" % _PICTURES[place]) as Texture2D


static func sky_of(place: int) -> Color:
	return _SKIES[place]


static func ground_of(place: int) -> Color:
	return _GROUNDS[place]
