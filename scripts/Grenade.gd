extends Node2D
class_name Grenade

var velocity := Vector2.ZERO
var fuse := 1.3
var z := 0.0
var z_vel := 230.0
var game: Node


func _ready() -> void:
	game = get_tree().get_first_node_in_group("game")


func setup(direction: Vector2) -> void:
	velocity = direction.normalized() * 380.0


func _process(delta: float) -> void:
	position += velocity * delta
	velocity *= pow(0.35, delta)
	z += z_vel * delta
	z_vel -= 620.0 * delta
	if z < 0.0:
		z = 0.0
		z_vel = absf(z_vel) * 0.35
	fuse -= delta
	queue_redraw()
	if fuse <= 0.0:
		if game != null:
			game.explode_at(global_position, 135, 70, "player")
		queue_free()


func _draw() -> void:
	var draw_pos := Vector2(0, -z * 0.35)
	draw_circle(Vector2(0, 2), 7, Color(0.0, 0.0, 0.0, 0.3))
	draw_circle(draw_pos, 6, Color(0.25, 0.32, 0.20))
	draw_rect(Rect2(draw_pos + Vector2(-2, -8), Vector2(4, 4)), Color(0.95, 0.55, 0.15))
	if int(fuse * 10.0) % 2 == 0:
		draw_circle(draw_pos + Vector2(0, -10), 3, Color(1.0, 0.9, 0.3))
