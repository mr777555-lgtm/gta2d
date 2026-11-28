extends CanvasLayer
class_name BigMap

var game: Node
var canvas: Control
var open := false


class MapCanvas extends Control:
	var game: Node

	func _draw() -> void:
		if game == null or game.city == null:
			return
		var ws: float = game.city.get_world_size()
		var bs: float = game.city.get_block()
		var scale_map: float = minf(size.x / ws, size.y / ws) * 0.88
		var offs := (size - Vector2(ws * scale_map, ws * scale_map)) * 0.5
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.05, 0.92))
		draw_rect(Rect2(offs, Vector2(ws * scale_map, ws * scale_map)), Color(0.10, 0.13, 0.12))
		for i in game.city.get_grid() + 1:
			draw_rect(Rect2(offs + Vector2((i * bs - 6) * scale_map, 0), Vector2(12 * scale_map, ws * scale_map)), Color(0.34, 0.36, 0.38))
			draw_rect(Rect2(offs + Vector2(0, (i * bs - 6) * scale_map), Vector2(ws * scale_map, 12 * scale_map)), Color(0.34, 0.36, 0.38))
		if game.gangs != null:
			for zone in game.gangs.zones:
				var c: Color = zone["color"]
				var ctrl: bool = zone["control"] == "player"
				draw_circle(offs + zone["center"] * scale_map, zone["radius"] * scale_map, Color(c.r, c.g, c.b, 0.18 if ctrl else 0.10))
				draw_arc(offs + zone["center"] * scale_map, zone["radius"] * scale_map, 0.0, TAU, 28, Color(c.r, c.g, c.b, 0.8), 2.0)
		for s in game.shops:
			if is_instance_valid(s):
				draw_circle(offs + s.global_position * scale_map, 5, Color(0.95, 0.5, 0.95))
		if game.mission != null and game.mission.marker != null and game.mission.marker.active:
			draw_circle(offs + game.mission.marker.target * scale_map, 6, Color(1.0, 0.85, 0.1))
		if game.side_mission != null and game.side_mission.marker != null and game.side_mission.marker.active:
			draw_circle(offs + game.side_mission.marker.target * scale_map, 6, Color(0.25, 0.9, 1.0))
		for p in game.packages:
			if is_instance_valid(p):
				draw_circle(offs + p.global_position * scale_map, 4, Color(1.0, 0.8, 0.2))
		for c in game.cars:
			if not is_instance_valid(c):
				continue
			var col := Color(0.35, 0.45, 1.0) if c.driver == "police" else Color(0.8, 0.8, 0.82)
			draw_circle(offs + c.global_position * scale_map, 3, col)
		if game.player != null:
			draw_circle(offs + game.player.global_position * scale_map, 7, Color(0.2, 0.75, 1.0))
		if game.hud != null and game.hud.font != null:
			draw_string(game.hud.font, Vector2(24, 36), game.l10n.t("الخريطة — اضغط Tab للإغلاق"), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1, 1, 1, 0.9))


func _ready() -> void:
	game = get_tree().get_first_node_in_group("game")
	canvas = MapCanvas.new()
	canvas.game = game
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(canvas)
	canvas.hide()
	game.l10n.changed.connect(_on_language_changed)


func _on_language_changed(_lang: String) -> void:
	if canvas != null:
		canvas.queue_redraw()


func toggle() -> void:
	open = not open
	canvas.visible = open
	if open:
		canvas.queue_redraw()


func _process(_delta: float) -> void:
	if open:
		canvas.queue_redraw()
