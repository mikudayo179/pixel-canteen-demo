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
	_open("after_c",3,{"agent":true,"promised":true})
	var view = stage.get_node("Stage/View")
	var cast = stage.get_node("Stage/StoryCast")
	var dock := preload("res://assets/maps/story/verification.gd").new()
	view.add_child(dock)
	if not _capture_dir.is_empty():
		port = SubViewport.new()
		port.size = Vector2i(384,216)
		port.transparent_bg = true
		port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(port)
		var art := preload("res://assets/maps/story/verification.gd").new()
		port.add_child(art)
		await _pixel("01-empty")
		art.get_node("Photo").hide()
		await _pixel("00-bare")
	# Only the preview hides the old desk and its bookkeeper.
	view.depot.hide()
	cast.hide()
	stage.place.text = "车行　·　等候处"
	stage._place(stage.get_node("Stage/Bar/Cook"),dock.get_node("Table"),Vector2(55,44),1)
	var cook = stage.map_actors.Cook
	var guest = cast.actors.claimant
	guest.reparent(dock,false)
	guest.position = Vector2(148,45)
	# Reuse the same blank back over the print between the two hands.
	var back := preload("res://assets/maps/pixels.gd").new()
	guest.add_child(back)
	back.draw.connect(func():
		back.box(0,29,8,7,"f9dcac")
		back.box(1,29,6,1,"ffedc6")
		back.box(1,35,6,1,"d4ac7b")
	)
	dock.get_node("Photo").hide()
	await _frames(25)
	await _capture("02-overlay")
	if not _check(cook.is_visible_in_tree() and not cast.is_visible_in_tree() and cook.position.x<dock.LINE and guest.event=="corners","outside with a single photo"):return
	if not _capture_dir.is_empty():
		var art = port.get_child(0)
		art.get_node("Photo").hide()
		art.get_node("Shift").show()
		art.get_node("Returned").show()
		await _pixel("03-sleeves")
		DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("layers"))
		for part in art.get_children():part.hide()
		for part in art.get_children():
			part.show()
			await _pixel("layers/"+str(part.name))
			part.hide()
		var mask := _layer("Partition")
		var hidden := _layer("Page").get_used_rect()
		if not _check(hidden==dock.PAGE,"only blank lower sheet"):return
		for y in range(hidden.position.y,hidden.end.y):
			for x in range(hidden.position.x,hidden.end.x):
				if mask.get_pixel(x,y).a<1:
					_check(false,"lower page exposed")
					return
		if not _check(_layer("Table").get_used_rect().end.x<dock.LINE,"outside ledge"):return
		if not _check(_layer("Shift").get_data()!=_layer("Returned").get_data(),"distinct sleeves"):return
		port.queue_free()
	var mei := preload("res://counter/story_actor.gd").new("mei")
	dock.add_child(mei)
	mei.play({},Vector2(dock.DESK,44),"stand",false)
	await _frames(4)
	await _capture("04-mei")
	mei.queue_free()
	back.hide()
	await _frames(1)
	guest.play({"enter_from":{"claimant":148}},Vector2(dock.TURN,45),"stand",true,true)
	if not await _until(func():return not guest._walking,"turn inside"):return
	back.show()
	guest.play(cast.direction(stage.flow),Vector2(dock.TURN,45),"stand",true)
	await _frames(26)
	await _capture("05-turn")
	if not _check(guest.position.x>dock.SILL and guest.scale.x<0 and cook.position.x==55,"can ask again"):return
	back.hide()
	guest.play({"enter_from":{"claimant":dock.TURN}},Vector2(148,45),"stand",true,true)
	if not await _until(func():return not guest._walking,"return outside"):return
	if not _check(guest.position.x<dock.LINE and cook.position.x==55,"agent never follows"):return
	guest.play({"enter_from":{"claimant":148}},Vector2(dock.DESK,45),"stand",false,true)
	if not await _until(func():return not guest._walking,"applicant at desk"):return
	await _capture("06-inside")
	guest.reparent(cast,false)
	cast.show()
	cook.reparent(view.depot,false)
	dock.free()
	_open("after_c",4,{"agent":true,"promised":true})
	if not _check(view.depot.visible and view.depot.study=="results" and cast.actors.claimant.event=="refused","return to original results"):return
	await _frames(24)
	await _capture("07-results")
	stage._forward()
	stage._forward()
	if not _check(stage.flow.state.id=="shoe" and stage.bar.visible,"follow up at diner"):return
	print("VERIFICATION_PASS ",_assertions," checks")
	_exit(0)

func _pixel(file: String) -> void:
	await RenderingServer.frame_post_draw
	var frame := port.get_texture().get_image()
	_check(frame.get_size()==Vector2i(384,216) and frame.get_used_rect().has_area() and frame.save_png(_capture_dir.path_join(file+".png"))==OK,"export "+file)

func _layer(key: String) -> Image:
	return Image.load_from_file(_capture_dir.path_join("layers/"+key+".png"))
