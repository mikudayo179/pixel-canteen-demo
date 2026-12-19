extends Node

# Run with a real audio driver and no fixed FPS. Measure the mix before it
# reaches the speakers, independently of the listener's system volume.
var tap := AudioEffectCapture.new()
var failures := 0

func _ready() -> void:
	tap.buffer_length = 0.5
	AudioServer.add_bus_effect(0, tap)
	var sound := GameState.sound
	sound.change_theme("day")
	await get_tree().create_timer(0.92).timeout
	await _measure("day")
	sound.change_theme("night")
	await get_tree().create_timer(0.92).timeout
	await _measure("night")
	sound.change_theme("home")
	await get_tree().create_timer(0.92).timeout
	await _measure("home")
	sound.set_volume("music", 0)
	await get_tree().create_timer(0.16).timeout
	await _measure("muted music", true)
	sound.set_weather("rain")
	await get_tree().create_timer(0.95).timeout
	await _measure("scheduled rain")
	sound.set_weather("clear")
	await get_tree().create_timer(0.95).timeout
	await _measure("clear night", true)
	for id in sound.CUES:
		sound.play(id)
		await _measure(id)
		await get_tree().create_timer(0.4).timeout
	sound.blip(1.1, 1)
	await _measure("blip")
	sound.set_volume("effects", 0)
	await get_tree().create_timer(0.15).timeout
	sound.play("pick")
	await _measure("muted cue", true)
	sound.stop_all()
	AudioServer.remove_bus_effect(0, AudioServer.get_bus_effect_count(0) - 1)
	await get_tree().create_timer(0.25).timeout
	print("MIX_PASS" if failures == 0 else "MIX_FAIL")
	get_tree().quit(failures)

func _measure(label: String, silent := false) -> void:
	tap.clear_buffer()
	await get_tree().create_timer(0.24).timeout
	var frames := tap.get_buffer(tap.get_frames_available())
	var peak := 0.0
	for frame in frames:
		peak = maxf(peak, maxf(absf(frame.x), absf(frame.y)))
	print(label, " frames=", frames.size(), " peak=", snappedf(peak, 0.00001))
	if frames.is_empty() or (peak >= 0.0001 if silent else peak < 0.0001):
		failures += 1
