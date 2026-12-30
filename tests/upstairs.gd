extends "res://tests/counter_story.gd"

const WindowArt = preload("res://assets/maps/story/upstairs.gd")
var stage

class Layer extends "res://assets/maps/story/upstairs.gd":
	var part := ""
	func _draw() -> void:
		match part:
			"Clean":_clear()
			"Table":_table()
			"Mist":_mist()
			"Trace":_trace()
			"Frame":_frame()


func _open(id: String, line := 0, flags := {}) -> void:
	stage.flow.open({"id":id,"flags":flags,"line":line,"seen":[]}, {})
	stage._show_scene()

func _run() -> void:
	get_tree().current_scene = null
	GameState.saving_enabled = false
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
	stage = preload("res://counter/mainline.tscn").instantiate()
	get_tree().root.add_child(stage)
	get_tree().current_scene = stage
	var window = stage.get_node("Stage/Bar/Upstairs")
	var cast = stage.get_node("Stage/StoryCast")
	if not _capture_dir.is_empty():await _street()
	for choice in 2:
		_open("lend",99)
		stage._select(choice)
		if not _check(stage.flow.state.id==["uniform","football"][choice] and not window.visible,"first evening stays inside"):return
		if not _check(stage.flow.matches("lent")==(choice==0),"table choice"):return
		await _capture(["06-uniform","07-football"][choice])
		_open("ribs",99,stage.flow.state.flags.duplicate())
		for i in [2,0,1]:
			stage._inspect(i)
			if not _check(not window.visible,"packing stays at counter"):return
		stage._forward()
		if not _check(stage.flow.state.id==["projector","together"][choice],"one week later"):return
		if choice:
			if not _check(not window.visible and cast.actors.size()==4 and stage.get_node("Stage/Prop").kind=="reel","four in original diner"):return
			await _capture("08-together")
			continue
		for i in 9:
			if i:stage._forward()
			if not _check(window.is_visible_in_tree() and window.pane==mini(2,i) and stage.bar.get_node("Owner").visible and stage.bar.get_node("Cook").visible,"same room "+str(i)):return
			if i<3:await _capture(["03-clear","04-mist","02-overlay"][i])
		_open("projector",2,{"lent":true})
		if not _check(window.visible and window.pane==WindowArt.Pane.TRACE,"restore trace"):return
		stage._previous()
		if not _check(window.pane==WindowArt.Pane.MIST,"undo trace"):return
		stage._previous()
		if not _check(window.pane==WindowArt.Pane.CLEAR,"clear glass"):return
	for id in ["boxes","curtain","cinema","qiu","tell"]:
		_open(id,0,{"lent":true})
		if not _check(not window.visible,"no leak "+id):return
	_open("projector")
	if not _check(not window.visible,"missing loan flag"):return
	print("UPSTAIRS_PASS ",_assertions," checks")
	_exit(0)

func _street() -> void:
	var port := SubViewport.new()
	port.size = Vector2i(384,216)
	port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(port)
	var street := preload("res://tests/upstairs_street.gd").new()
	port.add_child(street)
	var window := WindowArt.new()
	window.position = Vector2(144,25)
	window.scale = Vector2(3,3)
	port.add_child(window)
	for i in 4:
		window.present(maxi(i-1,0),i>0)
		await RenderingServer.frame_post_draw
		var file: String = ["01-empty","street-clear","street-mist","05-street"][i]
		var image := port.get_texture().get_image()
		_check(image.save_png(_capture_dir.path_join(file+".png"))==OK,file)
	street.hide()
	window.hide()
	var room := preload("res://tests/upstairs_room.gd").new()
	port.add_child(room)
	await RenderingServer.frame_post_draw
	_check(port.get_texture().get_image().save_png(_capture_dir.path_join("09-room.png"))==OK,"room study")
	room.hide()
	port.size = Vector2i(30,63)
	port.transparent_bg = true
	var layer := Layer.new()
	port.add_child(layer)
	DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("layers"))
	for part in ["Clean","Table","Mist","Trace","Frame"]:
		layer.part = part
		layer.present(WindowArt.Pane.TRACE,true)
		await RenderingServer.frame_post_draw
		var image := port.get_texture().get_image()
		_check(image.get_used_rect().has_area() and image.save_png(_capture_dir.path_join("layers/"+part+".png"))==OK,part)
	port.queue_free()
