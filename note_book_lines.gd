extends Control

func _draw()-> void:
	var y:= 28.0
	while y < size.y:
		draw_line(Vector2(0,y), Vector2(size.x, y), Color(0.35, 0.25, 0.15, 0.18,), 1.0)
		y += 28.0
