extends Node2D

const Room = preload("res://counter/cinema_room.gd")
const Props = preload("res://counter/cinema_props.gd")
const Diner = preload("res://counter/diner.gd")
const FATHER := Vector2(102,46)
const SON := Vector2(177,50)
const SEAT_Y := 104
var shot := ""
var uses := 0
var sticker := ""
var elapsed := 0.0
var _son
var _mirror: Sprite2D

func _ready() -> void:
	for key in ["Lobby","Window","Glass","Board","Stairs","Slide","Scanner","Pad",
			"Auditorium","Seats","Lights","Bridge","Rail"]:
		var part := Room.new()
		part.name = key
		add_child(part)
	for key in ["Sticker","Foreground","Wallet","TicketA","TicketB","Pass"]:
		var part := Props.new()
		part.name = key
		add_child(part)
	var pane := Control.new()
	pane.position = Vector2(14,40)
	pane.size = Vector2(63,41)
	pane.clip_contents = true
	pane.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Glass.add_child(pane)
	_mirror = Sprite2D.new()
	_mirror.texture = Diner.SHEETS.minato
	_mirror.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_mirror.region_enabled = true
	_mirror.scale = Vector2(0.5,0.5)
	pane.add_child(_mirror)
	show_plate("empty")

func present(flow, advancing: bool, cast) -> void:
	var row: Dictionary = cast.direction(flow)
	if row.is_empty():
		show_plate("empty")
		return
	show_plate(row.get("camera","rail" if flow.state.id=="bridge" else "aisle"))
	var father = cast.actors.get("saeki")
	_son = cast.actors.get("minato")
	if father==null or _son==null:return
	# Let the original cast own the cues and lifetime. Only the near seat
	# backs, the tickets and the detachable sticker sit in front of them.
	for actor in ([father,_son] if shot=="dark" else [_son,father]):
		actor.reparent(self,false)
		move_child(actor,$Foreground.get_index())
	match shot:
		"pass","return":
			father.position = FATHER
			father.owner_art.track.select("idle_right")
			var mark := SON if shot=="pass" else Vector2(147,50)
			var cue := row.duplicate(true)
			if advancing:cue.steps = {"minato":55 if shot=="pass" else -56}
			_son.play(cue,mark,"stand",shot=="return")
			_mirror.visible = flow.matches("movie")
			_reflect()
			set_process(_mirror.visible)
		"landing":
			father.position = Vector2(104,46)
			father.owner_art.track.select("idle_right")
			_son.position = Vector2(161,50)
			_son.scale.x = -1
		"dark","lit":
			_son.play(row,Vector2(173,SEAT_Y-51),"seat",false)
			father.position = Vector2(209,SEAT_Y-54)
			father.owner_art.track.select("read_left" if shot=="dark" else "book_seat_look_left")
			if shot=="dark":
				# The seated reach is already drawn with an empty hand.
				_son.track.select("pass")
				_son.track.advance(0.59)
				_son.set_process(false)
				# Hold the closed-eye frame of the existing seated pose.
				father.owner_art.track.advance(1.73)
				father.set_process(false)
				father.position.x -= 2
				father.modulate = Color("c8c8f2")
				_son.modulate = Color("aabada")
		"aisle":
			_son.position = Vector2(112,49)
			father.position = Vector2(164,45)
		"hand","rail":
			_son.position.y = 50
			father.position.y = 46
	if advancing and shot in ["pass","return","landing"]:
		set_time(0.0)
		set_process(true)

func _reflect() -> void:
	var rect: Rect2 = _son.track.region()
	_mirror.region_rect = rect
	_mirror.flip_h = _son.scale.x>0
	_mirror.position = Vector2(roundf(47-(_son.position.x-122)*0.46),25)
	_mirror.modulate = Color("a3c6db87" if shot=="return" else "b6c4d251")

# The thursday route decides admission. These are only camera states.
func show_plate(key: String) -> void:
	set_process(false)
	shot = key
	_son = null
	_mirror.hide()
	var lobby := key in ["empty","pass","return","landing"]
	var hall := key in ["dark","lit","aisle"]
	for part in [$Lobby,$Window,$Glass,$Stairs,$Slide,$Scanner,$Pad]:
		part.visible = lobby
		part.queue_redraw()
	$Board.visible = lobby and key!="empty"
	$Auditorium.visible = hall
	$Seats.visible = hall
	$Seats.queue_redraw()
	$Foreground.visible = hall
	$Lights.visible = hall and key!="dark"
	$Bridge.visible = not hall and not lobby
	$Rail.visible = $Bridge.visible
	# Reuse the lower-right item area. Paper is kept apart from ride credit.
	$TicketA.visible = key!="empty" and lobby
	$Wallet.visible = $TicketA.visible
	$TicketB.visible = $TicketA.visible
	$TicketA.position = Vector2(286,118)
	$TicketB.position = Vector2(308,120)
	$Sticker.modulate = Color("867b97") if shot=="dark" else Color.WHITE
	set_time(2.0)

func set_time(seconds: float) -> void:
	elapsed = seconds
	uses = 0
	sticker = ""
	match shot:
		"pass","return":
			if shot=="pass":
				if elapsed<0.32:$TicketA.position = Vector2(44,93)
				else:$TicketA.position = Vector2(286,118)
				if elapsed<0.65:$TicketB.position = Vector2(44,93)
				else:$TicketB.position = Vector2(308,120)
			$TicketB.visible = shot=="return" or elapsed>=0.32
			sticker = "pad"
			if shot=="return" and elapsed>=0.72:uses = 2
		"landing":
			uses = int(elapsed<0.50)+int(elapsed<1.04)
			sticker = "pad" if uses else "leg"
		"dark","lit","aisle":sticker = "leg"
		"hand","rail":sticker = shot
	$Pass.visible = uses>0
	$Pass.position = Vector2(179,93) if shot=="landing" else Vector2(162,94)
	$Sticker.visible = not sticker.is_empty()
	$Sticker.z_index = 0 if sticker=="pad" else 1
	match sticker:
		"pad":$Sticker.position = Vector2(132 if shot=="landing" else 124,117)
		"leg":
			$Sticker.position = Vector2(110,108) if shot=="landing" else Vector2(170,108)
			if shot in ["dark","lit"]:$Sticker.position = Vector2(205,106)
		"hand":$Sticker.position = Vector2(145,93)
		"rail":$Sticker.position = Vector2(164,80)
	for part in [$Board,$Scanner,$Sticker,$Pass]:part.queue_redraw()

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		set_process(false)
		return
	if elapsed<1.32:set_time(elapsed+delta)
	if _mirror.visible and is_instance_valid(_son):_reflect()
	elif elapsed>=1.32:set_process(false)
