extends "res://tests/immersion.gd"

var flags := OS.get_cmdline_user_args()
var replied := 0
var start_ms := Time.get_ticks_msec()

func _press(button: Control) -> void:
	if "--live" in flags and is_instance_valid(room) and button==room.captions.next_button and room.captions.visible and not room.captions.reader.auto:
		var text := room.captions.body_label.text
		await get_tree().create_timer(clampf(0.65+text.length()*0.119,1.35,5.1)).timeout
	await super(button)

func _capture(name: String) -> void:
	if "--live" in flags:
		if name.begins_with("prologue"):await _frames(77)
		if name.begins_with("page-"):await _frames(105)
		print("LIVE ",Time.get_ticks_msec()-start_ms," ",name)
	await super(name)


func _run() -> void:
	if "--quick" in flags and "--live" in flags:
		get_tree().current_scene = null
		_checkpoint_path = "user://late_%d.cfg" % Time.get_ticks_usec()
		GameState.checkpoint_path = _checkpoint_path
		GameState.set_language("zh")
		GameState.start_edition()
		GameState.saving_enabled = true
		GameState.save_checkpoint(GameState.stage)
		for arg in flags:
			if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
		await _price_read()
		return
	await super()

# Start the existing full-route regression from a pre-mail first-night save.
func _owner_line(row: Dictionary) -> bool:
	GameState.story.run.erase("mail")
	return await super(row)

func _new_later() -> void:
	var home = get_tree().current_scene
	await _frames(25)
	if not await _visit_desk(home):return
	await _press(home.links.bed)
	if not await _until(func():return home.choice.visible,"sleep"):return
	await _capture("sleep")
	await _press(home.choice.buttons.sleep)
	await _frames(22)
	await _press(get_tree().current_scene.outside)
	await _frames(22)
	await _wednesday()

func _visit_desk(home) -> bool:
	var n = home.device.notes
	var day := GameState.day_number
	print("READ ",day," ",n.episodes.keys()," ",n.fresh," ",n.unread," ",n.people.keys())
	if home.notice.visible:await _capture("home-"+str(day))
	if "--nochat" in flags or ("--late" in flags and day<9):return true
	if day>=6 and "--late" not in flags and not _check(n.episodes.has("s3"),"Saeki series complete"):return false
	if "--skip" in flags and day>=5:
		if not _check(not n.episodes.has("j2") and not n.episodes.has("j3") and not n.facts.has("paid"),"missed Friday stays unpaid"):return false
	if n.unread.is_empty():return true
	await _press(home.notice if home.notice.visible else home.links.pc)
	if not await _until(func():return home.terminal.visible,"enter terminal"):return false
	await _frames(8)
	var ui = home.device
	if day==1:await _capture("updates")
	if day==9:
		await _capture("day-nine")
		await _press(ui.tabs.profile)
		await _capture("dir-nine")
		await _press(ui.entries["p.lin"])
		await _capture("lin-nine")
		await _press(ui.tabs.new)
	for round in 130:
		if n.unread.is_empty():break
		if ui.opened=="" or n.done(ui.opened):
			await _press(ui.tabs.new)
			if not _check(not ui.entries.is_empty(),"pending list "+str(day)):return false
			await _press(ui.entries.values()[0])
		if not is_instance_valid(ui.advance) and ui.replies.is_empty():continue
		var k: String = ui.opened
		await _frames(6)
		if round<30:await _capture("page-"+k+"-"+str(ui.offset))
		if not ui.replies.is_empty():
			replied+=1
			await _press(ui.replies[-1 if "--other" in flags else 0])
		else:
			await _press(ui.advance)
	if not _check(n.unread.is_empty(),"read everything "+str(day)):return false
	print("FINISHED ",day," ",n.episodes.size()," episodes / ",n.people.size()," people / ",replied," answers")
	if day==9 and "--late" in flags and not _check(n.episodes.size()==16,"six back issues without another shift"):return false
	if day in [1,9,16]:
		await _press(ui.tabs.inbox)
		await _capture("list-"+str(day))
		await _press(ui.tabs.profile)
		await _capture("people-"+str(day))
		await _press(ui.entries["p.saeki"])
		await _capture("saeki-"+str(day))
	_key(KEY_ESCAPE)
	await _frames(7)
	if not _check(not home.terminal.visible and not home.light.visible,"ordinary PC"):return false
	if day==1:
		var stored := GameState.read_progress()
		if not _check(not stored.is_empty() and stored.chapter.run.notebook.seen.has("s1"),"read on disk"):return false
	return true

func _next_shift() -> bool:
	var home = get_tree().current_scene
	if not await _visit_desk(home):return false
	return await super()

func _nights_only() -> void:
	# In the wall-clock sample the last scene is the independent price preview.
	if "--live" in flags:return
	await super()

func _close_daily() -> void:
	if GameState.day_number==2 and "--nochat" not in flags and "--late" not in flags:
		await _select("owner")
		await _press(room.hud.chat)
		await _frames(26)
		await _capture("echosaeki")
		if not _check(room.captions.visible and GameState.story.run.notebook.echo.has("s1.saeki"),"owner replies"):return
		if "--live" in flags:await _frames(72)
		await _read()
		if "--live" in flags:
			await _price_read()
			return
	var later_friday := GameState.day_number==11 and "--late" not in flags
	if (GameState.day_number in [3,4] or later_friday) and "--nochat" not in flags and "--skip" not in flags:
		var thursday := GameState.day_number==3
		await _frames(560 if not thursday else 324)
		for key in (["mint","amber"] if thursday else ["violet"]):
			var actor: String = room.data.cast[key].id
			await _select(key)
			await _press(room.hud.chat)
			await _frames(24)
			if GameState.day_number==4:
				if not _check(room.captions.visible and room.captions.dialogue_lines.size()==1 and not GameState.story.run.notebook.echo.has("j1.jiang"),"legacy Friday repayment stands alone"):return
			if later_friday:
				var old: Dictionary = GameState.story.run.notebook
				var expected: String = GameState.story.notebook.book.stories.j1.echo.jiang[old.answers.j1]
				if not _check(room.captions.visible and room.captions.body_label.text==tr(expected),"legacy answer heard at next visit"):return
			if thursday and key=="mint":
				await _capture("wrist")
				if not _check(room.captions.dialogue_lines.size()>=5,"wrist kept"):return
			for i in 9:
				if not room.captions.visible:break
				if i==0 or i==5 or (not thursday and i==1):
					await _capture("echo-"+actor+"-"+str(i))
				await _press(room.captions.next_button)
			if GameState.day_number==4 and "--late" not in flags:continue
			if "--late" not in flags:
				if not _check(GameState.story.run.notebook.echo.has({"tao":"t1","lin":"l1","jiang":"j1"}[actor]+"."+actor),"seen response "+actor):return
			elif not _check(GameState.story.run.notebook.echo.is_empty(),"no false callback"):return
	await super()

func _price_read() -> void:
	var slot := FileAccess.get_file_as_bytes(GameState.checkpoint_path)
	GameState.saving_enabled = false
	get_tree().change_scene_to_file("res://counter/mainline.tscn")
	await get_tree().scene_changed
	await _frames(16)
	var stage = get_tree().current_scene
	stage.flow.open({"service_version":1,"id":"sunday","flags":{"truth":true,"promised":true},"line":0,"seen":[]}, {})
	stage._show_scene()
	await _frames(20)
	for step in 42:
		var id: String = stage.flow.state.id
		await _capture("live-"+id+"-"+str(stage.flow.state.line))
		var time := clampf(0.75+stage.words.text.length()*0.128,1.45,6.0)
		await get_tree().create_timer(time).timeout
		if id=="clock" and stage.flow.at_last_line():break
		if stage.forward.visible:
			_key(KEY_E)
		elif id=="hour" or id=="sit":
			await _frames(49)
			await _press(stage.buttons[1 if id=="hour" else 0])
		else:break
		await _frames(14)
	if not _check(stage.flow.state.id=="clock" and stage.flow.at_last_line(),"read quote and cost through visitor"):return
	if not _check(slot==FileAccess.get_file_as_bytes(GameState.checkpoint_path),"preview leaves story and notebook alone"):return
	print("LIVE_PASS ",Time.get_ticks_msec()-start_ms,"ms ",_assertions)
	_exit(0)
