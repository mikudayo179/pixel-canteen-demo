extends RefCounted

# Art state only. The room retains the real arrival, sale, bowl and exit.
const Track = preload("res://restaurant/pixel_track.gd")
const Expressions = preload("res://restaurant/expressions.gd")
const SHEET = preload("res://assets/characters/tao/side.png")
const PARCEL = preload("res://assets/characters/tao/parcel.png")
const COUNTER := Vector2i(150,104)
const BOWL := Vector2(-27,14)
const ID := "tao"
const DOOR := "door_"
const READY := "stand_"
const PACK := "pack_"
const PLAIN := {"":["wait","speak"],DOOR:["arrival","hello"],READY:["ready","talk"],PACK:["carry","bye"]}
const FOOD := ["eat","taste","spoon"]
const SEATED := ["knock","flex","cheek","indicate","parcel","finish"]
static var atlas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/characters/tao/atlas.json"))
var track := Track.new("side",atlas)
var _offset := -Vector2(track.view.origin[0],track.view.origin[1])
var _portrait := false
var _context := ""
var _gesture := ""
var _expression := ""
var _speaking_to_us := false
var _restart := false
var _sitting_down := false
var _seat_x := 0
var _last_sip := ""
var _restoring := false
var _garnish := ""

# Live service only. Restoring the order does not issue a second cue.
func notice_tofu(extra: bool) -> void:
	_garnish = "spoon" if extra else "indicate"

func _init(context: String) -> void:
	_portrait = context=="portrait"
	track.select("idle_left" if _portrait else "wait")

func at_door() -> void:
	_context = DOOR
	track.select("arrival")

# Rebuild from existing stage state. The actor can be saved after cash
# collection but before he has slung the kit over his shoulder.
func restore(state: String, rows: Array, cursor: int, selected: Callable) -> void:
	_restoring = cursor<rows.size() and rows[cursor].has("text")
	if state=="door":
		at_door()
	elif state=="paid":
		_context = READY
		for i in range(cursor):
			if Expressions.cue(rows[i],"gestures",ID)=="hoist" and selected.call(rows[i]):
				_context = PACK
		track.select(PLAIN[_context][0])

func caption(row: Dictionary, speaking: bool) -> void:
	end_caption()
	_expression = Expressions.resolve(row,ID,speaking,track.view)
	_speaking_to_us = not row.get("who","").is_empty()
	var cue := Expressions.cue(row,"gestures",ID)
	if cue!="finish":_last_sip = ""
	match cue:
		"rise":
			_context = READY
			_gesture = cue
		"hoist":
			_context = PACK
			_gesture = cue
		"unload","inspect","signal":
			if _context==DOOR:_gesture = cue
		_:
			if _context=="" and (cue in SEATED or cue in FOOD):_gesture = cue
	_restart = true
	if _restoring and _gesture in ["rise","hoist","parcel","finish","unload"]:
		track.select(_gesture,true)
		track.advance(track.period/1000.0)
		_restart = false
	_restoring = false

func end_caption() -> void:
	if _gesture=="finish":_last_sip = ""
	_expression = ""
	_gesture = ""
	_speaking_to_us = false
	_restart = false

func update(actor, delta: float, dx: float, walking: bool, dining: bool) -> void:
	if _portrait:
		track.advance(delta)
		return
	if walking:
		_sitting_down = false
		if not is_zero_approx(dx):
			if dx<0:
				track.select("leave")
			elif actor.standing:
				track.select("enter")
			else:
				_context = ""
				track.select("drag")
			track.advance(delta,absf(dx))
		return
	if actor.leaving:return
	if track.name=="drag_right":
		track.select("sit",true)
		_sitting_down = true
	if _sitting_down:
		if not track.advance(delta):return
		_sitting_down = false
	if _context=="":
		_seat_x = roundi(actor.position.x)
	var served: bool = dining and not (actor.delivery and actor.delivery.transferring(actor.get_instance_id()))
	if not dining:_garnish = ""
	if served and not _garnish.is_empty():
		track.select(_garnish)
		if track.advance(delta):
			_garnish = ""
			track.select("eat",true)
		return
	var event: String = PLAIN[_context][1 if actor.speaking else 0]
	if _gesture!="" and (_gesture not in FOOD or served):
		event = _gesture
	elif _expression!="":
		event = _context+_expression
	elif _context=="" and not actor.speaking:
		if _speaking_to_us and actor.look!=0:event = "listen"
		elif served:event = "eat"
	var resume_meal := event=="eat" and _gesture=="" and track.name!="eat_left"
	track.select(event,_restart and (_gesture!="" or _expression!=""))
	_restart = false
	track.advance(fmod(actor.moment,track.period/1000.0) if resume_meal else delta)

func finish_meal(dish: String) -> void:
	# The order closes just before the last sip. Keep the icon through the
	# stage delay and the gesture. A continued game has already finished it.
	_last_sip = dish

func parcel_x() -> int:
	# One parcel. The layer is empty until he reaches into the pocket.
	if _gesture=="parcel" and track.name!="parcel_left":return -1
	if track.name!="parcel_left":return COUNTER.x
	var released := track.index-int(track.clip.release)
	if released<0:return -1
	return maxi(COUNTER.x,_seat_x+int(track.clip.slide[released]))

func on_floor() -> bool:
	return not track.clip.has("support") or int(track.clip.support[track.index])==int(track.view.foot[1]-track.view.origin[1])

func draw_body(actor: Node2D) -> void:
	var region := track.region()
	actor.draw_texture_rect_region(SHEET,Rect2(_offset,region.size),region)
	# Draw the released parcel in front of the bowl until it reaches the
	# counter prop's resting position. Both use the same detached cel.
	var x := parcel_x()
	if x>COUNTER.x:
		actor.draw_texture(PARCEL,Vector2(x,COUNTER.y)-actor.position)
	if not _last_sip.is_empty():
		var pos := BOWL
		if track.clip.has("bowl"):
			var at: Array = track.clip.bowl[track.index]
			pos = Vector2(at[0],at[1])
		actor.draw_texture_rect(GameState.catalog.icon(_last_sip),Rect2(pos,Vector2(14,14)),false)
