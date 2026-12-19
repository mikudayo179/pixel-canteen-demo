extends Node

# Original temporary cues. Each phrase is built once, then looped by the mixer.
const RATE := 11025
const RAIN_GAIN := 0.035
const THEMES := {
	"home": [294,0,349,440,0,330,262,0,247,0,294,392,0,0,262,0,
			220,262,330,0,392,0,294,0,262,0,247,0,220,0,0,0],
	"day": [659, 784, 880, 0, 784, 587, 523, 0, 440, 523, 659, 784, 587, 0, 392, 0,
			659, 784, 988, 880, 784, 0, 659, 587, 440, 523, 587, 392, 523, 0, 0, 0],
	"night": [330, 0, 392, 494, 587, 0, 494, 0, 440, 392, 330, 0, 294, 0, 0, 0,
			247, 294, 330, 0, 392, 440, 494, 0, 587, 494, 440, 392, 330, 0, 0, 0]
}
const BASS := {"home":[73,87,98,65,55,82,65,55],
		"day": [131, 196, 110, 147, 165, 131, 147, 131],
		"night": [82, 98, 110, 73, 82, 123, 110, 82]}
const CUES := {"pick": [659, 880], "cook": [392, 523], "ready": [880, 1175],
		"serve": [784, 1047], "miss": [330, 247], "open": [523, 784],
		"happy": [784, 1047, 1319], "unhappy": [392, 311, 196], "ui": [740]}

# Offline fixed-frame tests have no mixer clock. Keep their envelope logic active.
var _audible := DisplayServer.get_name() != "headless"
var music := 0.55
var effects := 0.8
var theme := ""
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
		_voices.append(_phrase([hz], 0.055, [], hz == 587))
	for id: String in THEMES:
		var duration := 0.34 if id == "day" else 0.44
		tracks[id] = _player()
		tracks[id].stream = _phrase(THEMES[id], duration, BASS[id], id == "day")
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

func _phrase(notes: Array, duration: float, bass := [], bright := false) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	var samples := PackedByteArray()
	var count := roundi(RATE * duration)
	samples.resize(notes.size() * count * 2)
	for beat in notes.size():
		var pitch := TAU * float(notes[beat]) / RATE
		var low := 0.0 if bass.is_empty() else TAU * float(bass[beat >> 2]) / RATE
		for i in count:
			var t := float(i) / count
			var envelope := minf(t * 18.0, 1.0) * (1.0 - t) * (1.0 - t)
			var tone := sin(pitch * i)
			if bright:
				tone += 0.19 * sin(2 * pitch * i)
			if not bass.is_empty():
				tone += sin(low * i) * (0.64 if beat % 2 == 0 else 0.25)
			samples.encode_s16((beat * count + i) * 2, int(tone * envelope * 15800.0))
	stream.data = samples
	if not bass.is_empty():
		stream.loop_end = notes.size() * count
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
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
	tracks[id].volume_db = _db(0.25 * music * fades[id])

func change_theme(id: String) -> void:
	theme = id
	if _audible and tracks.has(id) and not tracks[id].playing:
		_set_track_gain(id)
		tracks[id].play()

func _process(delta: float) -> void:
	_rain_gain = move_toward(_rain_gain,_rain_target,delta*1.25)
	_rain.volume_db = _db(effects*_rain_gain*RAIN_GAIN)
	if _rain_gain==0 and _rain.playing:
		_rain.stop()
	for id: String in tracks:
		var goal := 1.0 if id == theme else 0.0
		if fades[id] == goal:
			continue
		fades[id] = move_toward(fades[id], goal, delta / 0.85)
		_set_track_gain(id)
		if fades[id] == 0:
			tracks[id].stop()

func stop_all() -> void:
	_rain_target = 0
	theme = ""
	for channel: AudioStreamPlayer in get_children():
		channel.stop()
