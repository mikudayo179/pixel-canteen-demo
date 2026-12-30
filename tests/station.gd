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
	_open("shoes")
	var view = stage.get_node("Stage/View")
	var room = view.station
	var cast = stage.get_node("Stage/StoryCast")
	if not _capture_dir.is_empty():
		port = SubViewport.new()
		port.size = Vector2i(384,216)
		port.transparent_bg = true
		port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(port)
		var art := preload("res://assets/maps/story/station.gd").new()
		port.add_child(art)
		await _pixel("01-empty")
		await _capture("02-overlay")
		DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("layers"))
		art.present({"station":"check"},true,null)
		art.set_process(false)
		art.age = 1
		art._update()
		await _pixel("03-locker")
		_detail("locker-detail",Rect2i(4,24,114,109))
		art.present({"station":"lace"},true,null)
		art.set_process(false)
		await _pixel("04-hatch")
		_detail("hatch-detail",Rect2i(244,59,123,68))
		for layer in art.get_children():layer.hide()
		for layer in art.get_children():
			layer.show()
			await _pixel("layers/"+str(layer.name))
			layer.hide()
		art.dusk = false
		art.get_node("Sky").show()
		art.get_node("Sky").queue_redraw()
		await _pixel("layers/Morning")
		port.queue_free()
	if not _check(room.visible and room.get_node("Letter").visible and not room.get_node("Light").visible and not room.get_node("Roster").visible and cast.actors.size()==1,"one letter"):return
	stage._forward()
	if not _check(room.get_node("Locker").visible and not room.get_node("Cable").visible and cast.actors.mei._walking,"remote unit"):return
	await _frames(29)
	if not _check(room.get_node("Cable").visible and not room.get_node("Light").visible,"connected"):return
	var visitor = cast.actors.mei
	if not _check(visitor.get_parent()==room and room.get_node("Roster").get_index()<visitor.get_index()
			and visitor.get_index()<room.get_node("Shelf").get_index() and visitor.get_index()<room.get_node("Water").get_index(),"walk behind shelf and both cups"):return
	await _capture("05-cable")
	await _frames(22)
	if not _check(not room.get_node("Locker").visible and not room.get_node("Light").visible,"receipt in transit"):return
	if not await _until(func():return room.get_node("Light").visible,"certificate"):return
	if not _check(room.get_node("Roster").visible and not cast.actors.mei._walking,"empty roster"):return
	await _capture("06-lit")
	stage._forward()
	stage._forward()
	var times := 0
	var shut := false
	for j in 52:
		await _frames(1)
		if room.gap>=17 and not shut:
			times+=1
			await _capture("07-close"+str(times))
		shut = room.gap>=17
	if not _check(times==2 and not room.get_node("Lace").visible and room.get_node("Shoes").visible,"two attempts, shoes remain"):return
	await _capture("08-quote")
	stage._previous()
	if not _check(room.get_node("Light").visible and not room.get_node("Hatch").visible,"back to afternoon"):return
	_open("shoes",3)
	if not _check(room.gap==0 and not room.get_node("Lace").visible,"restore"):return
	_open("shoes",5)
	if not _check(room.get_node("Shoes").visible and not room.get_node("Light").visible,"no final refund"):return
	await _capture("09-price")
	_open("shoes",1)
	if not _check(room.get_node("Light").visible and not room.get_node("Locker").visible,"no repeated insert"):return
	for id in ["flat","ladder","mei"]:
		_open(id)
		if not _check(not room.is_visible_in_tree(),"no station in "+id):return
	print("STATION_PASS ",_assertions," checks")
	_exit(0)

func _pixel(file: String) -> void:
	await RenderingServer.frame_post_draw
	var frame := port.get_texture().get_image()
	_check(frame.get_size()==Vector2i(384,216) and frame.get_used_rect().has_area() and frame.save_png(_capture_dir.path_join(file+".png"))==OK,"export "+file)

func _detail(file: String, rect: Rect2i) -> void:
	var frame := port.get_texture().get_image().get_region(rect)
	frame.resize(rect.size.x*3,rect.size.y*3,Image.INTERPOLATE_NEAREST)
	_check(frame.save_png(_capture_dir.path_join(file+".png"))==OK,"detail "+file)
