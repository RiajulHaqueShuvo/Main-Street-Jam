class_name SafeAreaContainer
extends MarginContainer
## Keeps its children away from camera cutouts and gesture bars.
## Put all buttons and text of a screen inside one of these.

## Space kept free on every side, even on a phone without a cutout.
@export var base_margin: int = 40


func _ready() -> void:
	get_viewport().size_changed.connect(_update_margins)
	_update_margins()


func _update_margins() -> void:
	var insets: Vector4 = Vector4.ZERO
	# On a PC the safe area describes the whole monitor, not our window.
	if OS.has_feature("mobile"):
		insets = calculate_insets(
			DisplayServer.get_display_safe_area(),
			DisplayServer.window_get_size(),
			get_viewport_rect().size
		)
	add_theme_constant_override("margin_left", base_margin + ceili(insets.x))
	add_theme_constant_override("margin_top", base_margin + ceili(insets.y))
	add_theme_constant_override("margin_right", base_margin + ceili(insets.z))
	add_theme_constant_override("margin_bottom", base_margin + ceili(insets.w))


## Returns the unsafe space as (left, top, right, bottom) in game units.
## The phone reports real pixels, while our layout uses a base of 1080 x 1920.
static func calculate_insets(safe_area: Rect2i, window_size: Vector2i, view_size: Vector2) -> Vector4:
	if window_size.x <= 0 or window_size.y <= 0 or safe_area.size.x <= 0 or safe_area.size.y <= 0:
		return Vector4.ZERO
	var unit: Vector2 = view_size / Vector2(window_size)
	return Vector4(
		maxf(0.0, safe_area.position.x * unit.x),
		maxf(0.0, safe_area.position.y * unit.y),
		maxf(0.0, (window_size.x - safe_area.end.x) * unit.x),
		maxf(0.0, (window_size.y - safe_area.end.y) * unit.y)
	)
