extends "res://tests/reading.gd"
var cjk := RegEx.create_from_string("[一-鿿]")
var problems := []
var tested := 0

func _verify(flag: bool, what: String) -> void:
	if not flag:
		print("CHECK_FAIL ",what)
		problems.append(what)

func _screen(tag: String) -> void:
	await _frames(2)
	var r = scene.reading
	var body: Label = r.words
	var h := body.get_minimum_size().y
	var height := 64 if r.byline.visible else 95
	tested += 1
	print("LINE ",tag," | ",h," | ",body.get_line_count()," | ",scene.place.text," | ",r.byline.text,": ",body.text)
	_verify(not cjk.search(body.text+r.byline.text+scene.place.text),tag+" mixed")
	_verify(h<=height+1 and body.get_line_count()<=2,tag+" wrapping "+str(h)+" "+body.text)
	_verify(scene.slate.size.x+scene.slate.position.x<scene.street.position.x,tag+" slate")
	for b in scene.buttons+scene.objects:
		if not b.is_visible_in_tree():continue
		var width: float = b.get_theme_font("font").get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,b.get_theme_font_size("font_size")).x
		var space: float = (482.0 if b in scene.buttons else 266.0)-b.get_theme_stylebox("normal").get_minimum_size().x
		_verify(width<=space+1 and not cjk.search(b.text),tag+" WIDTH "+str(width)+" / "+str(space)+" "+b.text)
	if tag in ["wrist-2","wrist-11","wrist-chase-0","wrist-owner-0","reader-9","reader-owner-0","reader-item0","reader-item1","giveback-6","outside-6","noodles-0","boxes-0","boxes-old-item0","boxes-packed-0","boxes-short-0","boxes-item1","boxes-4","closing-noodles","closing-boxes","closing-giveback","at-1105"]:
		await _capture(tag)

func _run() -> void:
	get_tree().current_scene = null
	GameState.saving_enabled = false
	_checkpoint_path = "user://en_review_%d.cfg" % Time.get_ticks_usec()
	GameState.checkpoint_path = _checkpoint_path
	GameState.set_language("en")
	GameState.story.begin()
	GameState.stage = "daytime"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
	scene = Stage.instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	GameState.reading.speed = 0
	await _frames(8)
	for group in [["noodles","",{}],["wrist","",{}],["wrist","-chase",{"chase":true}],["wrist","-owner",{"consult_owner":true}],["reader","",{}],["reader","-owner",{"consult_owner":true}],["outside","",{}],["giveback","",{}],["boxes","",{}],["boxes","-old",{}],["boxes","-packed",{"packed":true}],["boxes","-short",{"short_pantry":true}]]:
		var id: String = group[0]
		var tag: String = id+group[1]
		var state := {"id":id,"flags":group[2].duplicate(),"line":0,"seen":[]}
		if group[1]!="-old":state.service_version=1
		scene.flow.open(state,{})
		if id=="boxes":
			_verify(scene.flow.inspecting()==false and scene.flow.page.has("items")==(group[1]!="-packed"),tag+" packing")
		for i in scene.flow.lines.size():
			scene.flow.state.line=i
			scene._show_scene()
			await _screen(tag+"-"+str(i))
		for i in scene.flow.page.get("items",[]).size():
			_verify(scene.flow.inspect(i),"inspect "+tag)
			scene._render()
			await _screen(tag+"-item"+str(i))
	scene.closing = true
	for id in ["noodles","giveback","boxes"]:
		_open(id,0)
		await _screen("closing-"+id)
	scene.closing=false
	scene.preview=false
	GameState.day_number = int(GameState.story.tuesday.quest.day)
	GameState.story.run.arrival=665
	_open("noodles",0)
	await _screen("at-1105")
	_verify("11:05" in scene.place.text,"late time")
	GameState.story.run.paced=true
	for id in ["outside","giveback","boxes"]:
		_open(id,99)
		while scene.flow.inspecting():
			_verify(scene.flow.inspect(scene.flow.pending_item()),"inspect "+id)
			scene._render()
		_verify(scene._interlude(),"daytime break "+id)
		await _screen("onward-"+id)
		await _capture("onward-"+id)
	_open("wrist",99)
	var before: Dictionary = scene.flow.state.duplicate(true)
	var text: String = scene.words.text
	GameState.set_language("zh")
	scene._show_scene()
	_verify(scene.words.text.begins_with("没放心") and scene.speaker.text=="林澄" and scene.flow.state==before,"restore Chinese")
	GameState.set_language("en")
	scene._show_scene()
	_verify(scene.words.text==text and scene.flow.state==before,"restore English")
	if not _check(problems.is_empty(),"EN review issues "+str(problems.size())):return
	print("EN_REVIEW_PASS ",tested)
	_exit(0)
