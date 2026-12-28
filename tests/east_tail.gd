extends "res://tests/east.gd"

func _run() -> void:
	get_tree().current_scene = null
	GameState.saving_enabled = false
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
	stage = Stage.instantiate()
	get_tree().root.add_child(stage)
	get_tree().current_scene = stage
	east = stage.get_node("Stage/View/East")
	var cast = stage.get_node("Stage/StoryCast")
	var tail := east.get_node("Tail")
	var pair := tail.get_node("Passengers")
	var palm := tail.get_node("Palm")
	_open("heads",3)
	if not _capture_dir.is_empty():
		stage.ui.hide()
		cast.hide()
		pair.hide()
		palm.hide()
		await _capture("01-empty")
		stage.ui.show()
		cast.show()
		pair.show()
		palm.show()
		await _capture("02-overlay")
	_open("heads",1)
	stage._forward()
	await _frames(21)
	if not _check(not tail.visible and east.moment=="signal" and cast.actors.minato_child.get_parent()==east.get_node("Doorway"),"signal seen through slit"):return
	await _capture("03-outside")
	stage._forward()
	if not _check(tail.visible and not east.get_node("Car").visible and not east.get_node("Rack").visible and not east.get_node("Load").visible,"empty trial car"):return
	if not _check(pair.gaze=="down" and palm.visible and not cast.actors.ahe.visible,"anonymous pair and distant voice"):return
	stage._forward()
	await _frames(12)
	await _capture("04-before")
	var start: Vector2 = cast.actors.luwen_child.position
	stage._forward()
	var kid = cast.actors.luwen_child
	var friend = cast.actors.minato_child
	if not _check(kid.position==start and kid._walking and friend.track.name=="idle_right","same feet before the step"):return
	await _frames(8)
	if not _check(kid.position.x>start.x and kid.position.x<174 and pair.gaze=="down","walk before glance"):return
	await _capture("05-step")
	if not await _until(func():return pair.gaze=="lift","glance before wave"):return
	if not _check(not palm.visible and friend.track.name=="idle_right","no early second signal"):return
	await _capture("05b-glance")
	if not await _until(func():return friend.track.name=="signal_right","friend follows"):return
	if not _check(kid.position.x==start.x+36 and kid.track.name=="wave_right","two steps then wave"):return
	await _frames(10)
	await _capture("06-wave")
	stage._forward()
	if not _check(pair.gaze=="lift" and not cast.actors.ahe.visible and not stage.work.visible,"call outside, no answers"):return
	await _capture("07-call")
	stage._forward()
	if not _check(stage.work.visible and stage.objects[1].disabled and pair.gaze=="turn","door first"):return
	if not _check(stage.work.get_global_rect().position.x>=278*3 and stage.work.get_global_rect().end.x<=1152,"rear passenger clear of panel"):return
	await _capture("08-panel")
	stage._inspect(1)
	if not _check(stage.flow.state.seen.is_empty(),"no rear first"):return
	stage._inspect(0)
	if not _check(stage.flow.state.seen==[0] and stage.words.text.contains("五") and not stage.words.text.contains("六"),"front answer alone"):return
	await _capture("09-front")
	_open("heads",7,[0])
	if not _check(not stage.objects[1].disabled and not cast.actors.luwen_child._walking and pair.gaze=="turn","resume comparison"):return
	stage._inspect(1)
	if not _check(stage.flow.state.seen==[0,1] and not stage.work.visible and stage.words.text.contains("六"),"rear answer in dialogue"):return
	await _capture("10-back")
	stage._previous()
	if not _check(stage.work.visible and stage.flow.state.seen==[0],"undo inspection"):return
	stage._inspect(1)
	stage._forward()
	if not _check(not tail.visible and east.moment=="sign" and cast.actors.ahe.visible,"return to stall"):return
	stage._forward()
	if not _check(not tail.visible and east.get_node("Load").visible,"cargo only on opening day"):return
	_open("heads",5)
	if not _check(not cast.actors.luwen_child._walking and cast.actors.luwen_child.position.x==185 and pair.gaze=="lift","restore after walking"):return
	stage._previous()
	if not _check(pair.gaze=="down" and palm.visible and cast.actors.luwen_child.position==start,"rewind to kittens"):return
	stage._forward()
	stage._forward()
	stage._forward()
	await _frames(42)
	if not _check(pair.gaze=="turn" and east._walker==null,"skip cancels deferred action"):return
	_open("child",2)
	if not _check(not tail.is_visible_in_tree() and stage.bar.visible,"later witness stays in diner"):return
	if not _capture_dir.is_empty():
		if not await _parts():return
		if "--film" in OS.get_cmdline_user_args():await _film()
	print("EAST_TAIL_PASS ",_assertions," checks")
	_exit(0)

func _film() -> void:
	DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("frames"))
	_open("heads",1)
	stage.ui.hide()
	for n in 222:
		if n in [0,43,82,106,155,182]:stage._forward()
		await _capture("frames/%03d"%n)
	stage.ui.show()

func _parts() -> bool:
	DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("layers"))
	port = SubViewport.new()
	port.size = Vector2i(384,216)
	port.transparent_bg = true
	port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(port)
	art = East.new()
	port.add_child(art)
	art.show_plate("reverse")
	art.set_process(false)
	var tail := art.get_node("Tail")
	for part in tail.get_children():part.hide()
	for part in tail.get_children():
		part.show()
		if part.name=="Passengers":
			for state in ["down","lift","turn"]:
				part.look(state)
				await _pixel("layers/"+state)
		else:
			await _pixel("layers/"+str(part.name))
		part.hide()
	var screen := _image("layers/Partition")
	for y in range(48,116):
		for x in range(143,229):
			if screen.get_pixel(x,y).a<1:return _check(false,"hole in short screen")
	if not _check(screen.get_pixel(229,62).a==0 and screen.get_pixel(256,62).a==0 and screen.get_pixel(257,62).a==1,"mirrored twofold 14px slit"):return false
	if not _check(_image("layers/Palm").get_used_rect().end.x<278,"palm clear of HUD"):return false
	port.queue_free()
	return true
