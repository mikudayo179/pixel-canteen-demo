extends "res://tests/diners.gd"

# Rehearsal only. No guest definitions, authored lines or rotation entries.
const StageActor = preload("res://counter/story_actor.gd")
const VISITORS := ["luoxiao","jiyuan","m08"]
var _take := ""
var _step := 0
var _on_stage := {}
var _spacing := INF

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://trio_%d.cfg" % Time.get_ticks_usec()
	GameState.checkpoint_path = _checkpoint_path
	GameState.start_edition()
	GameState.mark_story_event_seen("prologue")
	GameState.mark_story_event_seen("tuesday_end")
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg=="--en":GameState.set_language("en")
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
		if arg.begins_with("--steps="):_folder = arg.trim_prefix("--steps=")
	if not _folder.is_empty():
		DirAccess.make_dir_recursive_absolute(_folder)
		RenderingServer.frame_post_draw.connect(_film)
		RenderingServer.frame_post_draw.connect(_record_frame)
	if not _check_models() or not _cues():return
	var edition: Dictionary = GameState.story.edition
	var original: Array = edition.guests
	for spec in original:
		if not _check(spec.get("id") not in VISITORS,"no implicit rotation"):return
	# Two human substitutions exercise real cooking, delivery, rating and departure.
	# Seat three stays with the original customer. M-08 never enters the shift.
	edition.guests = original.duplicate(true)
	var dishes := ["grilled_fish","noodle_soup"]
	if "--swap" in OS.get_cmdline_user_args():dishes.reverse()
	for i in 2:
		var spec: Dictionary = edition.guests[int(edition.rosters[0][i])]
		spec.id = VISITORS[i]
		spec.name = ["罗骁","纪原"][i]
		spec.dish = dishes[i]
	await _open(0)
	var served := await _service()
	edition.guests = original
	if not served:return
	if not _check(_visited.size()==3 and not _visited.has("m08") and _visited.has_all(["luoxiao","jiyuan"]),"service identities"):return
	if not await _bar():return
	print("TRIO_PASS ",_assertions," checks ",_visited," plus M-08 without orders")
	_exit(0)

func _cues() -> bool:
	for id in VISITORS:
		var actor := StageActor.new(id)
		var book: Dictionary = Art.Expressions.catalog[id]
		for group in ["speaker","listener","gestures"]:
			for label in book[group]:
				var key: String = book[group][label]
				var row := {"voice":id if group=="speaker" else ""}
				row["gestures" if group=="gestures" else "expressions"] = {id:label}
				for body in ["stand","seat"]:
					actor.play(row,Vector2.ZERO,body,false)
					var target := key
					if group=="gestures":
						if actor.track.view.clips[actor.track.view.events[key]].pose!=body:
							target = StageActor.REST[body]
					elif body=="stand":target = "stand_"+key
					if not _check(actor.event==target and actor.track.name==actor.track.view.events[target],id+" "+body+" "+label):return false
		if id=="m08":
			for action in ["warm","eat","happy","calm"]:
				if not _check(not actor.track.view.events.has(action),"visitor excludes "+action):return false
		actor.free()
	return true

func _bar() -> bool:
	GameState.saving_enabled = false
	get_tree().change_scene_to_file("res://counter/mainline.tscn")
	await get_tree().scene_changed
	await _frames(3)
	var director = get_tree().current_scene
	director.flow._enter("qiu")
	director._show_scene()
	for node in ["HUD","Stage/StoryCast","Stage/Prop"]:director.get_node(node).hide()
	var money := GameState.money
	var stock := GameState.inventory.duplicate()
	var orders := GameState.completed_order_count
	var arrivals := GameState.daily_arrivals
	var actors := _on_stage
	# Stage actors share the gesture dictionary with Person without joining a shift.
	for i in 3:
		var performer := StageActor.new(VISITORS[i])
		actors[VISITORS[i]] = performer
		director.get_node("Stage").add_child(performer)
	_roll("greet")
	for labels in [["欠身致意","招呼","行礼"],["理袖","扶耳机","摊手示意"]]:
		for i in 3:
			var id: String = VISITORS[i]
			actors[id].play({"gestures":{id:labels[i]}},Vector2(Counter.SEATS[2-i],88),"stand",false)
		await _frames(17)
		await _capture("greet" if labels[0]=="欠身致意" else "standing")
		await _frames(36)
	_roll("")
	for performer in actors.values():performer.queue_free()
	actors.clear()
	await _frames(2)
	_roll("arrive")
	# Counter.SEATS is ordered from the far end. Keep the doorway free.
	for i in [2,1,0]:
		var id: String = VISITORS[i]
		var guest := Room.ActorScene.instantiate() as Room.Person
		guest.setup(["mint","amber","violet"][i],{"id":id},Vector2(28,86),true)
		director.get_node("Stage").add_child(guest)
		actors[id] = guest
		guest.move_to(Counter.SEATS[2-i])
		await _frames(21)
	for id in VISITORS:
		if not await _until(func():return actors[id].diner_art.track.name=="wait_right",id+" seated"):return false
	await _frames(10)
	_roll("")
	await _capture("together")
	_roll("counter")
	for row in [["轻点桌沿","查接头","理票根"],["压掌","敲拍子","望门口"]]:
		for i in 3:
			if not _check(actors[VISITORS[i]].diner_art.perform(row[i]),row[i]):return false
		await _frames(16)
		await _capture("hands" if row[0]=="轻点桌沿" else "door")
		await _frames(46)
	_roll("")
	var faces := {"luoxiao":"打量","jiyuan":"有主意","m08":"没听清"}
	for id in VISITORS:
		actors[id].diner_art.line_started({"expressions":faces},id=="jiyuan")
	await _frames(8)
	for id in VISITORS:
		var group := "speaker" if id=="jiyuan" else "listener"
		var key: String = Art.Expressions.catalog[id][group][faces[id]]
		if not _check(actors[id].diner_art.track.name==key+"_right",id+" directed face"):return false
	await _capture("listen")
	await _frames(43)
	var robot: Room.Person = actors.m08
	robot.diner_art.bind({robot.role:"rated"},{},null)
	robot.diner_art.update(robot,0.03,0,false,true)
	if not _check(robot.diner_art.track.name=="wait_right" and robot.dish.is_empty(),"ignore unrelated service state"):return false
	_roll("depart")
	for id in VISITORS:
		actors[id].leaving = true
		actors[id].move_to(18)
		actors[id].reached.connect(actors[id].queue_free)
		await _frames(21)
	for id in VISITORS:
		if not await _until(func():return not is_instance_valid(actors[id]),id+" gone"):return false
	_roll("")
	if not _check(_spacing>=40.0 and _spacing<INF,"clear aisle throughout entry and exit"):return false
	return _check(GameState.money==money and stock==GameState.inventory and orders==GameState.completed_order_count and arrivals==GameState.daily_arrivals,"no bill or inventory change")

func _process(delta: float) -> void:
	super._process(delta)
	if _take not in ["arrive","depart"]:return
	# Measure the drawn position, including the seated part of a departure.
	var previous := -INF
	for id in VISITORS:
		var guest = _on_stage.get(id)
		if not is_instance_valid(guest):continue
		var x: float = guest.position.x+guest.diner_art._draw_x
		_spacing = minf(_spacing,x-previous)
		previous = x

func _roll(label: String) -> void:
	_take = label
	_step = 0

func _film() -> void:
	if _take.is_empty():return
	var rect := Rect2i(258,180,640,384) if _take in ["counter","greet"] else Rect2i(0,180,900,384)
	var shot := get_viewport().get_texture().get_image().get_region(rect)
	if shot.save_png(_folder.path_join("%s-%03d.png"%[_take,_step]))!=OK:push_error(_take)
	_step += 1
