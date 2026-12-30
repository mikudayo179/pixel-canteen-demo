extends "res://tests/counter_story.gd"

const Stage = preload("res://counter/mainline.tscn")
const Cinema = preload("res://assets/maps/story/cinema.gd")
var stage
var theater: Cinema
var port: SubViewport
var art: Cinema

func _open(id: String, line := 0, flags := {"movie":true,"private":true}) -> void:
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
	theater = stage.get_node("Stage/View/Cinema")
	_open("cinema")
	if not _capture_dir.is_empty():
		port = SubViewport.new()
		port.size = Vector2i(384,216)
		port.transparent_bg = true
		port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(port)
		art = Cinema.new()
		port.add_child(art)
		await _pixel("01-composition")
		await _frames(3)
		await _capture("02-overlay")
		await _plates()
		if not _verify():return
	if not await _routes():return
	print("CINEMA_PASS ",_assertions," checks")
	_exit(0)

func _pixel(file: String) -> void:
	await RenderingServer.frame_post_draw
	var frame := port.get_texture().get_image()
	_check(frame.get_size()==Vector2i(384,216) and frame.get_used_rect().has_area() and frame.save_png(_capture_dir.path_join(file+".png"))==OK,"export "+file)

func _plates() -> void:
	DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("layers"))
	var groups := {
		"empty":["Lobby","Window","Glass","Stairs","Slide","Scanner","Pad"],
		"pass":["Board","Wallet","TicketA","TicketB","Sticker"],
		"return":["Scanner","Pass"],
		"landing":["Lobby","Window","Glass","Board","Stairs","Slide","Scanner","Pad","Sticker"],
		"dark":["Auditorium","Seats","Sticker","Foreground"],
		"lit":["Seats","Lights","Sticker"],
		"aisle":["Sticker"],
		"hand":["Bridge","Rail","Sticker"],"rail":["Sticker"]}
	for key in groups:
		art.show_plate(key)
		await _pixel(key)
		if key in ["landing","dark","lit","rail"]:
			for layer in ["TicketA","TicketB","Wallet","Pass","Sticker","Board"]:
				art.get_node(layer).hide()
			await _pixel("bare-"+key)
		for part in art.get_children():part.hide()
		for layer in groups[key]:
			var part := art.get_node(layer)
			part.show()
			await _pixel("layers/"+key+"-"+layer)
			part.hide()
		for part in art.get_children():part.show()
	for j in 3:
		art.show_plate("landing")
		art.set_time(0.54*j)
		await _pixel("uses-"+str(2-j))
		if j<2:
			for part in art.get_children():part.hide()
			for layer in ["Scanner","Pass","Sticker"]:
				var part := art.get_node(layer)
				part.show()
				await _pixel("layers/uses-%d-%s"%[2-j,layer])
				part.hide()
			for part in art.get_children():part.show()
	port.queue_free()

func _image(file: String) -> Image:
	return Image.load_from_file(_capture_dir.path_join(file+".png"))

func _verify() -> bool:
	if not _check(_image("01-composition").get_data()==_image("empty").get_data(),"reusable empty lobby"):return false
	for key in ["empty","landing"]:
		var start := _image("layers/"+key+"-Slide").get_used_rect()
		var pad := _image("layers/"+key+"-Pad").get_used_rect()
		var stairs := _image("layers/"+key+"-Stairs").get_used_rect()
		if not _check(start.position.x>pad.position.x and start.position.x<pad.end.x and start.end.y>=pad.position.y,"exit over mat"):return false
		if not _check(start.end.x>stairs.position.x and start.position.y<46,"slide meets upper landing"):return false
	for key in ["TicketA","TicketB"]:
		var rect := _image("layers/pass-"+key).get_used_rect()
		if not _check(_image("uses-2").get_region(rect).get_data()==_image("uses-0").get_region(rect).get_data(),"paper stays after two rides"):return false
	return _check(_image("dark").get_data()!=_image("lit").get_data(),"house lights change")

func _routes() -> bool:
	var cast = stage.get_node("Stage/StoryCast")
	var a := theater.get_node("TicketA")
	var b := theater.get_node("TicketB")
	_open("thursday")
	if not _check(stage.bar.visible and not theater.visible and stage.words.text.contains("我还在店里"),"Lu stays at work"):return false
	stage._forward()
	if not _check(theater.shot=="pass" and a.visible and not b.visible and theater._mirror.visible,"first ticket and reflection"):return false
	await _frames(5)
	await _capture("03-pass")
	if not await _until(func():return b.visible,"second ticket emerges"):return false
	if not _check(a.position.x==286 and b.position.x==44,"first kept, second in slot"):return false
	await _frames(43)
	if not _check(b.visible and cast.actors.minato.position==Cinema.SON,"second ticket, passes window"):return false
	stage._forward()
	await _frames(46)
	if not _check(theater.uses==2 and cast.actors.minato.scale.x<0 and theater.sticker=="pad","second pass"):return false
	await _capture("04-return")
	stage._forward()
	if not _check(theater.uses==2 and theater.shot=="landing","start with both marks"):return false
	await _frames(9)
	var clerk = cast.actors.ticket_clerk
	if not _check(clerk.position.x==16 and clerk.position.y+clerk.crop_bottom==82 and clerk.get_index()<theater.get_node("Glass").get_index(),"clerk stays inside the shifted booth"):return false
	await _capture("05-two")
	if not await _until(func():return theater.uses==1,"one mark left"):return false
	await _capture("06-one")
	stage._previous()
	if not _check(cast.actors.ticket_clerk.position.x==34,"rewind to wide booth"):return false
	if not _check(theater.uses==2 and theater.elapsed>=1.32 and theater.sticker=="pad","previous cancels animation"):return false
	stage._forward()
	if not await _until(func():return theater.uses==0,"marks exhausted"):return false
	if not _check(a.visible and b.visible and theater.sticker=="leg" and not theater.get_node("Pass").visible,"tickets and only one patch"):return false
	await _capture("07-leg")
	_open("cinema",2)
	if not _check(cast.actors.ticket_clerk.position.x==16,"restore at landing"):return false
	if not _check(theater.uses==0 and theater.sticker=="leg" and not theater.is_processing(),"resume does not spend again"):return false
	stage._forward()
	await _frames(8)
	if not _check(theater.shot=="dark" and cast.actors.minato.pose=="seat" and cast.actors.saeki.position.y+54==Cinema.SEAT_Y and not theater.get_node("Lights").visible,"two seats"):return false
	await _capture("08-dark")
	await _frames(58)
	if not _check(not cast.actors.minato.is_processing() and not cast.actors.saeki.is_processing(),"support held through page wait"):return false
	await _capture("09-hold")
	stage._forward()
	if not _check(theater.get_node("Lights").visible and theater.sticker=="leg","house lights"):return false
	await _capture("10-lit")
	stage._forward()
	stage._forward()
	await _capture("11-aisle")
	for i in 3:stage._forward()
	if not _check(stage.flow.state.id=="bridge" and theater.sticker=="hand" and not a.visible and not theater._mirror.visible,"patch in hand at bridge"):return false
	await _capture("12-hand")
	stage._forward()
	if not _check(theater.sticker=="rail" and theater.get_node("Rail").visible,"one lifted corner on rail"):return false
	await _capture("13-rail")
	stage._previous()
	if not _check(theater.sticker=="hand","remove from rail on previous"):return false
	_open("bridge",10)
	await _capture("14-bridge")
	for row in [["supper","after_a"],["clock","after_b"],["agent","after_c"],["expand","payment"]]:
		for movie in [false,true]:
			var flags := {"private":true}
			flags[row[0]] = true
			if movie:flags.movie = true
			_open("thursday",0,flags)
			stage._forward()
			if movie:
				if not _check(theater.visible and stage.flow.state.id=="cinema" and not stage.bar.visible,"Sunday does not cancel movie"):return false
				_open("bridge",99,flags)
				stage._forward()
			if not _check(stage.flow.state.id==row[1] and not theater.is_visible_in_tree(),"Sunday outcome "+row[1]):return false
	for pick in [0,1,2]:
		_open("father_msg",99,{"private":true})
		stage._select(pick)
		var flags: Dictionary = stage.flow.state.flags.duplicate()
		if not _check(flags.has("movie")== (pick==0) and not theater.visible,"invite choice"):return false
		for id in ["relay","leave_msg"]:
			_open(id,99,flags)
			stage._forward()
			if not _check(stage.flow.state.id==["tickets","safe_msg","wash"][pick] and not theater.visible,"message routing "+id):return false
		_open("wash",0,flags)
		if not _check(stage.words.text.contains("几排")== (pick==0),"agreement gated"):return false
	_open("thursday",0,{"safe":true,"private":true})
	if not _check(stage.words.text.contains("霜") and not theater.is_visible_in_tree() and not theater._mirror.is_visible_in_tree(),"safe only"):return false
	await _capture("15-safe")
	stage._forward()
	return _check(not theater.visible and stage.flow.state.id=="payment","no invitation skips both scenes")
