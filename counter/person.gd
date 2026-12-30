extends "res://assets/maps/pixels.gd"

signal seated
signal reached

enum Pose { WALK, IDLE, EAT, TURN_AWAY }
const INK := "191624"
const LuWen = preload("res://counter/luwen.gd")
const Lin = preload("res://counter/lin.gd")
const Jiang = preload("res://counter/jiang.gd")
const Tao = preload("res://counter/tao.gd")
const Shuichi = preload("res://counter/shuichi.gd")
const Diner = preload("res://counter/diner.gd")
var diner_art: Diner
var owner_art: Shuichi
var visual: LuWen
var lin_art: Lin
var jiang_art: Jiang
var tao_art: Tao
var delivery: LuWen
var role := ""
var profile := {}
var pose := Pose.IDLE
var guest := false
var at_counter := false
var aisle_depth := 0
var _seat_end := 0.0
var _rising: RefCounted
var standing := false
var leaving := false
var destination := 0.0
var _corner := Vector2.ZERO
var look := 0
var speaking := false
var smiling := false
var appearance := ""
var highlight := false
var alert := false
var dish := ""
var moment := 0.0
var _step := 0.0
var _gaze := 0
var _phase := 0.0

func setup(key: String, data: Dictionary, at: Vector2, customer := false, outfit := "side") -> void:
	role = key
	appearance = data.get("appearance",key)
	profile = data
	position = at
	guest = customer
	destination = at.x
	_phase = float(key.hash() % 117) * 0.051
	moment = _phase
	lin_art = null
	jiang_art = null
	tao_art = null
	owner_art = null
	diner_art = null
	visual = null
	if role == "cook" and not guest:
		visual = LuWen.new(outfit)
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	elif data.get("id","") == "lin":
		lin_art = Lin.new(outfit)
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	elif data.get("id","") == Jiang.ID:
		jiang_art = Jiang.new(outfit)
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	elif data.get("id","") == Tao.ID:
		tao_art = Tao.new(outfit)
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	elif data.get("id","") == Shuichi.ID:
		owner_art = Shuichi.new(outfit)
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	elif data.get("id","")=="han" and outfit in ["portrait","desk"]:
		diner_art = Diner.new("han",outfit)
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	elif guest and data.get("id","") in Diner.SHEETS:
		diner_art = Diner.new(data.id)
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func move_to(x: float, via := Vector2.ZERO) -> void:
	if at_counter:
		_seat_end = maxf(position.x,x)
	_corner = via
	destination = x
	pose = Pose.WALK

# Returning customers have no first-night stage cue to get up. Only the
# departing sprite waits for its own clip. The ticket is already released.
func rise_from_stool() -> void:
	for art in [lin_art,jiang_art,tao_art]:
		if art:
			_rising = art.track
			_rising.select("rise",true)
			return

func _process(delta: float) -> void:
	if _rising:
		queue_redraw()
		if not _rising.advance(delta):return
		_rising = null
	var before := position
	moment += delta
	if pose == Pose.WALK:
		_step += delta * 12
		look = signi(int(destination-position.x))
		var step := delta * (85 if guest else 113)
		if _corner != Vector2.ZERO:
			position = position.move_toward(_corner,step)
			if position == _corner:
				_corner = Vector2.ZERO
		else:
			position.x = move_toward(position.x,destination,step)
		if _corner == Vector2.ZERO and position.x == destination:
			pose = Pose.IDLE
			look = 0
			if guest and not leaving:
				position.y = stool_height()
				seated.emit()
			else:
				reached.emit()
	var dx := position.x - before.x
	# Count the depth of the step around the counter, too.
	if visual and before.y != position.y:
		dx = signf(dx) * position.distance_to(before)
	if visual:
		var previous := visual.track.index
		visual.update(delta,position,dx,pose==Pose.WALK,look,speaking)
		if pose==Pose.WALK and not is_zero_approx(dx) and is_visible_in_tree():
			GameState.sound.stride(visual.track,previous)
	elif lin_art:
		lin_art.update(self,delta,dx,pose==Pose.WALK,pose==Pose.EAT)
	elif jiang_art:
		jiang_art.update(self,delta,dx,pose==Pose.WALK,pose==Pose.EAT)
	elif tao_art:
		tao_art.update(self,delta,dx,pose==Pose.WALK,pose==Pose.EAT)
	elif owner_art:
		owner_art.update(self,delta,dx,pose==Pose.WALK,pose==Pose.TURN_AWAY)
	elif diner_art:
		diner_art.update(self,delta,dx,pose==Pose.WALK,pose==Pose.EAT)
	if at_counter:
		var x := position.x + (diner_art._draw_x if diner_art else 0.0)
		var outgoing := destination<_seat_end
		aisle_depth = preload("res://assets/maps/diner/countertop.gd").aisle_depth(x,_seat_end,outgoing) if pose==Pose.WALK else 0
		z_index = aisle_depth
	queue_redraw()

func stool_height() -> int:
	# The Friday and Thursday visits don't use the original night’s slots.
	if jiang_art:return 90
	if lin_art or tao_art:return 88
	return 90 if role=="amber" else 88

func _draw() -> void:
	if profile.is_empty():
		return
	if aisle_depth:draw_set_transform(Vector2(0,aisle_depth))
	var walking := pose == Pose.WALK
	var bob := roundi(absf(sin(_step))*2) if walking else int(sin(moment*2)>0.6)
	var sip := pose == Pose.EAT and fmod(moment,3.7)<1.15
	var gesture := speaking or sip or alert
	_gaze = look
	if not speaking and look == 0 and guest and fmod(moment,6)<1.8:
		_gaze = -1 if position.x>=190 else 1
	if speaking or highlight:
		glow(0,24,29,38,"ffb24b4a")
	var show_meal := guest and dish!="" and not (delivery and delivery.transferring(get_instance_id()))
	if visual:
		if standing or walking:
			cut(-16,79,32,4,"19132088")
		visual.draw_body(self)
	elif owner_art:
		owner_art.draw_body(self)
	elif diner_art:
		diner_art.draw(self,show_meal,aisle_depth)
	elif lin_art:
		if lin_art.on_floor():
			cut(-16,79,32,4,"19132088")
		if show_meal:
			_draw_meal(lin_art.bowl_position(moment))
		lin_art.draw_body(self)
	elif jiang_art:
		draw_set_transform(Vector2(0,aisle_depth+jiang_art.entrance_offset(position.x)))
		if jiang_art.on_floor():
			cut(-16,79,32,4,"19132088")
		if show_meal:
			_draw_meal(Vector2(-27,12))
		jiang_art.draw_body(self)
		draw_set_transform(Vector2.ZERO)
	elif tao_art:
		# Two pixels between the doorway and this diner's floor.
		if tao_art.track.name=="enter_right":
			draw_set_transform(Vector2(0,aisle_depth+roundi(clampf((position.x-28)/14.0,0,2))))
		if tao_art.on_floor():
			cut(-17,79,34,4,"19132088")
		if show_meal:
			_draw_meal(Tao.BOWL)
		tao_art.draw_body(self)
		draw_set_transform(Vector2.ZERO)
	else:
		if walking or standing:
			_legs()
		draw_set_transform(Vector2(0,aisle_depth-bob))
		_coat(gesture)
		if guest and not standing and not walking and not leaving:
			draw_set_transform(Vector2.ZERO)
			_sitting(sip,gesture)
		draw_set_transform(Vector2(_gaze*2,aisle_depth-bob+int(sip)))
		_head()
		draw_set_transform(Vector2.ZERO)
	if show_meal and not diner_art and not lin_art and not jiang_art and not tao_art:
		var dish_x := 14 if role=="colleague" else -27
		var lift := roundi(6*sin(fmod(moment,3.7)*PI/1.15)) if sip else 0
		_draw_meal(Vector2(dish_x+lift,102-roundi(position.y)-lift),lift)
		if sip:
			box(-17,23,14,1,"ffce8b")
			box(-17,25,14,1,"cf9255")
	if speaking or highlight or (alert and not owner_art):
		var mark := "8af1dc" if highlight and not speaking else "ffdb85"
		var y := -7+roundi(sin(moment*5))
		if alert:
			box(-1,y-4,2,5,mark)
			box(-1,y+2,2,2,mark)
		elif speaking:
			cut(-8,y-5,17,9,INK,2)
			cut(-7,y-4,15,7,"ffdc96",2)
			box(-2,y+3,4,2,"ffdc96")
			for k in 3:
				box(-4+4*k,y-1-int(sin(moment*12-k*1.7)>0.25),2,2,"663339")
		else:
			for i in 3:
				box(-3+i,y+i,7-i*2,1,mark)

func _draw_meal(at: Vector2, lift := 0) -> void:
	draw_texture_rect(GameState.catalog.icon(dish),Rect2(at,Vector2(14,14)),false)
	for n in 2:
		var rise := (int(moment*12)+n*6)%12
		draw_rect(Rect2(at.x-lift+3+n*5,15-rise,2,2),Color(1,0.89,0.74,0.5-rise*0.04))

func _sitting(sip: bool, gesture: bool) -> void:
	var side := -1 if role=="mint" else 1
	var seat := 139-roundi(position.y)
	# Turn the knees towards the neighbour, with shoes resting on a foot rail.
	cut(-11,seat-5,23,9,INK,2)
	for leg in [-1,1]:
		var x: int = side*(10+leg*6)
		var y: int = seat-3 if leg==1 else seat-1
		var cloth := "453d4d" if leg==1 else "575063"
		var start := mini(x,0)
		cut(start-4,y-2,absi(x)+9,9,INK,2)
		cut(x-4,y,9,17,INK,2)
		box(start-2,y,absi(x)+5,5,cloth)
		box(x-2,y+1,5,13,cloth)
		box(x-2,y+1,5,1,"a06b66")
		box(x-2,y+3,1,8,"8a6060")
		box(x-3,y+11,7,2,"b27e5c")
		cut(x-5+side*2,y+14,12,6,INK)
		box(x-4+side*2,y+15,10,2,"7c5144")
		box(x-4+side*2,y+18,10,1,"c98b5f")
	# A resting arm across the lap, a cup, or a raised hand when speaking.
	var folded := 1 if role!="violet" else -1
	if not gesture or folded==1:
		cut(mini(1,folded*13)-2,39,15,7,INK)
		box(mini(4,folded*13),40,10,4,profile.coat)
		box(folded*6-1,40,2,4,profile.trim)
		box(folded*2-2,40,5,4,profile.skin)
	if sip or (role=="amber" and dish=="" and fmod(moment,5.0)<2):
		box(-16,26,5,14,INK)
		box(-15,28,3,10,profile.coat)
		box(-15,25,5,4,profile.skin)
		if not sip:
			box(-11,21,6,7,"aa6841")
			box(-10,21,5,5,"ffdc9c")
			box(-12,20,8,1,"fff4c0")

func _legs() -> void:
	cut(-16,79,32,4,"19132088")
	for d: int in [-1,1]:
		var x := d*7 + (roundi(sin(_step)*5*d) if pose == Pose.WALK else 0)
		var y := 75 - (maxi(0,roundi(cos(_step)*6*d)) if pose == Pose.WALK else 0)
		box(x-4,48,9,y-46,INK)
		box(x-3,50,6,y-50,"393544")
		box(x-3,50,2,y-53,"615062")
		box(x-3,56,6,2,"282538")
		cut(x-4,y-2,11,7,INK)
		box(x-3,y-1,8,3,"624343")
		box(x-2,y+2,8,1,"a0654d")

func _coat(gesture: bool) -> void:
	var cloth: String = profile.coat
	var fold: String = profile.shade
	var trim: String = profile.trim
	cut(-12,26,25,26,INK,3)
	box(-10,29,21,20,fold)
	box(-9,31,16,16,cloth)
	box(-3,26,7,6,profile.shadow)
	box(-4,31,9,5,INK)
	box(0,35,1,13,trim)
	for d: int in [-1,1]:
		var x := d*12
		cut(x-4,30,9,18,INK,2)
		cut(x-3,31,7,14,fold)
		box(x-3,32,5,9,cloth)
		box(x-3,34,6,2,trim)
		box(x-3,42,7,2,trim)
		var raised := gesture and d == -1
		var y := 32 if raised else 45
		if raised:
			box(-17,33,6,11,INK)
			box(-16,35,4,8,cloth)
		cut(x-4,y,8,6,INK)
		box(x-3,y+1,6,4,profile.shadow)
		box(x-3,y+1,4,3,profile.skin)
	if role == "cook" or role == "owner":
		box(-9,29,2,12,trim)
		box(7,29,2,12,trim)
		box(-9,36,18,16,trim)
		box(-9,37,3,15,"976052")
		box(-4,43,9,6,fold)
		box(-4,43,9,1,"fff0c6")
		box(4,39,3,2,"c96340")
	elif role == "amber":
		cut(-12,26,24,8,"a03932",2)
		box(-9,27,18,3,trim)
		box(-7,31,4,11,"de5f35")
		box(-7,38,4,2,trim)
	elif role == "mint":
		box(-11,29,22,3,trim)
		box(-8,34,5,6,fold)
		box(-7,36,3,1,"95ffec")
		box(5,32,2,17,trim)
	else:
		cut(-12,25,25,9,fold,2)
		box(-8,28,17,3,trim)
		box(-9,36,17,2,fold)
		box(4,35,3,4,"c69960")

func _head() -> void:
	var hair: String = profile.hair
	var rim: String = profile.rim
	var skin: String = profile.skin
	var shadow: String = profile.shadow
	var back := pose == Pose.TURN_AWAY
	# Individual silhouettes remain readable without labels or portraits.
	if role == "amber":
		cut(-15,5,28,26,INK,4)
		cut(-14,7,25,22,hair,3)
		cut(-17,1,11,13,INK,3)
		cut(-16,2,9,10,hair,2)
		box(-15,3,5,2,rim)
	elif role == "violet":
		cut(-15,1,30,29,INK,5)
		cut(-14,2,28,27,profile.shade,5)
		box(-10,3,19,3,profile.coat)
	cut(-12,3,25,23,INK,4)
	cut(-10,8,21,19,INK,3)
	cut(-9,11,19,15,shadow,3)
	cut(-8,11,16,13,skin,2)
	box(-6,24,11,2,shadow)
	cut(-13,16,4,6,INK)
	box(-12,17,3,3,shadow)
	cut(10,16,4,6,INK)
	box(10,17,3,3,shadow)
	cut(-12,2,25,13,hair,3)
	box(-10,1,16,5,hair)
	box(-12,9,4,10,hair)
	box(9,10,3,8,hair)
	box(-9,3,15,2,rim)
	box(-11,5,4,2,rim)
	box(5,5,5,1,rim)
	box(-8,12,5,4,hair)
	box(-4,12,3,2,hair)
	box(4,12,4,3,hair)
	match appearance:
		"cook":
			box(-8,0,8,3,hair)
			box(5,1,4,5,hair)
			box(-11,8,23,3,"e0a961")
			box(-10,8,19,1,"ffe9bb")
			box(10,10,6,2,"bc6235")
			box(13,12,3,5,"e19c56")
		"owner":
			box(-8,11,16,3,shadow)
			box(-6,9,13,6,skin)
			box(-11,10,3,8,rim)
			box(9,10,3,8,rim)
			box(-7,22,15,4,hair)
			box(-5,25,11,3,INK)
			box(-4,25,9,2,rim)
		"mint":
			cut(-13,3,27,9,INK,2)
			cut(-12,4,25,7,profile.coat,2)
			box(-10,4,18,1,profile.trim)
			box(-14,10,22,2,profile.shade)
			box(-10,7,5,2,"9fffe3")
			cut(8,12,7,10,INK)
			box(10,13,4,7,"638a94")
			box(11,15,2,4,"9bfff1")
		"violet":
			box(-11,9,3,15,hair)
			box(8,10,3,14,hair)
			box(-13,8,2,14,"ef967c")
			box(-13,14,2,4,"f6e3b2")
		"colleague":
			box(-12,9,20,3,rim)
			box(-11,3,4,14,hair)
			box(10,17,4,5,"7fe1dd")
		"amber":
			box(2,13,3,4,hair)
			box(-12,19,2,4,"ffca5f")
	if back:
		cut(-11,3,23,23,hair,4)
		box(-9,6,16,2,rim)
		box(-10,12,19,1,"85746b")
		box(-8,13,16,2,"877163")
		box(-8,21,15,2,rim)
		box(-10,17,3,4,rim)
		box(8,16,2,4,rim)
		box(-10,29,21,23,profile.shade)
		for i in 14:
			box(-7+i,29+i,2,2,profile.trim)
			box(6-i,29+i,2,2,profile.trim)
		box(-10,44,21,2,profile.trim)
		return
	for d: int in [-1,1]:
		var x := 5*d+_gaze*2
		var blink := fmod(moment,4.1) < 0.15 or (pose == Pose.EAT and fmod(moment,3.7)<1.0)
		box(x-2,15-int(alert),4,1,"533039")
		box(x-1,17+int(blink),3,1 if blink else 4,INK)
		if not blink:
			box(x,17,1,1,"fff5cf")
		box(x-2,21,4,1,"c07461")
		if role == "owner":
			box(x-3,16,7,1,INK)
			box(x-3,17,1,4,INK)
			box(x-2,21,5,1,INK)
		if appearance == "violet" and d == 1:
			box(x-1,21,4,1,"7af8f1")
	box(_gaze*2-1,21,2,1,shadow)
	box(_gaze*2-1,23,3,2 if speaking and sin(moment*21)>0 else 1,INK)
	if smiling:
		box(_gaze*2-2,22,1,1,INK)
		box(_gaze*2+2,22,1,1,INK)
