extends Area2D
class_name Collectible

var index := 0
var game: Node
var bob := 0.0


func _ready() -> void:
	add_to_group("package")
	collision_layer = 32
	collision_mask = 2
	monitoring = true
	body_entered.connect(_on_body_entered)
	game = get_tree().get_first_node_in_group("game")


func _process(delta: float) -> void:
	bob += delta
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		game.on_package_collected(self)


func _draw() -> void:
	var y := sin(bob * 2.5) * 2.0
	draw_circle(Vector2(0, y), 14, Color(0.95, 0.75, 0.15, 0.18))
	draw_arc(Vector2(0, y), 14, 0.0, TAU, 20, Color(1.0, 0.85, 0.2), 2.0)
	draw_rect(Rect2(Vector2(-8, y - 6), Vector2(16, 12)), Color(0.55, 0.36, 0.16))
	draw_line(Vector2(-8, y - 1), Vector2(8, y - 1), Color(0.9, 0.75, 0.3), 2.0)
	draw_line(Vector2(0, y - 6), Vector2(0, y + 6), Color(0.9, 0.75, 0.3), 2.0)
