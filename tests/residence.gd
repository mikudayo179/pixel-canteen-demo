extends "res://tests/counter_story.gd"

const Main = preload("res://counter/mainline.tscn")
const NightRoom = preload("res://assets/maps/home/story_room.gd")
const Apartment = preload("res://home/apartment.tscn")
var stage
var scene: NightRoom
var resident
var preview: SubViewport

func _open(id: String, line := 0, flags := {}, seen := []) -> void:
	stage.flow.open({"id":id,"flags":flags.duplicate(),"line":line,"seen":seen.duplicate()}, {})
	stage._show_scene()

func _run() -> void:
	get_tree().current_scene = null
	GameState.saving_enabled = false
	GameState.set_language("zh")
	GameState.story.begin()
	GameState.stage = "daytime"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
	stage = Main.instantiate()
	get_tree().root.add_child(stage)
	get_tree().current_scene = stage
	scene = stage.home
	resident = scene.get_node("Resident")
	_open("home",3)
	stage.ui.hide()
	resident.hide()
	await _frames(3)
	await _capture("01-composition")
	resident.show()
	stage.ui.show()
	_open("hole",2,{"checked":true},[0])
	await _frames(5)
	await _capture("02-overlay")
	if not await _archive():return
	if not await _dream():return
	if not await _tape():return
	if not _capture_dir.is_empty() and not await _layers():return
	if not await _apartment():return
	print("RESIDENCE_PASS ",_assertions," checks")
	_exit(0)

func _archive() -> bool:
	_open("home")
	if not _check(not scene._morning() and resident.position==Vector2(215,90) and scene.display=="reply","night without changing the street clock"):return false
	var crew = stage.get_node("Stage/ChapterCast")
	if not _check(crew._portrait.visible and not crew.chair,"phone only"):return false
	await _capture("03-call")
	_open("home",4)
	if not _check(scene.display=="dim" and not crew._portrait.visible,"old replies done"):return false
	await _capture("04-dim")
	stage._select(0)
	if not _check(stage.flow.state.id=="hole" and stage.flow.matches("checked") and scene.display=="reason","reason only on request"):return false
	await _capture("05-reason")
	stage._forward()
	stage._forward()
	if not _check(stage.work.visible and stage.objects[1].disabled,"second item locked"):return false
	stage._inspect(1)
	if not _check(stage.flow.state.seen.is_empty() and scene.display=="reason","no early comparison"):return false
	stage._inspect(0)
	if not _check(scene.display=="returned" and not stage.objects[1].disabled,"read before aligning"):return false
	stage._inspect(1)
	if not _check(scene.display=="aligned" and not stage.work.visible,"three cells aligned"):return false
	await _capture("06-aligned")
	stage._previous()
	if not _check(scene.display=="returned" and stage.flow.state.seen==[0],"previous hides pinholes"):return false
	_open("hole",2,{"checked":true},[0,1])
	if not _check(scene.display=="aligned" and stage.get_node("Stage/Prop").kind=="","resume without duplicate papers"):return false
	stage._forward()
	if not _check(scene.page=="dream" and scene.display=="" and not scene.get_node("Display").visible,"sleep after reading"):return false
	_open("home",4)
	stage._select(1)
	return _check(scene.page=="dream" and stage.flow.matches("!checked") and stage.flow.state.seen.is_empty() and scene.display=="","sleep without inquiry")

func _dream() -> bool:
	if not _check(scene.meter==1 and scene.recording.is_empty() and scene.traffic.is_empty(),"no records in dream"):return false
	await _capture("07-dream")
	stage._forward()
	await _frames(17)
	if not _check(scene.meter==2,"one extra charge for the next phrase"):return false
	await _capture("08-charge")
	stage._forward()
	await _frames(14)
	var near = scene.get_node("NearPalm")
	var far = scene.get_node("FarPalm")
	var glass = scene.get_node("Glass")
	if not _check(near.position==far.position and near.position==resident.position+Vector2(-22,28),"palms at inspection frame"):return false
	await _capture("09-contact")
	stage._forward()
	if not _check(near.position==far.position and scene.waking and resident.visual.track.cell==20,"alarm retains contact"):return false
	await _frames(12)
	await _capture("10-alarm")
	await _frames(20)
	if not _check(glass.modulate.a==0 and near.modulate.a==0 and far.modulate.a==0 and scene.get_node("Meter").modulate.a==0,"reflection fully gone"):return false
	await _capture("11-wall")
	stage._previous()
	if not _check(scene.pressing and glass.modulate.a==1 and not scene.waking,"previous restores glass"):return false
	_open("dream",3)
	if not _check(glass.modulate.a==0 and resident.position==Vector2(116,79),"resume at bare wall"):return false
	stage._forward()
	return _check(stage.flow.state.id=="seven" and not scene.visible and not scene.is_processing(),"dream leaves no overlay")

func _tape() -> bool:
	_open("record",1)
	if not _check(scene.display=="letter" and scene.recording.is_empty() and resident.is_processing(),"letter before recording"):return false
	await _capture("12-letter")
	stage._forward()
	if not _check(scene.recording=="start" and scene.pulse_count==0,"recorder starts before brake"):return false
	if not await _until(func():return scene.pulse_count==1,"first sound after brake"):return false
	await _capture("13-brake")
	if not await _until(func():return scene.pulse_count==2,"second sound"):return false
	await _frames(15)
	if not _check(scene.pulse_count==2 and scene.lamp==0,"no third sound"):return false
	stage._forward()
	if not _check(stage.flow.state.id=="fish" and not scene.visible,"childhood only in east"):return false
	_open("tape")
	for i in 4:
		if i:stage._forward()
		if not _check(scene.recording==["first","clear","second","local"][i] and scene.traffic==("pass" if i==1 else ""),"take "+str(i)):return false
		await _frames(14)
		await _capture(["14-first","15-delete","16-second","17-stop"][i])
	stage._select(1)
	if not _check(stage.flow.state.id=="dumpling" and stage.flow.matches("!signed"),"no automatic addendum"):return false
	_open("tape",3)
	stage._select(0)
	if not _check(stage.flow.state.id=="sign" and stage.flow.matches("signed"),"choosing addendum leads to office"):return false
	_open("agent",2,{"agent":true},[0])
	var office = stage.get_node("Stage/View/Office")
	return _check(office.unread==10 and not office.get_node("Display").visible and not scene.visible,"no old body after handover")

func _layers() -> bool:
	DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("layers"))
	preview = SubViewport.new()
	preview.size = Vector2i(384,216)
	preview.transparent_bg = true
	preview.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(preview)
	var art := NightRoom.new()
	preview.add_child(art)
	art.set_process(false)
	for row in [["home",3,0,"Base"],["home",3,0,"Night"],["home",3,0,"Terminal"],["hole",2,2,"Display"],
			["home",3,0,"Display","Reply"],["hole",2,1,"Display","Returned"],["record",1,0,"Display","Letter"],
			["record",0,0,"Base","LateBase"],["record",0,0,"Night","LateNight"],["tape",0,0,"Recorder","First"],
			["tape",1,0,"Recorder","Clear"],["tape",3,0,"Recorder","Stopped"],
			["dream",2,0,"Base","SleepBase"],["dream",2,0,"Night","SleepNight"],["dream",2,0,"Terminal","Off"],
			["record",2,0,"Traffic"],["tape",2,0,"Recorder"],["dream",2,0,"Glass"],["dream",2,0,"Meter"],
			["dream",2,0,"NearPalm"],["dream",2,0,"FarPalm"],["dream",3,0,"Alarm"]]:
		art.set_shot(row[0],row[1],row[2])
		var label: String = row[4] if row.size()>4 else row[3]
		if row[3]=="Alarm":art.elapsed = 0.2
		if row[3]!="Base":art.self_modulate = Color.TRANSPARENT
		for key in NightRoom.LAYERS:art.get_node(key).visible = key==row[3]
		await RenderingServer.frame_post_draw
		var frame: Image = preview.get_texture().get_image()
		if not _check(frame.get_used_rect().has_area() and frame.save_png(_capture_dir.path_join("layers/"+label+".png"))==OK,"layer "+label):return false
		if label=="Display":
			for i in 3:
				if not _check((frame.get_pixel(262+18*i,118).g>0.9)==(i<2),"hole in row "+str(i)):return false
	preview.queue_free()
	return true

func _apartment() -> bool:
	stage.hide()
	for modern in [true,false]:
		if not modern:GameState.story.run.clear()
		var apt = Apartment.instantiate()
		get_tree().root.add_child(apt)
		await _frames(3)
		if not _check(apt.room._morning(),"apartment dawn retained"):return false
		if modern:await _capture("18-day")
		apt.terminal.show()
		apt._show_page("inbox")
		if modern:
			if not _check(apt.terminal.size.x==1000 and not apt.device.contacts.has("minato") and not apt.tabs.has("sent"),"no address or outgoing mail"):return false
			for contact in apt.device.contacts:
				apt.device._open(contact)
				for caption in apt.device.feed.find_children("*","Label",true,false):
					if caption.text.contains("许平") or caption.text.contains("影院") or caption.text.contains("第二下是我"):
						return _check(false,"unexpected transcript "+contact)
			apt._show_page("inbox")
		elif not _check(apt.terminal.position==Vector2(48,83) and apt.terminal.size==Vector2(633,430),"classic panel unchanged"):return false
		await _capture("19-device" if modern else "20-legacy")
		apt.queue_free()
		await _frames(2)
	return true
