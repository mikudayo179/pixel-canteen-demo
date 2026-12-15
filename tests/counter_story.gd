extends "res://tests/pointer_shift.gd"

const Room = preload("res://counter/room.gd")
var room: Room

func _press(button: Control) -> void:
	_click(button.get_global_rect().get_center())
	await _frames(4)

func _read() -> void:
	for i in 5:
		if not room.captions.visible:
			break
		await _press(room.captions.next_button)

func _select(key: String) -> void:
	_click(room.cast[key].position*3+Vector2(0,50))
	await _frames(4)

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://counter_check_%d.cfg" % Time.get_ticks_usec()
	GameState.checkpoint_path = _checkpoint_path
	GameState.saving_enabled = true
	GameState.money = 333
	GameState.save_checkpoint("daytime")
	var original := FileAccess.get_sha256(_checkpoint_path)
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--capture="):
			_capture_dir = argument.trim_prefix("--capture=")
		if argument == "--zh":
			GameState.set_language("zh")
	get_tree().change_scene_to_file("res://main_menu.tscn")
	await get_tree().scene_changed
	await _frames(5)
	var menu := get_tree().current_scene as Menu
	await _capture("menu")
	var story_button := menu.new_game_button.get_node("../CounterButton") as Button
	_click(story_button.get_global_rect().get_center())
	await get_tree().scene_changed
	var day := get_tree().current_scene as Day
	await _frames(6)
	await _capture("street")
	if not _check(not GameState.saving_enabled and day != null and GameState.money == 25,"isolated preview entered"):
		return
	await _go(day.player,Vector2(318,228))
	if not _check(day.stamina < 8 and GameState.inventory.chili == 4,"collect from grow bed"):
		return
	await _go(day.player,Vector2(576,200))
	await _go(day.player,Vector2(576,200))
	if not _check(day.prep_panel.visible and day.prep_panel.panel_kind=="shop","enter existing market"):
		return
	await _press(day.prep_panel._action_buttons.rice)
	_key(KEY_ESCAPE)
	_key(KEY_ESCAPE)
	await _go(day.player,Vector2(576,536))
	if not await _until(func(): return get_tree().current_scene is Room,"south entrance transitions to counter"):
		return
	room = get_tree().current_scene
	if not _check(GameState.money==22 and GameState.inventory.rice==5 and GameState.inventory.chili==4,"wallet and supplies persist across perspective change"):
		return
	await _frames(97)
	await _capture("arrival")
	if not await _until(func(): return room.captions.visible,"third arrival triggers cups"):
		return
	await _frames(50)
	await _capture("cups")
	if not _check(room.cast.size()==5 and room.seated==3 and room.bar.spare_cup and room.cast.owner.pose==room.Person.Pose.TURN_AWAY,"three seats, two staff, extra cup, owner turns away"):
		return
	if not _check(room.captions.get_node("Panel").get_global_rect().end.y<=648 and room.captions.get_node("Panel").position.y>=515,"dialogue below faces and inside viewport"):
		return
	await _read()
	await _capture("room")
	if not _check(room.opened and room.heard.cups and not room.captions.visible,"arrivals finish"):
		return
	await _press(room.hud.bag)
	await _capture("pantry")
	if not _check(room.pantry.visible and get_tree().paused,"bag pauses the room"):
		return
	_key(KEY_ESCAPE)
	await _frames(4)
	await _select("mint")
	await _capture("guest")
	await _press(room.hud.chat)
	await _frames(62)
	await _capture("talk")
	if not _check(room.captions.is_playing and room.cast.mint.speaking and room.cast.amber.look==1,"neighbor listens"):
		return
	await _press(room.captions.next_button)
	await _frames(65)
	await _capture("neighbor")
	if not _check(room.cast.amber.speaking and room.cast.mint.look==-1,"neighbor responds"):
		return
	await _read()
	await _select("amber")
	var follow: Array = room.data.after.amber
	if not _check(room.hud.line.text == follow[2 if GameState.language=="en" else 1],"overhearing changes the next greeting"):
		return
	await _press(room.hud.chat)
	await _press(room.captions.next_button)
	await _frames(4)
	if not _check(room.dim.color.a>0,"last train flickers through the lamps"):
		return
	await _read()
	for id in ["mint","amber","violet"]:
		await _select(id)
		await _press(room.hud.action)
		if not _check(room.shift.pending(id),"take order "+id):
			return
	await _press(room.hud.orders_button)
	await _capture("orders")
	await _press(room.hud.orders_button)
	for i in 3:
		var key: String = room.Bar.TOOLS[i]
		var job = room.bar.jobs[key]
		await _press(room.hud.kitchen[key])
		if not await _until(func(): return room.recipes.visible,"walk to "+key):
			return
		await _frames(5)
		if i==0:
			await _capture("recipe")
		await _press(room.recipes.start_button)
		if not _check(not room.recipes.visible and not job.job.is_empty(),"real station job "+key):
			return
		if i==0:
			if not await _until(func(): return job.can_time_heat(),"heat cue"):
				return
			_click(Vector2(room.Bar.CENTERS[i]*3,300))
			await _frames(4)
			if not _check(job.job.timed_well and GameState.inventory.rice==4,"heat control and stock debit"):
				return
			await _capture("heat")
	if not await _until(func(): return room.bar.jobs.values().all(func(station): return not station.ready_meal.is_empty()),"all stations finish"):
		return
	if not _check(room._hit(Vector2(1098,254)) == "pot","finished dish in front of cook accepts clicks"):
		return
	if not _check(room.shift.tray.is_empty(),"pickup required"):
		return
	await _capture("ready")
	for i in 3:
		var id: String = room.Service.PEOPLE[i]
		var key: String = room.Bar.TOOLS[i]
		_click(Vector2(room.Bar.CENTERS[i]*3,302))
		if not await _until(func(): return room.shift.carrying==id,"pickup "+id):
			return
		if i==0:
			await _select("amber")
			await _press(room.hud.action)
			await _frames(60)
			if not _check(room.shift.carrying==id and GameState.money==22,"wrong table retains tray and cash"):
				return
		await _select(id)
		await _press(room.hud.action)
		if not await _until(func(): return room.shift.payments.has(id),"pay "+id):
			return
		await _frames(14)
		if i==0:
			await _capture("served")
	if not _check(room.captions.visible and room._scene=="toast","special guest thanks the former owner"):
		return
	await _press(room.captions.next_button)
	await _frames(40)
	await _capture("toast")
	await _read()
	if not _check(room.cast.owner.position.x==94 and GameState.completed_order_count==3 and GameState.money==22+GameState.daily_income,"owner returns and three payments reconcile"):
		return
	await _select("owner")
	await _press(room.hud.chat)
	if not _check(room.captions.body_label.text == room.data.scenes.after_owner[0][2 if GameState.language=="en" else 1],"a different conversation after the special delivery"):
		return
	await _read()
	if not _check(room.heard.owner,"former owner can talk independently"):
		return
	await _press(room.hud.finish)
	await _capture("summary")
	await _press(room.pause.title_button)
	if is_instance_valid(room) and room.pause.visible and room.pause._confirming_title:
		_click(room.pause.title_button.get_global_rect().get_center())
	if not await _until(func(): return get_tree().current_scene is Menu,"back to menu"):
		return
	if not _check(FileAccess.get_sha256(_checkpoint_path)==original and GameState.load_checkpoint()=="daytime" and GameState.money==333,"previous save is byte-identical and playable"):
		return
	print("COUNTER_PASS ",_assertions)
	_exit(0)
