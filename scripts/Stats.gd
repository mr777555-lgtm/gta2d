extends Node
class_name PlayerStats

signal xp_changed(level: int, xp: int, needed: int)
signal achievement_unlocked(title: String)

var level := 1
var xp := 0
var kills := 0
var missions := 0
var distance := 0.0
var money_earned := 0
var stunts := 0
var packages := 0
var achievements: Dictionary = {}
var game: Node


func _ready() -> void:
	game = get_tree().get_first_node_in_group("game")
	_emit()


func _emit() -> void:
	xp_changed.emit(level, xp, needed_xp())


func needed_xp() -> int:
	return 100 * level


func add_xp(amount: int) -> void:
	xp += amount
	while xp >= needed_xp():
		xp -= needed_xp()
		level += 1
		var p: Node2D = game.player
		p.max_health += 10
		p.max_stamina += 8
		p.heal(10)
		game.hud.toast(game.l10n.t("Level %d! صحة وطاقة أكتر", [level]))
		game.audio.play("mission", -10.0, 1.2)
	_emit()


func unlock(key: String, title: String) -> void:
	if achievements.has(key):
		return
	achievements[key] = true
	achievement_unlocked.emit(title)
	game.hud.toast("🏆 " + game.l10n.t(title))
	game.audio.play("mission", -4.0)
	add_xp(50)


func record_kill() -> void:
	kills += 1
	add_xp(15)
	if kills >= 10:
		unlock("kills10", "عشرة أعداء")


func record_mission() -> void:
	missions += 1
	add_xp(80)
	if missions >= 5:
		unlock("missions5", "خلصت كل المهمات")


func add_distance(amount: float) -> void:
	distance += amount
	if distance > 10000.0:
		unlock("drive10k", "10 كم قيادة")


func earn(amount: int) -> void:
	money_earned += amount
	if money_earned >= 10000:
		unlock("rich", "جمعت 10 آلاف")


func add_stunt() -> void:
	stunts += 1
	add_xp(25)
	if stunts >= 5:
		unlock("stunts5", "خمسة قفزات")


func add_package() -> void:
	packages += 1
	add_xp(40)
	if packages >= 8:
		unlock("packages8", "ثمانية طرود مخفية")


func to_dict() -> Dictionary:
	return {
		"level": level,
		"xp": xp,
		"kills": kills,
		"missions": missions,
		"distance": distance,
		"money_earned": money_earned,
		"stunts": stunts,
		"packages": packages,
		"achievements": achievements
	}


func from_dict(data: Dictionary) -> void:
	level = maxi(1, int(data.get("level", 1)))
	xp = maxi(0, int(data.get("xp", 0)))
	kills = int(data.get("kills", 0))
	missions = int(data.get("missions", 0))
	distance = float(data.get("distance", 0.0))
	money_earned = int(data.get("money_earned", 0))
	stunts = int(data.get("stunts", 0))
	packages = int(data.get("packages", 0))
	var saved: Variant = data.get("achievements", {})
	if typeof(saved) == TYPE_DICTIONARY:
		achievements = saved
	_emit()
