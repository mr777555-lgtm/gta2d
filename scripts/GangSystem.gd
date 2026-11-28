extends Node2D
class_name GangSystem

var zones: Array = []
var game: Node


func _ready() -> void:
	game = get_tree().get_first_node_in_group("game")
	_setup()


func _setup() -> void:
	zones.clear()
	var b: float = game.city.get_block()
	var data := [
		{"center": Vector2(b * 2.0, b * 2.0), "color": Color(0.90, 0.25, 0.25), "name": "حي الأحمر"},
		{"center": Vector2(b * 5.0, b * 4.0), "color": Color(0.25, 0.55, 0.95), "name": "حي الأزرق"},
		{"center": Vector2(b * 8.0, b * 3.0), "color": Color(0.35, 0.80, 0.35), "name": "حي الأخضر"}
	]
	for entry in data:
		var zone := {
			"center": entry["center"],
			"color": entry["color"],
			"name": entry["name"],
			"radius": b * 1.1,
			"control": "gang",
			"kills": 0,
			"members": []
		}
		zones.append(zone)
		for _i in 3:
			var ped := Ped.new()
			ped.gang_color = entry["color"]
			ped.global_position = game.city.random_sidewalk_point()
			game.add_child(ped)
			zone["members"].append(ped)
			ped.died.connect(_on_member_died.bind(zone))


func _process(_delta: float) -> void:
	if game.player == null:
		return
	for zone in zones:
		var members: Array = zone["members"]
		var near: bool = game.player.global_position.distance_to(zone["center"]) < zone["radius"]
		for m in members:
			if not is_instance_valid(m):
				continue
			m.hostile = near and zone["control"] != "player"
		queue_redraw()


func _on_member_died(_ped: Node2D, zone: Dictionary) -> void:
	if zone["control"] == "player":
		return
	zone["kills"] += 1
	if zone["kills"] >= 3:
		zone["control"] = "player"
		game.hud.toast(game.l10n.t("سيطرت على %s! +$50/دقيقة", [game.l10n.t(str(zone["name"]))]))
		game.stats.unlock("territory", "سيطرة على حي")
		game.save_game()


func controlled_count() -> int:
	var count := 0
	for zone in zones:
		if zone["control"] == "player":
			count += 1
	return count


func to_dict() -> Array:
	var out: Array = []
	for zone in zones:
		out.append({
			"control": zone["control"],
			"kills": zone["kills"]
		})
	return out


func from_dict(data: Array) -> void:
	for i in mini(data.size(), zones.size()):
		var entry: Dictionary = data[i]
		zones[i]["control"] = entry.get("control", "gang")
		zones[i]["kills"] = int(entry.get("kills", 0))
		if zones[i]["control"] == "player":
			for m in zones[i]["members"]:
				if is_instance_valid(m):
					m.queue_free()
			zones[i]["members"].clear()


func _draw() -> void:
	if game.hud == null or game.hud.font == null:
		return
	for zone in zones:
		var c: Color = zone["color"]
		var controlled: bool = zone["control"] == "player"
		draw_circle(zone["center"], zone["radius"], Color(c.r, c.g, c.b, 0.10 if controlled else 0.07))
		draw_arc(zone["center"], zone["radius"], 0.0, TAU, 40, Color(c.r, c.g, c.b, 0.7 if controlled else 0.4), 2.0)
		draw_string(game.hud.font, zone["center"] + Vector2(-60, -zone["radius"] - 8), zone["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(c.r, c.g, c.b, 0.9))
