extends RefCounted

# Daily customers share the original roster, delivery and service clocks.
# The slot controls a chair only. Only a registered identity owns artwork.
const Track = preload("res://restaurant/pixel_track.gd")
const SHEETS := {
	"regular_blue":preload("res://assets/characters/regular_blue/side.png"),
	"regular_brown":preload("res://assets/characters/regular_brown/side.png"),
	"guest_green":preload("res://assets/characters/guest_green/side.png"),
	"guest_red":preload("res://assets/characters/guest_red/side.png"),
	"guest_grey":preload("res://assets/characters/guest_grey/side.png"),
}
const BOWL := Vector2(-27,14)
static var _atlases := {}
var track: Track
var _sheet: Texture2D
var _offset: Vector2
var _states: Dictionary
var _runtime: Dictionary
var _dialogue: Control
var _seat_x := 0.0
var _leaving := false
var _last_x := 0.0
var _draw_x := 0.0
var _draw_y := 0
var _clock := 0.0
var _wait_time := 0.0
var _window := 5.0
var _bites := 0.0

func _init(id: String) -> void:
	if not _atlases.has(id):
		_atlases[id] = JSON.parse_string(FileAccess.get_file_as_string("res://restaurant/%s.json" % id))
	_sheet = SHEETS[id]
	track = Track.new("side",_atlases[id])
	_offset = -Vector2(track.view.origin[0],track.view.origin[1])
	# Use the same release frame as the cook, even after Continue.
	var chef: Dictionary = Track.atlas.side
	var handoff: Dictionary = chef.clips[chef.events.served]
	for i in int(handoff.release):_window -= handoff.ms[i]*0.001
	track.select("eat")
	# Fit whole bites before the plate clears. Allow up to 10% compression.
	# A quick eater can finish early and rest with the chopsticks lowered.
	var seconds := track.period*0.001
	_bites = seconds*maxi(1,floori(_window*1.1/seconds))
	track.select("idle")

func bind(states: Dictionary, runtime: Dictionary, dialogue: Control) -> void:
	_states = states
	_runtime = runtime
	_dialogue = dialogue

func _walk(event: String, distance: float) -> void:
	track.select(event)
	track.advance(0.0,distance)

# The actor already walks out at 85 px/s and releases the slot immediately.
# Spend the first portion of that same trip getting up, then stride by actual
# *drawn* distance over the rest of the trip. Finish at the same doorway tick.
func _depart(actor, dx: float) -> void:
	if not _leaving:
		_leaving = true
		_seat_x = actor.position.x-dx
		_last_x = _seat_x
	var x: float = actor.position.x
	if track.name=="walk_right" or _seat_x<100.0:
		_seat_x = 0.0
	else:
		var path: float = _seat_x-actor.destination
		var travel := _seat_x-x
		var rise: Dictionary = track.view.clips.rise_right
		var lift := 0.0
		for ms in rise.ms:lift += 0.085*ms
		if travel<lift:
			_draw_x = travel
			track.select("rise")
			track.advance(absf(dx)/85.0)
			return
		x = _seat_x-path*(travel-lift)/(path-lift)
	_draw_x = x-actor.position.x
	_walk("walk_left",absf(_last_x-x))
	_last_x = x

# Seek from the saved time remaining. No new fields in the save, and no
# replay of warming the bowl or a past rating when a player continues.
func _timed(event: String, elapsed: float) -> void:
	if track.name!=track.view.events[event] or elapsed<_clock:
		track.select(event,true)
		_clock = 0.0
	track.advance(maxf(0.0,elapsed-_clock))
	_clock = elapsed

func _waiting(actor,delta: float) -> void:
	var event := "wait"
	if actor.speaking:
		event = "speak"
	elif _dialogue and _dialogue.visible and actor.look!=0:
		event = "listen" if actor.look>0 else "watch"
	elif track.view.events.has("glance"):
		_wait_time += delta
		if _wait_time>=3.4:
			event = "glance"
	track.select(event)
	if track.advance(delta) and event=="glance":
		_wait_time = -4.0

func update(actor, delta: float, dx: float, walking: bool, eating: bool) -> void:
	_draw_y = 88-roundi(actor.position.y)
	if actor.position.y==86:
		_draw_y = roundi(clampf((actor.position.x-28.0)/14.0,0,2))
	if actor.leaving:
		_depart(actor,dx)
		return
	if walking:
		if not is_zero_approx(dx):_walk("walk_right" if dx>0 else "walk_left",absf(dx))
		return
	if actor.standing:
		track.select("idle")
		track.advance(delta)
		return
	var state: String = _states.get(actor.role,"waiting")
	if eating and actor.dish!="":
		if actor.delivery and actor.delivery.transferring(actor.get_instance_id()):
			track.select("wait")
			return
		var hot: bool = track.view.events.has("warm") and actor.dish.ends_with("_soup")
		var left: float = _runtime.get("meal",{}).get(actor.role,5.0-actor.moment)
		var elapsed := maxf(0.0,_window-left)
		if not hot:
			elapsed = minf(elapsed*maxf(1.0,_bites/_window),_bites-0.001)
		_timed("warm" if hot else "eat",elapsed)
		return
	if state=="rated":
		_timed("happy" if actor.smiling else "calm",2.4-float(_runtime.meal[actor.role]))
		return
	if track.name=="walk_right":
		track.select("sit")
		return
	if track.name=="sit_right":
		if not track.advance(delta):return
		if track.view.events.has("brim") and not actor.speaking:
			track.select("brim")
			return
	if track.name=="brim_right" and not actor.speaking and not track.advance(delta):return
	_waiting(actor,delta)

func bowl_position() -> Vector2:
	if not track.clip.has("bowl"):return BOWL
	var at: Array = track.clip.bowl[track.index]
	return Vector2(at[0],at[1])

func draw(actor: Node2D, show_meal: bool) -> void:
	actor.draw_set_transform(Vector2(roundf(_draw_x),_draw_y))
	if not track.clip.has("support") or track.clip.support[track.index]==79:
		actor.cut(-16,79,32,4,"19132088")
	if show_meal:actor._draw_meal(bowl_position())
	var region := track.region()
	actor.draw_texture_rect_region(_sheet,Rect2(_offset,region.size),region)
	actor.draw_set_transform(Vector2.ZERO)
