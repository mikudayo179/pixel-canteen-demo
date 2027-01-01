extends "res://tests/counter_story.gd"

const Mainline = preload("res://counter/mainline.gd")
const Visit = preload("res://counter/appointment.gd")
const Flow = preload("res://restaurant/mainline.gd")
const KEY_STOPS := ["noodles","wrist","reader","seven","fish","curtain","home","roof","cinema","depot","father_msg","last"]
var visited := {}

# The first option is the default only in this driver. E can never select it.
func _walk_book(picks: Dictionary, expected: String) -> bool:
	var flow := Flow.new()
	flow.open({},{"chase":true})
	for i in 950:
		var id: String = flow.state.id
		visited[id] = true
		if id=="boxes":
			var expected_note := "reported" if flow.matches("read") else "returned"
			if flow.state.get("serial")!=expected_note:
				return _check(false,"wrong serial result")
		if id in ["cinema","bridge"] and not flow.matches("movie,private"):
			return _check(false,"uninvited film")
		if id in ["flat","water","plate","wash"] and not flow.matches("private"):
			return _check(false,"no private conversation")
		if id in ["tang","return_plate"] and not flow.matches("truth"):
			return _check(false,"no disclosure at sink")
		if id == "eleven" and flow.matches("read") != ("报上去了" in "".join(flow.lines)):
			return _check(false,"read result leaked")
		if id == "refuse" and (flow.actions.size()==2) != flow.matches("promised"):
			return _check(false,"agent option without an invitation")
		if flow.inspecting():
			flow.inspect(flow.state.seen.size())
		elif flow.at_last_line() and flow.page.has("end"):
			var result := _check(flow.page.end == expected,"end at " + id + " / " + expected)
			flow.revisit_sunday()
			return result and _check(flow.state.id=="sunday" and flow.matches("!clock,!agent,!expand,!supper,!sent,!sold,!kept"),"before negotiations restored")
		elif flow.at_last_line() and not flow.actions.is_empty():
			if flow.next() or not flow.next(picks.get(id,0)):
				return _check(false,"invalid choice " + id)
		elif not flow.next():
			return _check(false,"blocked at " + id)
	return _check(false,"cycle")

func _branches() -> bool:
	if not _walk_book({},"灯火依旧"):return false
	if not _walk_book({"wrist":1,"home":1,"tell":1,"lend":1,"tape":1,"dumpling":1,"delivery":1,"page":1,"handoff":1,"terms":1,"hour":1},"没有招牌的交易所"):return false
	if not _walk_book({"dumpling":1,"father_msg":1,"hour":1},"没有招牌的交易所"):return false
	if not _walk_book({"wait":1,"handoff":1,"refuse":1},"自己的名字"):return false
	if not _walk_book({"dumpling":1,"roof":1,"hour":1,"sit":1},"没有招牌的交易所"):return false
	if not _walk_book({"father_msg":2,"wash":1,"refuse":1},"自己的名字"):return false
	var risk := {"hour":1,"sit":1,"kitchen":1,"rent":1,"cargo":1,"short":1}
	if not _walk_book(risk,"最后一晚"):return false
	for step in ["short","cargo","rent","payment"]:
		risk[step] = 1 if step=="payment" else 0
		if not _walk_book(risk,"暂歇"):return false
	var missing := []
	for id in Flow.new().book:
		if not visited.has(id):
			missing.append(id)
	return _check(missing.is_empty(),"unreached scenes: " + str(missing))

func _terminal(result: String, label: String) -> bool:
	if not _check(GameState.visit_apartment(true)==OK,"enter home for "+result):return false
	await _frames(22)
	var apt = get_tree().current_scene
	await _press(apt.links.pc)
	if not await _until(func():return apt.terminal.visible,"local terminal available"):return false
	await _press(apt.tabs.quest)
	var words: String = apt.device.task_note.text
	if not _check(label in words and "委托待续" not in words,"serial note matches "+result):return false
	await _capture("serial-"+result)
	_key(KEY_ESCAPE)
	await _frames(5)
	await _press(apt.outside)
	await _frames(24)
	return _check(get_tree().current_scene is Street,"terminal returns to street")

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://mainline_%d_%d.cfg" % [OS.get_process_id(),Time.get_ticks_usec()]
	GameState.checkpoint_path = _checkpoint_path
	GameState.set_language("en" if "--en" in OS.get_cmdline_user_args() else "zh")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			_capture_dir = arg.trim_prefix("--capture=")
	if not _branches():return
	GameState.start_edition()
	GameState.advance_day()
	GameState.minute = 650
	GameState.story.morning_home = false
	var chapter := GameState.story
	chapter.run.tasks.serial = chapter.tuesday.quest.duplicate()
	chapter.run.flags.consult_owner = true
	chapter.run.visit_step = "result"
	for event in ["prologue","bar_handover","SC-1-02","tuesday_end","serial_unlocked","serial_entered"]:
		GameState.mark_story_event_seen(event)
	GameState.saving_enabled = true
	# Load an older save with a chosen name. Its appointment and flags must survive.
	chapter.run.erase("paced")
	chapter.run.name = "旧昵称"
	GameState.save_checkpoint("daytime")
	if not _check(not GameState.load_checkpoint().is_empty() and GameState.story.run.name==tr("陆闻"),"legacy save retains progress but resets the name"):return
	chapter = GameState.story
	GameState.enter_stage()
	await _frames(22)
	var visit := get_tree().current_scene as Visit
	if not _check(visit and visit.result.visible and visit.follow.visible,"live meeting offers continuation"):return
	await _capture("meeting")
	var stock := GameState.inventory.duplicate()
	var balance := GameState.money
	await _press(visit.follow)
	await _frames(20)
	var stage := get_tree().current_scene as Mainline
	if not _check(stage and not stage.preview and stage.flow.matches("consult_owner"),"start inside main save"):return
	await _capture("noodles")
	_key(KEY_E)
	await _frames(3)
	if not _check(stage.speaker.text==tr("陆闻"),"fixed mainline name"):return
	await _press(stage.previous)
	if not _check(stage.flow.state.line==0,"previous line"):return
	await _press(stage.forward)
	await _press(stage.street)
	await _frames(20)
	var block := get_tree().current_scene as Street
	if not _check(block and GameState.has_seen_story_event("serial_met") and GameState.minute==650 and GameState.inventory==stock and GameState.money==balance,"back to street without charging shift"):return
	await _capture("street")
	await _press(block.get_node("HUD/QuickBar/Mainline"))
	await _frames(22)
	stage = get_tree().current_scene as Mainline
	if not _check(stage and stage.flow.state.line==1,"continue from street"):return
	for i in 60:
		if stage.flow.state.id=="wrist" and stage.flow.at_last_line():break
		stage._forward()
	_key(KEY_E)
	await _frames(4)
	if not _check(stage.buttons[0].visible and stage.flow.state.id=="wrist","E cannot accept a decision"):return
	await _capture("wrist")
	_key(KEY_1)
	await _frames(4)
	if not _check(stage.flow.state.id=="reader","number key chooses reader"):return
	for i in 30:
		if stage.flow.inspecting():break
		stage._forward()
	await _press(stage.forward)
	if not _check(stage.entrance.camera=="side" and ("Side door awning" if GameState.language=="en" else "侧门雨棚") in stage.place.text,"off-street chip reading"):return
	await _capture("reader")
	_key(KEY_ESCAPE)
	await _frames(8)
	var menu := get_tree().current_scene as Menu
	if not _check(menu and not menu.continue_button.disabled,"resume cursor is valid"):return
	await _capture("menu")
	var saved := FileAccess.get_file_as_bytes(_checkpoint_path)
	await _press(menu.preview)
	await _frames(8)
	stage = get_tree().current_scene as Mainline
	if not _check(stage and stage.preview and stage.flow.state.id=="noodles" and stage.flow.matches("!consult_owner"),"title trial starts independently"):return
	await _press(stage.title)
	await _frames(6)
	if not _check(saved==FileAccess.get_file_as_bytes(_checkpoint_path),"preview is read only"):return
	menu = get_tree().current_scene as Menu
	await _press(menu.continue_button)
	await _frames(22)
	stage = get_tree().current_scene as Mainline
	if not _check(stage and stage.flow.state.seen==[0] and stage.flow.state.id=="reader" and stage.flow.matches("read"),"resume between two chip readings"):return
	if not _check(GameState.sound.theme=="case","restore reader music"):return
	if not _check(("Side door awning" if GameState.language=="en" else "侧门雨棚") in stage.place.text,"restored side door label"):return
	await _press(stage.forward)
	var previous_id := ""
	var plans := [
		{"dumpling":1,"refuse":1}, {}, {"hour":1},
		{"hour":1,"sit":1,"kitchen":1,"rent":1,"cargo":1,"short":1}]
	var endings := ["自己的名字","灯火依旧","没有招牌的交易所","最后一晚"]
	var attempt := 0
	for i in 1400:
		var id: String = stage.flow.state.id
		if id!=previous_id:
			previous_id = id
			var cues := {"seven":"memory", "depot":"case", "roof":"roof", "fish":"day"}
			if cues.has(id) and not _check(GameState.sound.theme == cues[id],"score " + id):return
			if id in KEY_STOPS and not _capture_dir.is_empty():
				await _frames(6)
				await _capture(id+"-scene")
		if stage.words.get_minimum_size().y>92:
			_check(false,"overflow in " + id + ": " + stage.words.text)
			return
		if stage.work.visible and id=="ribs":
			if stage.flow.state.seen.is_empty():
				await _press(stage.objects[0])
				if not _check(stage.flow.state.seen.is_empty(),"wrong topping stays on this box"):return
				await _capture("pack")
			await _press(stage.objects[[2,0,1][stage.flow.state.seen.size()]])
		elif stage.work.visible and id=="seven" and stage.flow.state.seen.is_empty():
			await _press(stage.objects[1])
			if not _check(stage.flow.state.seen==[1],"inspect either receipt first"):return
		elif stage.forward.visible:
			stage._forward()
		elif not stage.flow.page.has("end"):
			if id=="father_msg":
				await _frames(4)
				await _capture("three")
			await _press(stage.buttons[plans[attempt].get(id,0)])
		else:
			var end: String = stage.flow.page.end
			if not _check(GameState.sound.theme=="campus","ending music " + end):return
			if not _check(end==endings[attempt],"onscreen ending "+end):return
			await _frames(4)
			await _capture(id+"-final")
			attempt += 1
			if attempt==plans.size():
				break
			await _press(stage.buttons[0])
			if not _check(stage.flow.state.id=="sunday" and stage.flow.matches("movie,!agent"),"replay keeps earlier choices"):return
	if not _check(attempt==plans.size() and stage.flow.state.id=="last" and stage.flow.at_last_line() and stage.flow.matches("sent"),"two codes sent before closure"):return
	await _press(stage.buttons[1])
	await _frames(20)
	if not _check(get_tree().current_scene is Street and GameState.minute==650 and GameState.inventory==stock and GameState.money==balance and GameState.sitting.is_empty(),"free play undisturbed"):return
	if not await _terminal("reported","Ten digits verified" if GameState.language=="en" else "十位原号"):return
	# A Friday save from before the appointment fix, without any new fields.
	GameState.story.run.erase("mainline_open")
	GameState.story.run.erase("mainline")
	GameState.seen_story_events.erase("serial_met")
	GameState.day_number = 4
	GameState.enter_stage()
	await _frames(24)
	_key(KEY_J)
	await _frames(24)
	stage = get_tree().current_scene as Mainline
	if not _check(stage and stage.flow.state.id=="noodles" and GameState.day_number==4,"late entry on old save"):return
	for i in 55:
		if stage.flow.state.id=="boxes":break
		if stage.flow.state.id=="wrist" and stage.flow.at_last_line():
			await _press(stage.buttons[1])
		else:
			stage._forward()
	if not _check(stage.flow.state.id=="boxes" and stage.flow.matches("!read"),"returned unread on old save"):return
	await _press(stage.street)
	await _frames(24)
	if not await _terminal("returned","without reading it" if GameState.language=="en" else "没有读号"):return
	block = get_tree().current_scene as Street
	block._switch_market(true)
	await _frames(22)
	if not _check(not block.story_button.visible,"market has no inactive story button"):return
	block._switch_market(false)
	await _frames(22)
	if not _check(block.story_button.visible,"button returns on street"):return
	print("MAINLINE_PASS ",visited.size()," scenes / ",_assertions," assertions")
	_exit(0)
