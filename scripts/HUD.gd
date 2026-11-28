extends CanvasLayer
class_name HUD

var game: Node
var font: Font
var overlay: ColorRect
var health_label: Label
var health_bar: ProgressBar
var armor_bar: ProgressBar
var stamina_bar: ProgressBar
var xp_bar: ProgressBar
var level_label: Label
var money_label: Label
var wanted_label: Label
var weapon_label: Label
var mission_label: Label
var side_label: Label
var prompt_label: Label
var speed_label: Label
var toast_label: Label
var minimap: Control
var crosshair: Control
var weather_fx: Control
var damage_fx: Control
var hint_label: Label
var shown_level := 1
var last_mission_text := ""
var last_mission_args: Array = []
var last_side_text := ""
var last_side_args: Array = []
var last_prompt_text := ""
var time := 0.0


class Minimap extends Control:
	var game: Node

	func _draw() -> void:
		if game == null or game.city == null:
			return
		var size_vec := size
		draw_rect(Rect2(Vector2.ZERO, size_vec), Color(0.02, 0.03, 0.05, 0.72))
		draw_rect(Rect2(Vector2.ZERO, size_vec), Color(0.6, 0.65, 0.7, 0.5), 2.0)
		var ws: float = game.city.get_world_size()
		var bs: float = game.city.get_block()
		var scale_map: float = size_vec.x / ws
		for i in game.city.get_grid() + 1:
			draw_rect(Rect2(Vector2((i * bs - 7) * scale_map, 0), Vector2(14 * scale_map, size_vec.y)), Color(0.32, 0.34, 0.37))
			draw_rect(Rect2(Vector2(0, (i * bs - 7) * scale_map), Vector2(size_vec.x, 14 * scale_map)), Color(0.32, 0.34, 0.37))
		if game.mission != null and game.mission.marker != null and game.mission.marker.active:
			draw_circle(game.mission.marker.target * scale_map, 5, Color(1.0, 0.85, 0.1))
		if game.side_mission != null and game.side_mission.marker != null and game.side_mission.marker.active:
			draw_circle(game.side_mission.marker.target * scale_map, 5, Color(0.25, 0.9, 1.0))
		for s in game.shops:
			if is_instance_valid(s):
				draw_circle(s.global_position * scale_map, 4, Color(0.9, 0.5, 0.9))
		for c in game.cars:
			if not is_instance_valid(c):
				continue
			var col := Color(0.35, 0.45, 1.0) if c.driver == "police" else Color(0.7, 0.72, 0.75)
			draw_circle(c.global_position * scale_map, 3, col)
		if game.player != null:
			draw_circle(game.player.global_position * scale_map, 5, Color(0.2, 0.75, 1.0))


class Crosshair extends Control:
	func _draw() -> void:
		draw_arc(Vector2.ZERO, 12, 0.0, TAU, 20, Color(1, 1, 1, 0.8), 1.5)
		draw_line(Vector2(-19, 0), Vector2(-7, 0), Color(1, 1, 1, 0.8), 1.5)
		draw_line(Vector2(7, 0), Vector2(19, 0), Color(1, 1, 1, 0.8), 1.5)
		draw_line(Vector2(0, -19), Vector2(0, -7), Color(1, 1, 1, 0.8), 1.5)
		draw_line(Vector2(0, 7), Vector2(0, 19), Color(1, 1, 1, 0.8), 1.5)


class WeatherFx extends Control:
	var game: Node
	var time := 0.0

	func _process(delta: float) -> void:
		time += delta
		if game != null and game.raining:
			queue_redraw()

	func _draw() -> void:
		if game == null or not game.raining:
			return
		for i in 90:
			var x := fmod(float(i) * 137.0 + time * 220.0, size.x + 40.0) - 20.0
			var y := fmod(float(i) * 89.0 + time * 620.0, size.y + 40.0) - 20.0
			draw_line(Vector2(x, y), Vector2(x - 6, y + 18), Color(0.65, 0.78, 0.95, 0.32), 1.0)


class DamageFx extends Control:
	var game: Node

	func _draw() -> void:
		if game == null or game.player == null:
			return
		var hp: int = game.player.health
		if hp >= 40:
			return
		var alpha := (40 - hp) / 40.0 * 0.38
		var rect := Rect2(Vector2.ZERO, size)
		draw_rect(rect, Color(0.7, 0.0, 0.0, alpha * 0.35))
		draw_rect(Rect2(Vector2.ZERO, Vector2(size.x, 26)), Color(0.8, 0.05, 0.05, alpha), true, 22.0)
		draw_rect(Rect2(Vector2(0, size.y - 26), Vector2(size.x, 26)), Color(0.8, 0.05, 0.05, alpha), true, 22.0)
		draw_rect(Rect2(Vector2.ZERO, Vector2(26, size.y)), Color(0.8, 0.05, 0.05, alpha), true, 22.0)
		draw_rect(Rect2(Vector2(size.x - 26, 0), Vector2(26, size.y)), Color(0.8, 0.05, 0.05, alpha), true, 22.0)


func _ready() -> void:
	game = get_tree().get_first_node_in_group("game")
	font = SystemFont.new()
	font.font_names = PackedStringArray(["Segoe UI", "Tahoma", "Arial"])

	overlay = ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.02, 0.03, 0.10, 0.0)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)

	damage_fx = DamageFx.new()
	damage_fx.game = game
	damage_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	damage_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(damage_fx)

	weather_fx = WeatherFx.new()
	weather_fx.game = game
	weather_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	weather_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(weather_fx)

	var panel := PanelContainer.new()
	panel.position = Vector2(16, 16)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	var vb := VBoxContainer.new()
	panel.add_child(vb)

	health_label = _mk_label(game.l10n.t("صحة: 100"), 18)
	vb.add_child(health_label)
	health_bar = _mk_bar(Color(0.85, 0.25, 0.25))
	vb.add_child(health_bar)
	armor_bar = _mk_bar(Color(0.25, 0.55, 0.95))
	vb.add_child(armor_bar)
	stamina_bar = _mk_bar(Color(0.35, 0.80, 0.40))
	vb.add_child(stamina_bar)
	level_label = _mk_label(game.l10n.t("المستوى: 1"), 16)
	vb.add_child(level_label)
	xp_bar = _mk_bar(Color(0.75, 0.45, 0.95))
	vb.add_child(xp_bar)
	money_label = _mk_label(game.l10n.t("فلوس: $500"), 16)
	vb.add_child(money_label)
	wanted_label = _mk_label(game.l10n.t("مطلوب: ☆☆☆☆☆"), 16)
	vb.add_child(wanted_label)

	mission_label = _mk_label("", 21)
	mission_label.anchor_left = 0.5
	mission_label.anchor_right = 0.5
	mission_label.offset_left = -440
	mission_label.offset_right = 440
	mission_label.offset_top = 14
	mission_label.offset_bottom = 48
	mission_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(mission_label)

	side_label = _mk_label("", 16)
	side_label.anchor_left = 0.5
	side_label.anchor_right = 0.5
	side_label.offset_left = -440
	side_label.offset_right = 440
	side_label.offset_top = 50
	side_label.offset_bottom = 76
	side_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	side_label.set("theme_override_colors/font_color", Color(0.4, 0.9, 1.0))
	add_child(side_label)

	prompt_label = _mk_label("", 18)
	prompt_label.anchor_left = 0.5
	prompt_label.anchor_right = 0.5
	prompt_label.offset_left = -360
	prompt_label.offset_right = 360
	prompt_label.anchor_top = 0.5
	prompt_label.anchor_bottom = 0.5
	prompt_label.offset_top = 70
	prompt_label.offset_bottom = 104
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.set("theme_override_colors/font_color", Color(1.0, 0.9, 0.4))
	add_child(prompt_label)

	weapon_label = _mk_label("", 16)
	weapon_label.anchor_top = 1.0
	weapon_label.anchor_bottom = 1.0
	weapon_label.offset_top = -62
	weapon_label.offset_bottom = -34
	weapon_label.offset_left = 16
	weapon_label.offset_right = 420
	add_child(weapon_label)

	hint_label = _mk_label(game.l10n.t("WASD حركة/قيادة | Mouse تصويب | E سيارة/محل | Shift جري | Space فرامل | 1-6 أسلحة | R تعبئة | P هاتف | Tab خريطة | Q راديو | K حفظ | L تحميل | M موسيقى"), 12)
	hint_label.anchor_top = 1.0
	hint_label.anchor_bottom = 1.0
	hint_label.offset_top = -20
	hint_label.offset_bottom = -4
	hint_label.offset_left = 16
	hint_label.offset_right = 960
	add_child(hint_label)

	speed_label = _mk_label("", 16)
	speed_label.anchor_top = 1.0
	speed_label.anchor_bottom = 1.0
	speed_label.anchor_right = 1.0
	speed_label.anchor_left = 1.0
	speed_label.offset_right = -220
	speed_label.offset_left = -420
	speed_label.offset_top = -62
	speed_label.offset_bottom = -34
	speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(speed_label)

	minimap = Minimap.new()
	minimap.game = game
	minimap.position = Vector2(1074, 16)
	minimap.size = Vector2(190, 190)
	minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(minimap)

	crosshair = Crosshair.new()
	crosshair.size = Vector2(40, 40)
	crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(crosshair)

	toast_label = _mk_label("", 22)
	toast_label.anchor_left = 0.5
	toast_label.anchor_right = 0.5
	toast_label.offset_left = -400
	toast_label.offset_right = 400
	toast_label.anchor_top = 0.5
	toast_label.anchor_bottom = 0.5
	toast_label.offset_top = -30
	toast_label.offset_bottom = 30
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(toast_label)
	toast_label.hide()


func _mk_label(text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	if game != null and game.l10n != null and not game.l10n.is_arabic():
		label.text_direction = Control.TEXT_DIRECTION_LTR
		label.language = &"en"
	else:
		label.text_direction = Control.TEXT_DIRECTION_RTL
		label.language = &"ar"
	label.set("theme_override_fonts/font", font)
	label.set("theme_override_font_sizes/font_size", size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _mk_bar(color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = 100
	bar.custom_minimum_size = Vector2(220, 10)
	bar.show_percentage = false
	bar.set("theme_override_colors/fill", color)
	return bar


func _process(delta: float) -> void:
	time += delta
	if game != null:
		var night: float = game.night_factor
		overlay.color.a = 0.04 + night * 0.24
	if game == null or game.player == null:
		return
	var p: Node2D = game.player
	health_label.text = game.l10n.t("صحة: %d   درع: %d", [p.health, p.armor])
	health_bar.value = p.health
	armor_bar.value = p.armor
	stamina_bar.value = p.stamina
	money_label.text = game.l10n.t("فلوس: $%d", [p.money])
	var stars := ""
	for i in 5:
		stars += "★" if i < p.wanted else "☆"
	wanted_label.text = game.l10n.t("مطلوب: ") + stars
	var w: Dictionary = p.weapons[p.weapon_index]
	var reserve := "∞" if w["reserve"] == -1 else str(w["reserve"])
	weapon_label.text = "%s   %d / %s   [%d/4]" % [game.l10n.t(str(w["name"])), w["ammo"], reserve, p.weapon_index + 1]
	if p.in_car != null and is_instance_valid(p.in_car):
		speed_label.text = game.l10n.t("سرعة: %d km/h", [int(absf(p.in_car.speed) * 0.6)])
	else:
		speed_label.text = ""
	crosshair.position = get_viewport().get_mouse_position() - Vector2(20, 20)
	minimap.queue_redraw()
	damage_fx.queue_redraw()


func toast(text: String) -> void:
	toast_label.text = text
	toast_label.show()
	await get_tree().create_timer(2.6).timeout
	if is_instance_valid(toast_label):
		toast_label.hide()


func show_mission(text: String, args: Array = []) -> void:
	last_mission_text = text
	last_mission_args = args
	mission_label.text = game.l10n.t(text, args)


func set_side(text: String, args: Array = []) -> void:
	last_side_text = text
	last_side_args = args
	side_label.text = game.l10n.t(text, args)


func set_prompt(text: String) -> void:
	last_prompt_text = text
	prompt_label.text = game.l10n.t(text)


func set_xp(level: int, xp: int, needed: int) -> void:
	shown_level = level
	level_label.text = game.l10n.t("المستوى: %d", [level])
	xp_bar.max_value = maxi(1, needed)
	xp_bar.value = xp


func apply_language(_lang: String = "") -> void:
	if game == null or game.l10n == null:
		return
	var arabic: bool = game.l10n.is_arabic()
	for label in [health_label, level_label, money_label, wanted_label, mission_label, side_label, prompt_label, weapon_label, speed_label, hint_label]:
		if label == null:
			continue
		label.text_direction = Control.TEXT_DIRECTION_RTL if arabic else Control.TEXT_DIRECTION_LTR
		label.language = &"ar" if arabic else &"en"
	health_label.text = game.l10n.t("صحة: 100")
	level_label.text = game.l10n.t("المستوى: %d", [shown_level])
	money_label.text = game.l10n.t("فلوس: $500")
	wanted_label.text = game.l10n.t("مطلوب: ☆☆☆☆☆")
	hint_label.text = game.l10n.t("WASD حركة/قيادة | Mouse تصويب | E سيارة/محل | Shift جري | Space فرامل | 1-6 أسلحة | R تعبئة | P هاتف | Tab خريطة | Q راديو | K حفظ | L تحميل | M موسيقى")
	mission_label.text = game.l10n.t(last_mission_text, last_mission_args)
	side_label.text = game.l10n.t(last_side_text, last_side_args)
	prompt_label.text = game.l10n.t(last_prompt_text)
