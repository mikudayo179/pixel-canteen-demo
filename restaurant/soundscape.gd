extends Node

# Music by 乌鸦Producer. Load only the playing and fading streams.
const RATE := 11025
const RAIN_GAIN := 0.035
const FADE_SECONDS := 1.35
const PREP := ["lantern", "night_view", "leisure", "campus", "sun"]
const THEMES := ["title", "day", "underground", "home", "night", "jiang", "case",
	"closing", "memory", "roof"] + PREP
const CUES := {"pick": [659, 880], "cook": [392, 523], "ready": [880, 1175],
		"serve": [784, 1047], "miss": [330, 247], "open": [523, 784],
		"happy": [784, 1047, 1319], "unhappy": [392, 311, 196], "ui": [740]}

# Offline fixed-frame tests have no mixer clock. Keep their envelope logic active.
var _audible := DisplayServer.get_name() != "headless"
var music := 0.55
var effects := 0.8
var theme := ""
var _last_prep := ""
var _prep_day := -1
var _random := RandomNumberGenerator.new()
var _night_resume := 0.0
var tracks: Dictionary[String, AudioStreamPlayer] = {}
var fades: Dictionary[String, float] = {}
var _sounds := {}
var _voices: Array[AudioStreamWAV] = []
var _voice: AudioStreamPlayer
var _cue: AudioStreamPlayer
var _ui: AudioStreamPlayer
var _rain: AudioStreamPlayer
var _rain_gain := 0.0
var _rain_target := 0.0

func set_weather(kind: String) -> void:
	_rain_target = 1.0 if kind=="rain" else 0.0
	if _audible and kind=="rain" and not _rain.playing:
		_rain.play()

func _shower() -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.mix_rate = RATE
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	var samples := PackedByteArray()
	var generator := RandomNumberGenerator.new()
	generator.seed = 1940
	var tone := 0.0
	samples.resize(RATE*4)
	for i in RATE*2:
		tone = tone*0.73+generator.randf_range(-0.24,0.24)
		samples.encode_s16(i*2,int(tone*16000))
	stream.data = samples
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = RATE*2
	return stream

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_voice = _player()
	_cue = _player()
	_ui = _player()
	_rain = _player()
	_rain.stream = _shower()
	_rain.volume_db = -100
	for id: String in CUES:
		_sounds[id] = _phrase(CUES[id], 0.055 if id == "ui" else 0.115)
	for hz in [392, 587]:
		_voices.append(_phrase([hz], 0.055, hz == 587))
	for id: String in THEMES:
		tracks[id] = _player()
		fades[id] = 0.0
	set_volume("effects", effects)
	get_tree().node_added.connect(_connect_button)

func _player() -> AudioStreamPlayer:
	var channel := AudioStreamPlayer.new()
	add_child(channel)
	return channel

func _connect_button(node: Node) -> void:
	if node is BaseButton:
		var cue := play.bind("ui")
		if not node.button_down.is_connected(cue):
			node.button_down.connect(cue)

func _phrase(notes: Array, duration: float, bright := false) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	var samples := PackedByteArray()
	var count := roundi(RATE * duration)
	samples.resize(notes.size() * count * 2)
	for beat in notes.size():
		var pitch := TAU * float(notes[beat]) / RATE
		for i in count:
			var t := float(i) / count
			var envelope := minf(t * 18.0, 1.0) * (1.0 - t) * (1.0 - t)
			var tone := sin(pitch * i)
			if bright:
				tone += 0.19 * sin(2 * pitch * i)
			samples.encode_s16((beat * count + i) * 2, int(tone * envelope * 15800.0))
	stream.data = samples
	return stream

func play(id: String) -> void:
	if not _audible or not _sounds.has(id) or effects <= 0:
		return
	var channel := _ui if id == "ui" else _cue
	channel.stream = _sounds[id]
	channel.play()

func blip(pitch: float, tone: int) -> void:
	if not _audible or effects <= 0:
		return
	_voice.stream = _voices[clampi(tone, 0, _voices.size() - 1)]
	_voice.pitch_scale = clampf(pitch, 0.5, 2.0)
	_voice.play()

func set_volume(kind: String, gain: float) -> void:
	if kind == "music":
		music = clampf(gain, 0, 1)
		for id: String in tracks:
			_set_track_gain(id)
	else:
		effects = clampf(gain, 0, 1)
		_cue.volume_db = _db(effects * 0.35)
		_voice.volume_db = _db(effects * 0.18)
		_ui.volume_db = _db(effects * 0.22)

func _db(gain: float) -> float:
	return linear_to_db(gain) if gain > 0 else -100.0

func _set_track_gain(id: String) -> void:
	# Ogg copies are matched to -26.5 LUFS before the player's music slider.
	tracks[id].volume_db = _db(music * fades[id])

func begin_prep(day: int) -> void:
	# Choose once per shift. Keep the same track across pauses and same-day reloads.
	if day != _prep_day:
		var pool := PREP.duplicate()
		pool.erase(_last_prep)
		_last_prep = pool[_random.randi_range(0, pool.size() - 1)]
		_prep_day = day
	change_theme(_last_prep)

func change_theme(id: String) -> void:
	if id == theme:
		return
	if id == "jiang" and theme == "night" and tracks.night.playing:
		_night_resume = tracks.night.get_playback_position()
	var offset := _night_resume if id == "night" and theme == "jiang" else 0.0
	if id != "jiang":
		_night_resume = 0.0
	theme = id
	if not _audible or id.is_empty() or not tracks.has(id) or tracks[id].playing:
		return
	var song := load("res://assets/music/%s.ogg" % id) as AudioStreamOggVorbis
	if song == null:
		return
	song.loop = true
	tracks[id].stream = song
	_set_track_gain(id)
	tracks[id].play(offset)

func _process(delta: float) -> void:
	_rain_gain = move_toward(_rain_gain,_rain_target,delta*1.25)
	_rain.volume_db = _db(effects*_rain_gain*RAIN_GAIN)
	if _rain_gain==0 and _rain.playing:
		_rain.stop()
	for id: String in tracks:
		var goal := 1.0 if id == theme else 0.0
		if fades[id] != goal:
			fades[id] = move_toward(fades[id], goal, delta / FADE_SECONDS)
			_set_track_gain(id)
		# Two changes in one frame can leave an outgoing track at zero.
		if goal == 0 and fades[id] == 0 and tracks[id].stream != null:
			tracks[id].stop()
			tracks[id].stream = null

func stop_all() -> void:
	_rain_target = 0
	theme = ""
	_night_resume = 0.0
	for id: String in tracks:
		fades[id] = 0.0
		tracks[id].stream = null
	for channel: AudioStreamPlayer in get_children():
		channel.stop()
