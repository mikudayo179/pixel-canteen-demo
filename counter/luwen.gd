extends RefCounted

# Only presentation state lives here. All transactions and movement belong to the room.
const Track = preload("res://restaurant/pixel_track.gd")
const Expressions = preload("res://restaurant/expressions.gd")
const ID := "player"
const Service = preload("res://counter/service.gd")
const WORK = preload("res://assets/characters/luwen/side.png")
const HOME = preload("res://assets/characters/luwen/home.png")
const BACK = preload("res://assets/characters/luwen/side-back.png")
const FRONT = preload("res://assets/characters/luwen/side-front.png")
var track: Track
var service: Service
var dialogue: CanvasItem
var stage := {}
var activity := ""
var taking_orders := false
var facing := "left"
var _expressions := {}
var _restart := false
var _once := ""
var _serving := ""
var _recipient := 0
var _outfit: Texture2D
var _offset: Vector2

func _init(view: String) -> void:
	track = Track.new(view)
	_outfit = HOME if view=="home" else WORK
	_offset = -Vector2(track.view.origin[0],track.view.origin[1])
	track.select("rest_left")

func office_visit(page: String) -> void:
	_outfit = preload("res://counter/flashbacks.gd").dress(page,"luwen",track,HOME)

func caption(row: Dictionary, speaking: bool) -> void:
	end_caption()
	if not row.has("expressions"):return
	# Facing may still change while an earlier delivery finishes.
	for dir in ["left","right"]:
		var event := Expressions.resolve(row,ID,speaking,track.view,dir)
		if not event.is_empty():
			_expressions[dir] = event
	_restart = true

func end_caption() -> void:
	_expressions.clear()
	_restart = false

func perform(event: String, meal := "", guest_id := 0) -> void:
	_once = event
	_serving = meal
	_recipient = guest_id
	track.select(event,true)
	facing = track.clip.dir

func transferring(id: int) -> bool:
	return id == _recipient and _once == "served" and track.index < track.clip.release

func held_meal() -> String:
	if transferring(_recipient):
		return _serving
	if service != null and not service.tray.is_empty():
		return service.tray.id
	return ""

func update(delta: float, position: Vector2, dx: float, walking: bool, look: int, speaking: bool) -> void:
	var moving := walking and not is_zero_approx(dx)
	if _once != "":
		if not moving and not track.advance(delta):
			return
		_once = ""
		_serving = ""
		_recipient = 0
	if moving:
		facing = "right" if dx > 0 else "left"
	elif look != 0:
		facing = "right" if look > 0 else "left"
	var event := "rest_" + facing
	var tray := service != null and not service.tray.is_empty()
	var listening := dialogue != null and dialogue.visible and look != 0
	if moving:
		event = ("tray_move_" if tray else "move_") + facing
	elif tray:
		var reaction := "speaking_" if speaking else ("listener_" if listening else "")
		event = "tray_" + reaction + facing
	elif activity != "":
		event = activity
	elif stage.has("tap") and not walking and is_equal_approx(position.x,210.0):
		event = "tap"
	elif stage.has("chop") and not taking_orders and not stage.has("box") and not walking and is_equal_approx(position.x,217.0):
		event = "chop"
	elif _expressions.has(facing):
		# Single reactions play once per caption. Sustained looks may keep
		# breathing across two adjacent lines with the same annotation.
		event = _expressions[facing]
		track.select(event,_restart and not track.view.clips[track.view.events[event]].loop)
		_restart = false
		track.advance(delta)
		return
	elif speaking:
		event = "speaking_" + facing
	elif listening:
		event = "listener_" + facing
	track.select(event)
	track.advance(delta, absf(dx))

func _split() -> bool:
	return service != null and (_once != "" or track.clip.has("contact") or track.clip.has("grip"))

func draw_body(actor: Node2D) -> void:
	var rect := track.region()
	actor.draw_texture_rect_region(BACK if _split() else _outfit, Rect2(_offset,rect.size),rect)

# Drawn by the Counter, between the worktop and the seated diners, never over a face.
func draw_hands(counter: Node2D, at: Vector2) -> void:
	if not _split():
		return
	var rect := track.region()
	counter.draw_texture_rect_region(FRONT, Rect2(at+_offset,rect.size),rect)
	var meal := held_meal()
	if meal.is_empty():
		return
	var hold := Vector2(-17,38)
	if track.clip.has("grip"):
		var point: Array = track.clip.grip[track.index]
		hold = Vector2(point[0],point[1])
	else:
		# A second stove is available even while a finished dish is held.
		counter.draw_rect(Rect2(at+hold-Vector2(8,0),Vector2(17,2)),Color("d5bc94"))
	var pos := at+hold-Vector2(7,13)
	var size := 14.0
	if _once=="collect" and track.index==0:
		# The ready icon belongs to the station until the collect event.
		var t := smoothstep(0.0,float(track.clip.ms[0]),track.elapsed)
		var stove := Vector2(at.x+6,87 if at.x!=270 else 91)
		size = roundf(lerpf(18,14,t))
		pos = stove.lerp(pos+Vector2(7,7),t)-Vector2.ONE*size*0.5
	elif _once=="served" and track.index>=1 and is_instance_id_valid(_recipient):
		var guest := instance_from_id(_recipient) as Node2D
		if guest and guest.is_inside_tree():
			# Lower the one live dish from the tray to the counter. The next
			# cel transfers drawing to the guest, without a second timer.
			var last := int(track.clip.release)-1
			var remaining := float(track.clip.ms[track.index])-track.elapsed
			var duration := 0.0
			for i in range(1,last+1):
				duration += track.clip.ms[i]
				if i>track.index:remaining += track.clip.ms[i]
			var target := Vector2(guest.position.x-27,102)
			pos = pos.lerp(target,smoothstep(0.0,duration,duration-remaining))
	counter.draw_texture_rect(GameState.catalog.icon(meal),Rect2(pos.round(),Vector2.ONE*size),false)
