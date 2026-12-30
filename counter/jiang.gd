extends RefCounted

# Presentation only. No timers or callbacks into sales, movement or the script.
const Track = preload("res://restaurant/pixel_track.gd")
const Expressions = preload("res://restaurant/expressions.gd")
const SHEET = preload("res://assets/characters/jiang/side.png")
const ID := "jiang"
const GESTURES := ["drain","signal","ceiling","stow","readout","numbers","poke","bite",
	"eat","sip","pay","pocket","putaway","fetch","smooth"]
static var atlas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/characters/jiang/atlas.json"))
var track := Track.new("side",atlas)
var _offset := -Vector2(track.view.origin[0],track.view.origin[1])
var _portrait := false
var _gesture := ""
var _expression := ""
var _conversation := false
var _restart := false
var _transition := ""
var _carrying := false
var _restored := false
var _bite := false

func _init(outfit: String) -> void:
	_portrait = outfit=="portrait"
	track.select("idle_right")

func arrive() -> void:
	_carrying = true
	track.select("carry")

func remember_pose(row: Dictionary) -> void:
	match Expressions.cue(row,"gestures",ID):
		"stow":_carrying = false
		"fetch":_carrying = true

func restored() -> void:
	_restored = true

func caption(row: Dictionary, speaking: bool) -> void:
	end_caption()
	_conversation = row.get("who","")!=""
	_expression = Expressions.resolve(row,ID,speaking,track.view)
	var cue := Expressions.cue(row,"gestures",ID)
	if cue in GESTURES:
		remember_pose(row)
		# Resume at the outcome of irreversible visual handoffs.
		if not (_restored and cue in ["stow","fetch"]):
			_gesture = cue
	_restored = false
	_restart = true

func end_caption() -> void:
	_expression = ""
	_gesture = ""
	_conversation = false
	_bite = false
	_restart = false

func rise() -> void:
	_transition = "rise"
	track.select(_transition,true)

func update(actor, delta: float, dx: float, walking: bool, dining: bool) -> void:
	if _portrait:
		track.advance(delta)
		return
	if walking:
		_transition = ""
		if not is_zero_approx(dx):
			if _carrying:
				track.select("loaded" if dx>0 else "leave")
			else:
				track.select("walk_right" if dx>0 else "walk_left")
			track.advance(delta,absf(dx))
		return
	if actor.leaving:return
	if track.name=="walk_right" and not actor.standing and not actor.leaving:
		_transition = "sit"
		track.select("sit",true)
	elif track.name=="walk_left" and actor.standing:
		_transition = "pivot"
		track.select("pivot",true)
	if _transition!="":
		if not track.advance(delta):return
		_transition = ""
	var served: bool = dining and not (actor.delivery and actor.delivery.transferring(actor.get_instance_id()))
	var event := "wait"
	if actor.standing:
		event = ("greet" if actor.speaking else "carry") if _carrying else ("chat" if actor.speaking else "idle_right")
	elif actor.speaking:
		event = "speak"
	elif _conversation and actor.look!=0:
		event = "listen"
	elif served:
		event = "eat"
	if not _expression.is_empty():
		var prefix := ("rain_" if _carrying else "stand_") if actor.standing else ""
		event = prefix+_expression
	if actor.standing and _gesture in ["drain","signal","ceiling","stow","fetch","smooth","pay","pocket","putaway"]:
		event = _gesture
	elif not actor.standing and _gesture in ["readout","numbers"]:
		event = _gesture
	elif served and _gesture in ["poke","eat","sip"]:
		event = _gesture
	elif served and _gesture=="bite" and (_bite or _expression.is_empty()):
		event = "eat"
	var follow_clock := event=="eat" and _gesture=="" and track.name!="eat_right"
	track.select(event,_restart and (_gesture!="" or _expression!=""))
	_restart = false
	var ended := track.advance(fmod(actor.moment,track.period/1000.0) if follow_clock else delta)
	if ended and _gesture=="bite":
		_bite = true

func on_floor() -> bool:
	return not track.clip.has("support") or int(track.clip.support[track.index])==int(track.view.foot[1]-track.view.origin[1])

func parked() -> bool:
	if track.clip.has("held"):
		return not track.clip.held[track.index]
	if track.name=="pivot_right":return true
	return not _carrying

func entrance_offset(x: float) -> int:
	# The doorway is four pixels higher than the floor. Spread the descent
	# over the entrance without moving the actor or changing arrival time.
	return roundi(clampf((x-28.0)/7.0,0,4)) if track.name=="loaded_right" else 0

func draw_body(actor: Node2D) -> void:
	var region := track.region()
	actor.draw_texture_rect_region(SHEET,Rect2(_offset,region.size),region)

# Through the rainy glass. The scene keeps her out of the diner roster until
# the normal enter action, and after exit until the doorbell finishes.
func draw_window(scene: Node2D) -> void:
	var region := track.region()
	scene.draw_texture_rect_region(SHEET,Rect2(Vector2(32,69)+_offset,region.size),region,Color("91a8cdc7"))
