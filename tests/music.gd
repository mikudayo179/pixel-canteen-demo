extends Node

# Run in an isolated copy with an active mixer, without --fixed-fps.
var sound := GameState.sound
var errors := 0

func _check(ok: bool, label: String) -> void:
	if not ok:
		errors += 1
		push_error(label)

func _ready() -> void:
	# The silent output bus still runs all players, including the Ogg decoder.
	AudioServer.set_bus_mute(0,true)
	print("driver ",AudioServer.get_driver_name())
	GameState.checkpoint_path = "user://music_no_save.cfg"
	var controls := preload("res://restaurant/audio_controls.gd").new()
	add_child(controls)
	_check(controls.find_children("*","HSlider",true,false).size()==2 and controls.get_child_count()==6, "volume sliders only")
	_check(sound.PREP.size()==5, "five prep tracks")
	var drawn := {}
	sound._random.seed = 2819
	var last := ""
	for day in range(1, 41):
		sound.begin_prep(day)
		_check(sound.PREP.has(sound.theme) and sound.theme != last, "shuffle without immediate repeat")
		last = sound.theme
		drawn[last] = true
		sound.begin_prep(day)
		_check(sound.theme == last, "same shift")
	_check(drawn.size()==5, "all five tracks drawn")
	print("Prep pool ", drawn.keys())
	for id: String in sound.THEMES:
		sound.change_theme(id)
		var player := sound.tracks[id]
		if not (player.playing and player.stream is AudioStreamOggVorbis):
			_check(false, "play " + id)
			continue
		var stream := player.stream as AudioStreamOggVorbis
		_check(stream.loop and stream.get_length()>90, "valid stream " + id)
		player.seek(stream.get_length()-0.15)
		await get_tree().create_timer(0.45).timeout
		var pos := player.get_playback_position()
		print("loop ",id," ",pos)
		_check(player.playing and pos>0 and pos<2.0, "loop boundary " + id)
	sound.change_theme("night")
	await get_tree().create_timer(1.5).timeout
	var cursor := sound.tracks.night.get_playback_position()
	sound.change_theme("jiang")
	await get_tree().create_timer(0.45).timeout
	_check(sound.fades.night>0 and sound.fades.jiang>0, "overlap")
	await get_tree().create_timer(1.2).timeout
	_check(sound.tracks.night.stream==null, "unload after fade")
	controls.hide()
	controls.show()
	_check(sound.theme=="jiang", "opening volume controls keeps the story cue")
	sound.change_theme("night")
	await get_tree().create_timer(0.24).timeout
	var resumed := sound.tracks.night.get_playback_position()
	print("rain return ",cursor," -> ",resumed)
	_check(resumed>=cursor and resumed<cursor+0.8,"resume rain")
	sound.change_theme("day")
	await get_tree().create_timer(1.55).timeout
	var street := sound.tracks.day.get_playback_position()
	sound.change_theme("underground",1.0,0.12)
	await get_tree().create_timer(1.55).timeout
	sound.change_theme("day")
	await get_tree().create_timer(0.25).timeout
	var returned := sound.tracks.day.get_playback_position()
	_check(returned>=street and returned<street+0.8, "return to street without restarting")
	sound.change_theme("night")
	await get_tree().create_timer(1.5).timeout
	var same := sound.tracks.night.get_playback_position()
	var before := sound.music
	sound.change_theme("night",0.4)
	await get_tree().create_timer(0.9).timeout
	_check(sound.tracks.night.get_playback_position()>same and sound.music==before and is_equal_approx(sound._trim,0.4), "quiet scene keeps cursor and slider")
	sound.play("ready")
	sound.play("collect")
	_check(sound._alert.playing and not sound._cue.playing, "instant pickup leaves the ready cue clear")
	sound.play("paid")
	sound.play("heat")
	_check(sound._alert.playing and sound._till.playing and sound._cue.playing,"independent kitchen, ready and payment")
	sound.set_volume("effects",0.0)
	for channel: AudioStreamPlayer in [sound._alert,sound._till,sound._cue,sound._feet]:
		_check(channel.volume_db<=-99.0,"mute active cues")
	sound.change_theme("case")
	sound.change_theme("")
	await get_tree().create_timer(1.55).timeout
	for player: AudioStreamPlayer in sound.tracks.values():
		_check(not player.playing and player.stream==null,"silence")
	sound.stop_all()
	print("MUSIC_PASS" if not errors else "MUSIC_FAIL")
	get_tree().quit(errors)
