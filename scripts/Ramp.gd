extends Area2D
class_name Ramp

var game: Node


func _ready() -> void:
	add_to_group("ramp")
	collision_layer = 32
	collision_mask = 4
	monitoring = true
	body_entered.connect(_on_body_entered)
	game = get_tree().get_first_node_in_group("game")


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("car") and body.driver == "player" and absf(body.speed) > 140.0:
		body.launch()
		game.on_stunt(body)


func _draw() -> void:
	var tri := PackedVector2Array([Vector2(20, -12), Vector2(20, 12), Vector2(-20, 8), Vector2(-20, -8)])
	draw_colored_polygon(tri, Color(0.45, 0.45, 0.48))
	draw_line(Vector2(-20, -8), Vector2(20, -12), Color(1.0, 0.8, 0.2), 2.0)
	draw_line(Vector2(-20, 8), Vector2(20, 12), Color(1.0, 0.8, 0.2), 2.0)
