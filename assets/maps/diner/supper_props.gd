extends "res://assets/maps/pixels.gd"

# Short interactions which share a prop with a room. Reconstruct from the
# current beat and the actor's atlas, never from a separate save flag.
var layout := ""
var receipt := false
var _actors: Dictionary
var _on_shelf := false
var _tag: Node2D
var _ink: Node2D

func _ready() -> void:
	process_priority = 5
	set_process(false)

func present(row: Dictionary, prop: Node2D, actors: Dictionary) -> void:
	layout = row.get("stage","")
	_actors = actors
	receipt = row.get("receipt",false)
	_on_shelf = false
	prop.show()
	if _ink:
		_ink.strokes = 6
		_ink.queue_redraw()
		_ink = null
	if _tag:
		_tag.self_modulate.a = 1.0
		_tag = null
	set_process(false)
	z_index = 1 if layout=="rush_out" else 0
	match layout:
		"rush_out":
			prop.present("",0)
			set_process(true)
		"signature":
			if row.get("gestures",{}).get("guarantee_chief")=="扩大范围签字":
				_ink = get_node("../../View/Office/Ink")
				_ink.strokes = 0
				_ink.queue_redraw()
				set_process(true)
		"ledge","pickup","collect":
			# The same two stacks leave the porch together. The boxes are
			# part of the hand animation throughout the message exchange.
			_on_shelf = row.get("gestures",{}).get("meal_runner","").is_empty()
			if layout=="collect":
				_on_shelf = true
				set_process(true)
			prop.hide()
		"elevator":
			if row.get("gestures",{}).get("open_collar")=="递货牌":
				_tag = get_node("../../View/Roof/Tag")
				_tag.self_modulate.a = 0.0
				set_process(true)
		"account","account_pair","cash_table","count","freezer":
			prop.present("",0)
	queue_redraw()

func _process(_delta: float) -> void:
	if layout=="rush_out":
		queue_redraw()
		if not _actors.meal_runner.visible:set_process(false)
		return
	if _ink:
		var chief = _actors.get("guarantee_chief")
		var k: int = chief.track.index if is_instance_valid(chief) else 12
		var count := clampi((k-3),0,6)
		if count!=_ink.strokes:
			_ink.strokes = count
			_ink.queue_redraw()
		if count==6:set_process(false)
		return
	if layout=="collect":
		var runner = _actors.get("meal_runner")
		if not is_instance_valid(runner) or not runner._walking:
			_on_shelf = false
			queue_redraw()
			set_process(false)
		return
	var guest = _actors.get("open_collar")
	if not is_instance_valid(guest) or guest.track.name!="leavepass_right" or guest.track.index>=guest.track.clip.release:
		_tag.self_modulate.a = 1.0
		set_process(false)

func _bundle(x: int, y: int) -> void:
	cut(x-5,y,11,6,DARK)
	box(x-4,y+1,9,1,"c8e4c9")
	box(x-3,y+2,7,2,"502f30")
	for h in [y+4,y+11]:
		cut(x-8,h,17,8,DARK)
		box(x-7,h+1,15,6,"a95c30")
		box(x-7,h+1,15,2,"ffd47b")
		for dx in [-5,5]:box(x+dx,h+2,1,5,"5b3428")

func _draw() -> void:
	if layout=="rush_out" and _actors.meal_runner.visible:
		var runner = _actors.meal_runner
		_bundle(int(runner.position.x)-9,int(runner.position.y)+29+runner.track.index%2)
	if _on_shelf:
		for x in [258,277]:_bundle(x,81)
	if layout=="freezer":
		# Measure down to the existing sill, not a second raised step.
		for x in [14,61]:
			box(x,28,5,120,DARK)
			box(x+1,28,3,119,"7c4642")
			box(x+1,28,1,119,"cc8156")
		box(12,147,57,3,"482836")
		box(14,147,52,1,"dc9358")
		box(14,148,52,1,"75433a")
	if layout in ["account","account_pair"] and "meal_runner" in _actors and not _actors.meal_runner._depart:
		var lid := Vector2i(_actors.meal_runner.position) + Vector2i(23,31)
		_bundle(lid.x,lid.y)
		if receipt:
			box(lid.x-5,lid.y+3,14,4,"5b3428")
			box(lid.x-4,lid.y+3,13,3,"ffd47b")
			box(lid.x+5,lid.y+4,3,2,"b05948")
			box(lid.x-2,lid.y+4,6,1,"a95c30")
