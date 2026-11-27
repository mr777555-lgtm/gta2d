extends CharacterBody2D
class_name Ped

signal died(ped: Node2D)

var hostile := false
var health := 30
var speed := 72.0
var target := Vector2.ZERO
var shoot_timer := 0.0
var color := Color(0.7, 0.7, 0.8)
var gang_color := Color(0.7, 0.7, 0.8)
var game: Node2D
var city: Node2D


func _ready() -> void:
	add_to_group("ped")
	collision_layer = 8
	collision_mask = 1 | 2 | 4 | 8
	var col := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 10
	col.shape = circle
	add_child(col)
	game = get_tree().get_first_node_in_group("game")
	city = game.city
	target = city.random_sidewalk_point()
	if hostile:
		color = Color(0.85, 0.25, 0.22)
		speed = 95.0
	else:
		color = gang_color


func _physics_process(delta: float) -> void:
	color = Color(0.85, 0.25, 0.22) if hostile else gang_color
	var p: Node2D = game.player
	if p == null:
		return
	var to_player := p.global_position - global_position
	var dist := to_player.length()

	if hostile:
		target = p.global_position
		shoot_timer -= delta
		if shoot_timer <= 0.0 and dist < 420.0:
			shoot_timer = 1.1
			var d := to_player.normalized().rotated(randf_range(-0.1, 0.1))
			game.spawn_bullet(global_position + d * 16.0, d, "enemy", self, 6, 620.0)
	elif p.wanted > 0 or p.recent_shot > 0.0:
		if dist < 320.0:
			target = global_position - to_player.normalized() * 240.0
			speed = 120.0
		else:
			speed = 72.0

	if global_position.distance_to(target) < 22.0:
		target = city.random_sidewalk_point()
		speed = 72.0 if not hostile else 95.0

	var dir := target - global_position
	if dir.length() > 0.0:
		dir = dir.normalized()
		rotation = dir.angle()
	velocity = dir * speed
	move_and_slide()
	global_position = city.clamp_to_world(global_position)


func take_damage(amount: int, _from: Node2D) -> void:
	health -= amount
	game.audio.play_at("hit", global_position, -10.0)
	if health <= 0:
		game.audio.play_at("hurt", global_position, -8.0)
		game.add_decal("blood", global_position)
		game.show_damage(global_position, "✕", Color(1.0, 0.3, 0.3))
		died.emit(self)
		game.on_ped_died(self)
		queue_free()


func _draw() -> void:
	draw_circle(Vector2(0, 3), 10, color)
	draw_circle(Vector2(4, 0), 6, Color(0.94, 0.76, 0.58))
	draw_rect(Rect2(Vector2(6, -2), Vector2(14, 4)), Color(0.15, 0.15, 0.17))
