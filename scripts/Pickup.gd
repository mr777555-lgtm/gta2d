extends Area2D
class_name Pickup

var kind := "money"
var amount := 50
var game: Node
var bob := 0.0


func setup(p_kind: String, p_amount: int) -> void:
	kind = p_kind
	amount = p_amount


func _ready() -> void:
	add_to_group("pickup")
	collision_layer = 32
	collision_mask = 2
	monitoring = true
	body_entered.connect(_on_body_entered)
	game = get_tree().get_first_node_in_group("game")


func _process(delta: float) -> void:
	bob += delta
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	match kind:
		"money":
			body.add_money(amount)
			game.hud.toast("+$%d" % amount)
		"health":
			body.heal(amount)
			game.hud.toast(game.l10n.t("+صحة %d", [amount]))
		"armor":
			body.add_armor(amount)
			game.hud.toast(game.l10n.t("+درع %d", [amount]))
		"ammo":
			body.add_ammo(amount)
			game.hud.toast(game.l10n.t("+ذخيرة %d", [amount]))
	game.audio.play_at("pickup", global_position, -4.0)
	game.on_pickup_collected(self)
	queue_free()


func _draw() -> void:
	var y := sin(bob * 3.0) * 2.0
	draw_circle(Vector2(0, y), 13, Color(0.0, 0.0, 0.0, 0.35))
	match kind:
		"money":
			draw_circle(Vector2(0, y), 10, Color(0.95, 0.80, 0.15))
			draw_rect(Rect2(Vector2(-4, y - 6), Vector2(8, 12)), Color(0.35, 0.28, 0.05), 2.0)
		"health":
			draw_circle(Vector2(0, y), 10, Color(0.90, 0.20, 0.20))
			draw_rect(Rect2(Vector2(-6, y - 2), Vector2(12, 4)), Color(1, 1, 1))
			draw_rect(Rect2(Vector2(-2, y - 6), Vector2(4, 12)), Color(1, 1, 1))
		"armor":
			draw_circle(Vector2(0, y), 10, Color(0.20, 0.50, 0.95))
			draw_circle(Vector2(0, y - 1), 5, Color(0.75, 0.88, 1.0))
		"ammo":
			draw_circle(Vector2(0, y), 10, Color(0.35, 0.38, 0.42))
			for i in 3:
				draw_rect(Rect2(Vector2(-6 + i * 5, y - 5), Vector2(3, 10)), Color(0.95, 0.75, 0.25))
