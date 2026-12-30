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
	_open("ladder")
	var view = stage.get_node("Stage/View")
	var hall = view.hall
	var cast = stage.get_node("Stage/StoryCast")
	if not _capture_dir.is_empty():
		port = SubViewport.new()
		port.size = Vector2i(384,216)
		port.transparent_bg = true
		port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(port)
		var art := preload("res://assets/maps/story/ladder.gd").new()
		port.add_child(art)
		art.present("close",true,null)
		art.set_process(false)
		await _pixel("01-empty")
		await _capture("02-overlay")
		DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("layers"))
		for cue in ["close","street","consult","fill","alone","scroll","buy"]:
			art.present(cue,cue=="close",null)
			art.set_process(false)
			await _pixel(cue)
			for layer in art.get_children():layer.hide()
			for layer in art.get_children():
				if not layer.name in {"close":["Street","Shutters","Rail","Ladder"],"street":["Shutters"],"consult":["Window","Booth","Form"],"fill":["Form"],"alone":["Window"],"scroll":["Details","Bottom"],"buy":["Ticket"]}[cue]:continue
				layer.show()
				await _pixel("layers/"+cue+"-"+str(layer.name))
				layer.hide()
		for cue in ["consult","fill"]:
			var frame := Image.load_from_file(_capture_dir.path_join(cue+".png"))
			for month in 12:
				for side in 2:
					var pixel := frame.get_pixel(205+month%6*11,47+int(month/6.0)*22+side*8)
					if not _check((pixel.to_html(false)=="ffc475")== (cue=="fill" and side==0),"cell "+str(month)+"/"+str(side)):return
		port.queue_free()
	_open("flat",2)
	stage._forward()
	if not _check(hall.visible and hall.get_node("Form").visible and not hall.filled and cast.actors.keys()==["minato"],"consult alone"):return
	stage._forward()
	stage._forward()
	await _frames(20)
	if not _check(hall.filled and not hall.get_node("Ticket").visible,"one station"):return
	await _capture("03-half")
	stage._forward()
	await _frames(15)
	if not _check(not hall.filled and not hall.get_node("Bottom").visible,"removed"):return
	await _capture("04-removed")
	_open("shoes",99)
	stage._forward()
	if not _check(hall.beat=="close" and hall.age==0 and cast.actors.has("saeki"),"street opens"):return
	await _capture("05-open")
	await _frames(46)
	stage._forward()
	if not _check(not hall.get_node("Ticket").visible and not hall.get_node("Booth").visible and stage.get_node("Stage/Prop").kind=="","no early tickets"):return
	await _capture("06-street")
	stage._forward()
	await _frames(10)
	if not _check(cast.actors.minato.position.x<145,"toward hall"):return
	await _capture("07-turn")
	await _frames(55)
	if not _check(cast.actors.minato.position.x==145,"returned"):return
	stage._forward()
	stage._forward()
	if not _check(cast.actors.keys()==["minato"] and hall.beat=="alone" and not hall.get_node("Form").visible,"apart"):return
	await _capture("08-alone")
	stage._forward()
	await _frames(12)
	if not _check(hall.scroll<24 and not hall.get_node("Bottom").visible,"scrolling"):return
	await _capture("09-details")
	await _frames(22)
	if not _check(hall.get_node("Bottom").visible and not hall.get_node("Ticket").visible,"at bottom"):return
	await _capture("10-bottom")
	stage._forward()
	await _frames(19)
	if not _check(not hall.get_node("Ticket").visible,"before ticket"):return
	await _capture("11-press")
	await _frames(18)
	if not _check(hall.get_node("Ticket").visible and not hall.get_node("Bottom").visible,"single ticket"):return
	await _capture("12-ticket")
	stage._previous()
	if not _check(hall.scroll==24 and not hall.get_node("Ticket").visible,"previous"):return
	_open("ladder",6)
	if not _check(hall.get_node("Ticket").visible and not hall.is_processing(),"restore"):return
	stage._forward()
	if not _check(not hall.is_visible_in_tree(),"leave"):return
	print("LADDER_PASS ",_assertions," checks")
	_exit(0)

func _pixel(file: String) -> void:
	await RenderingServer.frame_post_draw
	var frame := port.get_texture().get_image()
	_check(frame.get_size()==Vector2i(384,216) and frame.get_used_rect().has_area() and frame.save_png(_capture_dir.path_join(file+".png"))==OK,"export "+file)
