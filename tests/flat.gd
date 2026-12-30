extends "res://tests/counter_story.gd"

const Stage = preload("res://counter/mainline.tscn")
var stage
var port: SubViewport

func _open(id: String, line := 0, flags := {"private":true}) -> void:
	stage.flow.open({"id":id,"flags":flags,"line":line,"seen":[]}, {})
	stage._show_scene()

func _run() -> void:
	get_tree().current_scene = null
	GameState.saving_enabled = false
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
	stage = Stage.instantiate()
	get_tree().root.add_child(stage)
	get_tree().current_scene = stage
	_open("flat")
	var room = stage.get_node("Stage/View/Flat")
	var cast = stage.get_node("Stage/StoryCast")
	if not _capture_dir.is_empty():
		port = SubViewport.new()
		port.size = Vector2i(384,216)
		port.transparent_bg = true
		port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(port)
		var art := preload("res://assets/maps/story/flat.gd").new()
		port.add_child(art)
		art.set_process(false)
		art.get_node("Ferry").hide()
		await _pixel("01-empty")
		await _capture("02-overlay")
		art.get_node("Ferry").show()
		await _pixel("03-ferry")
		DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("layers"))
		for layer in art.get_children():layer.hide()
		for layer in art.get_children():
			layer.show()
			if layer.name=="Commute":
				for i in 3:
					art.zoom = i
					layer.queue_redraw()
					await _pixel("layers/Map"+str(i))
			else:await _pixel("layers/"+str(layer.name))
			layer.hide()
		for i in 3:
			var plate := Image.load_from_file(_capture_dir.path_join("layers/Map"+str(i)+".png"))
			if not _check(plate.get_pixel(174,68).to_html(false)=="98d1dc","water at fingertip"):return
		port.queue_free()
	for pick in 3:
		_open("father_msg",99,{"private":true})
		stage._select(pick)
		if pick<2:
			if not _check(stage.flow.state.id==["invite","safe"][pick],"choice"):return
			while not stage.flow.at_last_line():stage._forward()
			stage._forward()
		if not _check(room.is_visible_in_tree() and cast.actors.keys()==["minato"] and not room.get_node("Commute").visible,"private recollection"):return
	stage._forward()
	for i in 3:
		await _frames([3,7,10][i])
		if not _check(room.get_node("Commute").visible and room.zoom==i,"zoom "+str(i)):return
		if not _check(cast.actors.port_guide.position.x+12<room.TAPE_X,"guide clears the tape"):return
		await _capture("04-map"+str(i))
	stage._forward()
	if not _check(room.zoom==2 and not room.enlarging,"hold"):return
	await _capture("05-hold")
	stage._previous()
	if not _check(room.zoom==2 and not room.enlarging,"previous"):return
	_open("flat",1,{"private":true})
	if not _check(room.zoom==2 and not room.enlarging,"resume"):return
	for i in range(3,7):
		_open("flat",i,{"private":true})
		if not _check(not room.get_node("Commute").visible,"no reporting screen"):return
	for id in ["shoes","ladder","mei"]:
		_open(id)
		if not _check(not room.is_visible_in_tree(),"no flat in "+id):return
	print("FLAT_PASS ",_assertions," checks")
	_exit(0)

func _pixel(file: String) -> void:
	await RenderingServer.frame_post_draw
	var frame := port.get_texture().get_image()
	_check(frame.get_size()==Vector2i(384,216) and frame.get_used_rect().has_area() and frame.save_png(_capture_dir.path_join(file+".png"))==OK,"export "+file)
