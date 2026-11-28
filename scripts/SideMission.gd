extends Node
class_name SideMission

signal state_changed(text: String, args: Array)

var game: Node2D
var marker: Node2D
var active := false
var kind := ""
var time_left := 0.0
var cooldown := 18.0
var kills := 0
var targets: Array = []
var checkpoints: Array = []
var cp_index := 0


func _ready() -> void:
	game = get_tree().get_first_node_in_group("game")
	marker = Marker.new()
	marker.color = Color(0.25, 0.9, 1.0)
	marker.active = false
	game.add_child(marker)


func _process(delta: float) -> void:
	if not active:
		cooldown -= delta
		if cooldown <= 0.0 and game.mission != null and not game.mission.active:
			start()
		return

	time_left -= delta
	if time_left <= 0.0:
		fail()
		return

	var p: Node2D = game.player
	match kind:
		"deliver":
			if p.in_car == null and p.global_position.distance_to(marker.target) < 55.0:
				finish("توصيل الطلب", 400)
		"race":
			if p.in_car != null and p.global_position.distance_to(marker.target) < 65.0:
				cp_index += 1
				if cp_index >= checkpoints.size():
					finish("سباق سريع", 650)
				else:
					marker.target = checkpoints[cp_index]
					game.audio.play("ui")
		"kill":
			pass
		"taxi":
			if p.in_car != null and p.in_car.is_taxi and p.global_position.distance_to(marker.target) < 60.0:
				if cp_index == 0:
					cp_index = 1
					marker.target = game.city.random_road_point()
					state_changed.emit("مهمة جانبية: أوصل الراكب للنقطة الزرقاء  %ds", [int(time_left)])
					game.audio.play("ui")
				else:
					finish("تاكسي", 700)


func start() -> void:
	active = true
	kind = ["deliver", "race", "kill", "taxi"][randi_range(0, 3)]
	marker.active = true
	kills = 0
	targets.clear()
	checkpoints.clear()
	cp_index = 0
	match kind:
		"deliver":
			time_left = 60.0
			marker.target = game.city.random_sidewalk_point()
			state_changed.emit("مهمة جانبية: أوصل الطلب للنقطة الزرقاء  %ds", [int(time_left)])
		"race":
			time_left = 45.0
			for _i in 2:
				checkpoints.append(game.city.random_road_point())
			marker.target = checkpoints[0]
			state_changed.emit("مهمة جانبية: سباق — مرّ على نقطتين بالعربية  %ds", [int(time_left)])
		"taxi":
			time_left = 70.0
			cp_index = 0
			marker.target = game.city.random_sidewalk_point()
			state_changed.emit("مهمة جانبية: التقط الراكب بالتاكسي  %ds", [int(time_left)])
		"kill":
			time_left = 55.0
			marker.active = false
			for _i in 2:
				var ped := Ped.new()
				ped.hostile = true
				ped.global_position = game.city.random_sidewalk_point()
				game.add_child(ped)
				targets.append(ped)
				ped.died.connect(_on_target_died)
			state_changed.emit("مهمة جانبية: اقضِ على 2 من الأعداء  %ds", [int(time_left)])
	game.audio.play("mission", -8.0)


func _on_target_died(ped: Node2D) -> void:
	if not active or kind != "kill":
		return
	kills += 1
	targets.erase(ped)
	state_changed.emit("مهمة جانبية: اقضِ على 2 من الأعداء (%d/2)", [kills])
	if kills >= 2:
		finish("مطاردة جانبية", 550)


func finish(title: String, reward: int) -> void:
	active = false
	marker.active = false
	cooldown = 28.0
	game.player.add_money(reward)
	game.audio.play("mission", -6.0)
	game.hud.toast("✔ %s  +$%d" % [game.l10n.t(title), reward])
	state_changed.emit("", [])
	game.on_mission_done()


func fail() -> void:
	active = false
	marker.active = false
	cooldown = 35.0
	for t in targets:
		if is_instance_valid(t):
			t.queue_free()
	targets.clear()
	state_changed.emit("", [])
	game.hud.toast(game.l10n.t("فشلت المهمة الجانبية"))
