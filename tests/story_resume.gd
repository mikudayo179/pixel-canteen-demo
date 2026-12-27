extends "res://tests/counter_story.gd"

# Fixtures describe the old on-disk shapes. The normal --v2 route separately
# restores a live first shift with its kitchen, cast, receipts and checkbook.
const Flow = preload("res://restaurant/mainline.gd")
const Stage = preload("res://counter/mainline.gd")

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://story_resume_%d_%d.cfg" % [OS.get_process_id(),Time.get_ticks_usec()]
	GameState.checkpoint_path = _checkpoint_path
	GameState.set_language("zh")
	GameState.start_edition()
	GameState.saving_enabled = true
	if not _supper():return
	if not _table_routes():return
	if not _packing():return
	if not _doorstep() or not _retry():return
	if not await _buttons():return
	print("STORY_RESUME_PASS ",_assertions)
	_exit(0)

func _supper() -> bool:
	var story := GameState.story
	var saved := story.run.duplicate(true)
	saved.erase("service_first")
	var rows := story.night_rows(saved)
	if not _check(rows.size()==214 and story.night_rows(story.run)!=rows,"continuous save keeps its shipped 214 events"):return false
	if not _check(rows[8].n==42 and rows[54].n==357 and rows[208].n==429,"first, middle and last bookmarks"):return false
	if not _check(rows[172].n==rows[173].n and rows[172].has("act") and rows[173].has("text"),"two 385 entries are an action and a line"):return false
	for offset in [172,173]:
		story.run = saved.duplicate(true)
		story.run.cursor = offset
		var snapshot := story.save().duplicate(true)
		story.restore(snapshot)
		var row: Dictionary = story.night_rows(story.run)[story.run.cursor]
		if not _check(row==rows[offset],"round trip by cursor "+str(offset)):return false
	saved.erase("continuous")
	if not _check(story.night_rows(saved).size()==177,"first paced table"):return false
	saved.erase("paced")
	return _check(story.night_rows(saved).size()==353,"earliest table")

func _step(flow: Flow, picks: Dictionary) -> bool:
	while not flow.at_last_line():
		if not flow.next():return false
	while flow.inspecting():
		if not flow.inspect(flow.pending_item()):return false
	return flow.next(picks.get(flow.state.id,-1))

func _table_routes() -> bool:
	var checked := 0
	for told in [true,false]:
		for lent in [true,false]:
			var report := ["tell","confide" if told else "quiet","report","six","reply"]
			if told:report.append("father")
			var table := ["lend","uniform" if lent else "football","ribs","projector" if lent else "together"]
			var picks := {"tell":0 if told else 1,"lend":0 if lent else 1}
			var old := report+table
			var flags := {"checked":true}
			for index in old.size():
				var id: String = old[index]
				var flow := Flow.new()
				flow.open({"id":id,"flags":flags.duplicate(),"seen":[],"line":0},{})
				if not flow.matches("legacy_table"):return _check(false,"missing legacy marker at "+id)
				if id=="tell" and "算完四人桌" in flow.lines[0]:return _check(false,"old tell knows a future bill")
				if id=="father" and "魏师傅" not in flow.page.break_after:return _check(false,"old father directs to the table")
				if id in ["projector","together"] and "回家" not in flow.page.break_after:return _check(false,"old football night directs home")
				for expected in old.slice(index):
					if flow.state.id!=expected or not _step(flow,picks):return _check(false,id+" lost "+str(expected))
					# Persist the migration through another reload on each page.
					flow.open(flow.state.duplicate(true),{})
				if flow.state.id!="record":return _check(false,"legacy cycle starting at "+id)
				if id=="tell" and told:flags.told = true
				if id=="lend" and lent:flags.lent = true
				checked += 1
			var current := Flow.new()
			current.open({"id":"curtain","flags":{},"line":0,"seen":[]},{})
			for expected in ["curtain"]+table+report:
				if current.state.id!=expected or not _step(current,picks):return _check(false,"new order loses "+str(expected))
				current.open(current.state.duplicate(true),{})
			if not _check(current.state.id=="record" and current.matches("!legacy_table"),"borrow first, no repeated choice "+str(picks)):return false
	return _check(checked==38,"all 38 reachable mid-chapter suffixes return to the recording")

func _packing() -> bool:
	for seen in [[],[0],[1],[1,0]]:
		var flow := Flow.new()
		flow.open({"id":"boxes","line":8,"seen":seen,"flags":{"read":true}},{})
		if not _check(flow.state.seen==seen and "第三盒" in flow.page.items[0].name and "改了主意" not in flow.lines[0],"old packing order "+str(seen)):return false
		if not _step(flow,{}):return _check(false,"old packing blocked")
		flow.open(flow.state.duplicate(true),{})
		if not _check(flow.state.id=="eleven" and "辣椒" in flow.lines[0],"old observed packing retained"):return false
	var appointment := Flow.new()
	appointment.open({"id":"outside","line":6,"seen":[],"flags":{"read":true}},{})
	appointment.advance_service_pause()
	return _check(appointment.state.id=="boxes" and "订餐单" in appointment.page.items[0].name,"not yet packed stays a reservation")

func _doorstep() -> bool:
	for old in [true,false]:
		for pick in 3:
			var flow = Flow.new()
			var saved := {"id":"father_msg","flags":{"private":true},"line":99,"seen":[]}
			if not old:saved.service_version = 1
			flow.open(saved,{})
			if not _check(flow.next(pick) and flow.state.id==["invite","safe","flat"][pick],"doorstep choice "+str(pick)):return false
			if pick==2:continue
			flow.open(flow.state.duplicate(true),{})
			flow.state.line = flow.lines.size()-1
			if not _check(flow.service_pause()!=old and flow.next() and flow.state.id==("flat" if old else "mei"),"resume original break or end the night at the door"):return false
	return true

func _retry() -> bool:
	for id in ["refund","stop","sublet"]:
		var flow := Flow.new()
		var before := {"private":true,"movie":true,"promised":true}
		flow.open({"id":id,"line":99,"seen":[],"before_sunday":before,"flags":{"expand":true,"sold":true}}, {})
		flow.revisit_sunday()
		if not _check(flow.state.id=="sunday" and flow.matches("movie,private,promised,!expand,!sold"),"negotiation keeps only earlier choices "+id):return false
		var saved := flow.state.duplicate(true)
		flow.open(saved,{})
		for next in ["hour","refuse","meal"]:
			if not _step(flow,{"hour":0,"refuse":0}) or flow.state.id!=next:return _check(false,"cannot renegotiate at "+str(flow.state.id))
		flow.state.line = flow.lines.size()-1
		flow.advance_service_pause()
		if not _check(flow.state.id=="after_a","no second film "+id):return false
	return true

func _buttons() -> bool:
	GameState.start_edition()
	GameState.day_number = 6
	GameState.saving_enabled = true
	for event in ["prologue","bar_handover","first_open","tuesday_end","serial_unlocked","serial_met"]:
		GameState.mark_story_event_seen(event)
	GameState.story.run.tasks.serial = GameState.story.tuesday.quest.duplicate()
	GameState.begin_service()
	GameState.story.run.closing_day = GameState.day_number
	GameState.story.run.mainline = {"service_version":1,"id":"dumpling","line":5,"seen":[],"flags":{}}
	if not _check(GameState.save_checkpoint("night")==OK and GameState.load_checkpoint()=="night","persist unfinished scene"):return false
	if not _check(GameState.enter_stage()==OK,"enter from disk"):return false
	await get_tree().scene_changed
	await _frames(12)
	var stage := get_tree().current_scene as Stage
	if not _check(stage and stage.flow.state.line==5,"night resumes at current line"):return false
	_key(KEY_LEFT)
	await _frames(3)
	if not _check(stage.flow.state.line==4,"previous once"):return false
	for i in 18:
		_key(KEY_E)
		await _frames(1)
	if not _check(stage.flow.state.id=="dumpling" and stage.flow.actions.size()==2 and not stage.forward.visible and stage.buttons[1].visible,"repeated E stops before recognition choice"):return false
	_key(KEY_LEFT)
	await _frames(2)
	if not _check(stage.flow.at_last_line() and not stage.flow.matches("called"),"back key cannot choose for player"):return false
	await _press(stage.buttons[1])
	return _check(stage.flow.state.id=="name" and stage.flow.matches("called"),"only the explicit button commits the choice")
