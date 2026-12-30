extends RefCounted

# Rendering only. Script cues use identity and are independent of line numbers.
const Track = preload("res://restaurant/pixel_track.gd")
const Expressions = preload("res://restaurant/expressions.gd")
const SHEET = preload("res://assets/characters/lin/side.png")
const ID := "lin"
const GESTURES := ["stow","bowl","pocket","place","push","pay","rise","fetch"]
static var atlas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/characters/lin/atlas.json"))
var track := Track.new("side",atlas)
var restoring := false
var _visit := false
var _expression := ""
var _restart_expression := false
var _conversation := false
var _once := ""
var _raised := false
var _carrying := false
var _bowl_moved := false
var _offset := -Vector2(track.view.origin[0],track.view.origin[1])

func _init(context: String) -> void:
	_visit = context in ["visit","portrait"]
	track.select("visit" if _visit else "idle_right")

func enter_with_case() -> void:
	_carrying = true
	track.select("carry_right")

# Restore only persistent visual consequences. This never animates a past
# transaction, replays a line or writes to the save.
func remember_pose(row: Dictionary) -> String:
	var gesture := Expressions.cue(row,"gestures",ID)
	if gesture not in GESTURES or not track.view.events.has(gesture):return ""
	match gesture:
		"stow":_carrying = false
		"fetch":_carrying = true
		"bowl":_bowl_moved = true
		"rise":_raised = true
	return gesture

func caption(row: Dictionary, speaking: bool) -> void:
	_conversation = row.get("who","")!=""
	_expression = Expressions.resolve(row,ID,speaking,track.view)
	_restart_expression = speaking and not _expression.is_empty()
	var gesture := remember_pose(row)
	if not restoring and not gesture.is_empty():
		_perform(gesture)
	restoring = false

func end_caption() -> void:
	_expression = ""
	_restart_expression = false
	_conversation = false
	if _once not in ["sit","rise","stow","fetch"]:
		_once = ""

func _perform(event: String) -> void:
	_once = event
	track.select(event,true)

func update(actor, delta: float, dx: float, walking: bool, dining: bool) -> void:
	if walking:
		_once = ""
		if not is_zero_approx(dx):
			if not _visit and _carrying:
				track.select("leave" if dx<0 else "loaded")
			else:
				track.select("walk_left" if dx<0 else "walk_right")
			track.advance(delta,absf(dx))
		return
	if _visit:
		# The appointment plays a recording, not new spoken lines or a meal.
		track.select("visit")
		track.advance(delta)
		return
	if track.name=="walk_right" and not actor.standing and not actor.leaving:
		_perform("sit")
	if _once!="":
		if not track.advance(delta) or _once=="pocket":
			return
		_once = ""
	var event := "wait"
	if _carrying and (actor.standing or actor.leaving):
		event = "carry_left" if _raised else "carry_right"
	elif _raised or actor.leaving:
		event = "farewell" if actor.speaking else "idle_left"
	elif actor.standing:
		event = "talk" if actor.speaking else "idle_right"
	elif not _expression.is_empty():
		# These are seated performances, with hands and shoulders. Do not
		# replace the walking, standing or prop animation with a seated pose.
		track.select(_expression,_restart_expression)
		_restart_expression = false
		track.advance(delta)
		return
	elif actor.speaking:
		event = "speak"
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
