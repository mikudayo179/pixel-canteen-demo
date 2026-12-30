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
	var dining = stage.get_node("Stage/Dining")
	var room = dining.annex
	var cast = stage.get_node("Stage/StoryCast")
	_open("kitchen")
	if not _capture_dir.is_empty():
		port = SubViewport.new()
		port.size = Vector2i(384,216)
		port.transparent_bg = true
		port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(port)
		var base := preload("res://assets/maps/diner/interior.gd").new()
		var surface := preload("res://assets/maps/diner/countertop.gd").new()
		var art := preload("res://assets/maps/story/annex.gd").new()
		port.add_child(base)
		port.add_child(surface)
		port.add_child(art)
		art.present("kitchen")
		await _pixel("01-empty")
		await _capture("02-overlay")
		art.present("rent")
		await _pixel("03-both")
		art.present("sublet",true)
		await _pixel("04-recount")
		base.hide()
		surface.hide()
		art.set_process(false)
		DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("layers"))
		for part in art.get_children():part.hide()
		for part in art.get_children():
			part.show()
			await _pixel("layers/"+str(part.name))
			part.hide()
		port.queue_free()
	var wallet = GameState.money
	for choice in 2:
		_open("sit",99)
		stage._select(1)
		if not _check(room.mode=="kitchen" and cast.actors.has("qiu") and not room.get_node("Opening").visible,"view only"):return
		while not stage.flow.at_last_line():stage._forward()
		await _capture("05-choice")
		stage._select(choice)
		if not _check(stage.flow.state.id==["clock","expand"][choice] and not room.is_visible_in_tree(),"leave kitchen"):return
		if not _check(stage.flow.matches(["clock,!expand","expand,!clock"][choice]),"rent decision"):return
		await _capture("06-exit"+str(choice))
	for keep in 2:
		_open("sell",99,{"expand":true,"sold":true})
		stage._forward()
		if not _check(room.mode=="rent" and room.get_node("Opening").visible and room.get_node("FarPot").visible and room.get_node("NearPot").visible,"two pots"):return
		await _capture("07-width")
		stage._forward()
		stage._previous()
		if not _check(stage.flow.state.line==0 and room.get_node("Opening").visible,"previous restores both pots"):return
		stage._forward()
		stage._forward()
		await _frames(80)
		if not _check(cast.actors.frozen_vendor.track.index==19,"vendor measures door"):return
		await _capture("08-measure")
		stage._select(keep)
		if not _check(not cast.actors.has("frozen_vendor"),"remove tape"):return
		if keep:
			if not _check(stage.flow.state.id=="cargo" and not room.is_visible_in_tree() and stage.flow.matches("kept"),"roof"):return
		else:
			if not _check(room.mode=="sublet" and room.get_node("Opening").visible and not room.get_node("FarPot").visible and room.get_node("Recount").visible,"recalculate, no handover"):return
			if not _check(not room.get_node("Carton").visible,"before changing order"):return
			await _capture("09-sublet")
			stage._forward()
			if not _check(room.get_node("Carton").visible,"one loose carton"):return
			var paper: Node2D = room.get_node("Recount")
			var carton: Node2D = room.get_node("Carton")
			if not _check(paper.position==carton.position,"strike-through aligned to paper"):return
			if not _check(stage.buttons[0].visible and paper.to_global(Vector2(252,123)).y<stage.buttons[0].global_position.y,"whole order above exit choices"):return
			await _capture("10-carton")
			_open("sublet",0,{"expand":true,"sold":true})
			if not _check(room.get_node("Opening").visible and not room.get_node("Carton").visible,"restore open wall"):return
	_open("payment",99,{"expand":true})
	stage._select(1)
	if not _check(stage.flow.state.id=="stop" and not stage.flow.matches("sold") and stage.bar.visible,"food first"):return
	_open("cargo",99,{"expand":true,"sold":true,"kept":true})
	if not _check(not room.visible and stage.get_node("Stage/View/Roof").visible,"no vendor in cargo"):return
	for decision in 2:
		_open("short",99,{"expand":true,"sold":true,"kept":true})
		stage._select(decision)
		if not _check(stage.flow.state.id==["refund","lost"][decision] and not room.visible,"refund or lost"):return
		if decision and not _check(stage.flow.page.next=="close" and stage.flow.matches("sent"),"only lost leads to close"):return
	for id in ["stop","refund","sublet"]:
		_open(id,99,{"expand":true})
		if not _check(stage.flow.page.end=="暂歇" and room.visible==(id=="sublet"),"pause "+id):return
		await _capture("pause-"+id)
	if not _check(GameState.money==wallet,"no rent charged"):return
	print("ANNEX_PASS ",_assertions," checks")
	_exit(0)

func _pixel(file: String) -> void:
	await RenderingServer.frame_post_draw
	var frame := port.get_texture().get_image()
	_check(frame.get_size()==Vector2i(384,216) and frame.get_used_rect().has_area() and frame.save_png(_capture_dir.path_join(file+".png"))==OK,"export "+file)
