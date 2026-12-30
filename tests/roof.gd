extends "res://tests/counter_story.gd"

const Stage = preload("res://counter/mainline.tscn")
const Roof = preload("res://assets/maps/story/roof.gd")
var stage
var roof: Roof

func _open(id: String, line := 0, flags := {}, seen := []) -> void:
	stage.flow.open({"id":id,"flags":flags,"line":line,"seen":seen},{})
	stage._show_scene()

func _run() -> void:
	get_tree().current_scene = null
	GameState.saving_enabled = false
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			_capture_dir = arg.trim_prefix("--capture=")
	stage = Stage.instantiate()
	get_tree().root.add_child(stage)
	get_tree().current_scene = stage
	roof = stage.get_node("Stage/View/Roof")
	_open("expand")
	var cook = stage.map_actors.Cook
	if not _check(cook.visual and cook.standing and cook.position.x+17<114,"existing cook clear of test box"):return
	cook.hide()
	stage.ui.hide()
	await _frames(4)
	await _capture("01-composition")
	stage.ui.show()
	_open("cargo",4)
	await _frames(3)
	if not _check(cook.is_visible_in_tree() and cook.get_index()<roof.get_node("Cart").get_index() and cook.position.x+17<278,"cook behind cart and clear of inspection panel"):return
	await _capture("02-overlay")
	if not _check(roof.visible and stage.work.visible and stage.get_node("Stage/Prop").kind=="","real inspection panel replaces generic meals"):return
	if not _check(stage.work.get_global_rect().position==Vector2(836,91),"panel anchor"):return
	if not await _branches():return
	if not await _inspection():return
	if not _capture_dir.is_empty():
		await _layers()
		if not _check_images():return
	if not await _north():return
	if not await _walk():return
	print("ROOF_PASS ",_assertions," checks")
	_exit(0)

func _branches() -> bool:
	_open("dumpling",7)
	stage._select(0)
	if not _check(stage.flow.state.id=="wait" and not roof.visible,"no call bypasses roof"):return false
	_open("dumpling",7)
	stage._select(1)
	for i in 5:stage._forward()
	if not _check(stage.flow.state.id=="delivery" and stage.flow.matches("called"),"public call leads to delivery"):return false
	for i in 6:stage._forward()
	stage._select(1)
	if not _check(stage.flow.state.id=="distant" and not roof.visible,"proxy apology bypasses roof"):return false
	_open("delivery",6,{"called":true})
	stage._select(0)
	var window := roof.get_node("Window")
	var tag := roof.get_node("Tag")
	var cart := roof.get_node("Cart")
	var phone := roof.get_node("Terminal")
	if not _check(stage.flow.matches("called,sorry") and roof.visible and tag.visible and not cart.visible and not roof.get_node("First").visible and stage.get_node("Stage/Prop").kind=="","personal apology / no night meals"):return false
	var start: int = window.number
	stage._forward()
	var cook = stage.map_actors.Cook
	if not _check(cook.standing and cook.look==-1 and cook.position.x-17>93 and not cook.speaking,"watch call window without covering tag"):return false
	if not await _until(func():return window.number==start+1,"first call"):return false
	if not await _until(func():return window.number==start+2,"second call"):return false
	stage._forward()
	if not _check(cook.speaking,"cook answers on the roof"):return false
	await _capture("03-day")
	for i in 5:stage._forward()
	if not _check(tag.fastened and window.number==start+2,"tag refastened only at end"):return false
	await _capture("04-tag")
	_open("cart",2)
	if not _check(not cart.visible and not tag.visible and not phone.visible,"Sunday has no loading, tickets or pot yet"):return false
	stage._forward()
	if not _check(phone.visible and phone.message=="pot" and roof.photo.visible and not cart.visible,"pot only in a photo"):return false
	await _capture("05-cart")
	for promised in [false,true]:
		_open("expand",0,{"promised":true} if promised else {})
		if not _check(cart.visible and not cart.loaded and not roof.get_node("Sample").visible,"empty cart before trial"):return false
		if promised:stage._forward()
		stage._forward()
		if not _check(roof.get_node("Sample").visible and not cart.loaded,"water sample after gated call"):return false
		await _capture("06-trial")
		stage._forward()
		if not _check(cart.loaded and not roof.get_node("First").visible and not roof.get_node("Sample").visible,"meals without tickets"):return false
		await _capture("07-loaded")
	_open("cargo",2)
	if not _check(cart.visible and not cart.loaded and not roof.get_node("First").visible,"no early ticket"):return false
	stage._forward()
	if not _check(cart.loaded and roof.get_node("First").visible and roof.get_node("Second").visible and not stage.work.visible,"both stubs issued with loading"):return false
	stage._forward()
	return true

func _inspection() -> bool:
	var first := roof.get_node("First")
	var second := roof.get_node("Second")
	var phone := roof.get_node("Terminal")
	var cart := roof.get_node("Cart")
	await _press(stage.objects[1])
	if not _check(stage.flow.state.seen==[1] and second.active and not first.active and second.position.y>=99,"second stub first / above baseline and clear of panel"):return false
	await _capture("08-second-first")
	var cursor: Dictionary = stage.flow.state.duplicate(true)
	await _press(stage.previous)
	if not _check(stage.flow.state.seen==[] and not second.active,"back resets focus"):return false
	_open("cargo",cursor.line,cursor.flags,cursor.seen)
	if not _check(stage.map_actors.Cook.visible and not stage.map_actors.Cook.speaking,"inspection restore keeps silent cook"):return false
	if not _check(second.active and stage.objects[1].disabled and not stage.objects[0].disabled,"restore second-only cursor"):return false
	await _press(stage.objects[0])
	if not _check(stage.flow.state.seen==[1,0] and first.active and not stage.work.visible,"free order completed"):return false
	await _press(stage.buttons[1])
	if not _check(stage.flow.state.id=="short" and not cart.visible and not roof.photo.visible and phone.message=="pending" and first.visible and second.visible and stage.flow.matches("!sent"),"short is reversible"):return false
	stage._forward()
	await _pending("09-short")
	await _press(stage.buttons[0])
	if not _check(stage.flow.state.id=="refund" and not roof.photo.visible and phone.message=="separate" and stage.flow.matches("!sent"),"short may refund"):return false
	await _capture("10-refund")
	_open("short",1)
	await _press(stage.buttons[1])
	if not _check(stage.flow.state.id=="lost" and stage.flow.matches("sent") and phone.message=="one","lost sends first only"):return false
	await _capture("11-first-sent")
	stage._forward()
	if not _check(phone.message=="one","second still pending"):return false
	stage._forward()
	if not _check(phone.message=="remote" and not cart.visible and not roof.photo.visible,"open record is remote only"):return false
	await _capture("12-remote")
	stage._forward()
	if not _check(roof.photo.visible and roof.photo.message=="table" and phone.message=="table","photo only after remote log"):return false
	await _capture("13-table")
	stage._forward()
	if not _check(roof.photo.visible and roof.photo.message=="boxes" and phone.message=="boxes","second photo follows table"):return false
	await _capture("14-boxes")
	stage._previous()
	if not _check(roof.photo.visible and roof.photo.message=="table" and phone.message=="table","back restores first photo"):return false
	_open("cargo",4)
	await _press(stage.objects[0])
	if not _check(first.active and not second.active and first.position.y>=99,"first stub first"):return false
	await _capture("15-first")
	await _press(stage.forward)
	await _press(stage.buttons[0])
	if not _check(stage.flow.state.id=="ask" and not roof.photo.visible and phone.message=="pending" and first.visible and second.visible and not cart.visible and stage.flow.matches("!sent"),"ask after lost clears every remote state"):return false
	await _pending("16-ask")
	for i in 3:stage._forward()
	if not _check(stage.flow.state.id=="refund" and not roof.photo.visible and phone.message=="separate","ask sends separately"):return false
	_open("close")
	if not _check(not stage.map_actors.Cook.visible and stage.bar.visible,"back to original bar actor"):return false
	return _check(not roof.visible and stage.get_node("Stage/Prop").kind=="meals","outside the roof generic prop resumes")

func _pending(file: String) -> void:
	if file=="09-short":
		for i in 2:
			var option: Button = stage.buttons[i]
			if not _check(option.is_visible_in_tree() and option.get_global_rect().end.x<746,"answer clears table and both stubs "+str(i)):return
	if _capture_dir.is_empty():return
	await _capture(file)
	# Compare the same environment without either decision UI or idle animation.
	# One route has an extra pair of answers over the deck.
	_key(KEY_H)
	await _frames(2)
	if not _check(stage.reading.concealed,"hide choices for pixel comparison"):return
	stage.map_actors.Cook.hide()
	await _capture(file+"-empty")
	stage.map_actors.Cook.show()
	_key(KEY_H)
	await _frames(2)
	if not _check(not stage.reading.concealed,"input restores the same shot"):return

# Export a fresh 1:1 viewport. Keeping the original canvas origin makes all PNG
# layers stack directly, including the front riser and the independently held stubs.
func _layers() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(384,216)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	var art := Roof.new()
	viewport.add_child(art)
	DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("layers"))
	for i in 3:
		for node in art.get_children():node.show()
		art.show_platform(i,i==Roof.Light.DUSK)
		if i==Roof.Light.DAY:
			art.get_node("Window").number = Roof.FIRST_CALL+2
		await _pixel(viewport,["day","dusk","night"][i])
		for node in art.get_children():node.hide()
		for part in ["Deck","Window","Windbreak","ReturnPipe"]:
			art.get_node(part).show()
			await _pixel(viewport,"layers/%s-%s" % [i,part])
			art.get_node(part).hide()
	art.show_platform(Roof.Light.DAY,false)
	for node in art.get_children():node.hide()
	var window := art.get_node("Window")
	window.show()
	await _pixel(viewport,"layers/WindowBlank")
	for n in 2:
		window.number = Roof.FIRST_CALL+n
		window.queue_redraw()
		await _pixel(viewport,"layers/Window"+str(n))
	window.hide()
	var phone := art.get_node("Terminal")
	phone.show()
	for message in ["pot","pending","one","remote","table","boxes","separate"]:
		phone.message = message
		phone.position = Vector2(9,24 if message=="pot" else 8)
		phone.queue_redraw()
		await _pixel(viewport,"layers/Terminal-"+message)
	phone.hide()
	for part in ["Tag","Cart","Sample","Ledge","First","Second"]:
		art.get_node(part).show()
		await _pixel(viewport,"layers/"+part)
		art.get_node(part).hide()
	art.get_node("Tag").fastened = true
	art.get_node("Tag").show()
	art.get_node("Tag").queue_redraw()
	await _pixel(viewport,"layers/TagClipped")
	art.get_node("Tag").hide()
	art.get_node("Cart").loaded = true
	art.get_node("Cart").show()
	art.get_node("Cart").queue_redraw()
	await _pixel(viewport,"layers/Loaded")
	viewport.queue_free()

func _pixel(viewport: SubViewport, file: String) -> void:
	await RenderingServer.frame_post_draw
	var frame := viewport.get_texture().get_image()
	_check(frame.save_png(_capture_dir.path_join(file+".png"))==OK,"write "+file)

func _check_images() -> bool:
	for file in DirAccess.get_files_at(_capture_dir.path_join("layers")):
		if not file.ends_with(".png"):continue
		var layer := Image.load_from_file(_capture_dir.path_join("layers/"+file))
		if layer.get_size()!=Vector2i(384,216) or not layer.get_used_rect().has_area():
			return _check(false,"empty or misaligned layer "+file)
		if not file.contains("Deck") and layer.get_pixel(0,0).a>0:
			return _check(false,"layer has no transparency "+file)
	# Count dark runs across a horizontal cut in each handle and stub, ignoring hue.
	for row in [["Cart",172,96,1],["Cart",221,96,2],["First",271,113,1],["Second",298,113,2]]:
		var layer := Image.load_from_file(_capture_dir.path_join("layers/"+row[0]+".png"))
		var count := 0
		var inside := false
		for x in range(row[1]-6,row[1]+7):
			var dark := layer.get_pixel(x,row[2]).get_luminance()<0.25
			if dark and not inside:count += 1
			inside = dark
		if not _check(count==row[3],"monochrome grooves "+str(row)):return false
	var pending := Image.load_from_file(_capture_dir.path_join("09-short-empty.png"))
	var asking := Image.load_from_file(_capture_dir.path_join("16-ask-empty.png"))
	var band := Rect2i(0,62,1152,344)
	return _check(pending.get_region(band).get_data()==asking.get_region(band).get_data(),"no remote record leaked between short and ask")

func _walk() -> bool:
	get_tree().current_scene = null
	stage.queue_free()
	await _frames(3)
	var walk = preload("res://tests/roof_walk.tscn").instantiate()
	get_tree().root.add_child(walk)
	get_tree().current_scene = walk
	await _frames(5)
	var actor = walk.actor
	for x in [82,195,306,383,0]:
		_click(Vector2(x*3,381))
		await _frames(3)
		if not await _until(func():return actor.pose==actor.Pose.IDLE,"stop at "+str(x)):return false
		if not _check(actor.position==Vector2(clampi(x,walk.LEFT,walk.RIGHT),48),"feet at 128 / "+str(x)):return false
		await _capture("walk-"+str(x))
	if not _check(actor.visual.facing=="left","return trip faces left"):return false
	_key(KEY_2)
	await _frames(3)
	Input.action_press("ui_right")
	await _frames(27)
	Input.action_release("ui_right")
	await _frames(3)
	if not _check(actor.position.x>100 and actor.pose==actor.Pose.IDLE and actor.visual.facing=="right","keyboard release stops facing right"):return false
	_click(Vector2(331*3,380))
	await _frames(70)
	await _capture("walk-dusk")
	for i in 4:
		_key(KEY_E)
		await _frames(4)
	if not _check(walk.roof.rolling and walk.roof.get_node("Cart").loaded,"depart with loaded cart"):return false
	if not await _until(func():return walk.step==5 and not walk.roof.get_node("Cart").visible,"depart leaves empty marks"):return false
	await _capture("walk-night")
	_key(KEY_1)
	await _frames(3)
	return _check(walk.roof.ringing and not GameState.saving_enabled,"walk study resets locally")

func _north() -> bool:
	for id in ["cart","lost"]:
		var expected := ["","","","pot","pot"] if id=="cart" else ["","","","table","boxes","boxes",""]
		for i in expected.size():
			_open(id,i,{"sent":true} if id=="lost" else {})
			var photo := roof.photo
			if not _check(photo.is_visible_in_tree()==(expected[i]!="") and (not photo.visible or photo.message==expected[i]),"restore "+id+str(i)):return false
			if not _check(stage.map_actors.Cook.position==Vector2(324,48) and not stage.work.visible,"roof anchor"):return false
	_open("lost",4)
	if not _check(not roof.photo.visible and not roof.get_node("Terminal").visible,"no transfer flag"):return false
	if _capture_dir.is_empty():return true
	var port := SubViewport.new()
	port.size = Vector2i(128,98)
	port.transparent_bg = true
	port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(port)
	var art := preload("res://assets/maps/story/north_photo.gd").new()
	art.framed = false
	port.add_child(art)
	for key in ["pot","table","boxes"]:
		art.position = Vector2(4,4)
		art.empty = false
		art.present(key)
		await RenderingServer.frame_post_draw
		var raw := port.get_texture().get_image()
		var bounds := Rect2i(4,4,120,90)
		if not _check(raw.get_used_rect()==bounds,"no bleed "+key):return false
		var frame := raw.get_region(bounds)
		if not _check(frame.save_png(_capture_dir.path_join(key+".png"))==OK,"export "+key):return false
		if key=="boxes":
			for i in 2:
				var dark := false
				var runs := 0
				for x in range(42+26*i,53+26*i):
					var ink := frame.get_pixel(x,48+2*i).get_luminance()<0.25
					if ink and not dark:runs += 1
					dark = ink
				if not _check(runs==i+1,"grooves on lid "+str(i)):return false
		if key!="pot":
			art.empty = true
			art.queue_redraw()
			await RenderingServer.frame_post_draw
			frame = port.get_texture().get_image().get_region(bounds)
			if not _check(frame.save_png(_capture_dir.path_join(key+"-empty.png"))==OK,"empty "+key):return false
	port.queue_free()
	return true
