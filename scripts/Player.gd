extends CharacterBody2D
class_name Player

signal health_changed(value: int)
signal money_changed(value: int)
signal wanted_changed(value: int)
signal weapon_changed(name: String, ammo: int, reserve: int, index: int)
signal died

var max_health := 100
var health := 100
var armor := 0
var stamina := 100.0
var max_stamina := 100.0
var money := 500
var phone_open := false
var godmode := false
var cheat_buffer := ""
var wanted := 0
var in_car: Node2D = null
var near_shop: Node2D = null
var respawning := false
var recent_shot := 0.0
var muzzle_flash := 0.0

var weapons := [
	{"name": "مسدس", "mag": 12, "ammo": 12, "reserve": -1, "rate": 0.22, "damage": 14, "speed": 950, "pellets": 1, "spread": 0.02, "sound": "shot"},
	{"name": "رشاش", "mag": 30, "ammo": 30, "reserve": 120, "rate": 0.085, "damage": 8, "speed": 1100, "pellets": 1, "spread": 0.07, "sound": "smg"},
	{"name": "بندقية", "mag": 6, "ammo": 6, "reserve": 36, "rate": 0.75, "damage": 9, "speed": 820, "pellets": 6, "spread": 0.20, "sound": "shotgun"},
	{"name": "قناص", "mag": 5, "ammo": 5, "reserve": 20, "rate": 1.0, "damage": 65, "speed": 1500, "pellets": 1, "spread": 0.005, "sound": "sniper"},
	{"name": "قبضة", "mag": 0, "ammo": 0, "reserve": -1, "rate": 0.42, "damage": 22, "speed": 0, "pellets": 0, "spread": 0.0, "sound": "hit", "melee": true},
	{"name": "قنبلة", "mag": 5, "ammo": 5, "reserve": 12, "rate": 1.0, "damage": 0, "speed": 0, "pellets": 0, "spread": 0.0, "sound": "ui", "grenade": true}
]
var weapon_index := 0
var rifle_unlocked := false

var cooldown := 0.0
var aim_angle := 0.0
var game: Node2D


func _ready() -> void:
	add_to_group("player")
	collision_layer = 2
	collision_mask = 1 | 4 | 8 | 16
	var col := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 14
	col.shape = circle
	add_child(col)
	game = get_tree().get_first_node_in_group("game")
	_emit_stats()


func _process(delta: float) -> void:
	cooldown -= delta
	recent_shot = maxf(0.0, recent_shot - delta)
	muzzle_flash = maxf(0.0, muzzle_flash - delta * 8.0)

	var anchor := global_position
	if in_car != null:
		anchor = in_car.global_position
	aim_angle = (get_global_mouse_position() - anchor).angle()
	rotation = aim_angle
	visible = in_car == null and not respawning

	if not respawning and not phone_open and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and cooldown <= 0.0:
		shoot()


func _physics_process(delta: float) -> void:
	if respawning or in_car != null:
		velocity = Vector2.ZERO
		return
	var dir := Vector2(
		int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A)),
		int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))
	)
	if dir.length() > 0.0:
		dir = dir.normalized()
	var wants_sprint := Input.is_key_pressed(KEY_SHIFT) and dir.length() > 0.0 and stamina > 0.0
	if wants_sprint:
		stamina = maxf(0.0, stamina - 24.0 * delta)
	else:
		stamina = minf(max_stamina, stamina + 16.0 * delta)
	velocity = dir * (265.0 if wants_sprint else 180.0)
	move_and_slide()
	global_position = game.city.clamp_to_world(global_position)


func _unhandled_input(event: InputEvent) -> void:
	if respawning:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_A and event.keycode <= KEY_Z:
			cheat_buffer += char(event.keycode).to_lower()
			if cheat_buffer.length() > 14:
				cheat_buffer = cheat_buffer.substr(cheat_buffer.length() - 14)
			_check_cheats()
		match event.keycode:
			KEY_E:
				if near_shop != null and is_instance_valid(near_shop):
					near_shop.interact(self)
				else:
					try_vehicle()
			KEY_1:
				switch_weapon(0)
			KEY_2:
				switch_weapon(1)
			KEY_3:
				switch_weapon(2)
			KEY_4:
				switch_weapon(3)
			KEY_5:
				switch_weapon(4)
			KEY_6:
				switch_weapon(5)
			KEY_R:
				reload()
			KEY_K:
				game.save_game()
			KEY_L:
				game.load_game()
			KEY_M:
				game.audio.toggle_music()
			KEY_Q:
				if in_car != null:
					game.audio.next_station()
			KEY_P:
				game.phone.toggle()
			KEY_H:
				game.audio.play("ui", -6.0, 0.6)
			KEY_G:
				game.l10n.toggle()


func _check_cheats() -> void:
	if cheat_buffer.ends_with("money"):
		add_money(10000)
		game.hud.toast("CHEAT: +10000$")
		cheat_buffer = ""
	elif cheat_buffer.ends_with("heal"):
		health = max_health
		armor = 100
		stamina = max_stamina
		game.hud.toast(game.l10n.t("CHEAT: صحة كاملة"))
		cheat_buffer = ""
	elif cheat_buffer.ends_with("wanted"):
		set_wanted(5)
		cheat_buffer = ""
	elif cheat_buffer.ends_with("god"):
		godmode = not godmode
		game.hud.toast(game.l10n.t("CHEAT: وضع الإله ") + game.l10n.t("مفعل" if godmode else "مغلق"))
		cheat_buffer = ""
	elif cheat_buffer.ends_with("cars"):
		game.spawn_cheat_car(global_position)
		cheat_buffer = ""


func _emit_stats() -> void:
	health_changed.emit(health)
	money_changed.emit(money)
	wanted_changed.emit(wanted)
	var w: Dictionary = weapons[weapon_index]
	weapon_changed.emit(w["name"], w["ammo"], w["reserve"], weapon_index)


func switch_weapon(index: int) -> void:
	if index < 0 or index >= weapons.size():
		return
	if index == 3 and not rifle_unlocked:
		game.hud.toast(game.l10n.t("القناص مقفول — اشترِه من محل الأسلحة"))
		game.audio.play("ui", 0.0, 0.7)
		return
	weapon_index = index
	cooldown = 0.15
	game.audio.play("ui", -6.0, 1.2)
	_emit_stats()


func reload() -> void:
	var w: Dictionary = weapons[weapon_index]
	if w["reserve"] == -1 or w["reserve"] <= 0:
		return
	var need: int = w["mag"] - w["ammo"]
	var take: int = mini(need, w["reserve"])
	if take <= 0:
		return
	w["ammo"] = w["ammo"] + take
	w["reserve"] = w["reserve"] - take
	game.audio.play("reload", -6.0)
	_emit_stats()


func shoot() -> void:
	var w: Dictionary = weapons[weapon_index]
	if w.has("melee") and w["melee"]:
		_melee_attack(w)
		return
	if w["ammo"] <= 0:
		reload()
		return
	w["ammo"] = w["ammo"] - 1
	cooldown = w["rate"]
	recent_shot = 4.0
	muzzle_flash = 1.0
	var dir := Vector2.RIGHT.rotated(aim_angle)
	var origin := global_position + dir * 24.0
	if w.has("grenade") and w["grenade"]:
		var grenade := Grenade.new()
		grenade.setup(dir)
		grenade.global_position = origin
		game.add_child(grenade)
		game.audio.play("ui", -6.0, 0.7)
		_emit_stats()
		return
	var ignore: Node2D = in_car if in_car != null else self
	var pellets: int = w["pellets"]
	for _i in pellets:
		var spread := randf_range(-w["spread"], w["spread"])
		game.spawn_bullet(origin, dir.rotated(spread), "player", ignore, w["damage"], w["speed"])
	game.audio.play_at(w["sound"], origin, -5.0, randf_range(0.92, 1.08))
	game.report_crime(global_position)
	game.add_shake(2.0 if pellets == 1 else 4.0)
	game.stats.add_xp(1)
	_emit_stats()


func _melee_attack(w: Dictionary) -> void:
	cooldown = w["rate"]
	var dir := Vector2.RIGHT.rotated(aim_angle)
	var best: Node2D = null
	var best_dist := 62.0
	for node in get_tree().get_nodes_in_group("ped"):
		var ped := node as Node2D
		if ped == null or not is_instance_valid(ped):
			continue
		var to := ped.global_position - global_position
		var d := to.length()
		if d < best_dist and to.normalized().dot(dir) > 0.1:
			best = ped
			best_dist = d
	if best != null and best.has_method("take_damage"):
		best.take_damage(w["damage"], self)
		game.show_damage(best.global_position, str(w["damage"]), Color(1.0, 0.8, 0.3))
		game.stats.add_xp(3)
		game.audio.play("hit", -4.0)
	else:
		game.audio.play("ui", -10.0, 0.6)


func try_vehicle() -> void:
	if in_car != null:
		var current: Node2D = in_car
		current.exit(self)
		in_car = null
		return
	var best: Node2D = null
	var best_dist := 85.0
	for c in game.cars:
		if not is_instance_valid(c):
			continue
		var d := global_position.distance_to(c.global_position)
		if d < best_dist:
			best = c
			best_dist = d
	if best != null:
		best.enter(self)
		in_car = best
		game.audio.play("ui", -8.0)


func take_damage(amount: int, _from: Node2D) -> void:
	if respawning or godmode:
		return
	var left := amount
	if armor > 0:
		var absorbed := mini(armor, left)
		armor -= absorbed
		left -= absorbed
	health = maxi(0, health - left)
	health_changed.emit(health)
	game.audio.play_at("hurt", global_position, -6.0)
	if health <= 0:
		die()


func die() -> void:
	if respawning:
		return
	respawning = true
	if in_car != null and is_instance_valid(in_car):
		in_car.exit(self)
		in_car = null
	died.emit()


func respawn() -> void:
	health = max_health
	armor = 0
	stamina = max_stamina
	set_wanted(0)
	global_position = game.respawn_point()
	velocity = Vector2.ZERO
	recent_shot = 0.0
	respawning = false
	_emit_stats()


func add_money(amount: int) -> void:
	money = maxi(0, money + amount)
	money_changed.emit(money)


func heal(amount: int) -> void:
	health = mini(max_health, health + amount)
	health_changed.emit(health)


func add_armor(amount: int) -> void:
	armor = mini(100, armor + amount)


func add_ammo(amount: int) -> void:
	for w in weapons:
		if w["reserve"] >= 0:
			w["reserve"] += amount
	_emit_stats()


func unlock_rifle() -> void:
	rifle_unlocked = true
	game.hud.toast(game.l10n.t("انفتح القناص! اضغط 4"))


func set_wanted(value: int) -> void:
	wanted = clampi(value, 0, 5)
	wanted_changed.emit(wanted)


func _draw() -> void:
	draw_circle(Vector2(-3, 4), 15, Color(0.0, 0.0, 0.0, 0.25))
	draw_circle(Vector2(4, 0), 14, Color(0.85, 0.55, 0.35))
	draw_circle(Vector2(11, 0), 7, Color(0.96, 0.78, 0.58))
	draw_rect(Rect2(Vector2(10, -3), Vector2(24, 6)), Color(0.12, 0.12, 0.14))
	if muzzle_flash > 0.0:
		draw_circle(Vector2(36, 0), 7.0 * muzzle_flash, Color(1.0, 0.85, 0.3, 0.8 * muzzle_flash))
