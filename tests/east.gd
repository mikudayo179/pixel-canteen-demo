extends "res://tests/counter_story.gd"

const Stage = preload("res://counter/mainline.tscn")
const East = preload("res://assets/maps/story/east.gd")
var stage
var east: East
var port: SubViewport
var art: East

func _open(id: String, line := 0, seen := []) -> void:
	stage.flow.open({"id":id,"flags":{},"line":line,"seen":seen}, {})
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
	east = stage.get_node("Stage/View/East")
	_open("fish")
	if not _capture_dir.is_empty():
		port = SubViewport.new()
		port.size = Vector2i(384,216)
		port.transparent_bg = true
		port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(port)
		art = East.new()
		port.add_child(art)
		art.show_plate("signal")
		art.set_process(false)
		await _pixel("01-composition")
		await _frames(3)
		await _capture("02-overlay")
		await _plates()
		if not _verify_images():return
	if not await _routes():return
	print("EAST_PASS ",_assertions," checks")
	_exit(0)

func _pixel(file: String) -> void:
	await RenderingServer.frame_post_draw
	var frame := port.get_texture().get_image()
	_check(frame.get_size()==Vector2i(384,216) and frame.get_used_rect().has_area() and frame.save_png(_capture_dir.path_join(file+".png"))==OK,"export "+file)

func _plates() -> void:
	DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("layers"))
	for key in ["sign","trial","signal","loaded","call","impact","turned","evening"]:
		art.show_plate(key)
		art.set_process(false)
		art.get_node("Horn").hide()
		await _pixel(key)
		var groups := {
			"sign":["Sky","Platform","Awning","Chute","Pool","Flowers","Fish","Lamp","Brush"],
			"trial":["Car","Door","Partition","Rack"],"signal":["Signal"],
			"loaded":["Load","Horn"],"impact":["Rack","Splash","Horn","Catch"],"turned":["Horn"],"evening":["Sky"]}
		for part in art.get_children():part.hide()
		for layer in groups.get(key,[]):
			var part := art.get_node(layer)
			part.show()
			await _pixel("layers/"+key+"-"+layer)
			part.hide()
		for part in art.get_children():part.show()
	art.show_plate("impact")
	art.set_process(false)
	art.get_node("Horn").hide()
	for i in 17:
		art.set_drop(i/16.0)
		if not _check(art.get_node("Load").visible!=art.get_node("Catch").visible,"one location for catch"):return
		await _pixel("drop-%02d"%i)
	art.show_plate("sign")
	art.set_process(false)
	for step in [-4,4]:
		art.get_node("Brush").swing(step)
		await _pixel("wind-%d"%(step+4))
	port.queue_free()

func _image(file: String) -> Image:
	return Image.load_from_file(_capture_dir.path_join(file+".png"))

func _verify_images() -> bool:
	if not _check(_image("signal").get_data()==_image("01-composition").get_data(),"fixed trial camera"):return false
	var cover := _image("layers/trial-Partition")
	for y in range(55,90):
		for x in range(227,270):
			if cover.get_pixel(x,y).a<1.0:return _check(false,"rear row exposed")
	if not _check(_image("layers/signal-Signal").get_used_rect().end.x<=227,"signal by door"):return false
	if not _check(_image("wind-0").get_data()!=_image("wind-8").get_data(),"brush swings"):return false
	var pool := Rect2i(0,48,103,86)
	for row in [["drop-00","loaded"],["drop-16","impact"]]:
		if not _check(_image(row[0]).get_region(pool).get_data()==_image(row[1]).get_region(pool).get_data(),"drop endpoints "+row[1]):return false
	return _check(_image("trial").get_region(Rect2i(188,40,130,65)).get_data()==_image("impact").get_region(Rect2i(188,40,130,65)).get_data(),"same car and opaque screen")

func _routes() -> bool:
	var cast = stage.get_node_or_null("Stage/StoryCast")
	var car := east.get_node("Car")
	var rack := east.get_node("Rack")
	var load_box := east.get_node("Load")
	var spray := east.get_node("Splash")
	var horn := east.get_node("Horn")
	_open("record",99)
	if not _check(stage.home.visible and not east.visible,"adult recording stays home"):return false
	stage._forward()
	for i in 9:
		if not _check(east.moment=="sign" and not car.visible and not horn.visible and stage.get_node("Stage/Prop").kind=="","no recording or cargo at fish "+str(i)):return false
		stage._forward()
	if not _check(east.moment=="trial" and not load_box.visible and car.visible and rack.position.y==0,"trial empty"):return false
	stage._forward()
	stage._forward()
	if not _check(east.moment=="signal" and east.get_node("Partition").visible,"partition during signal"):return false
	if cast:
		if not _check(cast.actors.ahe.visible and not cast.actors.luwen_child.visible and cast.actors.minato_child.get_parent()==east.get_node("Doorway"),"hand only"):return false
	await _frames(21)
	await _capture("03-signal")
	for i in 3:stage._forward()
	await _frames(36)
	await _capture("04-wave")
	if cast and not _check(east.moment=="reverse" and cast.actors.luwen_child.visible and not cast.actors.ahe.visible,"second wave inside"):return false
	stage._forward()
	stage._forward()
	if not _check(stage.work.visible and stage.objects[1].disabled and not horn.visible,"front first"):return false
	stage._inspect(1)
	if not _check(stage.flow.state.seen.is_empty(),"cannot inspect rear first"):return false
	await _capture("05-panel")
	stage._inspect(0)
	_open("heads",7,[0])
	if not _check(not stage.objects[1].disabled and stage.objects[0].disabled and not load_box.visible,"restore first inspection"):return false
	stage._inspect(1)
	if not _check(not stage.work.visible and east.moment=="reverse" and not spray.visible,"second row stays inside"):return false
	stage._previous()
	if not _check(stage.work.visible and stage.flow.state.seen==[0],"back to inspection"):return false
	stage._inspect(1)
	stage._forward()
	if not _check(not car.visible and not rack.visible,"memory between trips"):return false
	stage._forward()
	if not _check(car.visible and load_box.visible and not spray.visible,"loaded before call"):return false
	if not _check(not horn.visible and (not cast or cast.actors.ahe.event=="horn"),"no duplicate or floating horn"):return false
	await _frames(37)
	await _capture("06-loaded")
	stage._forward()
	await _frames(8)
	await _capture("07-call")
	stage._forward()
	if not _check(east.progress==0.0 and load_box.visible,"drop begins on forward"):return false
	await _frames(6)
	if not _check(rack.position.y>0 and not spray.visible,"fall before splash"):return false
	stage._previous()
	if not _check(east.moment=="call" and rack.position.y==0 and not spray.visible,"interrupt drop"):return false
	stage._forward()
	if not await _until(func():return east.progress==1.0,"finish unloading"):return false
	if not _check(spray.visible and not load_box.visible and rack.position.y==28,"empty rack and spray"):return false
	if not _check(horn.visible==(cast!=null),"prop attached only with actor"):return false
	await _capture("08-impact")
	_open("first",3)
	if not _check(east.progress==1.0 and spray.visible and not load_box.visible,"resume without replay"):return false
	await _frames(54)
	await _capture("09-pause")
	stage._forward()
	if not _check(not car.visible and not spray.visible and east.get_node("Catch").visible and not east.get_node("Door").visible,"car gone before offering horn"):return false
	if cast and not _check(cast.actors.ahe.scale.x<0 and cast.actors.ahe.event=="offer" and not horn.visible,"horn faces pool"):return false
	await _frames(34)
	await _capture("10-turned")
	stage._forward()
	if not _check(not car.visible and not horn.visible and not rack.visible,"reset for evening"):return false
	await _capture("11-evening")
	stage._forward()
	if not _check(stage.home.visible and not east.visible and not east.is_processing(),"back at home"):return false
	_open("child",2)
	if not _check(stage.bar.visible and not east.visible,"later account stays inside"):return false
	_open("heads",2)
	_open("first",3)
	stage._previous()
	_open("fish",0)
	return _check(not car.visible and not load_box.visible and not spray.visible and not horn.visible,"clean re-entry")
