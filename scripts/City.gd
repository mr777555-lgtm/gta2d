extends Node2D
class_name City

const BLOCK := 340.0
const ROAD := 120.0
const GRID := 10
const WORLD_SIZE := BLOCK * GRID

var lots: Array = []
var buildings_root: Node2D


func _ready() -> void:
	buildings_root = Node2D.new()
	buildings_root.name = "Buildings"
	add_child(buildings_root)
	_precompute()
	_build_colliders()
	queue_redraw()


func get_block() -> float:
	return BLOCK


func get_grid() -> int:
	return GRID


func get_world_size() -> float:
	return WORLD_SIZE


func _precompute() -> void:
	lots.clear()
	var inner := BLOCK - ROAD
	var gap := 8.0
	var lot_size := (inner - gap * 3.0) * 0.5
	for i in GRID:
		for j in GRID:
			for a in 2:
				for b in 2:
					var center := Vector2(
						i * BLOCK + ROAD * 0.5 + gap + lot_size * 0.5 + a * (lot_size + gap),
						j * BLOCK + ROAD * 0.5 + gap + lot_size * 0.5 + b * (lot_size + gap)
					)
					var district := "residential"
					if center.x < WORLD_SIZE / 3.0:
						district = "industrial"
					elif center.x > WORLD_SIZE * 2.0 / 3.0:
						district = "downtown"
					var is_water := district != "downtown" and randf() < 0.035
					lots.append({
						"center": center,
						"size": lot_size,
						"park": not is_water and randf() < 0.10,
						"water": is_water,
						"district": district,
						"color": _random_building_color(district),
						"height": randi_range(3, 6) if district == "downtown" else randi_range(1, 3),
						"tree": randi_range(0, 2)
					})


func _random_building_color(district: String) -> Color:
	var palette: Array
	match district:
		"industrial":
			palette = [Color(0.34, 0.33, 0.30), Color(0.40, 0.35, 0.28), Color(0.30, 0.32, 0.33)]
		"downtown":
			palette = [Color(0.24, 0.34, 0.48), Color(0.28, 0.40, 0.52), Color(0.32, 0.36, 0.50)]
		_:
			palette = [Color(0.36, 0.31, 0.32), Color(0.28, 0.35, 0.34), Color(0.38, 0.36, 0.30)]
	return palette[randi_range(0, palette.size() - 1)]


func _build_colliders() -> void:
	for lot in lots:
		if lot["park"] or lot["water"]:
			continue
		var body := StaticBody2D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		body.position = lot["center"]
		var col := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(lot["size"] - 6, lot["size"] - 6)
		col.shape = rect
		body.add_child(col)
		buildings_root.add_child(body)


func _draw() -> void:
	var grass := Color(0.12, 0.16, 0.14)
	var road := Color(0.13, 0.14, 0.16)
	var line := Color(0.75, 0.72, 0.35, 0.55)
	var walk := Color(0.30, 0.32, 0.33)

	draw_rect(Rect2(Vector2.ZERO, Vector2(WORLD_SIZE, WORLD_SIZE)), grass)

	for i in GRID + 1:
		var x := i * BLOCK - ROAD * 0.5
		draw_rect(Rect2(x, 0, ROAD, WORLD_SIZE), road)
		var y := i * BLOCK - ROAD * 0.5
		draw_rect(Rect2(0, y, WORLD_SIZE, ROAD), road)

	for i in GRID + 1:
		for y in range(0, int(WORLD_SIZE), 64):
			draw_rect(Rect2(i * BLOCK - 2, y, 4, 30), line)
		for x in range(0, int(WORLD_SIZE), 64):
			draw_rect(Rect2(x, i * BLOCK - 2, 30, 4), line)

	for i in GRID + 1:
		for j in GRID + 1:
			var signal_pos := Vector2(i * BLOCK + 48, j * BLOCK + 48)
			var green := (i + j) % 2 == 0
			draw_rect(Rect2(signal_pos, Vector2(7, 7)), Color(0.15, 0.55, 0.2) if green else Color(0.75, 0.15, 0.12))
			draw_circle(signal_pos + Vector2(-40, -40), 4, Color(0.95, 0.88, 0.5, 0.45))

	for lot in lots:
		var c: Vector2 = lot["center"]
		var s: float = lot["size"]
		var r := Rect2(c - Vector2(s * 0.5, s * 0.5), Vector2(s, s))
		if lot["water"]:
			draw_rect(r, Color(0.12, 0.32, 0.48))
			draw_line(c + Vector2(-30, -12), c + Vector2(10, -12), Color(0.35, 0.65, 0.80, 0.6), 2.0)
			draw_line(c + Vector2(-10, 12), c + Vector2(30, 12), Color(0.35, 0.65, 0.80, 0.6), 2.0)
		elif lot["park"]:
			draw_rect(r, Color(0.18, 0.34, 0.20))
			draw_circle(c + Vector2(-14, 10), 11, Color(0.16, 0.28, 0.14))
			draw_circle(c + Vector2(16, -12), 9, Color(0.16, 0.28, 0.14))
			draw_circle(c + Vector2(6, 22), 8, Color(0.16, 0.28, 0.14))
		else:
			draw_rect(r, walk)
			var inner := Rect2(
				c - Vector2((s - 10) * 0.5, (s - 10) * 0.5),
				Vector2(s - 10, s - 10)
			)
			draw_rect(inner, lot["color"])
			var rows: int = lot["height"]
			for wy in rows:
				for wx in 2:
					var wpos := inner.position + Vector2(12 + wx * 34, 14 + wy * 26)
					draw_rect(Rect2(wpos, Vector2(18, 12)), Color(0.85, 0.82, 0.45, 0.85))


func lane_offset(dir: Vector2) -> Vector2:
	if absf(dir.x) >= absf(dir.y):
		return Vector2(0.0, 30.0 * signf(dir.x))
	return Vector2(-30.0 * signf(dir.y), 0.0)


func intersection_point(cell: Vector2i, dir: Vector2) -> Vector2:
	return Vector2(cell.x * BLOCK, cell.y * BLOCK) + lane_offset(dir)


func nearest_intersection(p: Vector2) -> Vector2i:
	return Vector2i(
		clampi(roundi(p.x / BLOCK), 0, GRID),
		clampi(roundi(p.y / BLOCK), 0, GRID)
	)


func is_valid_cell(c: Vector2i) -> bool:
	return c.x >= 0 and c.x <= GRID and c.y >= 0 and c.y <= GRID


func random_road_point() -> Vector2:
	var i := randi_range(1, GRID - 1)
	var j := randi_range(1, GRID - 1)
	var dirs := [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]
	var d: Vector2 = dirs[randi_range(0, 3)]
	return Vector2(i * BLOCK, j * BLOCK) + d * randf_range(BLOCK * 0.25, BLOCK * 0.75) + lane_offset(d)


func random_sidewalk_point() -> Vector2:
	var i := randi_range(0, GRID - 1)
	var j := randi_range(0, GRID - 1)
	var x0 := i * BLOCK + ROAD * 0.5 + 12
	var x1 := (i + 1) * BLOCK - ROAD * 0.5 - 12
	var y0 := j * BLOCK + ROAD * 0.5 + 12
	var y1 := (j + 1) * BLOCK - ROAD * 0.5 - 12
	match randi_range(0, 3):
		0:
			return Vector2(randf_range(x0, x1), y0)
		1:
			return Vector2(randf_range(x0, x1), y1)
		2:
			return Vector2(x0, randf_range(y0, y1))
		_:
			return Vector2(x1, randf_range(y0, y1))


func clamp_to_world(p: Vector2) -> Vector2:
	return Vector2(clampf(p.x, 20.0, WORLD_SIZE - 20.0), clampf(p.y, 20.0, WORLD_SIZE - 20.0))
