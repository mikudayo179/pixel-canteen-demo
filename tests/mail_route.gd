extends "res://tests/immersion.gd"

var delivered := []
var other := "--other" in OS.get_cmdline_user_args()

func _press(button: Control) -> void:
	var stage = get_tree().current_scene
	if stage is Main and stage.flow.state.id in ["call","own"] and stage._interlude():
		if not _check(stage.flow.lines[-1]=="陆闻|能，我收完店看。" and stage.get_node("Stage/StoryCast").actors.mei.is_visible_in_tree(),"Mei stays for the answer"):return
		await _capture("permission-"+stage.flow.state.id)
	await super(button)

func _desk(home) -> bool:
	var ui = home.device
	var mail = ui.notes.mail
	var run := GameState.story.run
	var scene: String = run.get("mainline",{}).get("id","")
	var ids: Array = mail.inbox.keys().filter(func(k):return not delivered.has(k))
	print("MAIL NIGHT ",GameState.day_number," ",scene," ",ids," ",mail.box.get("mei",false))
	if not _check(ids.size()<=1 and mail.inbox.size()==delivered.size()+ids.size(),"one new thread at most"):return false
	if scene in ["report","reply","father","sign","name","distant","invite","safe","plate","price"] or mail.box.has("sunday"):
		if not _check(ids.is_empty(),"no mail during "+scene):return false
	if scene in ["call","own"] and not _check(mail.box.has("mei") and ids==["11"],"Mei after permission "+scene):return false
	if ids.is_empty():return true
	var id: String = ids[0]
	var who: String = mail.inbox[id].person
	delivered.append(id)
	await _press(home.links.pc)
	if not await _until(func():return home.terminal.visible,"read after service"):return false
	await _frames(7)
	if ui.opened!="m."+who:
		await _press(ui.tabs.inbox)
		ui.contacts[who].grab_focus()
		await _frames(6)
		await _press(ui.contacts[who])
	await _frames(5)
	if not _check(ui.opened=="m."+who and not ui.replies.is_empty(),"letter "+id):return false
	await _capture("mail-"+id)
	var pick := 1 if other and ui.replies.size()>1 else 0
	var expected: String = mail.options(id)[pick]
	await _press(ui.replies[pick])
	if not _check(mail.inbox[id].lines.any(func(row):return row[0]=="player" and row[1]==expected),"sent verbatim "+id):return false
	if not ui.replies.is_empty():await _press(ui.replies[0])
	await _frames(5)
	await _capture("sent-"+id)
	_key(KEY_ESCAPE)
	await _frames(6)
	var stored := GameState.read_progress()
	return _check(stored.chapter.run.mail.threads[id]==mail.inbox[id],"saved from UI "+id)

func _new_later() -> void:
	await _frames(24)
	if not await _desk(get_tree().current_scene):return
	await super()

func _next_shift() -> bool:
	if not await _desk(get_tree().current_scene):return false
	if GameState.story.run.has("cleared_ending"):
		print("MAIL ROUTE ",delivered)
		if not _check(delivered.size()==11,"all eleven on the service route"):return false
	return await super()

func _close_daily() -> void:
	var mail := GameState.story.notebook.mail
	match GameState.day_number:
		2:
			await _select("owner")
			await _press(room.hud.chat)
			if not _check(room.captions.visible and room.captions.dialogue_lines.size()==1,"owner gets one line"):return
			if not _check(room.captions.body_label.text==tr(mail.topics["01"].visit["follow_B" if other else "follow_A"]),"owner echoes actual follow"):return
			print("OWNER ",room.captions.body_label.text)
			await _read()
		3:
			await _frames(420)
			await _select("mint")
			await _press(room.hud.chat)
			if not _check(room.captions.dialogue_lines.size()==GameState.story.edition.wrist_chat.size(),"wrist scene takes priority"):return
			for i in 10:
				if not room.captions.visible:break
				await _press(room.captions.next_button)
		4:
			await _frames(540)
			await _select("violet")
			await _press(room.hud.chat)
			await _frames(44)
			if not _check(room.captions.visible and room.captions.dialogue_lines.size()==1 and room.captions.body_label.text==tr(mail.topics["02"].visit["B" if other else "A"]),"actual Friday"):return
			await _capture("mail-friday")
			await _read()
	await super()
