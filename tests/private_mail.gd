extends "res://tests/terminal.gd"

var mail

func _start_mail() -> void:
	_seed()
	GameState.story.run.mail = notes.Mail.start()
	mail = notes.mail
	_home(1)

func _home(day: int) -> void:
	GameState.stage = "home"
	GameState.story.morning_home = false
	GameState.minute = 1380
	GameState.day_number = day
	notes.sync(GameState.story)
	mail.homecoming(notes)
	notes.sync(GameState.story)

func _morning(day: int) -> void:
	GameState.stage = "daytime"
	GameState.day_number = day
	GameState.story.morning_home = true
	GameState.minute = 480
	mail.morning()

func _pick(id: String, index: int) -> bool:
	mail.inbox[id].read = true
	return mail.send(id,index)

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://mail_%d_%d.cfg" % [OS.get_process_id(),Time.get_ticks_usec()]
	GameState.checkpoint_path = _checkpoint_path
	GameState.set_language("en" if "--en" in args else "zh")
	for arg in args:
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
	print("DISPLAY ",DisplayServer.get_name()," ",DisplayServer.window_get_size()," mode ",DisplayServer.window_get_mode()," ",OS.get_user_data_dir())
	if "--more" in args:
		if not await _more():return
	elif "--receive" in args or "--read" in args or "--sent" in args:
		if not await _cold():return
	else:
		if not await _first_two():return
		if not await _fridays():return
	print("MAIL_PASS ",_assertions)
	_exit(0)

func _cold() -> bool:
	var path := "user://test_mail_restart.cfg"
	if "--receive" in args:
		if not _check(not FileAccess.file_exists(path),"new process slot"):return false
		GameState.checkpoint_path = path
		_start_mail()
		return _check(GameState.save_checkpoint("home")==OK,"received on disk")
	GameState.checkpoint_path = path
	if not await _reload(false):return false
	mail = notes.mail
	if "--read" in args:
		if not _check(not mail.inbox["01"].read,"cold unread"):return false
		if not await _pc(apt.links.pc):return false
		await _press(ui.entries["m.saeki"])
		_key(KEY_2)
		await _frames(7)
		return await _shut()
	_checkpoint_path = path
	return _check(mail.inbox["01"].sent=="B" and mail.options("01")==["那糖呢？"] and not apt.notice.visible,"preserve actual answer, never auto follow")

func _first_two() -> bool:
	for pick in [-2,-1,0,1,2,3]:
		_start_mail()
		if not _check(mail.inbox.keys()==["01"] and notes.episodes.is_empty(),"handover only"):return false
		if pick!=-2:mail.inbox["01"].read = true
		if pick>=0:
			if not _check(mail.send("01",pick%2),"first A/B"):return false
			if pick>=2 and not _check(mail.send("01",0),"optional follow-up"):return false
		_morning(2)
		mail.morning()
		var row: Dictionary = mail.inbox["01"]
		if not _check(mail.options("01").is_empty() and row.read==(pick!=-2),"morning expiry, preserve unread"):return false
		if pick<0:
			if not _check(row.lines.size()==3 and not row.has("sent") and mail.visit("saeki",false)=="","only one close"):return false
		else:
			var expected := ["下回试铃","你要问我","陆老板","糖也归"][pick] as String
			if not _check(mail.visit("saeki",false).begins_with(expected),"correct response "+expected):return false
			mail.heard("saeki")
			if not _check(mail.visit("saeki",false)=="","one response"):return false
	_start_mail()
	if not await _reload() or not await _pc(apt.notice):return false
	mail = notes.mail
	if not _check(ui.entries.has("m.saeki") and mail.inbox.size()==1,"updates contain message"):return false
	await _capture("01-notice")
	await _press(ui.entries["m.saeki"])
	await _capture("01-choices")
	_key(KEY_E)
	await _frames(4)
	if not _check(ui.replies.size()==2 and ui.replies[0].has_focus() and not mail.inbox["01"].has("sent"),"E only focuses"):return false
	_key(KEY_2)
	await _frames(6)
	await _capture("01-follow")
	if not _check(ui.replies.size()==1 and mail.options("01")==["那糖呢？"],"actual follow text"):return false
	if not await _shut() or not await _reload(false) or not await _pc(apt.links.pc):return false
	mail = notes.mail
	await _press(ui.tabs.inbox)
	await _press(ui.contacts.saeki)
	await _press(ui.replies[0])
	await _frames(5)
	await _capture("01-end")
	if not _check(mail.inbox["01"].lines[-1][1]=="睡了。" and ui.replies.is_empty(),"follow after reopen"):return false
	_key(KEY_BACKSPACE)
	await _frames(5)
	if not _check(ui.contacts.saeki.has_focus(),"directory focus"):return false
	if not await _shut():return false
	_morning(2)
	_home(2)
	if not await _reload() or not await _pc(apt.notice):return false
	mail = notes.mail
	if ui.opened!="m.jiang":await _press(ui.entries["m.jiang"])
	if not _check(ui.replies.size()==2 and ui.contacts.size()==2,"two contacts"):return false
	var previous: Dictionary = mail.box.duplicate(true)
	mail.homecoming(notes)
	if not _check(previous==mail.box and ui.opened=="m.jiang","same closing and direct notification"):return false
	await _capture("02-choices")
	_key(KEY_ESCAPE)
	await _frames(5)
	_morning(3)
	_home(3)
	_morning(4)
	if not _check(mail.options("02").size()==2 and not mail.inbox["02"].has("sent"),"no auto answer before Friday morning"):return false
	if not _check(GameState.visit_apartment(false)==OK,"leave once"):return false
	await get_tree().scene_changed
	await _frames(12)
	if not _check(GameState.visit_apartment(true)==OK,"return on Friday"):return false
	await get_tree().scene_changed
	await _frames(18)
	if not _check(GameState.load_checkpoint()=="daytime","load after return"):return false
	mail = GameState.story.notebook.mail
	if not _check(mail.options("02").is_empty() and mail.inbox["02"].lines.size()==3 and mail.box.nights==3,"leave closes once; backtracking no night"):return false
	return true

func _fridays() -> bool:
	for scenario in ["A","B","none","empty","other","silent","missed","zero","paid"]:
		_start_mail()
		_morning(2)
		_home(2)
		_morning(3)
		_home(3)
		_morning(4)
		var run := GameState.story.run
		run.notebook.answers.j1 = 0
		run.notebook.seen.j1 = "1"
		run.ledger.jiang = "tab" if scenario in ["A","empty"] else "cash_next"
		if scenario=="zero":run.ledger.due = 0
		if scenario=="paid":run.ledger.jiang = "paid"
		if scenario in ["empty","A"]:
			for item in GameState.inventory:GameState.inventory[item] = 0
		if scenario=="other":GameState.active_menu.assign(["pan_tofu"])
		var before := [GameState.money,GameState.inventory.duplicate(),GameState.daily_income]
		if scenario in ["A","B","silent","missed","paid","zero"] and not _check(_pick("02",int(scenario=="B")),"reply Friday morning"):return false
		mail.leave_home()
		if not _check(before==[GameState.money,GameState.inventory,GameState.daily_income],"reply reserves nothing"):return false
		GameState.story.morning_home = false
		GameState.begin_service()
		if not _check(GameState.enter_stage()==OK,"Friday shift"):return false
		await get_tree().scene_changed
		room = get_tree().current_scene
		if scenario=="missed":
			await _frames(40)
			await _press(room.hud.finish)
			await _press(room.pause.title_button)
			await _frames(35)
			if not _check(run.ledger.jiang=="cash_next" and before[0]==GameState.money and not mail.box.has("paid_day"),"early close before arrival"):return false
			continue
		if not await _until(func():return room.runtime.has("friday"),"Jiang waiting"):return false
		await _frames(5)
		var paid: bool = scenario not in ["paid","zero"]
		var amount := 16 if paid else 0
		if not _check(GameState.money==before[0]+amount and GameState.daily_income==before[2]+amount and room.runtime.has("repaid")==paid,"one ledger entry "+scenario):return false
		if not paid:continue
		if not _check(room.shift.orders.has("violet")== (scenario not in ["A","empty"]),"real ticket "+scenario):return false
		if not _check(GameState.load_checkpoint()=="night","reload repaid"):return false
		GameState.enter_stage()
		await get_tree().scene_changed
		await _frames(40)
		room = get_tree().current_scene
		notes = GameState.story.notebook
		mail = notes.mail
		if not _check(GameState.money==before[0]+16 and GameState.story.run.ledger.jiang=="paid" and GameState.inventory==before[1],"no second charge"):return false
		if scenario!="silent":
			await _select("violet")
			await _press(room.hud.chat)
			await _frames(43)
			var key: String = scenario if scenario in ["A","B"] else ("empty" if scenario=="empty" else "meal")
			var actual := room.captions.body_label.text
			print("FRIDAY ",scenario," ",actual)
			if not _check(room.captions.visible and room.captions.dialogue_lines.size()==1 and actual==tr(mail.topics["02"].visit[key]),"display exactly one "+scenario):return false
			await _capture("friday-"+scenario)
			await _read()
		if not _check(mail.inbox["02"].has("heard")== (scenario in ["A","B"]),"heard only on display"):return false
		_home(4)
		if not _check(not mail.inbox.has("04"),"no egg on repayment night"):return false
		_home(5)
		if not _check(mail.inbox.has("04") and mail.inbox["04"].lines[1][1].contains("再挑" if scenario in ["silent","A"] else ("上回" if scenario=="B" else "我是江岚")),"egg follows real send "+scenario):return false
	return true

func _more() -> bool:
	if not _branches():return false
	if not await _callbacks():return false
	if not await _priority():return false
	if not await _portraits():return false
	_seed()
	notes.sync(GameState.story)
	notes.state.offset.s1 = 3
	notes.state.answers.j1 = 1
	notes.state.seen.j1 = "1"
	notes.state.echo["j1.jiang"] = "4"
	notes.notify(notes.versions.keys())
	var saved: Dictionary = notes.state.duplicate(true)
	if not await _reload():return false
	if not _check(notes.state==saved and not notes.mail.enabled() and notes.mail.inbox.is_empty(),"old page / answer / visit unchanged"):return false
	GameState.story.run.erase("notebook")
	if not await _reload():return false
	return _check(notes.state.answers.is_empty() and notes.mail.inbox.is_empty(),"pre-notebook checkpoint")

func _branches() -> bool:
	for id in ["03","04","05","06","07","08","09","10","11"]:
		for pick in range(1 if id=="08" else 2):
			_start_mail()
			if id=="08":
				mail._deliver("07")
				_pick("07",0)
			mail._deliver(id)
			var line: String = mail.options(id)[pick]
			if not _check(_pick(id,pick) and mail.inbox[id].lines.any(func(r):return r[0]=="player" and r[1]==line),"sent exact option "+id+" "+str(pick)):return false
			_morning(2)
			if not _check(mail.options(id).is_empty(),"no new choice "+id):return false
	for late in [false,true]:
		for pick in [0,1]:
			_start_mail()
			_morning(2)
			_home(2)
			GameState.story.run.mainline = {"serial":"returned"}
			_home(3)
			if not _check(mail.inbox.has("06"),"serial permits Lin"):return false
			if late:_morning(4)
			if not _check(_pick("06",pick),"Lin chooses"):return false
			var row: Dictionary = mail.inbox["06"]
			if not _check(row.lines[4][1]==[["四十七。","这个可以问。"],["现在？封底。","你可别问。我刚看完，一问我就全说了。"]][int(late)][pick],"late book differs"):return false
			if not _check(mail.options("06").size()==int(not late and pick==1),"only same night B"):return false
			if not _check(mail.visit("lin",false).begins_with("这回" if late else ["我就","我现"][pick]),"Lin visit branch"):return false
			_morning(5 if late else 4)
			if not _check(not mail.send("06",0),"no next morning follow"):return false
	_start_mail()
	mail._deliver("06")
	_morning(2)
	_morning(3)
	if not _check(mail.options("06").is_empty() and not mail.inbox["06"].read,"expired unread"):return false
	for answer in [-1,0,1]:
		_start_mail()
		_home(2)
		mail._deliver("04")
		if answer>=0:_pick("04",answer)
		for day in [3,4,5]:
			_morning(day)
			_home(day)
			if not _check(mail.inbox.has("05")== (day==5 and answer>=0),"two complete intervening nights"):return false
		for wrist in [true,false]:
			_start_mail()
			_home(2)
			GameState.story.note("tao").tofu = {"extra":wrist}
			_home(3)
			if not _check(not mail.inbox.has("07"),"Tao waits another homecoming"):return false
			_home(4)
			if answer>=0:_pick("07",answer)
			_home(5)
			if not _check(not mail.inbox.has("08") and (mail.visit("tao",false)!="")== (answer>=0),"visit before result"):return false
			if wrist and answer>=0:mail.heard("tao")
			_home(6)
			if not _check(mail.inbox.has("08")== (answer>=0) and mail.visit("tao",false)=="","result supersedes visit"):return false
			if answer<0:continue
			if not _check(mail.inbox["08"].lines[0][1].contains("倒数" if answer==0 else "转过去"),"correct sign"):return false
			if wrist:GameState.story.note("tao").seen.append("wrist_chat")
			if not _check(_pick("08",0),"asks for bus"):return false
			if not wrist:GameState.story.note("tao").seen.append("wrist_chat")
			notes.sync(GameState.story)
			if not _check(mail.inbox["08"].lines.size()==5+int(wrist),"only previously heard reminder"):return false
	_start_mail()
	_home(2)
	mail._deliver("07")
	_pick("07",0)
	for day in [3,4,5]:
		GameState.day_number = day
		mail.seated("tao")
		mail.seated("tao")
		if not _check((mail.visit("tao",false)!="")== (day<5),"two actual returns without duplicate on load"):return false
	_start_mail()
	_home(2)
	_mark_page("blanket",{})
	_home(3)
	if not _check(mail.inbox.has("10"),"Han window"):return false
	_morning(4)
	if not _check(mail.options("10").is_empty() and mail.inbox["10"].lines[-1][1].begins_with("换班"),"one shift only"):return false
	_mark_page("report",{})
	var count: int = mail.inbox.size()
	_home(4)
	if not _check(count==mail.inbox.size(),"quiet report"):return false
	_start_mail()
	_home(2)
	_mark_page("own",{})
	_home(3)
	if not _check(not mail.inbox.has("11") and not mail.inbox.has("10"),"no implicit Mei or late Han"):return false
	GameState.story.run.mainline.line += 3 # The sign and both consent lines completed.
	mail.box.mei = true
	_home(4)
	if not _check(mail.inbox.has("11"),"consent is independent of job"):return false
	_morning(5)
	if not _check(mail.options("11").size()==2,"before price"):return false
	mail.negotiation()
	_home(5)
	if not _check(mail.options("11").is_empty() and mail.box.last==4,"Sunday and retry stay silent"):return false
	GameState.saving_enabled = false
	var frozen: Dictionary = mail.box.duplicate(true)
	mail.homecoming(notes)
	mail.morning()
	mail.leave_home()
	GameState.saving_enabled = true
	if not _check(frozen==mail.box,"preview and reread are inert"):return false
	_start_mail()
	mail.inbox["01"].sent = "B"
	mail.inbox["01"].sent_night = 1
	mail.repair(GameState.story.run)
	if not _check(mail.visit("saeki",false)=="" and not mail.inbox["01"].has("sent"),"broken optional field cannot synthesize reply"):return false
	_start_mail()
	_home(2)
	_mark_page("projector",{})
	_home(3)
	if not _check(mail.inbox.has("06"),"ordinary priority first"):return false
	_home(4)
	if not _check(mail.inbox.has("09"),"apprentice waits a service"):return false
	_home(5)
	return _check(mail.inbox.has("03") and not mail.inbox["01"].has("sent"),"tofu independent of bell")

func _callbacks() -> bool:
	for who in ["saeki","lin","tao"]:
		_start_mail()
		var id: String = mail.VISITS[who]
		if who!="saeki":mail._deliver(id)
		_pick(id,1)
		if who!="tao":_pick(id,0)
		_morning(2 if who=="saeki" else 3)
		GameState.story.note("lin").met = true
		GameState.story.note("tao").met = true
		GameState.story.note("tao").seen.append("wrist_chat")
		GameState.story.morning_home = false
		GameState.begin_service()
		GameState.enter_stage()
		await get_tree().scene_changed
		room = get_tree().current_scene
		await _frames(400)
		var key: String = {"saeki":"owner","lin":"amber","tao":"mint"}[who]
		var expected: String = mail.visit(who,false)
		if not _check(expected!="" and room.data.cast[key].id==who,"actual guest "+who):return false
		await _select(key)
		await _press(room.hud.chat)
		await _frames(32)
		if not _check(room.captions.visible and room.captions.dialogue_lines.size()==1 and room.captions.body_label.text==tr(expected) and mail.inbox[id].has("heard"),"visible visit "+who):return false
		await _capture("visit-"+who)
		await _read()
		if not _check(mail.visit(who,false)=="","never twice "+who):return false
	return true

func _priority() -> bool:
	for reason in ["task","stove","tray","wrist"]:
		_start_mail()
		var duo: bool = reason=="wrist"
		var id := "06" if duo else "01"
		if duo:mail._deliver(id)
		_pick(id,0)
		_morning(3 if duo else 2)
		GameState.story.note("lin").met = true
		GameState.story.note("tao").met = true
		if reason=="task":GameState.story.run.counter_note = "boxes"
		GameState.story.morning_home = false
		GameState.begin_service()
		GameState.enter_stage()
		await get_tree().scene_changed
		room = get_tree().current_scene
		await _frames(400)
		var key := "amber" if duo else "owner"
		var who := "lin" if duo else "saeki"
		var line: String = mail.visit(who,false)
		await _select(key)
		# Isolate the busy predicates without advancing a fake dish or timer.
		if reason=="stove":room.shift.assigned.pot = "mint"
		if reason=="tray":
			room.shift.carrying = "mint"
			room.shift.tray = {"name":"test"}
		room._talk()
		room.shift.assigned.clear()
		room.shift.carrying = ""
		room.shift.tray = {}
		if not _check(room.captions.visible and room.captions.body_label.text!=tr(line) and mail.visit(who,false)==line and not mail.inbox[id].has("heard"),"priority without consuming "+reason):return false
		await _read()
	return true

func _portraits() -> bool:
	_start_mail()
	# Layout fixture only. Actual chapter eligibility is checked separately.
	for id in ["02","06","07","09","10","11"]:mail._deliver(id)
	if not await _reload() or not await _pc(apt.notice):return false
	mail = notes.mail
	await _press(ui.tabs.inbox)
	for who in ["jiang","lin","tao","apprentice_short","han","mei","saeki"]:
		var b: Button = ui.contacts[who]
		b.grab_focus()
		await _frames(6)
		await _press(b)
		await _frames(5)
		if not _check(ui.opened=="m."+who and ui.replies.size()==2 and ui.contacts.size()==7,"one entry "+who):return false
		await _capture(who)
		for parent in [ui.contacts[who],ui.messages]:
			var faces: Array = parent.find_children("*","TextureRect",true,false).filter(func(f):return f.texture is AtlasTexture)
			print("FACES ",faces.size()," ",faces[0].texture.region," ",faces[0].texture.atlas.resource_path," ",parent==ui.messages)
			var atlas: AtlasTexture = faces[0].texture
			if not _check(faces.size()==1 and atlas.atlas.resource_path==mail.people[who].atlas and atlas.region.size.x==(26 if parent!=ui.messages else 24),"own portrait "+who):return false
		for reply in ui.replies:
			if not _check(reply.size.x<=538 and reply.get_global_rect().end.y<=569,"reply fits"):return false
		await _press(ui.replies[1])
		if who in ["lin","saeki"]:
			if not _check(ui.replies.size()==1,"follow remains optional"):return false
			await _press(ui.replies[0])
		await _frames(6)
		await _capture(who+"-sent")
		if not _check(ui.replies.is_empty() and ui.messages.get_h_scroll_bar().max_value<=ui.messages.size.x+1,"no hidden right edge"):return false
		var all_faces: Array = ui.messages.find_children("*","TextureRect",true,false).filter(func(f):return f.texture is AtlasTexture)
		if not _check(all_faces.any(func(f):return f.texture.atlas.resource_path.ends_with("luwen/home.png")),"resident portrait"):return false
		if who=="lin":
			var y: int = ui.messages.scroll_vertical
			_key(KEY_PAGEUP)
			await _frames(3)
			if not _check(y>ui.messages.scroll_vertical,"backscroll"):return false
			_key(KEY_PAGEDOWN)
			await _frames(3)
			if not _check(y==ui.messages.scroll_vertical,"latest line"):return false
		_click(Vector2(144,573))
		await _frames(4)
		if not _check(apt.terminal.visible and apt.target=="","modal"):return false
	mail._deliver("03")
	notes.sync(GameState.story)
	await _press(ui.tabs.inbox)
	if not _check(ui.contacts.size()==7 and not mail.inbox["03"].read,"aggregate without auto read"):return false
	await _press(ui.contacts.saeki)
	if not _check(ui.replies.size()==2 and mail.inbox["03"].read,"latest topic"):return false
	await _capture("history")
	var history: Array = ui.feed.get_children().filter(func(c):return c is Button and c.text.begins_with("‹ ") and c!=ui.back)
	if not _check(history.size()==1,"exactly one older topic"):return false
	await _press(history[0])
	if not _check(ui.replies.is_empty() and mail.inbox["01"].sent=="B","past reply read only"):return false
	GameState.last_save_error = ERR_FILE_CANT_WRITE
	ui.refresh_status()
	if not _check(ui.stamp.text==tr("暂时无法存档，请检查磁盘。"),"failed-save warning"):return false
	await _capture("failure")
	return await _shut()
