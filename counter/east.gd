extends Node2D

const Market = preload("res://counter/east_market.gd")
const Goods = preload("res://counter/east_goods.gd")
const DROP_SECONDS := 0.52
var moment := ""
var elapsed := 0.0
var progress := 1.0
var _doorway: Control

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
	var wave := Node2D.new()
	wave.name = "Wave"
	_doorway.add_child(wave)
	for part in [$Fish,$Lamp,$Brush]:part.position = Vector2(5,-7)
	show_plate("sign")

# Stay on the awning side even when the children describe the other row.
# The original inspection state and dialogue supply both answers.
func present(flow, advancing: bool, cast) -> void:
	var line: int = flow.state.line
	match flow.state.id:
		"fish": show_plate("sign")
		"heads": show_plate("signal" if line in [2,5] else "trial")
		"first":
			show_plate(["sign","loaded","call","impact","turned","evening"][line])
			if moment=="impact" and advancing:set_drop(0.0)
	if cast==null:
		$Horn.hide()
		return
	var actors: Dictionary = cast.actors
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
		var wave = actors.get("luwen_child")
		var waving: bool = wave!=null and wave.event=="wave"
		for id in ["minato_child","luwen_child"]:
			var child = actors.get(id)
			if not child:continue
			if id=="luwen_child" and waving:
				# Preserve the original two steps and clip the second wave.
				var steps: int = cast.direction(flow).get("steps",{}).get(id,0)
				$Doorway/Wave.position = Vector2(-12-child.position.x-steps,-17-child.position.y)
				child.reparent($Doorway/Wave,false)
				$Signal.hide()
			elif id=="minato_child" and child.event=="signal" and not waving:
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
	$Sky.modulate = Color("816cab") if key=="evening" else Color.WHITE
	$Car.visible = key in ["signal","trial","loaded","call","impact"]
	$Door.visible = $Car.visible
	$Partition.visible = $Car.visible
	$Signal.visible = key=="signal"
	$Rack.visible = key not in ["sign","evening"]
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
	$Brush.swing(roundi(sin(elapsed*3.4)*4))
	if progress<1.0:set_drop(progress+delta/DROP_SECONDS)
