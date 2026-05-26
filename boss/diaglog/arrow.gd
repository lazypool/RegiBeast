class_name DialogBubbleArrow extends Control

@export var fill_color: Color = Color.WHITE
@export var stroke_color: Color = Color.WHITE
@export var stroke_width: float = 0.2

func _draw():
	var points = PackedVector2Array([
		Vector2(size.x, size.y * 0.5),
		Vector2(size.x * 0.5, size.y),
		Vector2(size.x * 1.8, size.y * 1.2)
	])
	draw_polygon(points, [fill_color])
	draw_line(points[0], points[1], stroke_color, stroke_width)
	draw_line(points[1], points[2], stroke_color, stroke_width)
	draw_line(points[2], points[0], stroke_color, stroke_width)
