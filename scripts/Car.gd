extends CharacterBody2D
class_name Car

signal died(car: Node2D)

var driver := "traffic"
var player: Node2D = null
var color := Color(0.7, 0.2, 0.2)
var speed := 0.0
var max_speed := 190.0
var accel := 320.0
var brake := 500.0
var turn_speed := 2.6
var health := 100
var owned := false
var kind := "car"
var is_taxi := false
var z := 0.0
var z_vel := 0.0
var air_time := 0.0
var target := Vector2.ZERO
var cell := Vector2i.ZERO
var next_cell := Vector2i.ZERO
var dir := Vector2.RIGHT
var shoot_timer := 0.0
var siren_timer := 0.0
var blink := 0.0
var game: Node2D
var city: Node2D
var engine_player: AudioStreamPlayer2D


func setup(is_police: bool, p_kind: String = "car") -> void:
	kind = "police" if is_police else p_kind
	if is_police:
		driver = "police"
		color = Color(0.10, 0.13, 0.19)
		max_speed = 340.0
		accel = 420.0
	else:
		driver = "traffic"
		max_speed = randf_range(150.0, 215.0)
		var palette := [
			Color(0.68, 0.22, 0.20), Color(0.22, 0.42, 0.70),
			Color(0.78, 0.72, 0.25), Color(0.30, 0.60, 0.38),
			Color(0.55, 0.55, 0.58), Color(0.72, 0.42, 0.20)
		]
		color = palette[randi_range(0, palette.size() - 1)]
		match kind:
			"taxi":
				color = Color(0.95, 0.75, 0.12)
				max_speed = 190.0
				is_taxi = true
			"bike":
				color = Color(0.20, 0.22, 0.25)
				max_speed = 250.0
				accel = 460.0
				turn_speed = 3.4
			"truck":
				color = Color(0.45, 0.48, 0.50)
				max_speed = 155.0
				accel = 210.0
			"ambulance":
				color = Color(0.92, 0.94, 0.95)
				max_speed = 230.0


func _ready() -> void:
	add_to_group("car")
	collision_layer = 4
	collision_mask = 1 | 2 | 4 | 8 | 16
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	if kind == "bike":
		rect.size = Vector2(30, 12)
	elif kind == "truck":
		rect.size = Vector2(64, 26)
	else:
		rect.size = Vector2(46, 24)
	col.shape = rect
	add_child(col)
	game = get_tree().get_first_node_in_group("game")
	city = game.city
	cell = city.nearest_intersection(global_position)
	_pick_next_cell()
	if game.audio != null:
		engine_player = AudioStreamPlayer2D.new()
		engine_player.stream = game.audio.engine_stream()
		engine_player.volume_db = -22.0
		add_child(engine_player)


func _physics_process(delta: float) -> void:
	blink += delta
	if air_time > 0.0:
		z += z_vel * delta
		z_vel -= 900.0 * delta
		air_time -= delta
		if z <= 0.0:
			z = 0.0
			z_vel = 0.0
			air_time = 0.0
			game.add_shake(4.0)
	if driver == "player":
		_drive_player(delta)
		if player != null and is_instance_valid(player):
			player.global_position = global_position
		if engine_player != null:
			if not engine_player.playing:
				engine_player.play()
			engine_player.pitch_scale = 0.8 + clampf(absf(speed) / max_speed, 0.0, 1.0) * 1.4
			engine_player.volume_db = -24.0 + clampf(absf(speed) / max_speed, 0.0, 1.0) * 12.0
	else:
		if engine_player != null and engine_player.playing:
			engine_player.stop()
		if driver == "police":
			_drive_police(delta)
		else:
			_drive_traffic(delta)
	global_position = city.clamp_to_world(global_position)


func _drive_player(delta: float) -> void:
	var throttle := 0.0
	if Input.is_key_pressed(KEY_W):
		throttle += 1.0
	if Input.is_key_pressed(KEY_S):
		throttle -= 1.0
	var steer := 0.0
	if Input.is_key_pressed(KEY_A):
		steer -= 1.0
	if Input.is_key_pressed(KEY_D):
		steer += 1.0
	var handbrake := Input.is_key_pressed(KEY_SPACE)

	if throttle != 0.0:
		speed += throttle * accel * delta
	else:
		var slow := brake if handbrake else 140.0
		speed = move_toward(speed, 0.0, slow * delta)
	speed = clampf(speed, -max_speed * 0.45, max_speed)
	if handbrake:
		speed *= 0.98

	rotation += steer * turn_speed * delta * clampf(absf(speed) / 120.0, 0.0, 1.0) * signf(speed)
	velocity = Vector2.RIGHT.rotated(rotation) * speed
	move_and_slide()
	if get_slide_collision_count() > 0:
		speed *= 0.6
	game.stats.add_distance(absf(speed) * delta * 0.12)
	if handbrake and absf(speed) > 120.0 and randf() < 0.35:
		game.add_skid(global_position - Vector2.RIGHT.rotated(rotation) * 18.0, rotation)


func _drive_traffic(delta: float) -> void:
	if global_position.distance_to(target) < 45.0:
		cell = next_cell
		_pick_next_cell()
	var desired := (target - global_position).angle()
	var diff := angle_difference(desired, rotation)
	var steer := clampf(diff / 0.6, -1.0, 1.0)
	speed = move_toward(speed, max_speed, accel * delta)
	rotation += steer * turn_speed * delta * clampf(absf(speed) / 120.0, 0.3, 1.0)
	velocity = Vector2.RIGHT.rotated(rotation) * speed
	move_and_slide()
	if get_slide_collision_count() > 0:
		speed *= 0.5
		cell = city.nearest_intersection(global_position)
		_pick_next_cell()


func _drive_police(delta: float) -> void:
	var p: Node2D = game.player
	if p == null or p.wanted <= 0:
		speed = move_toward(speed, 0.0, accel * delta)
		velocity = Vector2.RIGHT.rotated(rotation) * speed
		move_and_slide()
		return
	var to_player := p.global_position - global_position
	var dist := to_player.length()
	var wanted_speed := 70.0 if dist < 220.0 else max_speed
	speed = move_toward(speed, wanted_speed, accel * delta)
	var steer := clampf(angle_difference(to_player.angle(), rotation) / 0.6, -1.0, 1.0)
	rotation += steer * turn_speed * delta
	velocity = Vector2.RIGHT.rotated(rotation) * speed
	move_and_slide()
	if get_slide_collision_count() > 0:
		speed *= 0.7
		for i in get_slide_collision_count():
			var body := get_slide_collision(i).get_collider() as Node2D
			if body != null and body.is_in_group("player"):
				game.on_arrest()
				return

	shoot_timer -= delta
	if shoot_timer <= 0.0 and dist < 520.0:
		shoot_timer = 0.85
		var d := to_player.normalized().rotated(randf_range(-0.12, 0.12))
		var origin := global_position + Vector2.RIGHT.rotated(rotation) * 26.0
		game.spawn_bullet(origin, d, "enemy", self, 7, 700.0)
	siren_timer -= delta
	if siren_timer <= 0.0:
		siren_timer = 1.5
		game.audio.play_at("siren", global_position, -16.0)


func _pick_next_cell() -> void:
	var back := Vector2i.ZERO
	if absf(dir.x) > 0.5:
		back.x = -int(signf(dir.x))
	else:
		back.y = -int(signf(dir.y))
	var options := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	options.shuffle()
	var chosen: Vector2i = options[0]
	for o in options:
		if o != back and city.is_valid_cell(cell + o):
			chosen = o
			break
	if not city.is_valid_cell(cell + chosen):
		chosen = back
	if not city.is_valid_cell(cell + chosen):
		chosen = Vector2i(1, 0)
	dir = Vector2(chosen.x, chosen.y).normalized()
	next_cell = cell + chosen
	target = city.intersection_point(next_cell, dir)


func enter(p: Node2D) -> void:
	driver = "player"
	player = p
	speed = 0.0
	p.in_car = self
	game.hud.set_prompt("")


func exit(p: Node2D) -> void:
	p.in_car = null
	p.global_position = global_position + Vector2.UP.rotated(rotation) * 38.0
	player = null
	driver = "traffic"
	cell = city.nearest_intersection(global_position)
	dir = Vector2.RIGHT.rotated(rotation)
	if absf(dir.x) >= absf(dir.y):
		dir = Vector2(signf(dir.x), 0.0)
	else:
		dir = Vector2(0.0, signf(dir.y))
	var chosen := Vector2i(int(dir.x), int(dir.y))
	if not city.is_valid_cell(cell + chosen):
		chosen = Vector2i(0, int(signf(dir.y))) if absf(dir.y) > 0.0 else Vector2i(int(signf(dir.x)), 0)
	if not city.is_valid_cell(cell + chosen):
		chosen = Vector2i(1, 0)
	next_cell = cell + chosen
	target = city.intersection_point(next_cell, dir)


func take_damage(amount: int, _from: Node2D) -> void:
	health -= amount
	if health <= 0:
		if player != null and is_instance_valid(player):
			player.in_car = null
			player.take_damage(20, self)
		game.audio.play_at("explode", global_position, -4.0)
		game.add_shake(10.0)
		died.emit(self)
		queue_free()


func launch() -> void:
	air_time = 0.85
	z_vel = 280.0


func _draw() -> void:
	var dp := Vector2(0, -z * 0.35)
	if health < 70:
		var smoke := (70 - health) / 70.0
		for i in 3:
			draw_circle(dp + Vector2(-10 + i * 11, -4 + sin(blink * 6.0 + i) * 3), 6 + i * 2, Color(0.12, 0.12, 0.13, 0.22 * smoke))
	draw_circle(Vector2(-3 + z * 0.05, 4 + z * 0.18), 15, Color(0.0, 0.0, 0.0, 0.22))
	var length := 46.0
	var height := 24.0
	if kind == "bike":
		length = 30.0
		height = 12.0
	elif kind == "truck":
		length = 64.0
		height = 26.0
	draw_rect(Rect2(dp + Vector2(-length * 0.5, -height * 0.5), Vector2(length, height)), color)
	draw_rect(Rect2(dp + Vector2(-length * 0.12, -height * 0.42), Vector2(length * 0.34, height * 0.84)), Color(0.10, 0.15, 0.20, 0.9))
	draw_rect(Rect2(dp + Vector2(length * 0.41, -height * 0.38), Vector2(4, 5)), Color(1.0, 0.95, 0.6))
	draw_rect(Rect2(dp + Vector2(length * 0.41, height * 0.18), Vector2(4, 5)), Color(1.0, 0.3, 0.2))
	draw_rect(Rect2(dp + Vector2(-length * 0.5, -height * 0.38), Vector2(4, 5)), Color(0.8, 0.1, 0.1))
	draw_rect(Rect2(dp + Vector2(-length * 0.5, height * 0.18), Vector2(4, 5)), Color(0.8, 0.1, 0.1))
	if kind == "taxi":
		draw_rect(Rect2(dp + Vector2(-9, -height * 0.5 - 7), Vector2(18, 6)), Color(1.0, 0.95, 0.7))
	elif kind == "ambulance":
		draw_rect(Rect2(dp + Vector2(-3, -height * 0.5 - 6), Vector2(6, 14)), Color(0.9, 0.1, 0.1))
		draw_rect(Rect2(dp + Vector2(-7, -height * 0.5 - 2), Vector2(14, 6)), Color(0.9, 0.1, 0.1))
	elif kind == "bike":
		draw_circle(dp + Vector2(-2, 0), 7, Color(0.9, 0.6, 0.4))
	else:
		draw_rect(Rect2(dp + Vector2(-length * 0.36, -height * 0.5 - 4), Vector2(11, 4)), Color(0.05, 0.05, 0.05))
		draw_rect(Rect2(dp + Vector2(length * 0.14, -height * 0.5 - 4), Vector2(11, 4)), Color(0.05, 0.05, 0.05))
		draw_rect(Rect2(dp + Vector2(-length * 0.36, height * 0.5), Vector2(11, 4)), Color(0.05, 0.05, 0.05))
		draw_rect(Rect2(dp + Vector2(length * 0.14, height * 0.5), Vector2(11, 4)), Color(0.05, 0.05, 0.05))
	if driver == "police":
		var c := Color(0.2, 0.3, 1.0) if int(blink * 6.0) % 2 == 0 else Color(1.0, 0.15, 0.15)
		draw_rect(Rect2(dp + Vector2(-4, -height * 0.5 - 6), Vector2(8, 4)), c)
	if owned:
		draw_rect(Rect2(dp + Vector2(-8, -height * 0.5 - 4), Vector2(16, 3)), Color(0.95, 0.8, 0.2))
	if game != null and game.night_factor > 0.35:
		var alpha: float = (float(game.night_factor) - 0.35) * 0.22
		var cone := PackedVector2Array([
			dp + Vector2(length * 0.5, -8), dp + Vector2(180, -55),
			dp + Vector2(180, 55), dp + Vector2(length * 0.5, 8)
		])
		draw_colored_polygon(cone, Color(1.0, 0.95, 0.7, alpha))
