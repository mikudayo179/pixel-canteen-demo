extends RefCounted

# Daily customers share the original roster, delivery and service clocks.
# The slot controls a chair only. Only a registered identity owns artwork.
const Track = preload("res://restaurant/pixel_track.gd")
const Expressions = preload("res://restaurant/expressions.gd")
const SHEETS := {
	"east_fish":preload("res://assets/characters/east_fish/side.png"),
	"time_buyer":preload("res://assets/characters/time_buyer/side.png"),
	"fish_carrier":preload("res://assets/characters/fish_carrier/side.png"),
	"port_guide":preload("res://assets/characters/port_guide/side.png"),
	"ticket_clerk":preload("res://assets/characters/ticket_clerk/side.png"),
	"reader_clerk":preload("res://assets/characters/reader_clerk/side.png"),
	"bookkeeper":preload("res://assets/characters/bookkeeper/side.png"),
	"claimant":preload("res://assets/characters/claimant/side.png"),
	"advance_guest":preload("res://assets/characters/advance_guest/side.png"),
	"courier":preload("res://assets/characters/courier/side.png"),
	"open_collar":preload("res://assets/characters/open_collar/side.png"),
	"meal_runner":preload("res://assets/characters/meal_runner/side.png"),
	"guarantee_chief":preload("res://assets/characters/guarantee_chief/side.png"),
	"frozen_vendor":preload("res://assets/characters/frozen_vendor/side.png"),
	"last_rider":preload("res://assets/characters/last_rider/side.png"),
	"fan_four":preload("res://assets/characters/fan_four/side.png"),
	"fan_box":preload("res://assets/characters/fan_box/side.png"),
	"fan_roll":preload("res://assets/characters/fan_roll/side.png"),
	"fan_cap":preload("res://assets/characters/fan_cap/side.png"),
	"wei_partner":preload("res://assets/characters/wei_partner/side.png"),
	"luoxiao":preload("res://assets/characters/luoxiao/side.png"),
	"jiyuan":preload("res://assets/characters/jiyuan/side.png"),
	"m08":preload("res://assets/characters/m08/side.png"),
	"minato":preload("res://assets/characters/minato/side.png"),
	"mei":preload("res://assets/characters/mei/side.png"),
	"qiu":preload("res://assets/characters/qiu/side.png"),
	"han":preload("res://assets/characters/han/side.png"),
	"wei":preload("res://assets/characters/wei/side.png"),
	"apprentice_tall":preload("res://assets/characters/apprentice_tall/side.png"),
	"apprentice_short":preload("res://assets/characters/apprentice_short/side.png"),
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
var _was_seated := false
var _last_x := 0.0
var _draw_x := 0.0
var _draw_y := 0
var _clock := 0.0
var _wait_time := 0.0
var _window := 5.0
var _bites := 0.0
var _can_eat: bool

var _identity: String
var _context: String
var _pending := ""
var _from_line := false
var _restart := false

func _init(id: String, context := "side") -> void:
	_identity = id
	_context = context
	if not _atlases.has(id):
		_atlases[id] = JSON.parse_string(FileAccess.get_file_as_string("res://restaurant/%s.json" % id))
	_sheet = SHEETS[id]
	track = Track.new("side",_atlases[id])
	_offset = -Vector2(track.view.origin[0],track.view.origin[1])
	# A visitor can use the same stool and dialogue path without a meal.
	_can_eat = track.view.events.has("eat")
	if not _can_eat:
		track.select("idle")
		return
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
	if actor.standing or track.name=="walk_right" or _seat_x<100.0:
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

# Only authored gestures can be requested. Service actions and props from
# other roles cannot be selected by entering their atlas keys in a line.
func perform(label: String) -> bool:
	var event: String = Expressions.catalog.get(_identity,{}).get("gestures",{}).get(label,"")
	if event.is_empty() or not track.view.events.has(event):return false
	_pending = event
	_restart = true
	_from_line = false
	return true

func line_started(row: Dictionary, speaking: bool) -> void:
	_pending = Expressions.resolve(row,_identity,speaking,track.view)
	perform(Expressions.cue(row,"gestures",_identity))
	_from_line = true
	_restart = true

func _perform(pose: String, delta: float) -> bool:
	if _pending.is_empty():return false
	var name: String = track.view.events[_pending]
	if track.view.clips[name].get("pose")!=pose or (_from_line and _dialogue and not _dialogue.visible):
		_pending = ""
		return false
	track.select(_pending,_restart)
	_restart = false
	if track.advance(delta):_pending = ""
	return true

func update(actor, delta: float, dx: float, walking: bool, eating: bool) -> void:
	var rated: bool = _can_eat and _states.get(actor.role)=="rated"
	eating = _can_eat and eating
	if actor.leaving or walking or eating or rated:
		_pending = ""
	if _context in ["portrait","desk"]:
		_draw_y = 0
		if _context=="desk" and _perform("desk",delta):return
		track.select("desk" if _context=="desk" else "call")
		track.advance(delta)
		return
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
		# A takeaway is collected before the guest leaves. Never replay
		# getting up on departure or when restoring a standing customer.
		if _was_seated:
			track.select("rise")
			if not track.advance(delta):return
			_was_seated = false
		if _perform("stand",delta):return
		track.select("idle")
		track.advance(delta)
		return
	_was_seated = true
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
	if rated:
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
	if not _perform("seat",delta):_waiting(actor,delta)

func bowl_position() -> Vector2:
	if not track.clip.has("bowl"):return BOWL
	var at: Array = track.clip.bowl[track.index]
	return Vector2(at[0],at[1])

func draw(actor: Node2D, show_meal: bool, depth: int) -> void:
	actor.draw_set_transform(Vector2(roundf(_draw_x),_draw_y+depth))
	if not track.clip.has("support") or track.clip.support[track.index]==79:
		actor.cut(-16,79,32,4,"19132088")
	if _can_eat and show_meal:actor._draw_meal(bowl_position())
	var region := track.region()
	actor.draw_texture_rect_region(_sheet,Rect2(_offset,region.size),region)
	actor.draw_set_transform(Vector2.ZERO)
