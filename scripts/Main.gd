extends Node2D
class_name Main

const SAVE_PATH := "user://gta2d_save.json"

var city: Node2D
var player: CharacterBody2D
var hud: CanvasLayer
var mission: Node
var side_mission: Node
var stats: Node
var gangs: Node
var phone: CanvasLayer
var big_map: CanvasLayer
var story: CanvasLayer
var l10n: Node
var audio: Node
var camera: Camera2D
var cars: Array = []
var peds: Array = []
var police: Array = []
var shops: Array = []
var pickups: Array = []
var packages: Array = []
var businesses: Array = []
var crime_timer := 0.0
var crime_cooldown := 0.0
var day_time := 0.0
var night_factor := 0.0
var raining := false
var weather_timer := 80.0
var pickup_timer := 6.0
var autosave_timer := 60.0
var income_timer := 60.0
var shake := 0.0
var safehouse_owned := false
var safehouse_pos := Vector2.ZERO


func _ready() -> void:
	randomize()
	add_to_group("game")

	city = City.new()
	add_child(city)

	player = Player.new()
	player.global_position = Vector2(city.get_block() * 3.5, city.get_block() * 3.5)
	add_child(player)

	camera = Camera2D.new()
	camera.zoom = Vector2(0.85, 0.85)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 9.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(city.get_world_size())
	camera.limit_bottom = int(city.get_world_size())
	add_child(camera)

	l10n = L10n.new()
	add_child(l10n)

	hud = HUD.new()
	add_child(hud)
	l10n.changed.connect(hud.apply_language)
	l10n.changed.connect(_on_language_changed)

	audio = GameAudio.new()
	add_child(audio)

	stats = PlayerStats.new()
	add_child(stats)
	stats.xp_changed.connect(hud.set_xp)

	story = Story.new()
	add_child(story)

	mission = Mission.new()
	add_child(mission)
	mission.stage_started.connect(story.on_stage_started)
	mission.finished_all.connect(story.show_ending)
	story.choice_made.connect(_on_story_choice)
	mission.start()

	side_mission = SideMission.new()
	add_child(side_mission)

	gangs = GangSystem.new()
	add_child(gangs)

	phone = PhoneUI.new()
	add_child(phone)

	big_map = BigMap.new()
	add_child(big_map)

	_add_shops()
	_add_content()
	_spawn_initial()
	player.died.connect(on_player_died)
	mission.completed.connect(_on_mission_completed)
	mission.objective_changed.connect(hud.show_mission)
	side_mission.state_changed.connect(hud.set_side)
	hud.toast(l10n.t("P الهاتف · Tab الخريطة · Q راديو · K حفظ · L تحميل"))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB:
		big_map.toggle()


func _on_language_changed(_lang: String) -> void:
	if story != null and story.active:
		story.refresh()


func _add_shops() -> void:
	var b: float = city.get_block()
	_add_shop("cars", "معرض عربيات", 2500, Vector2(b + 30, b * 2 + 30))
	_add_shop("guns", "محل أسلحة", 1200, Vector2(b * 6 + 30, b + 30))
	_add_shop("safehouse", "بيت آمن", 4000, Vector2(b * 8 + 30, b * 7 + 30))
	_add_shop("pizza", "مطعم", 150, Vector2(b * 3 + 30, b * 8 + 30))
	_add_shop("gym", "جيم", 900, Vector2(b * 7 + 30, b * 8 + 30))
	_add_shop("garage", "ورشة إصلاح", 300, Vector2(b * 2 + 30, b * 6 + 30))
	_add_shop("business", "مطعم دخل", 5000, Vector2(b * 4 + 30, b * 3 + 30))
	_add_shop("business", "شركة تاكسي", 6000, Vector2(b * 9 + 30, b * 5 + 30))


func _add_content() -> void:
	var b: float = city.get_block()
	for i in 8:
		var item := Collectible.new()
		item.index = i
		item.global_position = city.random_sidewalk_point()
		add_child(item)
		packages.append(item)
	var ramp_positions := [
		Vector2(b * 2 + 30, b * 4), Vector2(b * 5, b * 7 + 30),
		Vector2(b * 7 + 30, b * 2), Vector2(b * 3, b * 9 + 30)
	]
	for i in ramp_positions.size():
		var ramp := Ramp.new()
		ramp.global_position = ramp_positions[i]
		add_child(ramp)
	for _i in 3:
		var taxi := Car.new()
		taxi.setup(false, "taxi")
		taxi.global_position = city.random_road_point()
		add_child(taxi)
		taxi.died.connect(_on_car_destroyed)
		cars.append(taxi)


func _add_shop(type: String, label: String, price: int, pos: Vector2) -> void:
	var shop := Shop.new()
	shop.setup(type, label, price)
	shop.global_position = pos
	add_child(shop)
	shops.append(shop)


func _spawn_initial() -> void:
	for _i in 20:
		_spawn_traffic()
	for _i in 38:
		var p := Ped.new()
		p.global_position = city.random_sidewalk_point()
		add_child(p)
		peds.append(p)


func _spawn_traffic() -> Node2D:
	var car := Car.new()
	car.setup(false)
	car.global_position = city.random_road_point()
	add_child(car)
	car.died.connect(_on_car_destroyed)
	cars.append(car)
	return car


func _spawn_police() -> Node2D:
	var pos: Vector2 = city.random_road_point()
	for _i in 12:
		if pos.distance_to(player.global_position) > 650.0:
			break
		pos = city.random_road_point()
	var car := Car.new()
	car.setup(true)
	car.global_position = pos
	add_child(car)
	car.died.connect(_on_car_destroyed)
	cars.append(car)
	police.append(car)
	return car


func _process(delta: float) -> void:
	if player == null:
		return
	day_time = fmod(day_time + delta / 180.0, 1.0)
	night_factor = 0.5 + 0.5 * sin(TAU * (day_time - 0.25))

	shake = maxf(0.0, shake - delta * 22.0)
	camera.global_position = player.global_position + Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	crime_cooldown = maxf(0.0, crime_cooldown - delta)

	var wanted: int = player.wanted
	while police.size() < mini(wanted, 4):
		_spawn_police()
	if wanted == 0:
		for c in police.duplicate():
			if is_instance_valid(c):
				c.queue_free()
		police.clear()

	if wanted > 0 and police.is_empty():
		crime_timer += delta
		if crime_timer > 10.0:
			crime_timer = 0.0
			player.set_wanted(wanted - 1)
	else:
		crime_timer = 0.0

	if cars.size() < 16:
		_spawn_traffic()

	weather_timer -= delta
	if weather_timer <= 0.0:
		raining = not raining
		weather_timer = 30.0 if raining else 75.0
		if raining:
			hud.toast(l10n.t("المطر نزل ... خلي بالك من الطريق"))

	pickup_timer -= delta
	if pickup_timer <= 0.0:
		pickup_timer = 11.0
		_spawn_pickup()

	autosave_timer -= delta
	if autosave_timer <= 0.0:
		autosave_timer = 60.0
		save_game()

	var income := 0
	if safehouse_owned:
		income += 150
	income += businesses.size() * 100
	income += gangs.controlled_count() * 50
	if income > 0:
		income_timer -= delta
		if income_timer <= 0.0:
			income_timer = 60.0
			player.add_money(income)
			hud.toast(l10n.t("+%d$ دخل ثابت", [income]))


func _spawn_pickup() -> void:
	for p in pickups.duplicate():
		if not is_instance_valid(p):
			pickups.erase(p)
	if pickups.size() >= 8:
		return
	var roll := randf()
	var kind := "money"
	var amount := 80
	if roll < 0.30:
		kind = "money"
		amount = randf_range(60, 160)
	elif roll < 0.55:
		kind = "health"
		amount = 35
	elif roll < 0.75:
		kind = "armor"
		amount = 35
	else:
		kind = "ammo"
		amount = 30
	var item := Pickup.new()
	item.setup(kind, int(amount))
	item.global_position = city.random_sidewalk_point()
	add_child(item)
	pickups.append(item)


func spawn_bullet(origin: Vector2, direction: Vector2, team: String, ignore: Node2D, damage: int, speed: float) -> void:
	var bullet := Bullet.new()
	bullet.team = team
	bullet.ignore_body = ignore
	bullet.damage = damage
	bullet.velocity = direction.normalized() * speed
	bullet.global_position = origin
	bullet.rotation = direction.angle()
	add_child(bullet)


func report_crime(pos: Vector2) -> void:
	if crime_cooldown > 0.0 or player.wanted >= 5:
		return
	for c in police:
		if not is_instance_valid(c):
			continue
		if c.global_position.distance_to(pos) < 700.0:
			crime_cooldown = 1.5
			player.set_wanted(player.wanted + 1)
			break


func add_shake(amount: float) -> void:
	shake = maxf(shake, amount)


func add_skid(pos: Vector2, angle: float) -> void:
	var decal := GroundDecal.new()
	decal.setup("skid", Color(0.05, 0.05, 0.05, 0.55))
	decal.global_position = pos
	decal.rotation = angle
	add_child(decal)


func add_decal(kind: String, pos: Vector2) -> void:
	var decal := GroundDecal.new()
	decal.setup(kind, Color(0.55, 0.05, 0.05, 0.75))
	decal.global_position = pos
	add_child(decal)


func show_damage(pos: Vector2, text: String, color: Color) -> void:
	var label := FloatingText.new()
	label.setup(text, color)
	label.global_position = pos + Vector2(randf_range(-8, 8), -12)
	add_child(label)


func explode_at(pos: Vector2, radius: float, damage: int, team: String) -> void:
	add_shake(14.0)
	audio.play_at("explode", pos, -3.0)
	add_decal("scorch", pos)
	var blast := GroundDecal.new()
	blast.setup("scorch", Color(1.0, 0.55, 0.15, 0.6))
	blast.global_position = pos
	add_child(blast)
	for node in get_tree().get_nodes_in_group("ped"):
		var ped := node as Node2D
		if ped != null and is_instance_valid(ped) and ped.global_position.distance_to(pos) < radius:
			if ped.has_method("take_damage"):
				ped.take_damage(damage, null)
	for c in cars:
		if is_instance_valid(c) and c.global_position.distance_to(pos) < radius:
			c.take_damage(damage, null)
	if player.global_position.distance_to(pos) < radius * 0.7 and team != "player":
		player.take_damage(damage, null)


func on_package_collected(item: Node2D) -> void:
	packages.erase(item)
	player.add_money(500)
	stats.add_package()
	audio.play("cash", -5.0)
	hud.toast(l10n.t("طلب مخفي! +500$  (%d/8)", [stats.packages]))
	item.queue_free()


func on_stunt(car: Node2D) -> void:
	stats.add_stunt()
	show_damage(car.global_position, "STUNT +25 XP", Color(1.0, 0.85, 0.2))
	hud.toast(l10n.t("قفزة ناجحة!"))


func buy_business(label: String) -> void:
	businesses.append(label)
	hud.toast(l10n.t("اشتريت %s — +$100/دقيقة", [l10n.t(label)]))


func spawn_cheat_car(pos: Vector2) -> void:
	var kinds := ["car", "taxi", "bike", "truck", "ambulance"]
	var car := Car.new()
	car.setup(false, kinds[randi_range(0, kinds.size() - 1)])
	car.global_position = pos + Vector2(randf_range(-60, 60), randf_range(-60, 60))
	add_child(car)
	car.died.connect(_on_car_destroyed)
	cars.append(car)


func phone_action(action: String) -> void:
	match action:
		"side":
			if not side_mission.active:
				side_mission.start()
			else:
				hud.toast(l10n.t("في مهمة جانبية شغالة بالفعل"))
		"taxi":
			var car := Car.new()
			car.setup(false, "taxi")
			car.global_position = city.random_road_point()
			add_child(car)
			car.died.connect(_on_car_destroyed)
			cars.append(car)
			hud.toast(l10n.t("تاكسي جاي"))
		"bribe":
			if player.wanted <= 0:
				hud.toast(l10n.t("مش مطلوب"))
			elif player.money < 600:
				hud.toast(l10n.t("فلوسك مش كفاية"))
			else:
				player.add_money(-600)
				player.set_wanted(0)
				hud.toast(l10n.t("اترشيت — النجوم راحت"))
		"heal":
			if player.money < 150:
				hud.toast(l10n.t("فلوسك مش كفاية"))
			else:
				player.add_money(-150)
				player.heal(100)
		"ammo":
			if player.money < 400:
				hud.toast(l10n.t("فلوسك مش كفاية"))
			else:
				player.add_money(-400)
				player.add_ammo(60)
		"radio":
			audio.next_station()
			hud.toast(l10n.t("الراديو: ") + l10n.t(audio.radio_name()))
		"stats":
			hud.toast(l10n.t("مستوى %d | XP %d | قتلى %d | مهمات %d | أحياء %d/%d | طرود %d/8", [
				stats.level, stats.xp, stats.kills, stats.missions,
				gangs.controlled_count(), gangs.zones.size(), stats.packages
			]))
		"save":
			save_game()
		"load":
			load_game()
		"lang":
			l10n.toggle()
		"close":
			pass
	audio.play("ui", -6.0)


func respawn_point() -> Vector2:
	if safehouse_owned:
		return safehouse_pos
	return city.random_sidewalk_point()


func on_arrest() -> void:
	if player.respawning:
		return
	hud.toast(l10n.t("اتقبض عليك! خسرت فلوسك"))
	player.die()


func on_player_died() -> void:
	player.add_money(-500)
	player.set_wanted(0)
	hud.toast(l10n.t("انطر ... هترجع بعد ثانيتين"))
	audio.play("explode", -10.0, 0.6)
	await get_tree().create_timer(2.0).timeout
	if is_instance_valid(player):
		player.respawn()
		camera.global_position = player.global_position


func on_ped_died(_ped: Node2D) -> void:
	player.add_money(40)
	stats.record_kill()
	stats.earn(40)
	audio.play_at("cash", _ped.global_position, -14.0)
	if randf() < 0.22:
		var item := Pickup.new()
		item.setup("money", 60)
		item.global_position = _ped.global_position
		add_child(item)
		pickups.append(item)


func on_pickup_collected(item: Node2D) -> void:
	pickups.erase(item)
	stats.earn(80)


func buy_car(pos: Vector2) -> void:
	var car := Car.new()
	car.setup(false)
	car.owned = true
	car.color = Color(randf_range(0.2, 0.9), randf_range(0.2, 0.9), randf_range(0.2, 0.9))
	car.global_position = pos + Vector2(randf_range(-45, 45), randf_range(-45, 45))
	add_child(car)
	car.died.connect(_on_car_destroyed)
	cars.append(car)
	hud.toast(l10n.t("اشتريت عربية جديدة! اضغط E"))
	save_game()


func buy_ammo(p: Node2D) -> void:
	for w in p.weapons:
		if w["reserve"] >= 0:
			w["reserve"] += 90
	if not p.rifle_unlocked:
		p.unlock_rifle()
	hud.toast(l10n.t("اشتريت ذخيرة +90 لكل سلاح"))
	save_game()


func buy_safehouse(pos: Vector2) -> void:
	safehouse_owned = true
	safehouse_pos = pos
	hud.toast(l10n.t("اشتريت بيت آمن! هترجع فيه وبيجيب إيجار"))
	save_game()


func on_mission_done() -> void:
	stats.record_mission()
	audio.play("mission", -8.0)
	save_game()


func _on_car_destroyed(car: Node2D) -> void:
	cars.erase(car)
	police.erase(car)
	pickups.erase(car)


func _on_mission_completed(title: String, reward: int) -> void:
	hud.toast("✔ %s   +$%d" % [l10n.t(title), reward])


func _on_story_choice(_stage: int, _choice: int, key: String) -> void:
	if key != "":
		hud.toast(l10n.t("قرارك: ") + story.choice_label(key))
	save_game()


func save_game() -> void:
	var remaining_packages: Array = []
	for p in packages:
		if is_instance_valid(p):
			remaining_packages.append(p.index)
	var data := {
		"version": 3,
		"lang": l10n.lang,
		"money": player.money,
		"max_health": player.max_health,
		"max_stamina": player.max_stamina,
		"stats": stats.to_dict(),
		"gangs": gangs.to_dict(),
		"businesses": businesses.duplicate(),
		"packages": remaining_packages,
		"health": player.health,
		"armor": player.armor,
		"wanted": player.wanted,
		"pos": [player.global_position.x, player.global_position.y],
		"weapon_index": player.weapon_index,
		"rifle_unlocked": player.rifle_unlocked,
		"safehouse_owned": safehouse_owned,
		"safehouse_pos": [safehouse_pos.x, safehouse_pos.y],
		"mission_stage": mission.stage,
		"story": story.to_dict(),
		"weapons": [],
		"cars": []
	}
	for w in player.weapons:
		data["weapons"].append({"ammo": w["ammo"], "reserve": w["reserve"]})
	for c in cars:
		if is_instance_valid(c) and c.owned:
			data["cars"].append({
				"pos": [c.global_position.x, c.global_position.y],
				"color": [c.color.r, c.color.g, c.color.b],
				"rotation": c.rotation
			})
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		hud.toast(l10n.t("مش قادر أحفظ!"))
		return
	file.store_string(JSON.stringify(data))
	file.close()


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		hud.toast(l10n.t("ملف الحفظ مش موجود"))
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		hud.toast(l10n.t("الحفظ تالف"))
		return
	var data: Dictionary = parsed
	l10n.set_lang(str(data.get("lang", "ar")))
	player.money = int(data.get("money", 500))
	player.max_health = int(data.get("max_health", 100))
	player.max_stamina = int(data.get("max_stamina", 100))
	player.health = clampi(int(data.get("health", 100)), 1, player.max_health)
	player.armor = int(data.get("armor", 0))
	player.set_wanted(int(data.get("wanted", 0)))
	player.weapon_index = clampi(int(data.get("weapon_index", 0)), 0, player.weapons.size() - 1)
	player.rifle_unlocked = bool(data.get("rifle_unlocked", false))
	var saved_weapons: Array = data.get("weapons", [])
	for i in mini(saved_weapons.size(), player.weapons.size()):
		var entry: Dictionary = saved_weapons[i]
		player.weapons[i]["ammo"] = int(entry.get("ammo", player.weapons[i]["ammo"]))
		player.weapons[i]["reserve"] = int(entry.get("reserve", player.weapons[i]["reserve"]))
	var saved_player_pos := _to_vec2(data.get("pos", [0, 0]))
	safehouse_owned = bool(data.get("safehouse_owned", false))
	safehouse_pos = _to_vec2(data.get("safehouse_pos", [0, 0]))
	for c in cars.duplicate():
		if is_instance_valid(c) and c.owned:
			c.died.emit(c)
			c.queue_free()
			cars.erase(c)
	var saved_cars: Array = data.get("cars", [])
	for entry in saved_cars:
		var car := Car.new()
		car.setup(false)
		car.owned = true
		var color_arr: Array = entry.get("color", [0.7, 0.2, 0.2])
		car.color = Color(float(color_arr[0]), float(color_arr[1]), float(color_arr[2]))
		car.global_position = _to_vec2(entry.get("pos", [0, 0]))
		car.rotation = float(entry.get("rotation", 0.0))
		add_child(car)
		car.died.connect(_on_car_destroyed)
		cars.append(car)
	var saved_stats: Variant = data.get("stats", {})
	if typeof(saved_stats) == TYPE_DICTIONARY:
		stats.from_dict(saved_stats)
	var saved_gangs: Variant = data.get("gangs", [])
	if typeof(saved_gangs) == TYPE_ARRAY:
		gangs.from_dict(saved_gangs)
	businesses = []
	for b in data.get("businesses", []):
		businesses.append(str(b))
	var saved_packages: Array = data.get("packages", [])
	for p in packages.duplicate():
		if not is_instance_valid(p):
			packages.erase(p)
		elif p.index not in saved_packages:
			p.queue_free()
			packages.erase(p)
	story.from_dict(data.get("story", {}))
	story.suppress = true
	mission.load_stage(clampi(int(data.get("mission_stage", 0)), 0, 4))
	story.suppress = false
	player.respawn()
	player.global_position = saved_player_pos
	camera.global_position = player.global_position
	hud.toast(l10n.t("تم تحميل اللعبة"))


func _to_vec2(arr: Array) -> Vector2:
	if arr.size() < 2:
		return Vector2.ZERO
	return Vector2(float(arr[0]), float(arr[1]))
