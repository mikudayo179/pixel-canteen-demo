extends "res://tests/street_people.gd"

const Stage = preload("res://counter/mainline.gd")

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://links_%d.cfg" % Time.get_ticks_usec()
	GameState.checkpoint_path = _checkpoint_path
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
	if not await _round_trip():return
	if not await _preview_route():return
	var flow := Stage.Story.new()
	for row in [["thursday",{"supper":true},"after_a"],["thursday",{"movie":true,"supper":true},"cinema"],["reply",{"told":true},"father"],["reply",{},"record"],["cart",{"truth":true},"return_plate"],["cart",{},"sunday"],["invite",{"legacy_door":true},"flat"],["invite",{"movie":true},"mei"],["wrist",{},""],["ribs",{},""]]:
		flow.open({"id":row[0],"flags":row[1],"line":99,"seen":[],"service_version":1},{})
		var snapshot := flow.state.duplicate(true)
		if not _check(flow.automatic_target()==row[2] and flow.state==snapshot,"read-only route "+row[0]):return
		if row[2]!="":
			if not _check(flow.next() and flow.state.id==row[2],"actual route "+row[2]):return
	print("MAP_LINKS_PASS ",_assertions)
	_exit(0)

func _round_trip() -> bool:
	await _open_day()
	var story := GameState.story
	story.run.tasks.serial = story.tuesday.quest.duplicate()
	for event in ["bar_handover","SC-1-02","serial_unlocked"]:
		GameState.mark_story_event_seen(event)
	await _go(day.player,day.neighbor.position)
	await _press(day.choice.buttons.accepted)
	await _go(day.player,day.merchant.position)
	await _frames(24)
	if not _check(day.status_label.text.contains("顺路带米") and day.status_label.text.contains("柜台"),"shop errand"):return false
	await _capture("market")
	await _go(day.player,day.vendor.position)
	await _press(day.prep_panel._action_buttons.rice)
	_key(KEY_ESCAPE)
	await _frames(38)
	await _go(day.player,day.exit_gate.position)
	await _frames(22)
	if not _check(day.status_label.text.contains("交给街坊") and day.status_label.text.contains("林澄"),"both objectives"):return false
	await _capture("rice")
	await _go(day.player,day.neighbor.position)
	await _press(day.choice.buttons.completed)
	if not _check(GameState.requests.rice_run=="completed" and GameState.minute==505,"errand before appointment"):return false
	await _go(day.player,Vector2(576,536))
	await _capture("choice")
	_key(KEY_ESCAPE)
	await _frames(5)
	if not _check(day.player.controls_enabled and GameState.minute==505,"continue preparing"):return false
	_key(KEY_E)
	await _frames(4)
	var door := day.player.position
	await _press(day.choice.buttons.wait_for_lin)
	await _frames(24)
	var scene := get_tree().current_scene as Stage
	if not _check(scene and GameState.minute==650,"meet at 10:50"):return false
	await _press(scene.street)
	await _frames(24)
	day = get_tree().current_scene
	await _capture("return")
	if not _check(day.player.position==door and not day.status_label.text.contains("交给街坊"),"E at shop and finished errand"):return false
	await _press(day.story_button)
	await _frames(24)
	scene = get_tree().current_scene
	await _press(scene.title)
	await _frames(12)
	return _check(get_tree().current_scene is Menu,"return to title")

func _preview_route() -> bool:
	var menu := get_tree().current_scene as Menu
	var save := FileAccess.get_file_as_bytes(_checkpoint_path)
	await _press(menu.preview)
	await _frames(8)
	var scene := get_tree().current_scene as Stage
	if not _check(scene and scene.preview,"title preview"):return false
	var seen := {}
	var last := {}
	for i in 1200:
		var id: String = scene.flow.state.id
		if not seen.has(id):
			seen[id] = true
			await _frames(3)
			if id=="cinema" and not _check(scene.flow.page.title=="下午场" and "售票窗" in scene.place.text,"film has started"):return false
			await _capture("start-"+id)
		if id=="after_c":
			var day_label: String = {3:"第七天",4:"后来",5:"后来"}.get(scene.flow.state.line,"第六天")
			if not _check(day_label in scene.place.text and "旧港货栈" in scene.place.text,"depot "+day_label):return false
			if scene.flow.state.line==3:
				await _capture("depot-day-seven")
				await _press(scene.previous)
				if not _check("第六天" in scene.place.text,"back to the receipt"):return false
				await _press(scene.forward)
		if id=="reader" and not _check(scene.entrance.camera=="bar" and "吧台" in scene.place.text,"offline at counter"):return false
		if id=="cinema" and scene.flow.state.line in [2,3,5]:
			var where: String = {2:"滑道",3:"影厅",5:"过道"}[scene.flow.state.line]
			if not _check(where in scene.place.text,"cinema "+where):return false
			await _capture("film-"+str(scene.flow.state.line))
		if scene.flow.at_last_line() and not scene.work.visible and not last.has(id):
			last[id] = true
			if id in ["thursday","cinema","bridge"]:
				var destination: String = {"thursday":"影院售票窗","cinema":"平桥","bridge":"旧港货栈"}[id]
				if not _check(destination in scene._arrival_label(scene.flow.automatic_target()) and not scene.hint.visible and scene.forward.visible,"branch hint "+id):return false
			await _capture("end-"+id)
		if scene.work.visible and id=="ribs":
			await _press(scene.objects[[2,0,1][scene.flow.state.seen.size()]])
		elif scene.forward.visible:
			_key(KEY_E)
			await _frames(2)
		elif not scene.flow.page.has("end"):
			await _press(scene.buttons[1 if id=="refuse" else 0])
		else:
			if not _check(scene.flow.page.end=="自己的名字" and seen.has_all(["dream","seven","fish","cinema","bridge","after_c"]),"preview through agency"):return false
			await _press(scene.buttons[1])
			await _frames(12)
			return _check(get_tree().current_scene is Menu and save==FileAccess.get_file_as_bytes(_checkpoint_path),"preview preserves exact save")
	return _check(false,"preview route stalled")
