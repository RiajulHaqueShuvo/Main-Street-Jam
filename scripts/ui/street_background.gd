class_name StreetBackground
extends Control
## Draws the sky, a row of shops and the sidewalk. Used by every screen.

const PICTURE_SIZE: Vector2 = Vector2(1080, 460)
const TILE: float = 120.0

var _place: int = 0
var _sidewalk_top: float = 606.0
var _zoom: float = 1.0
var _picture: Texture2D


func _ready() -> void:
	set_place(0)


func set_place(place: int) -> void:
	_place = place
	_picture = PlaceCatalog.picture_of(place)
	queue_redraw()


## sidewalk_top is where the shops touch the ground.
func set_street(sidewalk_top: float, zoom: float) -> void:
	_sidewalk_top = sidewalk_top
	_zoom = zoom
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), PlaceCatalog.sky_of(_place))
	for cloud: Vector2 in [Vector2(0.16, 0.40), Vector2(0.80, 0.47)]:
		_draw_cloud(Vector2(size.x * cloud.x, _sidewalk_top * cloud.y))
	var ground: Color = PlaceCatalog.ground_of(_place)
	draw_rect(Rect2(0, _sidewalk_top, size.x, size.y - _sidewalk_top), ground)
	var line: Color = ground.darkened(0.08)
	var y: float = _sidewalk_top
	while y < size.y:
		draw_rect(Rect2(0, y, size.x, 3), line)
		y += TILE * 0.65
	var x: float = fmod(size.x / 2.0, TILE)
	while x < size.x:
		draw_rect(Rect2(x, _sidewalk_top, 3, size.y - _sidewalk_top), line)
		x += TILE
	# On a wide tablet the shops repeat to the left and right.
	var picture_size: Vector2 = PICTURE_SIZE * _zoom
	var copies: int = ceili(maxf(0.0, size.x - picture_size.x) / 2.0 / picture_size.x)
	for i: int in range(-copies, copies + 1):
		var left: float = (size.x - picture_size.x) / 2.0 + i * picture_size.x
		draw_texture_rect(_picture, Rect2(Vector2(left, _sidewalk_top - picture_size.y), picture_size), false)


func _draw_cloud(center: Vector2) -> void:
	var color: Color = PlaceCatalog.sky_of(_place).lerp(Color.WHITE, 0.75)
	draw_circle(center + Vector2(-48, 6), 32, color)
	draw_circle(center, 44, color)
	draw_circle(center + Vector2(50, 8), 30, color)
