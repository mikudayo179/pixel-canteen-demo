extends "res://tests/counter_story.gd"

const Stage = preload("res://counter/mainline.tscn")
const Depot = preload("res://assets/maps/story/depot.gd")
var stage
var depot: Depot
var port: SubViewport
var art: Depot

func _open(id: String, line := 0, flags := {}) -> void:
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
	depot = stage.get_node("Stage/View/Depot")
	_open("depot")
	if not _capture_dir.is_empty():
		port = SubViewport.new()
		port.size = Vector2i(384,216)
		port.transparent_bg = true
		port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(port)
		art = Depot.new()
		port.add_child(art)
		art.show_plate("supper")
		art.get_node("MealB").show()
		await _pixel("01-composition")
		await _frames(3)
		await _capture("02-overlay")
		await _plates()
		if not _verify_images():return
	if not await _routes():return
	print("DEPOT_PASS ",_assertions," checks")
	_exit(0)

func _pixel(file: String) -> void:
	await RenderingServer.frame_post_draw
	var frame := port.get_texture().get_image()
	_check(frame.get_size()==Vector2i(384,216) and frame.get_used_rect().has_area() and frame.save_png(_capture_dir.path_join(file+".png"))==OK,"export "+file)

func _plates() -> void:
	DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("layers"))
	for mode in ["hall","arrival","supper","month","blank","mixed","face","reverse","pages","results","book","reply","bunk","private"]:
		art.show_plate(mode)
		await _pixel(mode)
		for part in art.get_children():part.hide()
		var groups := {
			"hall":["Hall","Loft","Call","Tables","Lamp","Table"],
			"arrival":["MealA","MealB"],"supper":["West","South"],
			"month":["West","South","Dates"],"blank":["Desk","West","South"],
			"face":["MealA","MealB"],"reverse":["West","South","Ink"],
			"pages":["West","South"],"results":["Results"],
			"book":["Bundle"],"reply":["Reply"],"bunk":["Bunk"],"private":["Curtain"]}
		for key in groups.get(mode,[]):
			var part := art.get_node(key)
			part.show()
			await _pixel("layers/"+mode+"-"+key)
			part.hide()
	art.show_plate("reverse")
	for i in 25:
		art.set_turn(i/24.0)
		await _pixel("flip-%02d"%i)
	port.queue_free()

func _image(file: String) -> Image:
	return Image.load_from_file(_capture_dir.path_join(file+".png"))

func _verify_images() -> bool:
	var front := _image("face")
	var ink := _image("layers/reverse-Ink")
	var aligned := _image("reverse")
	if not _check(front.get_data()==_image("flip-00").get_data() and aligned.get_data()==_image("flip-24").get_data(),"turn endpoints match restore"):return false
	for x in [87,161]:
		if not _check(ink.get_pixel(x+23,104).a>0.9 and aligned.get_pixel(x+23,104).get_luminance()<0.4,"ink on aligned back"):return false
	for x in [41,207]:
		# Compare the whole signing area. The front has darker ruled entries too.
		for y in range(98,109):
			for col in range(x+18,x+58):
				if front.get_pixel(col,y).is_equal_approx(Color("503338")):
					return _check(false,"signature leaked to front")
	var result := _image("results")
	if not _check(result.get_pixel(134,104).g>result.get_pixel(134,104).r and result.get_pixel(245,120).r>result.get_pixel(245,120).g,"circular punch and returned corner"):return false
	for x in [85,178]:
		if not _check(result.get_pixel(x,84).get_luminance()>0.65,"separate page on mat"):return false
	var curtain := _image("layers/private-Curtain")
	for x in range(186,265):
		for y in range(67,111):
			if curtain.get_pixel(x,y).a<1.0:return _check(false,"gap in curtain")
	var book := _image("layers/book-Bundle")
	var reply := _image("layers/reply-Reply")
	return _check(book.get_used_rect().size.x>140 and reply.get_pixel(110,48).a>0.9 and reply.get_pixel(166,48).a>0.9 and book.get_data()!=reply.get_data(),"bound book and reply with two stubs")

func _routes() -> bool:
	_open("agent",99,{"agent":true,"promised":true})
	if not _check(stage.work.visible and stage.objects[1].disabled and not depot.visible,"handover precedes signing"):return false
	stage._inspect(1)
	if not _check(stage.flow.state.seen.is_empty(),"cannot sign first"):return false
	stage._inspect(0)
	stage._inspect(1)
	stage._forward()
	var cook = stage.map_actors.Cook
	var ink := depot.get_node("Ink")
	var dates := depot.get_node("Dates")
	var west := depot.get_node("West")
	var south := depot.get_node("South")
	var meals := depot.get_node("MealB")
	if not _check(depot.is_visible_in_tree() and depot.wide and cook.get_parent()==depot and cook.get_index()<depot.get_node("Table").get_index(),"Lu Wen at desk, no substitute actor"):return false
	if not _check(depot.get_node("MealA").visible and not meals.visible and stage.get_node("Stage/Prop").kind=="" and not stage.work.visible,"hot supper without extra interaction"):return false
	stage._forward()
	if not _check(dates.visible and not ink.visible and not cook.visible and not meals.visible,"unsigned stacks and no second supper"):return false
	await _capture("03-month")
	stage._forward()
	stage._forward()
	if not _check(cook.visible and cook.speaking and not dates.visible,"return to conversation"):return false
	for flags in [{"agent":true},{"agent":true,"relayed":true}]:
		_open("depot",4,flags)
		if not _check(depot.study=="waiting" and not ink.visible and not meals.visible and not cook.visible,"both next day alternatives clear the table"):return false
	_open("thursday",99,{"agent":true})
	stage._forward()
	if not _check(stage.flow.state.id=="after_c" and depot.wide and cook.visible and meals.visible and not west.visible,"sixth day, two boxes, no signature"):return false
	await _capture("04-arrival")
	stage._forward()
	if not _check(dates.visible and not ink.visible and not west.back and not south.back,"request to turn still shows face"):return false
	await _capture("05-face")
	stage._forward()
	if not _check(depot.is_processing() and not ink.visible,"no back at start"):return false
	if not await _until(func():return west.back and not south.back,"separate flips"):return false
	if not _check(ink.visible and dates.visible,"partial turn retains second date"):return false
	stage._previous()
	if not _check(not ink.visible and not depot.is_processing() and not west.back,"interrupt with Previous"):return false
	stage._forward()
	if not await _until(func():return not depot.is_processing(),"finish turn"):return false
	if not _check(ink.visible and not dates.visible and south.position.x-west.position.x==74,"joined month"):return false
	await _capture("06-back")
	_open("after_c",2,{"agent":true})
	if not _check(depot.turn==1.0 and ink.visible and not depot.is_processing(),"direct restore with no replay"):return false
	stage._forward()
	if not _check(depot.study=="pages" and not depot.get_node("Results").visible and not ink.visible and not meals.visible,"only authorised sheets, no early outcome"):return false
	await _capture("07-pages")
	stage._forward()
	if not _check(depot.get_node("Results").visible and not depot.get_node("Bundle").visible and not cook.visible,"results without full book or agent at identity check"):return false
	await _capture("08-results")
	stage._previous()
	if not _check(not depot.get_node("Results").visible,"back clears results"):return false
	for i in 3:stage._forward()
	if not _check(stage.flow.state.id=="shoe" and stage.bar.visible and not depot.visible,"end in diner"):return false
	for id in ["number","noodle","page","own"]:
		_open(id,99)
		if not _check(not depot.is_visible_in_tree() and (stage.bar.visible or stage.entrance.visible),"original camera "+id):return false
		if id=="number":await _capture("09-number")
	for flags in [{"clock":true},{"clock":true,"private":true},{"clock":true,"private":true,"truth":true}]:
		_open("thursday",99,flags)
		stage._forward()
		if not _check(stage.flow.state.id=="after_b" and stage.bar.visible and not depot.visible,"book stays in retelling"):return false
		if flags.has("truth"):await _capture("11-after-b")
		for i in 6:stage._forward()
		if not _check((stage.flow.state.id=="tang")==flags.has("truth") and not depot.visible,"Tang only after disclosure"):return false
		if flags.has("truth"):
			stage._forward()
			await _capture("10-tang")
			while stage.flow.state.id=="tang":
				if not _check(stage.bar.visible and stage.get_node("Stage/Prop").kind=="bowl","breakfast, no public names"):return false
				stage._forward()
	_open("after_c",1)
	stage._forward()
	stage._forward()
	if not _check(not depot.is_processing() and not ink.visible and depot.study=="pages","skip animation safely"):return false
	_open("roof")
	if not _check(cook.get_parent()==stage.get_node("Stage/View/Roof") and not depot.visible,"cook returns to roof"):return false
	return true
