extends "res://tests/cinema.gd"

func _run() -> void:
	get_tree().current_scene = null
	GameState.saving_enabled = false
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
	stage = Stage.instantiate()
	get_tree().root.add_child(stage)
	get_tree().current_scene = stage
	theater = stage.get_node("Stage/View/Cinema")
	_open("bridge",2)
	if not _capture_dir.is_empty():
		port = SubViewport.new()
		port.size = Vector2i(384,216)
		port.transparent_bg = true
		port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(port)
		art = Cinema.new()
		port.add_child(art)
		art.show_plate("rail")
		art.get_node("Sticker").hide()
		await _pixel("01-empty")
		await _capture("02-overlay")
		DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("layers"))
		for part in art.get_children():part.hide()
		for key in ["Bridge","Socks","Cup","Belt","Strip1","Strip2","Strip3","Bay","Rail","Fork","Sticker"]:
			var part := art.get_node(key)
			part.show()
			await _pixel("layers/"+key)
			part.hide()
		for i in 3:
			var layer := _image("layers/Strip"+str(i+1))
			var x := 66+13*i
			if not _check(layer.get_pixel(x,117).g>0.8,"lit strip "+str(i)):return
		art.show_plate("hand")
		art.get_node("Sticker").hide()
		for i in 3:
			art.set_time(0.24+i*0.20)
			await _pixel("belt-"+str(i+1))
			var frame := _image("belt-"+str(i+1))
			for j in 3:
				if not _check((frame.get_pixel(66+13*j,117).g>0.8)==(j<=i),"sequential lights"):return
		port.queue_free()
	_open("cinema",99)
	stage._forward()
	if not _check(theater._riding and theater.sticker=="hand","arrive by belt"):return
	for i in 3:
		await _frames(7)
		await _capture("03-light"+str(i+1))
	await _frames(32)
	if not _check(theater._son.position.x==131 and theater._father.position.x==189,"off belt"):return
	await _capture("04-hand")
	stage._forward()
	await _frames(8)
	await _capture("05-rail")
	if not _check(theater.sticker=="rail" and theater.get_node("Socks").visible,"single patch"):return
	stage._forward()
	stage._forward()
	await _frames(42)
	if not _check(theater.get_node("Cup").visible and theater._son.position.x==131,"wait on dry bay"):return
	await _capture("06-wait")
	_open("bridge",7)
	stage._forward()
	await _frames(15)
	await _capture("07-step")
	await _frames(60)
	if not _check(theater._father.position==Vector2(264,27) and theater._son.position.x==209,"stairs"):return
	await _capture("08-stairs")
	stage._forward()
	await _frames(90)
	if not _check(theater._son.position.x==337 and theater._son.scale.x>0,"freight lane"):return
	await _capture("09-call")
	stage._forward()
	if not _check(theater._son.scale.x<0 and theater._father.look==1,"turn back"):return
	await _capture("10-turn")
	stage._previous()
	if not _check(theater._son.position.x==337 and not theater._son._walking,"previous settles"):return
	_open("bridge")
	if not _check(not theater._riding and theater.sticker=="hand","restore settles"):return
	print("BRIDGE_PASS ",_assertions," checks")
	_exit(0)
