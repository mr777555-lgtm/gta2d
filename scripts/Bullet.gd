extends Area2D
class_name Bullet

var velocity := Vector2.ZERO
var team := "player"
var damage := 12
var life := 1.2
var ignore_body: Node2D = null


func _ready() -> void:
	collision_layer = 16
	collision_mask = 1 | 2 | 4 | 8
	monitoring = true
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	position += velocity * delta
	life -= delta
	if life <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body == ignore_body:
		return
	if team == "player":
		if body.is_in_group("player"):
			return
		if body.has_method("take_damage"):
			body.take_damage(damage, self)
	else:
		if body.is_in_group("player") and body.has_method("take_damage"):
			body.take_damage(damage, self)
	queue_free()
