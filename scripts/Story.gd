extends CanvasLayer
class_name Story

signal choice_made(stage: int, choice: int, key: String)

var game: Node
var dim: ColorRect
var panel: PanelContainer
var speaker_label: Label
var body_label: Label
var choices_box: VBoxContainer
var active := false
var mode := ""
var current_stage := -1
var suppress := false
var _last_key := ""

var flags := {}
var alignment := 0
var ending := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 25
	game = get_tree().get_first_node_in_group("game")

	dim = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.0, 0.0, 0.66)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	panel = PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -360
	panel.offset_right = 360
	panel.offset_top = -160
	panel.offset_bottom = 160
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	speaker_label = _label("", 22)
	speaker_label.set("theme_override_colors/font_color", Color(1.0, 0.82, 0.35))
	vb.add_child(speaker_label)

	body_label = _label("", 17)
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.custom_minimum_size = Vector2(680, 110)
	vb.add_child(body_label)

	choices_box = VBoxContainer.new()
	choices_box.add_theme_constant_override("separation", 6)
	vb.add_child(choices_box)

	dim.hide()
	panel.hide()


func _label(text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.text_direction = Control.TEXT_DIRECTION_RTL
	label.language = &"ar"
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if game != null and game.hud != null:
		label.set("theme_override_fonts/font", game.hud.font)
	label.set("theme_override_font_sizes/font_size", size)
	return label


func on_stage_started(stage: int) -> void:
	if suppress or not _chapters().has(stage):
		return
	var c: Dictionary = _chapters()[stage]
	var choices: Array = c.get("choices", [])
	var texts := []
	for option in choices:
		var d: Dictionary = option
		texts.append(str(d.get("label", "اختيار")))
	show_scene(str(c.get("speaker", "؟")), _chapter_text(stage), texts, stage, "choice")


func _chapter_text(stage: int) -> String:
	var base := str(_chapters()[stage].get("text", ""))
	match stage:
		1:
			if flags.has("greedy_start"):
				base += "\n\nسالم: «طلبت زيادة؟ فتحي عرف إنك وراك.»"
		2:
			if flags.has("sell_info"):
				base += "\n\nليلى: «بعت المعلومة؟ تمام ... فتحي هيستقبلك هو.»"
		3:
			if flags.has("face_captain"):
				base += "\n\nالراديو: «ما زلت واقفاً؟ هشوفك في السباق.»"
		4:
			if flags.has("escape_smart"):
				base += "\n\nسالم: «هربت بذكاء ... دلوقتي وقت الكابتن.»"
	return base


func show_scene(speaker: String, text: String, choices: Array, stage: int, scene_mode: String) -> void:
	for b in choices_box.get_children():
		b.queue_free()
	speaker_label.text = speaker
	body_label.text = text
	current_stage = stage
	mode = scene_mode
	active = true

	if choices.is_empty():
		var btn := _button("متابعة", -1)
		choices_box.add_child(btn)
	else:
		for i in choices.size():
			choices_box.add_child(_button("%d — %s" % [i + 1, str(choices[i])], i))

	dim.show()
	panel.show()
	get_tree().paused = true
	if game != null and game.audio != null:
		game.audio.play("ui", -6.0, 0.8)


func _button(text: String, index: int) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(640, 38)
	if game != null and game.hud != null:
		btn.set("theme_override_fonts/font", game.hud.font)
	btn.set("theme_override_font_sizes/font_size", 16)
	btn.pressed.connect(choose.bind(index))
	return btn


func choose(index: int) -> void:
	if not active:
		return
	var stage := current_stage
	var key := ""
	if mode == "choice" and index >= 0 and _chapters().has(stage):
		_apply_choice(stage, index)
		key = _last_key
	choice_made.emit(stage, index, key)
	_close()


func _apply_choice(stage: int, index: int) -> void:
	var options: Array = _chapters()[stage].get("choices", [])
	if index >= options.size():
		return
	var option: Dictionary = options[index]
	var key := str(option.get("key", "choice_%d_%d" % [stage, index]))
	_last_key = key
	flags[key] = true
	match stage:
		0:
			if key == "trust_salem":
				game.player.add_money(300)
				alignment += 1
			else:
				game.player.add_money(900)
				game.player.set_wanted(mini(5, game.player.wanted + 1))
				alignment -= 1
		1:
			if key == "trust_leila":
				game.stats.earn(80)
				alignment += 1
			else:
				game.player.add_money(700)
				alignment -= 1
		2:
			if key == "escape_smart":
				game.player.add_money(500)
			else:
				game.stats.earn(120)
				alignment += 1
		3:
			if key == "call_taxi":
				game.phone_action("taxi")
		4:
			ending = "hero" if key == "ending_hero" else "corrupt"
			if ending == "hero":
				game.stats.earn(250)
				alignment += 2
			else:
				game.player.add_money(3000)
				game.player.set_wanted(0)
				alignment -= 2


func show_ending() -> void:
	var good := ending == "hero"
	var text := ""
	if good:
		text = "ليلى: «الصحافة نشرت الملف. فتحي اعتقل، والمدينة تنفّست.»\n\nسالم: «عملت الصح يا بطل ... بس الطريق لسه طويل.»"
	else:
		text = "فتحي: «ذكي. الفلوس لك والملف لي.»\n\nليلى (بصوت هادئ): «كان ممكن تكون بطل ...»"
	if ending == "":
		text = "انتهت المهمات الخمس. قصتك لسه مكتوبة ... جرّب اختيارات تانية في Running من جديد."
	show_scene("النهاية", text, [], 99, "message")


func _unhandled_input(event: InputEvent) -> void:
	if not active or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if mode == "choice":
		if event.keycode == KEY_1:
			choose(0)
		elif event.keycode == KEY_2:
			choose(1)
	elif event.keycode == KEY_ENTER or event.keycode == KEY_SPACE or event.keycode == KEY_ESCAPE:
		choose(-1)


func _close() -> void:
	active = false
	mode = ""
	current_stage = -1
	dim.hide()
	panel.hide()
	get_tree().paused = false


func choice_label(key: String) -> String:
	match key:
		"trust_salem": return "ثقتك بسالم"
		"greedy_start": return "طلب زيادة الفلوس"
		"trust_leila": return "تعاونك مع ليلى"
		"sell_info": return "بيع المعلومة"
		"escape_smart": return "هروب ذكي"
		"face_captain": return "مواجهة فتحي"
		"drive_self": return "قيادتك بنفسك"
		"call_taxi": return "استدعاء تاكسي"
		"ending_hero": return "الأدلة للصحافة"
		"ending_corrupt": return "الأدلة لفتحي"
	return key


func to_dict() -> Dictionary:
	return {"flags": flags.duplicate(), "alignment": alignment, "ending": ending}


func from_dict(data: Variant) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	flags.clear()
	var saved_flags: Variant = data.get("flags", {})
	if typeof(saved_flags) == TYPE_DICTIONARY:
		for k in saved_flags:
			flags[str(k)] = bool(saved_flags[k])
	alignment = int(data.get("alignment", 0))
	ending = str(data.get("ending", ""))


func _chapters() -> Dictionary:
	return {
		0: {
			"speaker": "سالم — الميكانيكي",
			"text": "يا بطل، الكابتن فتحي سارق ملفاتي. الملف جوه عربية توصيل ... قُدها للنقطة الصفراء قبل ما يوصل هو.",
			"choices": [
				{"label": "أوافق — ثقة في سالم", "key": "trust_salem"},
				{"label": "أطلب ضعف الفلوس وإلا مش هتحرك", "key": "greedy_start"}
			]
		},
		1: {
			"speaker": "ليلى — صحفية",
			"text": "اللى قتلتهم مش عشوائيين ... دول وكلاء فتحي. ساعديني أفهم الشبكة قبل ما يمسح الأدلة.",
			"choices": [
				{"label": "أصدّق ليلى وأشارك المعلومات", "key": "trust_leila"},
				{"label": "أخلص صفقتي وأبيع المعلومة", "key": "sell_info"}
			]
		},
		2: {
			"speaker": "الكابتن فتحي — اللاسلكي",
			"text": "عندك 3 نجوم دلوقتي. إما تهرب ... أو تقف وتواجهني في الشارع.",
			"choices": [
				{"label": "ههرب وأرجع أقوى", "key": "escape_smart"},
				{"label": "هواجه فتحي دلوقتي", "key": "face_captain"}
			]
		},
		3: {
			"speaker": "سالم",
			"text": "السباق غطاء لنقل الأدلة. اختار طريقة توصل بيها ...",
			"choices": [
				{"label": "هقود بنفسي", "key": "drive_self"},
				{"label": "استدعى تاكسي", "key": "call_taxi"}
			]
		},
		4: {
			"speaker": "ليلى",
			"text": "القرار الأخير: الأدلة تروح للصحافة ... ولا لفتحي؟",
			"choices": [
				{"label": "أسلّم الأدلة للصحافة", "key": "ending_hero"},
				{"label": "أبيعها لفتحي", "key": "ending_corrupt"}
			]
		}
	}
