extends CanvasLayer
class_name PhoneUI

var game: Node
var panel: PanelContainer
var open := false


func _ready() -> void:
	game = get_tree().get_first_node_in_group("game")
	panel = PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -190
	panel.offset_right = 190
	panel.offset_top = -250
	panel.offset_bottom = 250
	add_child(panel)
	var vb := VBoxContainer.new()
	panel.add_child(vb)
	var title := Label.new()
	title.text = "الهاتف — P للإغلاق"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if game.hud != null:
		title.set("theme_override_fonts/font", game.hud.font)
	title.set("theme_override_font_sizes/font_size", 18)
	vb.add_child(title)
	_add_button(vb, "مهمة جانبية", "side")
	_add_button(vb, "استدعاء تاكسي", "taxi")
	_add_button(vb, "رشوة الشرطة ($600)", "bribe")
	_add_button(vb, "علاج سريع ($150)", "heal")
	_add_button(vb, "شراء ذخيرة ($400)", "ammo")
	_add_button(vb, "المحطة التالية", "radio")
	_add_button(vb, "إحصائياتي وإنجازاتي", "stats")
	_add_button(vb, "حفظ الآن", "save")
	_add_button(vb, "تحميل", "load")
	_add_button(vb, "إغلاق", "close")
	panel.hide()


func _add_button(parent: Node, text: String, action: String) -> void:
	var btn := Button.new()
	btn.text = text
	if game.hud != null:
		btn.set("theme_override_fonts/font", game.hud.font)
	btn.set("theme_override_font_sizes/font_size", 16)
	btn.custom_minimum_size = Vector2(330, 34)
	btn.pressed.connect(_on_button.bind(action))
	parent.add_child(btn)


func _on_button(action: String) -> void:
	game.phone_action(action)
	if action == "close":
		toggle()


func toggle() -> void:
	open = not open
	panel.visible = open
	if game.player != null:
		game.player.phone_open = open
