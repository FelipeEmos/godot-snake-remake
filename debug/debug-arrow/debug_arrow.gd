@tool
extends Node2D
class_name DebugArrow

@export var vector: Vector2 = Vector2i.DOWN:
	set(value):
		vector = value
		queue_redraw()

@export var color: Color = Color.CYAN:
	set(value):
		color = value
		queue_redraw()

@export var stroke_width: float = 1.0:
	set(value):
		stroke_width = value
		queue_redraw()


func _draw():
	if vector == Vector2.ZERO:
		return
	draw_arrow()


func draw_arrow():
	var arrow_head_size = 3.0

	var stroke_final_width = clampf(stroke_width * vector.length(), 0.5, 2.0)

	var start = Vector2.ZERO
	var end = vector

	draw_line(start, end, color, stroke_final_width)

	var angle = vector.angle()
	var left_point = end + Vector2.RIGHT.rotated(angle + PI * 0.7) * arrow_head_size
	var right_point = end + Vector2.RIGHT.rotated(angle - PI * 0.7) * arrow_head_size

	draw_line(end, left_point, color, stroke_final_width / 2)
	draw_line(end, right_point, color, stroke_final_width / 2)
