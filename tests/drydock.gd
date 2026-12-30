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
	_open("flat",3)
	var view = stage.get_node("Stage/View")
	view.show_view("flat") # Preview over the original window, before the consultation cut.
	var cast = stage.get_node("Stage/StoryCast")
	var dock := preload("res://assets/maps/story/drydock.gd").new()
	view.add_child(dock)
	if not _check(cast.actors.keys()==["minato"] and view.flat.visible,"reuse the viewing scene in preview only"):return
	if not _capture_dir.is_empty():
		port = SubViewport.new()
		port.size = Vector2i(384,216)
		port.transparent_bg = true
		port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(port)
		var art := preload("res://assets/maps/story/drydock.gd").new()
		port.add_child(art)
		await _pixel("01-empty")
		await _capture("02-overlay")
		art.pose(false,false)
		await _pixel("03-still")
		dock.pose(false,true)
		await _capture("04-turn")
		art.pose(false,true)
		await _pixel("05-side")
		DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("layers"))
		for layer in art.get_children():layer.hide()
		for layer in art.get_children():
			layer.show()
			art.pose(true,false)
			await _pixel("layers/"+str(layer.name))
			if layer.name in ["Bellows","Flaps"]:
				art.pose(false,true)
				await _pixel("layers/"+str(layer.name)+"-still")
			layer.hide()
		for key in ["Flaps","Bellows","Birds","Flaps-still","Bellows-still"]:
			var bounds := Image.load_from_file(_capture_dir.path_join("layers/"+key+".png")).get_used_rect()
			if not _check(bounds.position.y>=21 and bounds.end.y<=135,"safe "+key):return
		var wide := _layer("Bellows").get_used_rect()
		var narrow := _layer("Bellows-still").get_used_rect()
		if not _check(wide.size.x-5==dock.LOAD.x and narrow.size.x-5==dock.LOAD.y,"same load in two orientations"):return
		if not _check(narrow.position.x>=273 and narrow.end.x<=273+dock.GAP,"clear both walls"):return
		var flap := _layer("Flaps").get_used_rect()
		var hanging := _layer("Flaps-still").get_used_rect()
		if not _check(flap.intersects(narrow) and not hanging.intersects(narrow),"wait for exhaust"):return
		port.queue_free()
	if not _check(dock.LOAD.x>dock.GAP and dock.LOAD.y<dock.GAP,"turn to pass"):return
	dock.free()
	stage._render()
	if not _check(view.hall.is_visible_in_tree() and stage.flow.state.id=="flat","return to original shot"):return
	print("DRYDOCK_PASS ",_assertions," checks")
	_exit(0)

func _pixel(file: String) -> void:
	await RenderingServer.frame_post_draw
	var frame := port.get_texture().get_image()
	_check(frame.get_size()==Vector2i(384,216) and frame.get_used_rect().has_area() and frame.save_png(_capture_dir.path_join(file+".png"))==OK,"export "+file)

func _layer(key: String) -> Image:
	return Image.load_from_file(_capture_dir.path_join("layers/"+key+".png"))
