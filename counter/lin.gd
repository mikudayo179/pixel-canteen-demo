extends RefCounted

# No scene or save references. Tuesday supplies line numbers shared by both languages.
const Track = preload("res://restaurant/pixel_track.gd")
const SHEET = preload("res://assets/characters/lin/side.png")
const GESTURES := {361:"taste",363:"taste",366:"bowl",373:"pocket",375:"place",
		391:"push",400:"pay",406:"rise"}
static var atlas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://restaurant/lin.json"))
var track := Track.new("side",atlas)
var restoring := false
var _visit := false
var _line := 0
var _conversation := false
var _once := ""
var _raised := false
var _bowl_moved := false
var _offset := -Vector2(track.view.origin[0],track.view.origin[1])

func _init(context: String) -> void:
	_visit = context in ["visit","portrait"]
	track.select("visit" if _visit else "idle_right")

func caption(number: int, voiced: bool) -> void:
	_line = number
	_conversation = voiced
	_raised = number>=406
	_bowl_moved = number>=366
	# A saved line already includes its transaction. Restore the resulting pose.
	if not restoring and GESTURES.has(number):
		_perform(GESTURES[number])
	restoring = false

func end_caption() -> void:
	_line = 0
	_conversation = false
	if _once not in ["sit","rise"]:
		_once = ""

func _perform(event: String) -> void:
	_once = event
	track.select(event,true)

func update(actor, delta: float, dx: float, walking: bool, dining: bool) -> void:
	if walking:
		_once = ""
		if not is_zero_approx(dx):
			track.select("walk" if _visit else ("leave" if dx<0 else "loaded"))
			track.advance(delta,absf(dx))
		return
	if _visit:
		# The appointment plays a recording, not new spoken lines or a meal.
		track.select("visit")
		track.advance(delta)
		return
	if track.name=="loaded_right" and not actor.standing and not actor.leaving:
		_perform("sit")
	if _once!="":
		if not track.advance(delta) or _once=="pocket":
			return
		_once = ""
	var event := "wait"
	if _raised or actor.leaving:
		event = "farewell" if actor.speaking else "idle_left"
	elif actor.standing:
		event = "talk" if actor.speaking else "idle_right"
	elif actor.speaking:
		event = "speak"
	elif _line in [373,375,383,385,388,391]:
		event = "glance"
	elif _conversation and actor.look!=0:
		event = "listen"
	elif dining and not (actor.delivery and actor.delivery.transferring(actor.get_instance_id())):
		event = "eat"
	# Rejoin the original 3.7 s rhythm after talking. Never reset the guest clock.
	if event=="eat" and track.name!="eat_right":
		track.select(event)
		track.advance(fmod(actor.moment,track.period/1000.0))
	else:
		track.select(event)
		track.advance(delta)

func on_floor() -> bool:
	return not track.clip.has("support") or int(track.clip.support[track.index])==int(track.view.foot[1]-track.view.origin[1])

func bowl_position(moment: float) -> Vector2:
	var pos := Vector2(-27,14)
	if _bowl_moved and (track.name!="bowl_right" or track.index>=3):
		pos -= Vector2.ONE
	if track.name=="eat_right" and fmod(moment,3.7)<1.15:
		var lift := sin(fmod(moment,3.7)*PI/1.15)
		pos += Vector2(roundi(2*lift),-roundi(lift))
	return pos

func chip_x(rest: int) -> int:
	# Hide the table copy until the fingers release it. The chip remains on the
	# counter when Lin leaves, including after a skip or a restored checkpoint.
	if _once=="place" and track.index<3:
		return -1
	if _once=="push":
		return [210,210,210,215,220,222,222][track.index]
	return rest

func draw_body(actor: Node2D) -> void:
	var region := track.region()
	actor.draw_texture_rect_region(SHEET,Rect2(_offset,region.size),region)
