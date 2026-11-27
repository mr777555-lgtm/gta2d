extends Node2D
class_name Marker

var target := Vector2.ZERO
var active := false
var color := Color(1.0, 0.85, 0.1)


func _process(_delta: float) -> void:
	if active:
		queue_redraw()


func _draw() -> void:
	if not active:
		return
	var t := Time.get_ticks_msec() * 0.001
	var pulse := 1.0 + sin(t * 4.0) * 0.12
	draw_circle(target, 36.0 * pulse, Color(color.r, color.g, color.b, 0.18))
	draw_arc(target, 36.0 * pulse, 0.0, TAU, 32, color, 3.0)
	draw_circle(target, 6.0, color)
