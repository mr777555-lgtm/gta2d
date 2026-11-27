extends Node2D
class_name FloatingText

var text := ""
var color := Color.WHITE
var life := 1.1
var game: Node


func setup(p_text: String, p_color: Color) -> void:
	text = p_text
	color = p_color


func _ready() -> void:
	game = get_tree().get_first_node_in_group("game")


func _process(delta: float) -> void:
	position.y -= 34.0 * delta
	life -= delta
	if life <= 0.0:
		queue_free()
	else:
		queue_redraw()


func _draw() -> void:
	if game == null or game.hud == null:
		return
	var a: float = clampf(life / 1.1, 0.0, 1.0)
	var c := Color(color.r, color.g, color.b, a)
	draw_string(game.hud.font, Vector2.ZERO, text, HORIZONTAL_ALIGNMENT_CENTER, -1, 18, c)
