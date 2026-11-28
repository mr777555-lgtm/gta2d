extends Node
class_name Mission

signal objective_changed(text: String, args: Array)
signal completed(title: String, reward: int)
signal stage_started(stage: int)
signal finished_all

var game: Node2D
var stage := -1
var kills := 0
var needed_kills := 3
var escape_left := 0.0
var race_left := 0.0
var marker: Node2D
var targets: Array = []
var checkpoints: Array = []
var cp_index := 0
var active := false


func _ready() -> void:
	game = get_tree().get_first_node_in_group("game")
	marker = Marker.new()
	marker.active = false
	game.add_child(marker)


func start() -> void:
	stage = -1
	next()


func load_stage(saved_stage: int) -> void:
	for t in targets:
		if is_instance_valid(t):
			t.queue_free()
	targets.clear()
	stage = saved_stage - 1
	next()


func next() -> void:
	stage += 1
	if stage > 4:
		active = false
		marker.active = false
		objective_changed.emit("خلصت كل المهمات! مبروك 🎉", [])
		finished_all.emit()
		return
	active = true
	marker.active = false
	match stage:
		0:
			marker.active = true
			marker.target = game.city.random_road_point()
			objective_changed.emit("مهمة 1 / 5: قُد أي عربية ووصل للنقطة الصفراء", [])
		1:
			_spawn_targets(3)
			objective_changed.emit("مهمة 2 / 5: اقضِ على الأعداء (0/3)", [])
		2:
			escape_left = 25.0
			game.player.set_wanted(3)
			objective_changed.emit("مهمة 3 / 5: افلت من الشرطة - 25 ثانية", [])
		3:
			race_left = 50.0
			checkpoints.clear()
			for _i in 3:
				checkpoints.append(game.city.random_road_point())
			cp_index = 0
			marker.active = true
			marker.target = checkpoints[0]
			objective_changed.emit("مهمة 4 / 5: سباق — 3 نقاط في 50 ثانية", [])
		4:
			_spawn_targets(5)
			objective_changed.emit("مهمة 5 / 5: العملية الأخيرة — اقضِ على 5 أعداء (0/5)", [])
	stage_started.emit(stage)


func _spawn_targets(count: int) -> void:
	kills = 0
	needed_kills = count
	targets.clear()
	for _i in count:
		var ped := Ped.new()
		ped.hostile = true
		ped.global_position = game.city.random_sidewalk_point()
		game.add_child(ped)
		targets.append(ped)
		ped.died.connect(_on_target_died)


func _process(delta: float) -> void:
	if not active:
		return
	var p: Node2D = game.player
	match stage:
		0:
			if p.in_car != null and p.global_position.distance_to(marker.target) < 70.0:
				complete("توصيل السيارة", 1000)
		2:
			escape_left -= delta
			objective_changed.emit("مهمة 3 / 5: افلت من الشرطة - %d ث", [maxi(0, ceili(escape_left))])
			if escape_left <= 0.0:
				p.set_wanted(0)
				complete("الهروب من الشرطة", 2500)
		3:
			race_left -= delta
			objective_changed.emit("مهمة 4 / 5: سباق — نقطة %d/3 - %d ث", [cp_index + 1, maxi(0, ceili(race_left))])
			if race_left <= 0.0:
				objective_changed.emit("فشل السباق — هتعيش المحاولة", [])
				race_left = 50.0
				cp_index = 0
				marker.target = checkpoints[0]
			if p.in_car != null and p.global_position.distance_to(marker.target) < 70.0:
				cp_index += 1
				game.audio.play("ui")
				if cp_index >= checkpoints.size():
					complete("سباق المدينة", 3000)
				else:
					marker.target = checkpoints[cp_index]


func _on_target_died(ped: Node2D) -> void:
	if not active or (stage != 1 and stage != 4):
		return
	kills += 1
	targets.erase(ped)
	var total: int = 5 if stage == 4 else 3
	var template := "مهمة 5 / 5: العملية الأخيرة: اقضِ على الأعداء (%d/%d)" if stage == 4 else "مهمة 2 / 5: اقضِ على الأعداء (%d/%d)"
	objective_changed.emit(template, [kills, total])
	if kills >= needed_kills:
		complete("العملية الأخيرة" if stage == 4 else "تصفية الأعداء", 5000 if stage == 4 else 1500)


func complete(title: String, reward: int) -> void:
	active = false
	marker.active = false
	game.player.add_money(reward)
	completed.emit(title, reward)
	game.on_mission_done()
	get_tree().create_timer(2.5).timeout.connect(next)
