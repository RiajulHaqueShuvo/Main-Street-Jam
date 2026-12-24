extends Node2D
## Draws the street, the 36 cells and the exit. It is drawn once, not every frame.

const CURB: Color = Color("fff8ea")
const STREET: Color = Color("56606c")
const CELL: Color = Color("626d7a")
const ARROW: Color = Color("ffd23f")
const EXIT_LANE_LENGTH: float = 3000.0  # Reaches the screen edge on any device.


func _draw() -> void:
	var cell: float = BoardView.CELL_SIZE
	var side: float = cell * BoardState.SIZE
	var exit_top: float = cell * BoardState.EXIT_ROW
	_draw_box(Rect2(-22, -22, side + 44, side + 44), CURB, 34)
	draw_rect(Rect2(side, exit_top - 14, EXIT_LANE_LENGTH, cell + 28), CURB)
	_draw_box(Rect2(-10, -10, side + 20, side + 20), STREET, 24)
	draw_rect(Rect2(side, exit_top - 2, EXIT_LANE_LENGTH, cell + 4), STREET)
	for row: int in BoardState.SIZE:
		for column: int in BoardState.SIZE:
			_draw_box(Rect2(column * cell + 5, row * cell + 5, cell - 10, cell - 10), CELL, 18)
	var tip: Vector2 = Vector2(side + 82, exit_top + cell / 2.0)
	draw_colored_polygon(PackedVector2Array([
		tip, tip + Vector2(-42, -44), tip + Vector2(-42, -20), tip + Vector2(-68, -20),
		tip + Vector2(-68, 20), tip + Vector2(-42, 20), tip + Vector2(-42, 44),
	]), ARROW)


func _draw_box(area: Rect2, color: Color, radius: int) -> void:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(radius)
	draw_style_box(box, area)
