extends Node2D

const Market = preload("res://assets/maps/story/east_market.gd")
const Goods = preload("res://assets/maps/story/east_goods.gd")
const Tail = preload("res://assets/maps/story/east_tail.gd")
const DROP_SECONDS := 0.52
var moment := ""
var elapsed := 0.0
var progress := 1.0
var _doorway: Control
var _walker
var _follower

func _ready() -> void:
	for key in ["Sky","Platform","Car","Door","Partition","Signal","Awning","Chute","Pool","Flowers"]:
		var part := Market.new()
		part.name = key
		add_child(part)
	for key in ["Fish","Lamp","Brush","Rack","Load","Catch","Splash","Horn"]:
		var part := Goods.new()
		part.name = key
		add_child(part)
	_doorway = Control.new()
	_doorway.name = "Doorway"
	_doorway.clip_contents = true
	_doorway.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_doorway.position = Vector2(213,56)
	_doorway.size = Vector2(14,34)
	add_child(_doorway)
	var tail := Node2D.new()
	tail.name = "Tail"
	add_child(tail)
	for key in ["Cabin","Canopy","Brush","Partition","Rack","Seats","Passengers","Palm","Rail"]:
		var part := Tail.new()
		part.name = key
		tail.add_child(part)
		if key in ["Partition","Canopy","Brush"]:part.position.x = -11
	for part in [$Fish,$Lamp,$Brush]:part.position = Vector2(5,-7)
	show_plate("sign")

# The first hand stays in the exterior slit. Turn the camera only once.
func present(flow, advancing: bool, cast) -> void:
	var line: int = flow.state.line
	var row: Dictionary = cast.direction(flow) if cast and flow.state.id=="heads" else {}
	if row.has("tail"):
		show_plate("reverse")
		_reverse(row,cast.actors,advancing)
		return
	match flow.state.id:
		"fish": show_plate("sign")
		"heads": show_plate("signal" if line==2 else "trial")
		"first":
			show_plate(["sign","loaded","call","impact","turned","evening"][line])
			if moment=="impact" and advancing:set_drop(0.0)
	if cast==null:
		$Horn.hide()
		return
	var actors: Dictionary = cast.actors
	var seller = actors.get("east_fish")
	if seller:
		seller.reparent(self,false)
		move_child(seller,$Pool.get_index())
	var ahe = actors.get("ahe")
	if not ahe:
		$Horn.hide()
	else:
		# Existing clips already carry the horn. Keep one separate prop for
		# the stunned pause and the actor-free composition.
		$Horn.visible = $Horn.visible and ahe.event not in ["announce","offer","horn"]
		if ahe.event=="offer":ahe.scale.x = -1
	if moment in ["trial","signal"]:
		if ahe:ahe.position = Vector2(124,53)
		for id in ["minato_child","luwen_child"]:
			var child = actors.get(id)
			if not child:continue
			if id=="minato_child" and child.event=="signal":
				# Only the moving hand fits between the post and partition.
				child.reparent(_doorway,false)
				child.position = Vector2(-12,-17)
				$Signal.hide()
			else:
				child.hide()
	else:
		# Keep hook and supper poses together at their authored offsets.
		if moment in ["sign","evening"]:
			for actor in actors.values():
				if actor==seller:continue
				actor.position.x += 65
				if actor.pose=="stand":actor.position.y += 4
		else:
			if ahe:ahe.position = Vector2(124,53)
			for id in ["minato_child","luwen_child"]:
				var child = actors.get(id)
				if child:
					child.position.x = 181 if id=="minato_child" else 216
					child.position.y = 53
					child.scale.x = -1

func show_plate(key: String) -> void:
	moment = key
	$Tail.visible = key=="reverse"
	_walker = null
	_follower = null
	for layer in [$Sky,$Platform,$Awning,$Chute,$Pool,$Flowers,$Fish,$Lamp,$Brush,_doorway]:
		layer.visible = not $Tail.visible
	$Sky.modulate = Color("816cab") if key=="evening" else Color.WHITE
	$Car.visible = key in ["signal","trial","loaded","call","impact"]
	$Door.visible = $Car.visible
	$Partition.visible = $Car.visible
	$Signal.visible = key=="signal"
	$Rack.visible = key not in ["sign","evening","reverse"]
	$Horn.visible = key in ["loaded","call","impact","turned"]
	$Horn.scale.x = -1 if key=="turned" else 1
	$Horn.position = Vector2(107,86) if key=="turned" else Vector2(136,90)
	if key=="impact":$Horn.position = Vector2(135,105)
	set_drop(1.0)
	set_process(is_visible_in_tree())

func set_drop(t: float) -> void:
	progress = clampf(t,0.0,1.0)
	var fall := progress*progress
	$Rack.position.y = roundf(fall*28) if moment in ["impact","turned"] else 0.0
	$Load.visible = moment in ["loaded","call"] or (moment=="impact" and progress<0.83)
	$Load.position.y = $Rack.position.y
	$Splash.visible = moment=="impact" and not $Load.visible
	$Catch.visible = $Splash.visible or moment in ["turned","evening"]
	$Splash.position.y = roundf((1.0-progress)*46.0)

func _notification(what: int) -> void:
	if what==NOTIFICATION_VISIBILITY_CHANGED:
		set_process(is_visible_in_tree())

func _process(delta: float) -> void:
	elapsed += delta
	var swing := roundi(sin(elapsed*3.4)*4)
	if moment=="reverse":
		$Tail/Brush.swing(swing)
		if is_instance_valid(_walker):
			# Glance as the last third of the stride enters peripheral vision.
			if _walker.position.x>=_walker._target-11:_look("lift")
			if not _walker._walking and _walker.track.index>=2:
				_follower.track.select(_follower.event,true)
				_follower.set_process(true)
				_follower.queue_redraw()
				_walker = null
		return
	$Brush.swing(swing)
	if progress<1.0:set_drop(progress+delta/DROP_SECONDS)

func _reverse(row: Dictionary,actors: Dictionary,advancing: bool) -> void:
	# The awning is audible, but the short screen hides the child below it.
	actors.ahe.hide()
	_look({"palm":"down","steps":"lift","call":"lift","turn":"turn"}[row.tail])
	if row.tail=="steps" and advancing:
		_walker = actors.luwen_child
		_follower = actors.minato_child
		_follower.track.select("idle",true)
		_follower.set_process(false)
		_look("down")

func _look(state: String) -> void:
	$Tail/Passengers.look(state)
	$Tail/Palm.visible = state=="down"
