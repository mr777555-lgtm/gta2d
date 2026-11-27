extends Node
class_name GameAudio

const RATE := 22050
const POOL_SIZE := 14

var sounds: Dictionary = {}
var players: Array = []
var players_2d: Array = []
var music_player: AudioStreamPlayer
var music_on := true
var stations := ["music", "music2", "music3"]
var station_names := ["راديو المدينة", "راديو الشارع", "راديو الليل"]
var station_index := 0
var game: Node


func _ready() -> void:
	game = get_tree().get_first_node_in_group("game")
	_build_sounds()
	for _i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
		var p2 := AudioStreamPlayer2D.new()
		add_child(p2)
		players_2d.append(p2)
	music_player = AudioStreamPlayer.new()
	music_player.stream = sounds["music"]
	music_player.volume_db = -22.0
	add_child(music_player)
	music_player.play()


func _build_sounds() -> void:
	sounds["shot"] = _make_stream("shot", 0.18, false)
	sounds["smg"] = _make_stream("smg", 0.10, false)
	sounds["shotgun"] = _make_stream("shotgun", 0.30, false)
	sounds["sniper"] = _make_stream("sniper", 0.26, false)
	sounds["reload"] = _make_stream("reload", 0.34, false)
	sounds["hit"] = _make_stream("hit", 0.12, false)
	sounds["explode"] = _make_stream("explode", 0.70, false)
	sounds["siren"] = _make_stream("siren", 1.0, true)
	sounds["engine"] = _make_stream("engine", 0.20, true)
	sounds["pickup"] = _make_stream("pickup", 0.22, false)
	sounds["cash"] = _make_stream("cash", 0.36, false)
	sounds["mission"] = _make_stream("mission", 0.70, false)
	sounds["ui"] = _make_stream("ui", 0.08, false)
	sounds["hurt"] = _make_stream("hurt", 0.22, false)
	sounds["music"] = _make_stream("music", 8.0, true)
	sounds["music2"] = _make_stream("music2", 8.0, true)
	sounds["music3"] = _make_stream("music3", 8.0, true)


func _make_stream(sound: String, duration: float, loop: bool) -> AudioStreamWAV:
	var count := int(duration * RATE)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var t := float(i) / float(RATE)
		var v := clampf(_sample(sound, t), -1.0, 1.0)
		var s := int(v * 32000.0)
		data[i * 2] = s & 0xFF
		data[i * 2 + 1] = (s >> 8) & 0xFF
	var stream := AudioStreamWAV.new()
	stream.data = data
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	return stream


func _sample(sound: String, t: float) -> float:
	var noise := randf() * 2.0 - 1.0
	match sound:
		"shot":
			return noise * exp(-t * 26.0) * 0.85 + sin(TAU * 95.0 * t) * exp(-t * 18.0) * 0.35
		"smg":
			return noise * exp(-t * 38.0) * 0.75 + sin(TAU * 150.0 * t) * exp(-t * 26.0) * 0.25
		"shotgun":
			return noise * exp(-t * 13.0) * 0.95 + sin(TAU * 60.0 * t) * exp(-t * 10.0) * 0.45
		"sniper":
			return noise * exp(-t * 20.0) * 0.8 + sin(TAU * 320.0 * t) * exp(-t * 14.0) * 0.4
		"reload":
			if t < 0.07:
				return noise * exp(-t * 60.0) * 0.5
			elif t > 0.16 and t < 0.23:
				return noise * exp(-(t - 0.16) * 60.0) * 0.6
			return 0.0
		"hit":
			return noise * exp(-t * 35.0) * 0.5 + sin(TAU * 220.0 * t) * exp(-t * 25.0) * 0.3
		"hurt":
			return sin(TAU * (180.0 - 90.0 * t) * t) * exp(-t * 8.0) * 0.5 + noise * exp(-t * 20.0) * 0.2
		"explode":
			var sweep := sin(TAU * (90.0 - 60.0 * t) * t)
			return noise * exp(-t * 5.5) * 0.9 + sweep * exp(-t * 4.0) * 0.5
		"siren":
			return sin(TAU * (560.0 + 260.0 * sin(TAU * 0.5 * t)) * t) * 0.28
		"engine":
			return sin(TAU * 55.0 * t) * 0.26 + sin(TAU * 110.0 * t) * 0.12 + (fmod(t * 55.0, 1.0) * 2.0 - 1.0) * 0.07
		"pickup":
			var notes := [523.0, 659.0, 784.0]
			var idx := mini(int(t * 13.0), 2)
			return sin(TAU * notes[idx] * t) * exp(-t * 5.0) * 0.4
		"cash":
			var notes2 := [784.0, 988.0, 1175.0]
			var idx2 := mini(int(t * 10.0), 2)
			return sin(TAU * notes2[idx2] * t) * exp(-t * 4.0) * 0.35
		"mission":
			var melody := [392.0, 523.0, 659.0, 784.0, 659.0, 784.0, 988.0]
			var idx3 := mini(int(t * 10.0), 6)
			return sin(TAU * melody[idx3] * t) * exp(-t * 2.5) * 0.35
		"ui":
			return sin(TAU * 880.0 * t) * exp(-t * 55.0) * 0.3
		"music", "music2", "music3":
			var bass_notes: Array = [55.0, 55.0, 65.4, 73.4, 55.0, 82.4, 65.4, 49.0]
			var lead_notes: Array = [220.0, 261.6, 329.6, 392.0, 329.6, 261.6, 220.0, 196.0]
			var tempo := 4.0
			if sound == "music2":
				bass_notes = [65.4, 73.4, 82.4, 73.4, 65.4, 98.0, 82.4, 73.4]
				lead_notes = [329.6, 392.0, 440.0, 523.3, 440.0, 392.0, 329.6, 293.7]
				tempo = 6.0
			elif sound == "music3":
				bass_notes = [49.0, 58.3, 65.4, 58.3, 55.0, 65.4, 73.4, 65.4]
				lead_notes = [196.0, 233.1, 261.6, 311.1, 261.6, 233.1, 196.0, 174.6]
				tempo = 3.0
			var beat := int(t * tempo) % 8
			var step := int(t * tempo * 2.0) % 8
			var bass := sin(TAU * bass_notes[beat] * t) * 0.24
			var lead := sin(TAU * lead_notes[step] * t) * 0.07
			var hat := noise * 0.025 if fmod(t * tempo * 2.0, 1.0) < 0.08 else 0.0
			return bass + lead + hat
	return 0.0


func play(sound: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if not sounds.has(sound):
		return
	for p in players:
		if not p.playing:
			p.stream = sounds[sound]
			p.volume_db = volume_db
			p.pitch_scale = pitch
			p.play()
			return


func play_at(sound: String, pos: Vector2, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if not sounds.has(sound):
		return
	for p in players_2d:
		if not p.playing:
			p.stream = sounds[sound]
			p.volume_db = volume_db
			p.pitch_scale = pitch
			p.global_position = pos
			p.play()
			return


func engine_stream() -> AudioStream:
	return sounds["engine"]


func toggle_music() -> void:
	music_on = not music_on
	if music_on:
		music_player.play()
	else:
		music_player.stop()


func next_station() -> void:
	station_index = (station_index + 1) % stations.size()
	music_player.stream = sounds[stations[station_index]]
	if music_on:
		music_player.play()
	play("ui", -8.0, 1.3)


func radio_name() -> String:
	return station_names[station_index]
