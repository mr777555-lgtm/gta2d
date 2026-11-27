extends Node2D
class_name GroundDecal

var kind := "blood"
var color := Color(0.6, 0.05, 0.05, 0.7)
var life := 40.0
var max_life := 40.0


func setup(p_kind: String, p_color: Color) -> void:
	kind = p_kind
	color = p_color
	max_life = 40.0 if p_kind == "blood" else 18.0
	life = max_life


func _process(delta: float) -> void:
	life -= delta
	if life <= 0.0:
		queue_free()
	else:
		queue_redraw()


func _draw() -> void:
	var alpha: float = clampf(life / max_life, 0.0, 1.0)
	var c := Color(color.r, color.g, color.b, color.a * alpha)
	match kind:
		"blood":
			draw_circle(Vector2(-5, 2), 7, c)
			draw_circle(Vector2(4, -3), 5, c)
			draw_circle(Vector2(0, 8), 4, c)
		"skid":
			draw_line(Vector2(-16, 0), Vector2(16, 0), c, 4.0)
		"scorch":
			draw_circle(Vector2.ZERO, 22, Color(0.05, 0.05, 0.05, 0.6 * alpha))
			draw_circle(Vector2.ZERO, 12, Color(0.15, 0.12, 0.08, 0.7 * alpha))
