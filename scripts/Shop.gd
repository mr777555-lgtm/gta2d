extends Area2D
class_name Shop

var shop_type := "cars"
var shop_label := "SHOP"
var price := 100
var game: Node
var label_node: Label


func setup(p_type: String, p_label: String, p_price: int) -> void:
	shop_type = p_type
	shop_label = p_label
	price = p_price


func _ready() -> void:
	add_to_group("shop")
	collision_layer = 32
	collision_mask = 2
	monitoring = true
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	game = get_tree().get_first_node_in_group("game")
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(70, 70)
	col.shape = rect
	add_child(col)

	label_node = Label.new()
	label_node.text = game.l10n.t(shop_label)
	if game.hud != null and game.hud.font != null:
		label_node.set("theme_override_fonts/font", game.hud.font)
	label_node.set("theme_override_font_sizes/font_size", 15)
	label_node.text_direction = Control.TEXT_DIRECTION_RTL
	label_node.language = &"ar"
	label_node.position = Vector2(-90, -70)
	label_node.size = Vector2(180, 26)
	label_node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(label_node)
	game.l10n.changed.connect(apply_language)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.near_shop = self
		game.hud.set_prompt(game.l10n.t("اضغط E: %s  ($%d)", [game.l10n.t(shop_label), price]))


func _on_body_exited(body: Node2D) -> void:
	if body.near_shop == self:
		body.near_shop = null
		game.hud.set_prompt("")


func _draw() -> void:
	var col := Color(0.2, 0.8, 0.9)
	if shop_type == "guns":
		col = Color(0.95, 0.55, 0.2)
	elif shop_type == "safehouse":
		col = Color(0.65, 0.45, 0.95)
	elif shop_type == "pizza":
		col = Color(0.95, 0.35, 0.35)
	elif shop_type == "gym":
		col = Color(0.35, 0.85, 0.55)
	elif shop_type == "garage":
		col = Color(0.55, 0.60, 0.65)
	elif shop_type == "business":
		col = Color(0.95, 0.80, 0.25)
	draw_circle(Vector2.ZERO, 26, Color(col.r, col.g, col.b, 0.22))
	draw_arc(Vector2.ZERO, 26, 0.0, TAU, 24, col, 2.0)
	draw_rect(Rect2(Vector2(-14, -14), Vector2(28, 28)), col)
	draw_rect(Rect2(Vector2(-5, -5), Vector2(10, 10)), Color(0.05, 0.06, 0.08))


func interact(player: Node2D) -> void:
	if player.money < price:
		game.hud.toast(game.l10n.t("فلوسك مش كفاية!"))
		game.audio.play("ui", 0.0, 0.7)
		return
	player.add_money(-price)
	game.audio.play("cash")
	match shop_type:
		"cars":
			game.buy_car(global_position)
		"guns":
			game.buy_ammo(player)
		"safehouse":
			game.buy_safehouse(global_position)
		"pizza":
			player.heal(100)
			game.hud.toast(game.l10n.t("أكلت وجبة — صحة كاملة"))
		"gym":
			player.max_health += 20
			player.max_stamina += 20
			player.heal(20)
			player.stamina = player.max_stamina
			game.hud.toast(game.l10n.t("الجيم: صحة وطاقة قصوى +20"))
		"garage":
			if player.in_car != null and is_instance_valid(player.in_car):
				player.in_car.health = 100
				game.hud.toast(game.l10n.t("اتصلحت العربيّة"))
			else:
				game.hud.toast(game.l10n.t("ادخل عربية أولاً"))
		"business":
			game.buy_business(shop_label)
	game.save_game()


func apply_language(_lang: String = "") -> void:
	if game == null or game.l10n == null or label_node == null:
		return
	label_node.text = game.l10n.t(shop_label)
	label_node.text_direction = Control.TEXT_DIRECTION_RTL if game.l10n.is_arabic() else Control.TEXT_DIRECTION_LTR
