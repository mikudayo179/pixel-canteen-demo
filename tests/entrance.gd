extends "res://tests/street_people.gd"

const Stage = preload("res://counter/mainline.tscn")
const Entry = preload("res://assets/maps/diner/entrance.gd")
var stage
var view: Entry
var prop

func _open(id: String, line := 0, flags := {}, seen := []) -> void:
	stage.flow.open({"id":id,"flags":flags,"line":line,"seen":seen},{})
	stage._show_scene()

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://entrance_%d.cfg" % Time.get_ticks_usec()
	GameState.checkpoint_path = _checkpoint_path
	GameState.saving_enabled = false
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
	stage = Stage.instantiate()
	get_tree().root.add_child(stage)
	get_tree().current_scene = stage
	view = stage.entrance
	prop = stage.get_node("Stage/Prop")
	_open("last",5)
	stage.map_actors.Cook.hide()
	stage.ui.hide()
	await _frames(6)
	await _capture("01-seat")
	_open("reader",99,{"consult_owner":true,"read":true},[0])
	var lin = stage.map_actors.Lin
	var cook = stage.map_actors.Cook
	if not _check(lin.lin_art and lin.standing and lin.profile.id=="lin" and cook.visual and lin.position.x<prop.position.x and prop.position.x<cook.position.x,"Lin and cook flank reader"):return
	if not _check(lin.get_index()<view.get_node("Furniture").get_index() and not lin.speaking,"reader in front, no speaking on inspection"):return
	stage.ui.show()
	await _frames(4)
	await _capture("02-reader")
	if not await _reader():return
	if not await _front():return
	if not await _closing():return
	if not _capture_dir.is_empty() and not await _plates():return
	await _open_day()
	await _go(day.player,Vector2(878,122))
	if not _check(day.choice.visible and day.choice.title.text=="中层换乘站" and day.choice.buttons.is_empty(),"middle level gate remains closed"):return
	await _capture("gate")
	print("ENTRANCE_PASS ",_assertions," checks")
	_exit(0)

func _reader() -> bool:
	_open("noodles",6)
	stage._forward()
	if not _check(view.camera=="bar" and stage.bar.visible and not view.raised and prop.kind=="bowl" and stage.bar.get_node("Lin").speaking,"Lin stays at the counter"):return false
	await _capture("03-counter")
	stage._forward()
	if not _check(stage.bar.visible and view.raised,"raise board without a cut"):return false
	await _capture("04-board")
	stage._previous()
	if not _check(stage.bar.visible and not view.raised and view.camera=="bar","previous stays inside"):return false
	for flags in [{"consult_owner":true},{"drawer":true},{"chase":true}]:
		_open("wrist",99,flags.duplicate())
		if not _check(prop.kind=="cloth" and view.raised,"still wrapped before decision"):return false
		await _press(stage.buttons[0])
		var side: bool = flags.has("consult_owner")
		if not _check(stage.map_actors.Lin.visible==side and stage.map_actors.Cook.visible==side,"one cast on the selected side of the door"):return false
		if not _check(stage.flow.state.id=="reader" and prop.kind=="offline" and (view.camera=="side")==side and stage.bar.visible!=side,"machine selected only on reading route"):return false
		if not _check((stage.get_node("Stage/View").view=="awning")==side and not view.rain,"dry awning only after advice"):return false
		if side:await _capture("05-offline")
		while stage.flow.state.line<stage.flow.lines.size()-2:
			if not _check(prop.kind=="offline","display stays dark before first pass"):return false
			stage._forward()
		if not _check(prop.kind=="chip" and prop.inspected==0 and not stage.work.visible,"first pass before the two controls"):return false
		stage._forward()
		if not _check(stage.work.visible and not stage.objects[0].disabled and stage.objects[1].disabled,"flatten before rereading"):return false
		await _press(stage.objects[1])
		if not _check(stage.flow.state.seen.is_empty(),"clicking the locked button has no effect"):return false
		if not await _readout(8):return false
		await _capture("06-eight" if side else "07-indoor")
		await _press(stage.objects[0])
		if not _check(stage.flow.state.seen==[0] and not stage.objects[1].disabled,"first item unlocks second"):return false
		if not await _readout(10):return false
		await _press(stage.previous)
		if not await _readout(8):return false
		_open("reader",99,stage.flow.state.flags.duplicate(),[0])
		if not _check(stage.objects[0].disabled and prop.inspected==1 and (view.camera=="side")==side,"restore after flattening"):return false
		await _press(stage.objects[1])
		if not _check(stage.flow.state.seen==[0,1] and not stage.work.visible,"second reading complete"):return false
		if not await _readout(10):return false
		if side:await _capture("08-ten-again")
		stage._forward()
		if not _check(stage.map_actors.Lin.position.x>241 and not stage.map_actors.Cook.visible,"Lin alone beyond eave"):return false
		if not _check(stage.flow.state.id=="outside" and prop.kind=="" and view.camera=="side","step past the eave without exposing a code"):return false
		if side:await _capture("09-beyond")
		stage._forward()
		stage._forward()
		if not _check(stage.map_actors.Lin.speaking and stage.map_actors.Cook.visible and not stage.map_actors.Cook.speaking,"return to door with correct speaker"):return false
		_open("wrist",99,flags.duplicate())
		await _press(stage.buttons[1])
		if not _check(not stage.map_actors.Lin.visible and not stage.map_actors.Cook.visible,"unread route clears exterior actors"):return false
		if not _check(stage.flow.state.id=="giveback" and prop.kind=="cloth" and stage.bar.visible and not stage.work.visible,"unread branch returns cloth inside"):return false
		await _capture("10-unread")
		for i in 7:
			if not _check(prop.kind in ["cloth",""] and view.camera=="bar","no device or call on return"):return false
			stage._forward()
		if not _check(stage.flow.state.id=="boxes" and stage.flow.state.serial=="returned","skip the call entirely"):return false
	return true

# Count illuminated segments in the actual prop, never render the serial.
func _readout(expected: int) -> bool:
	if _capture_dir.is_empty():return true
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var n := 0
	for j in 10:
		var p: Vector2 = prop.to_global(Vector2(-14+j*3,-12))
		var ink := img.get_pixel(roundi(p.x),roundi(p.y))
		if ink.g>0.72 and ink.g>ink.r:n+=1
		if stage.work.get_global_rect().has_point(p):return _check(false,"covered by panel")
	return _check(n==expected,"visible contact count "+str(expected))

func _front() -> bool:
	_open("curtain",5)
	await _capture("11-reflection")
	stage._forward()
	if not _check(view.sign and view.angle,"shift sightline on lit glass"):return false
	var owner = stage.map_actors.Owner
	if not _check(owner.owner_art and owner.speaking and owner.get_index()<view.get_node("Door").get_index(),"owner behind glass at a diagonal"):return false
	await _capture("12-diagonal")
	stage._previous()
	if not _check(not owner.visible,"window post hides owner on return"):return false
	if not _check(not view.angle,"previous line restores parallax"):return false
	_open("lend",1)
	await _press(stage.buttons[1])
	if not _check(stage.flow.state.id=="football" and not stage.flow.matches("lent"),"no inspection shift when declined"):return false
	_open("lend",1)
	await _press(stage.buttons[0])
	if not _check(stage.flow.state.id=="uniform" and stage.flow.matches("lent") and not view.visible,"inspection stays in the borrowed shop"):return false
	_open("delivery",4)
	await _capture("13-delivery")
	if not _check(view.opened and prop.kind=="" and not view.stool,"crate at threshold, no dinner or stool"):return false
	for flags in [{},{"private":true}]:
		_open("mei",0,flags)
		if not _check(view.stool and not view.rain,"folding stool in both introductions"):return false
	await _capture("14-mei")
	for i in 2:
		_open("page",99)
		await _press(stage.buttons[i])
		var own := i==1
		if not _check(view.page==("own" if own else "call") and view.opened==own and view.rain and view.stool,"separate callers and wet return"):return false
		if not _check(stage.get_node("Stage/ChapterCast")._portrait.visible!=own,"remote portrait only in call"):return false
		await _capture("16-own" if own else "15-call")
	_open("terms",3)
	var portrait = stage.get_node("Stage/ChapterCast")._portrait
	var cast = stage.get_node("Stage/StoryCast")
	if not _check(portrait.visible and not stage.bar.visible and cast.actors.is_empty(),"private call outside"):return false
	stage._forward()
	if not _check(stage.bar.visible and not portrait.visible and cast.actors.mei.pose=="seat" and prop.kind=="egg","Mei stays inside until cut back"):return false
	await _capture("17-terms")
	stage._previous()
	if not _check(portrait.visible and cast.actors.is_empty() and prop.kind=="" and stage.place.text==stage.flow.page.place,"return to call"):return false
	_open("handoff")
	if not _check(prop.kind=="pickup" and not stage.buttons[0].visible,"two meals before asking for a favor"):return false
	stage._forward()
	stage._forward()
	if not _check(stage.buttons[0].visible and prop.kind=="pickup","handover complete before decision"):return false
	await _capture("18-handoff")
	await _press(stage.buttons[1])
	stage._forward()
	if not _check(view.page=="leave_msg" and prop.kind=="","no names or identity on notice"):return false
	await _capture("19-notice")
	_open("handoff",2)
	await _press(stage.buttons[0])
	if not _check(view.page=="relay" and prop.kind=="pickup" and stage.flow.matches("relayed"),"the runner already has both meals"):return false
	_open("safe",1)
	var before := view.drop
	stage._forward()
	if not _check(view.drop<before and view.opened,"rolling shutter moves separately"):return false
	await _capture("20-shutter")
	return true

func _closing() -> bool:
	_open("close",99)
	if not _check(not view.visible,"closing account keeps original interior"):return false
	stage._forward()
	if not _check(view.camera=="seat" and not view.opened and not view.wedged,"last night starts at the near table"):return false
	stage._forward()
	if not await _until(func():return view.inward,"one chair inward"):return false
	await _capture("21-inward")
	if not await _until(func():return not view.inward,"back to the corner"):return false
	stage._forward()
	if not _check(not view.opened and not view.arrival,"no early propping or transfer light"):return false
	stage._forward()
	if not _check(view.wedged and view.opened and view.arrival and not view.washed,"open with bucket at first service"):return false
	await _capture("22-first")
	for i in 2:stage._forward()
	if not _check(view.second and not view.washed,"second serving"):return false
	if not _check(stage.map_actors.Cook.position.x<0,"cook enters from the kitchen side"):return false
	if not await _until(func():return stage.map_actors.Cook.position.x==54,"cook reaches opposite chair"):return false
	await _capture("23-supper")
	for i in 3:stage._forward()
	if not _check(view.washed and not view.wedged and view.opened and view.lit,"clean table, bucket inside on second service"):return false
	if not _check(not stage.map_actors.Cook.visible,"no lingering figure at washed table"):return false
	await _capture("24-clean")
	stage._forward()
	if not _check(not view.opened and view.departing and view.lit,"turning lights through the closed door"):return false
	await _frames(21)
	await _capture("25-tail")
	var previous := view.clock
	stage._forward()
	await _frames(8)
	if not _check(not view.lit and not view.opened and view.clock>previous and view.get_node("Traffic").is_visible_in_tree(),"lights out leaves traffic running"):return false
	await _capture("26-dark")
	_open("last",3)
	if not _check(view.wedged and not view.washed and view.lit,"reload restores bucket without the blackout"):return false
	_open("roof")
	return _check(not view.visible and stage.get_node("Stage/View/Roof").visible,"other locations keep their layers")

# All plates share a canvas origin. Render the moving street separately so
# shutting the door can never remove the vehicle or paint it on the glass.
var port: SubViewport
var art: Entry

func _plates() -> bool:
	DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("layers"))
	port = SubViewport.new()
	port.size = Vector2i(384,216)
	port.transparent_bg = true
	port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(port)
	art = Entry.new()
	port.add_child(art)
	for shot in [["outside",2,"front"],["reader",0,"side"],["last",5,"seat"]]:
		_open(shot[0],shot[1],{"consult_owner":true})
		art.present(stage.flow)
		if shot[2]=="front":
			art.raised = false
			art.refresh()
		art.set_process(false)
		art.clock = 0.2
		await _plate(shot[2])
		var layers := []
		for child in art.get_children():
			if child.visible:layers.append(child)
			child.hide()
		for child in layers:
			child.show()
			await _plate("layers/"+shot[2]+"-"+child.name)
			child.hide()
		art.refresh()
		art.set_process(false)
		match shot[2]:
			"front":
				art.angle = true
				await _variant("diagonal")
				art.angle = false
				art.sign = true
				await _variant("sign")
				await _part("Reflections","sign")
				art.sign = false
				art.raised = true
				await _variant("board")
				await _part("Board","up")
				art.opened = true
				await _part("Door","open")
				await _part("Reflections","open")
				art.drop = 23
				await _part("Shutter","lowered")
				art.rain = true
				await _part("Rain","front")
				for scene in [["mei",0],["delivery",4],["handoff",2],["own",1],["leave_msg",1]]:
					_open(scene[0],scene[1])
					art.present(stage.flow)
					await _part("Furniture",scene[0])
			"side":
				art.rain = true
				await _part("Rain","side")
			"seat":
				art.inward = true
				await _variant("inward")
				art.inward = false
				art.opened = false
				art.wedged = false
				art.second = false
				art.washed = true
				art.departing = true
				art.arrival = false
				await _variant("closed")
				await _part("Furniture","clean")
				await _part("Traffic","tail")
				await _part("Bucket","in")
				await _part("Door","closed")
				await _part("Sill","closed")
				await _part("Reflections","closed")
				art.refresh()
				art.set_process(false)
				await _plate("traffic-a")
				art._process(0.4)
				await _plate("traffic-b")
				var a := Image.load_from_file(_capture_dir.path_join("traffic-a.png"))
				var b := Image.load_from_file(_capture_dir.path_join("traffic-b.png"))
				var street := Rect2i(261,53,63,52)
				if not _check(a.get_region(street).get_data()!=b.get_region(street).get_data(),"moving street visible through glass"):return false
				art.lit = false
				await _part("Shade","night")
				await _variant("off")
	# The original doorway is drawn in 4x rectangles. Capture it without
	# the diary, actor or handover UI at its own native size.
	art.hide()
	port.size = Vector2i(288,162)
	var shop := preload("res://restaurant/storefront.gd").new()
	shop.lower_block = true
	shop.scale = Vector2(0.25,0.25)
	port.add_child(shop)
	shop.set_process(false)
	await _plate("old-shop")
	port.queue_free()
	return true

func _variant(file: String) -> void:
	art.refresh()
	art.set_process(false)
	await _plate(file)

func _part(part: String,variant: String) -> void:
	art.refresh()
	art.set_process(false)
	for child in art.get_children():child.visible = child.name==part
	await _plate("layers/"+art.camera+"-"+part+"-"+variant)

func _plate(file: String) -> void:
	await RenderingServer.frame_post_draw
	var frame := port.get_texture().get_image()
	_check(frame.get_used_rect().has_area() and frame.save_png(_capture_dir.path_join(file+".png"))==OK,"export "+file)
