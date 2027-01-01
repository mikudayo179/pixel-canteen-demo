extends "res://tests/counter_story.gd"

const Stage = preload("res://counter/mainline.tscn")
var scene

func _open(id: String, index: int, flags := {}) -> void:
	scene.flow.open({"service_version":1,"id":id,"flags":flags.duplicate(),"line":index,"seen":[]}, {})
	scene._show_scene()

func _run() -> void:
	get_tree().current_scene = null
	GameState.saving_enabled = false
	_checkpoint_path = "user://read_%d_%d.cfg" % [OS.get_process_id(),Time.get_ticks_usec()]
	GameState.checkpoint_path = _checkpoint_path
	GameState.set_language("en" if "--en" in OS.get_cmdline_user_args() else "zh")
	GameState.story.begin()
	GameState.stage = "daytime"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
	scene = Stage.instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	await _frames(12)
	if "--fit-window" in OS.get_cmdline_user_args():
		get_window().borderless = true
		get_window().size = Vector2i(1920,1080)
		await _frames(8)
	if "--live" in OS.get_cmdline_user_args():
		await _live()
		return
	for item in [["noodles",0],["noodles",8],["wrist",98],["reader",98],["dream",1],["seven",0],["blanket",0],["tang",3],["father_msg",98],["shoes",0],["shoes",1],["shoes",2],["shoes",3],["ladder",0],["ladder",5],["eleven",1],["sunday",9],["meal",3],["page",0],["mei",9],["after_a",99],["shoe",99],["talk",99],["last",99],["stop",99]]:
		_open(item[0], item[1],{"read":true,"private":true,"truth":true})
		await _frames(19 if item[0]=="shoes" else 6)
		await _capture("%s-%d"%item)
	print("WINDOW ",get_window().mode," ",get_window().size," VIEW ",get_viewport().get_visible_rect())
	var r = scene.reading
	if not _check(scene.preview and not FileAccess.file_exists(_checkpoint_path),"preview isolates saves"):return
	GameState.transcript.clear()
	_open("shoes",1)
	await _frames(95)
	await _capture("shoes-clear")
	if not _check(not r.byline.visible and not r.mark.visible and not scene.slate.visible and scene.flow.page.title not in r.words.text,"no heading byline or permanent slate"):return
	_open("noodles",0)
	await _frames(4)
	if not _check(r.byline.visible and r.byline.text==tr("林澄"),"dialogue byline"):return
	_key(KEY_H)
	await _frames(2)
	await _capture("hidden")
	if not _check(r.concealed,"H hides UI"):return
	_click(Vector2(550,300))
	await _frames(2)
	if not _check(not r.concealed and scene.flow.state.line==0,"restore absorbs click"):return
	_key(KEY_SPACE)
	_key(KEY_E)
	await _frames(3)
	if not _check(scene.flow.state.line==1,"two events in one frame advance only once"):return
	_click(Vector2(550,300))
	_click(Vector2(550,300))
	await _frames(2)
	if not _check(scene.flow.state.line==2,"fast pair of clicks"):return
	_key(KEY_ENTER)
	await _frames(3)
	if not _check(scene.flow.state.line==3,"Enter advances once"):return
	_key(KEY_E)
	await _frames(3)
	if not _check(scene.flow.state.line==4,"E advances once"):return
	_key(KEY_R)
	await _frames(4)
	if not _check(r.modal!=null and r.sliders.size()==4,"reading settings"):return
	_key(KEY_DOWN)
	_key(KEY_RIGHT)
	await _frames(2)
	if not _check(r.sliders.pace.has_focus() and GameState.reading.pace>100 and scene.flow.state.line==4,"slider input does not advance story"):return
	r.sliders.speed.value = 30
	r.sliders.pace.value = 120
	r.sliders.opacity.value = 88
	await _frames(3)
	await _capture("preferences")
	var stored := ConfigFile.new()
	GameState.store_preferences(stored)
	if not _check(stored.save(_checkpoint_path+".read")==OK,"serialize local options"):return
	stored.clear()
	GameState.reading.speed = 0
	if not _check(stored.load(_checkpoint_path+".read")==OK,"load local options"):return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(_checkpoint_path+".read"))
	GameState.read_preferences(stored)
	if not _check(GameState.reading.speed==30 and GameState.reading.pace==120 and GameState.reading.opacity==88,"preferences round trip"):return
	_key(KEY_ESCAPE)
	await _frames(3)
	_open("wrist",2)
	await _frames(4)
	if not _check(r.words.visible_characters>0 and r.words.visible_characters<r.count,"typewriter starts"):return
	_click(Vector2(574,321))
	await _frames(3)
	if not _check(scene.flow.state.line==2 and r.words.visible_characters==-1,"click finishes current line"):return
	_click(Vector2(574,321))
	await _frames(2)
	if not _check(scene.flow.state.line==3,"second click advances"):return
	GameState.reading.speed = 0
	GameState.reading.opacity = 92
	for i in range(scene.flow.lines.size()-1):_open("wrist",i)
	_key(KEY_A)
	await _frames(8)
	await _capture("auto")
	if not _check(r.auto,"auto on"):return
	await _frames(232)
	if not _check(not r.auto and scene.flow.at_last_line() and scene.flow.state.id=="wrist" and scene.buttons[0].visible,"auto stops at choice"):return
	var snap: Dictionary = scene.flow.state.duplicate(true)
	var inv := GameState.inventory.duplicate(true)
	var log_copy := GameState.transcript.duplicate(true)
	_key(KEY_L)
	await _frames(7)
	if not _check(r.modal!=null and r.scroll.scroll_vertical>0,"history starts at bottom"):return
	_key(KEY_PAGEUP)
	_key(KEY_1)
	_click(scene.buttons[0].get_global_rect().get_center())
	await _frames(3)
	_key(KEY_END)
	_key(KEY_ESCAPE)
	await _frames(4)
	if not _check(scene.flow.state==snap and inv==GameState.inventory and GameState.transcript==log_copy and r.modal==null,"history is read-only and blocks input"):return
	_key(KEY_DOWN)
	await _frames(2)
	if not _check(scene.buttons[0].has_focus() and scene.flow.state==snap,"arrows focus without accepting"):return
	_key(KEY_2)
	await _frames(6)
	if not _check(scene.flow.state.id=="giveback" and GameState.transcript[-2].kind=="choice","selected route logged"):return
	_key(KEY_L)
	await _frames(6)
	await _capture("history")
	if not _check(("Try the old reader" if GameState.language=="en" else "拿旧终端试试") not in str(GameState.transcript) and ("Give it back" if GameState.language=="en" else "先还给林澄") in str(GameState.transcript),"no other answer in log"):return
	_key(KEY_ESCAPE)
	await _frames(2)
	_open("reader",99)
	_key(KEY_A)
	await _frames(118)
	if not _check(not r.auto and scene.flow.state.seen.is_empty() and scene.work.visible,"no automatic inspection"):return
	_open("sunday",7)
	if not _check(r.kind=="thought" and "一锅饭" in r.words.text,"thought index after condition filtering"):return
	_open("sunday",9,{"truth":true})
	if not _check(r.kind=="thought" and "一锅饭" in r.words.text,"thought index with variant"):return
	if not _check(not FileAccess.file_exists(_checkpoint_path),"preview still leaves no save"):return
	var samples := 0
	for page in scene.flow.book.values():
		for entry: String in page.lines:
			var text: String = entry.split("|")[-1]
			r.words.text = text
			if r.words.get_line_count()>2:
				_check(false,"wrap exceeded two lines: "+text)
				return
			samples += 1
	for data in [GameState.story.supper,GameState.story.supper_v1,GameState.story.supper_v2,GameState.story.tuesday.events]:
		for row in data:
			if not row.has("text"):continue
			for key in ["text","en"]:
				r.words.text = row[key].replace("{name}","Lu Wen")
				if r.words.get_line_count()>2:
					_check(false,"wrap exceeded two lines: "+r.words.text)
					return
				samples += 1
	if not _check(samples>800,"dialogue wraps using theme font: "+str(samples)):return
	print("READING_PASS ",_assertions)
	_exit(0)

# For a separate wall-clock run without --fixed-fps. Each wait has a deadline.
func _live() -> void:
	var r = scene.reading
	_open("noodles",0)
	_key(KEY_A)
	var start := Time.get_ticks_msec()
	while int(scene.flow.state.line)<1 and Time.get_ticks_msec()-start<5200:
		await get_tree().process_frame
	var short_ms := Time.get_ticks_msec()-start
	if not _check(scene.flow.state.line==1 and short_ms>900,"short line timed"):return
	r.set_auto(false)
	_open("wrist",2)
	_key(KEY_A)
	start = Time.get_ticks_msec()
	while int(scene.flow.state.line)==2 and Time.get_ticks_msec()-start<10000:
		await get_tree().process_frame
	var long_ms := Time.get_ticks_msec()-start
	if not _check(scene.flow.state.line==3 and long_ms>short_ms+1200,"long line timed"):return
	_key(KEY_L)
	var where: Dictionary = scene.flow.state.duplicate(true)
	await get_tree().create_timer(1.1).timeout
	if not _check(not r.auto and where==scene.flow.state and r.modal!=null,"opening history stops auto"):return
	_key(KEY_ESCAPE)
	_open("shoes",1)
	await get_tree().create_timer(0.6).timeout
	if not _check(scene.slate.visible,"time card at entry"):return
	await get_tree().create_timer(2.6).timeout
	if not _check(not scene.slate.visible,"time card fades while reading"):return
	print("LIVE_PASS ",_assertions,"  short=",short_ms,"ms  long=",long_ms,"ms")
	_exit(0)
