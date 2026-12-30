extends "res://tests/counter_story.gd"

const Stage = preload("res://counter/mainline.tscn")
const Office = preload("res://assets/maps/story/office.gd")
var stage
var office: Office
var port: SubViewport
var art: Office

func _open(id: String, line := 0, flags := {}, seen := []) -> void:
	stage.flow.open({"id":id,"flags":flags,"line":line,"seen":seen}, {})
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
	office = stage.get_node("Stage/View/Office")
	_open("seven")
	if not _capture_dir.is_empty():
		port = SubViewport.new()
		port.size = Vector2i(384,216)
		port.transparent_bg = true
		port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(port)
		art = Office.new()
		port.add_child(art)
		art.show_desk("seven")
		await _pixel("01-composition")
		stage._inspect(1)
		await _frames(3)
		await _capture("02-overlay")
		await _plates()
		if not _verify_images():return
	if not await _routes():return
	print("OFFICE_PASS ",_assertions," checks")
	_exit(0)

func _pixel(file: String) -> void:
	await RenderingServer.frame_post_draw
	var frame := port.get_texture().get_image()
	_check(frame.get_size()==Vector2i(384,216) and frame.get_used_rect().has_area() and frame.save_png(_capture_dir.path_join(file+".png"))==OK,"export "+file)

func _plates() -> void:
	DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("layers"))
	for row in [
		["empty","",0,[],["Windows","Partition","Tracks","Desk","Phone","Monitor","Tray","Shared"]],
		["blank","seven",0,[],["Display","Left","Right"]],
		["entry","seven",0,[0],["Display"]],
		["pickup","seven",0,[1],["Display"]],
		["pair","seven",0,[1,0],["Display","Left","Right"]],
		["transfer","blanket",2,[],["Display","Shared"]],
		["first","report",4,[],["Windows","Display","Shared","Left"]],
		["second","report",5,[],["Display"]],
		["piles","report",7,[],["Left","Middle","Right"]],
		["filed","report",9,[],["Middle"]],
		["match","six",0,[],["Left","Right","Ink"]],
		["six","six",3,[],["Frost","Display"]],
		["scope","six",8,[],["Left","Ink"]],
		["letter","reply",0,[],["Left","Right","Ink"]],
		["reply","reply",2,[],["Left"]],
		["group","reply",4,[],["Ink"]],
		["addendum","sign",0,[],["Windows","Left"]],
		["added","sign",3,[],["Ink"]],
		["nine","agent",2,[],["Windows","Display","Shared","Left","Right"]],
		["locked","agent",2,[0],["Shared"]],
		["filled","agent",2,[0,1],["Ink"]]]:
		art.show_desk(row[1],row[2],row[3],true)
		art.move_screen(206 if row[1]=="agent" else 202)
		await _pixel(row[0])
		for part in art.get_children():part.hide()
		for key in row[4]:
			var part := art.get_node(key)
			part.show()
			await _pixel("layers/"+row[0]+"-"+key)
			part.hide()
		for part in art.get_children():part.show()
	port.queue_free()

func _image(file: String) -> Image:
	return Image.load_from_file(_capture_dir.path_join(file+".png"))

func _verify_images() -> bool:
	var blank := _image("empty")
	var both := _image("pair")
	for i in 2:
		var one := _image("pickup" if i else "entry")
		for j in 2:
			var card := Rect2i(211+j*55,104,49,20)
			var expected := both if i==j else _image("blank")
			if not _check(one.get_region(card).get_data()==expected.get_region(card).get_data(),"only inspected card has time"):return false
	for key in ["locked","filled"]:
		var locked := _image(key)
		var rect := Rect2i(57,51,74,37)
		if not _check(locked.get_region(rect).get_data()==blank.get_region(rect).get_data(),"old inbox removed "+key):return false
	var rows := _image("layers/six-Display")
	var bands := 0
	for y in range(56,82):
		if rows.get_pixel(66,y).a>0.8 and rows.get_pixel(66,y-1).a<0.8:bands += 1
	if not _check(bands==6,"exactly six entries"):return false
	for i in 6:
		if not _check(rows.get_pixel(66,58+i*4).get_luminance()>0.5,"six anonymous rows"):return false
	var desk := _image("layers/empty-Desk")
	for x in range(120,175):
		for y in range(123,131):
			if desk.get_pixel(x,y).a>0:return _check(false,"caster lane obstructed")
	return true

func _routes() -> bool:
	var cast = stage.get_node("Stage/ChapterCast")
	var shared := office.get_node("Shared")
	var ink := office.get_node("Ink")
	for index in [0,1]:
		_open("seven")
		if not _check(office.is_visible_in_tree() and cast.chair==136 and stage.map_actors.Resident.is_visible_in_tree(),"Han at adjacent seat"):return false
		stage._inspect(index)
		var seen: Array = stage.flow.state.seen.duplicate()
		_open("seven",0,{},seen)
		if not _check(office.get_node("Left").revealed==(index==0) and office.get_node("Right").revealed==(index==1),"restore one card"):return false
		stage._inspect(1-index)
		if not _check(not stage.work.visible and office.get_node("Left").revealed and office.get_node("Right").revealed,"both orders"):return false
	await _capture("03-pair")
	var han = cast.actors.han
	stage._forward()
	if not _check(cast.actors.han==han and cast.chair==136,"same chair across scenes"):return false
	stage._forward()
	if not _check(cast.actors.han==han and cast.chair==136 and office.display=="compare","before rolling"):return false
	await _capture("03-before")
	stage._forward()
	if not _check(cast.chair==136 and office.display=="transfer","no jump on rolling cue"):return false
	await _frames(12)
	if not _check(cast.chair>136 and cast.chair<158 and han.position.x==cast.chair,"actor moves with chair"):return false
	await _capture("04-chair")
	if not await _until(func():return cast.chair==158,"chair arrives"):return false
	await _capture("04-arrived")
	stage._previous()
	if not _check(cast.actors.han==han and cast.chair==136,"previous restores adjacent seat"):return false
	_open("blanket",3)
	if not _check(cast.chair==158,"later line resumes at shared screen"):return false
	_open("report",4)
	if not _check(office.display=="first" and office.paper=="hold","cash inquiry only"):return false
	await _capture("05-first")
	stage._forward()
	if not _check(office.display=="second","trial drops one rank"):return false
	await _capture("06-second")
	stage._forward()
	stage._forward()
	if not _check(office.paper=="piles","three destinations"):return false
	await _capture("07-piles")
	stage._forward()
	stage._forward()
	if not _check(office.paper=="filed" and stage.flow.actions.is_empty(),"submitted, no choice"):return false
	await _capture("08-filed")
	stage._forward()
	stage._forward()
	if not _check(office.paper=="match" and office.get_node("Frost").visible and not cast.chair,"switch to guarantee desk"):return false
	for i in 3:stage._forward()
	if not _check(office.display=="anonymous" and not ink.visible and office.paper=="" and office.unread==0,"no signatures"):return false
	await _capture("09-six")
	_open("six",8)
	if not _check(office.paper=="scope" and ink.visible and office.display=="anonymous","supervisor sheet only"):return false
	await _capture("10-scope")
	for i in 2:stage._forward()
	if not _check(office.paper=="letter" and not office.get_node("Frost").visible,"later letter"):return false
	await _capture("11-letter")
	_open("six",3,{"signed":true,"agent":true})
	if not _check(office.display=="anonymous" and not ink.visible and not office.get_node("Left").visible and not office.get_node("Right").visible and office.unread==0,"no letter or flags leak into anonymous review"):return false
	_open("reply",0)
	for i in 2:stage._forward()
	if not _check(office.paper=="reply" and not ink.visible,"single line without signature"):return false
	for i in 2:stage._forward()
	if not _check(office.paper=="group" and ink.visible,"group only"):return false
	await _capture("12-group")
	for choice in [0,1]:
		_open("tape",99)
		stage._select(choice)
		if not _check(office.visible==(choice==0) and stage.flow.matches("signed")==(choice==0),"optional addendum"):return false
		if choice==0:
			if not _check(not ink.visible and office.paper=="addendum","blank addendum"):return false
			for i in 3:stage._forward()
			if not _check(ink.visible and office.paper=="added","signed page"):return false
			await _capture("13-added")
		_open("water",0,stage.flow.state.flags)
		if not _check(stage.words.text.contains("交那批单号") and not office.visible,"original report remains"):return false
	_open("sign",3)
	if not _check(not ink.visible and office.paper=="","no addendum without signed"):return false
	_open("refuse",99,{"promised":true})
	stage._select(1)
	if not _check(stage.flow.matches("agent,!signed") and office.visible and office.unread==0,"independent handover"):return false
	stage._forward()
	stage._forward()
	if not _check(office.unread==9 and shared.position.x==182 and stage.objects[1].disabled,"nine, signing disabled"):return false
	stage._inspect(1)
	if not _check(stage.flow.state.seen.is_empty(),"no signing before transfer"):return false
	await _frames(16)
	await _capture("14-push")
	if not await _until(func():return shared.position.x==206,"shared screen reaches Lu"):return false
	await _capture("15-nine")
	stage._inspect(0)
	if not _check(office.unread==10 and not office.get_node("Display").visible and not ink.visible,"ten, no message body"):return false
	await _capture("16-locked")
	stage._inspect(1)
	if not _check(office.paper=="filled" and ink.visible and office.unread==10,"both agent fields"):return false
	await _capture("17-filled")
	stage._previous()
	if not _check(office.unread==10 and not ink.visible,"reverse signature"):return false
	stage._previous()
	if not _check(office.unread==9 and office.display=="mail","reverse handover"):return false
	_open("agent",2,{"agent":true,"signed":true},[0])
	if not _check(office.unread==10 and office.paper=="forms" and shared.position.x==206 and not ink.visible,"restore locked without replaying sign"):return false
	stage._inspect(1)
	stage._forward()
	if not _check(stage.flow.state.id=="depot" and not office.visible and not cast.chair,"exit office"):return false
	for row in [["home",0],["call",1],["terms",2]]:
		_open(row[0],row[1])
		if not _check(not office.visible and not cast.chair and cast._portrait.visible and not stage.map_actors.Resident.visible,"remote only "+row[0]):return false
		await _capture("18-"+row[0])
	for id in ["hole","water","plate"]:
		_open(id)
		if not _check(not office.visible and not cast.chair and not stage.map_actors.Resident.visible,"no physical office in "+id):return false
	return true
