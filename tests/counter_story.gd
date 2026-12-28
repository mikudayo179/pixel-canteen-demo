extends "res://tests/pointer_shift.gd"

const Home = preload("res://home/home.gd")
const Street = preload("res://counter/street.gd")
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
	var resume := false
	var keep := false
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--slot="):
			var token := argument.trim_prefix("--slot=")
			if token.is_valid_identifier():
				_checkpoint_path = "user://bar_story_replay_" + token + ".cfg"
				GameState.checkpoint_path = _checkpoint_path
				keep = true
		if argument=="--resume":
			resume = true
		if argument.begins_with("--capture="):
			_capture_dir = argument.trim_prefix("--capture=")
		if argument == "--zh":
			GameState.set_language("zh")
	get_tree().change_scene_to_file("res://main_menu.tscn")
	await get_tree().scene_changed
	await _frames(5)
	var menu := get_tree().current_scene as Menu
	await _capture("menu")
	if resume:
		await _resume_game(menu)
		return
	if not _check(menu.continue_button.visible and menu.continue_button.disabled and ProjectSettings.get_setting("application/config/name")=="The Diner Between Floors","diner title, no prior save"):
		return
	if not _check(_check_compatibility(), "V3 defaults, unreadable shift guard, refused task and reset"):
		return
	await _press(menu.content.get_node("SettingsButton"))
	await _capture("settings")
	var music: HSlider = menu.settings.get_node("Volume/music")
	music.value = 33
	if not _check(menu.settings.visible and is_equal_approx(GameState.sound.music,0.33),"settings change audio"):
		return
	await _press(menu.settings.get_node("Done"))
	# Retain the previous unstructured run for compatibility checks. New game is covered in chapter.gd.
	GameState.start_new_game()
	GameState.saving_enabled = true
	GameState.enter_stage()
	await get_tree().scene_changed
	var day := get_tree().current_scene as Street
	await _frames(6)
	await _capture("street")
	if not _check(GameState.saving_enabled and day != null and GameState.money == 25 and GameState.day_number==1 and GameState.phase=="DAY","new game day one"):
		return
	var origin := day.player.position
	Input.action_press("move_right")
	await _frames(9)
	Input.action_release("move_right")
	await _frames(3)
	if not _check(day.player.position.x > origin.x and GameState.minute==480,"keyboard motion and stable clock"):
		return
	await _go(day.player,Vector2(403,327))
	await _capture("neighbor_request")
	if not _check(day.choice.visible and GameState.requests.rice_run=="unaccepted","neighbor offers a request"):
		return
	await _press(day.choice.buttons.accepted)
	if not _check(GameState.requests.rice_run=="accepted","accept request"):
		return
	await _go(day.player,Vector2(318,228))
	if not _check(day.stamina < 8 and GameState.inventory.chili == 4,"collect from grow bed"):
		return
	var energy := day.stamina
	await _go(day.player,Vector2(576,200))
	await _capture("market")
	if not _check(GameState.current_map=="underground" and GameState.requests.rice_run=="in_progress" and GameState.inventory.chili==4 and day.stamina==energy,"market keeps inventory, task and stamina"):
		return
	await _go(day.player,Vector2(576,200))
	if not _check(day.prep_panel.visible and day.prep_panel.panel_kind=="shop","enter existing market"):
		return
	await _press(day.prep_panel._action_buttons.rice)
	_key(KEY_ESCAPE)
	await _frames(5)
	day = await _reload_at_title() as Street
	if not _check(day.market.visible and day.stamina==energy and day.collection_spots.get_child_count()==11 and GameState.market_stock.rice==11 and GameState.money==22 and GameState.requests.rice_run=="in_progress","continue restores underground, picked plots, purchase, errand"):
		return
	await _go(day.player,Vector2(576,480))
	await _go(day.player,Vector2(403,327))
	await _press(day.choice.buttons.completed)
	if not _check(GameState.requests.rice_run=="completed" and GameState.money==27 and GameState.inventory.rice==4 and not GameState.respond("rice_run","completed"),"handover once, cash and rice reconcile"):
		return
	await _go(day.player,Vector2(576,536))
	if not await _until(func(): return get_tree().current_scene is Room,"south entrance transitions to counter"):
		return
	room = get_tree().current_scene
	if not _check(GameState.money==27 and GameState.inventory.rice==4 and GameState.inventory.chili==4,"wallet and supplies persist across perspective change"):
		return
	await _frames(97)
	await _capture("arrival")
	if not await _until(func(): return room.captions.visible,"third arrival triggers cups"):
		return
	await _frames(50)
	await _capture("cups")
	if not _check(room.cast.size()==5 and room.seated==3 and room.bar.spare_cup and room.cast.owner.pose==room.Person.Pose.TURN_AWAY,"three seats, two staff, extra cup, owner turns away"):
		return
	if not _check(room.captions.reader.band.get_global_rect().end.y<=648 and room.captions.reader.band.position.y>=478 and room.cast.values().all(func(person):return person.position.y*3+120 < room.captions.reader.band.position.y),"dialogue below faces and inside viewport"):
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
			if not _check(job.job.timed_well and GameState.inventory.rice==3,"heat control and stock debit"):
				return
			await _capture("heat")
			room = await _reload_at_title() as Room
			if not _check(room.bar.jobs.wok.job.timed_well and GameState.inventory.rice==3 and room.shift.tickets().size()==3 and GameState.daily_arrivals==3, "reload cooking job, timing and pending orders"):
				return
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
			room = await _reload_at_title() as Room
			if not _check(room.shift.carrying=="mint" and not room.bar.jobs.pot.ready_meal.is_empty() and room.seated==3,"tray and ready pots restored"):
				return
			await _select("amber")
			await _press(room.hud.action)
			await _frames(60)
			if not _check(room.shift.carrying==id and GameState.money==27,"wrong table retains tray and cash"):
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
	if not _check(room.cast.owner.position.x==94 and GameState.completed_order_count==3 and GameState.money==27+GameState.daily_income,"owner returns and three payments reconcile"):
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
	if not await _until(func(): return get_tree().current_scene is Home,"close up goes home"):
		return
	var home := get_tree().current_scene as Home
	await _frames(12)
	await _capture("home")
	var wallet := GameState.money
	var income := GameState.daily_income
	if not _check(GameState.phase=="HOME" and GameState.minute==1380 and GameState.day_number==1 and GameState.recorded_days==1,"day one ends only on sleep"):
		return
	_click(Vector2(951,292))
	if not await _until(func(): return home.terminal.visible,"computer opens"):
		return
	await _capture("inbox")
	if not _check(home.receipt.text.contains("$%d" % income) and GameState.has_seen_story_event("home_mail_1"),"computer has the real ledger"):
		return
	_key(KEY_ESCAPE)
	await _frames(4)
	_click(Vector2(424,353))
	if not await _until(func(): return home.choice.visible,"inspect personal radio"):
		return
	await _capture("radio")
	_key(KEY_ESCAPE)
	await _frames(3)
	home = await _reload_at_title() as Home
	if not _check(home.room.station and GameState.money==wallet and GameState.completed_order_count==3 and GameState.daily_income==income and GameState.phase=="HOME","home restore with object flag and ledger"):
		return
	_click(Vector2(240,393))
	if not await _until(func(): return home.choice.buttons.has("sleep"),"bed offers sleep"):
		return
	await _capture("bed")
	await _press(home.choice.buttons.later)
	if not _check(GameState.day_number==1 and not home.choice.visible,"cancel sleep keeps the date"):
		return
	_key(KEY_E)
	await _frames(4)
	if not _check(home.choice.visible and home.choice.buttons.has("sleep"),"use E near the bed"):
		return
	await _press(home.choice.buttons.sleep)
	if not await _until(func(): return get_tree().current_scene is Street,"wake on street"):
		return
	day = get_tree().current_scene
	await _frames(12)
	if day.letter.visible:
		await _press(day.letter.next_button)
	await _capture("day2")
	if not _check(GameState.day_number==2 and GameState.phase=="DAY" and GameState.current_map=="street" and GameState.money==wallet and GameState.daily_income==0 and GameState.run_total_income==income and day.stamina==8 and day.collection_spots.get_child_count()==12,"morning renews harvest, keeps wallet and totals"):
		return
	await _go(day.player,Vector2(206,228))
	await _go(day.player,Vector2(576,200))
	if not _check(GameState.current_map=="underground" and GameState.inventory.greens==4 and GameState.stamina<8,"saved day two in market"):
		return
	print("COUNTER_PASS ",_assertions,"   day=",GameState.day_number," wallet=",GameState.money," sales=",income," map=",GameState.current_map)
	if keep:
		_checkpoint_path = ""
	_exit(0)

func _reload_at_title() -> Node:
	if get_tree().current_scene is Room:
		await _press(room.hud.finish)
		_click(room.pause.title_button.get_node("../SaveAndExit").get_global_rect().get_center())
	elif get_tree().current_scene is Home:
		var home := get_tree().current_scene as Home
		_click(home.get_node("Header/Exit").get_global_rect().get_center())
	else:
		get_tree().change_scene_to_file("res://main_menu.tscn")
	await get_tree().scene_changed
	await _frames(5)
	var menu := get_tree().current_scene as Menu
	_click(menu.continue_button.get_global_rect().get_center())
	await get_tree().scene_changed
	await _frames(5)
	return get_tree().current_scene

func _resume_game(menu: Menu) -> void:
	if not _check(not menu.continue_button.disabled,"second process finds save on disk"):
		return
	_click(menu.continue_button.get_global_rect().get_center())
	await get_tree().scene_changed
	await _frames(8)
	var day := get_tree().current_scene as Street
	await _capture("restored")
	if not _check(day.market.visible and GameState.day_number==2 and GameState.inventory.greens==4 and day.stamina<8 and day.collection_spots.get_child_count()==11 and GameState.requests.rice_run=="completed","continue finds day 2 market, inventory, task, energy"):
		return
	if not _check(GameState.money==27+GameState.run_total_income and GameState.run_completed_orders==3 and GameState.has_seen_story_event("bar_toast") and GameState.has_seen_story_event("tuned_radio"),"earnings and story flags survived process restart"):
		return
	_key(KEY_ESCAPE)
	await _frames(4)
	await _go(day.player,Vector2(576,536))
	if not await _until(func(): return get_tree().current_scene is Room,"enter second shift"):
		return
	room = get_tree().current_scene
	if not await _until(func(): return room.opened,"already seen arrival doesn't block"):
		return
	var minutes := GameState.minute
	await _frames(100)
	if not _check(GameState.minute==minutes and GameState.daily_arrivals==3 and room.cast.size()==5 and room.shift.accepted.is_empty(),"idle clock, seats, fresh tickets"):
		return
	await _press(room.hud.finish)
	await _press(room.pause.title_button)
	var home := get_tree().current_scene as Home
	await _press(home.links.bed)
	await _frames(40)
	await _press(home.choice.buttons.sleep)
	await _frames(8)
	day = get_tree().current_scene
	if not _check(GameState.day_number==3 and GameState.recorded_days==2 and day.player.controls_enabled,"early close, second sleep"):
		return
	_key(KEY_M)
	await _frames(5)
	for id in ["egg_rice","veg_rice","mushroom_soup","chilled_tofu","grilled_fish"]:
		var option: Button = day.prep_panel._action_buttons[id]
		day.prep_panel._scroll.ensure_control_visible(option)
		await _frames(5)
		await _press(option)
	if not _check(GameState.active_menu == ["chilled_tofu"],"scroll menu to select only chilled tofu"):
		return
	_key(KEY_ESCAPE)
	await _frames(4)
	await _go(day.player,Vector2(576,536))
	if not await _until(func(): return get_tree().current_scene is Room,"enter third shift"):
		return
	room = get_tree().current_scene
	if not await _until(func(): return room.opened,"day three seating"):
		return
	if not _check(room.hud.kitchen.has("prep") and room.bar.jobs.has("prep") and GameState.active_menu.has("chilled_tofu"),"prep counter unlocks with new recipe"):
		return
	await _select("mint")
	await _press(room.hud.action)
	await _press(room.hud.kitchen.prep)
	if not await _until(func(): return room.recipes.visible,"walk to unlocked prep board"):
		return
	await _press(room.recipes.start_button)
	if not await _until(func(): return not room.bar.jobs.prep.ready_meal.is_empty(),"chilled tofu finished"):
		return
	await _capture("cold")
	_click(Vector2(828,307))
	if not await _until(func(): return room.shift.carrying=="mint","cold dish pickup"):
		return
	await _select("mint")
	await _press(room.hud.action)
	if not await _until(func(): return room.shift.payments.has("mint"),"day three meal paid"):
		return
	print("BAR_RESTART_PASS ",_assertions)
	_exit(0)

func _check_compatibility() -> bool:
	# Only use a temporary fixture. Never write to either normal user save.
	var temporary := _checkpoint_path + ".legacy"
	var legacy := ConfigFile.new()
	legacy.set_value("restaurant","version",1)
	legacy.set_value("restaurant","progress",{"day":5,"money":73,"inventory":{"rice":6},
		"relationships":{"light":3},"menu":["egg_rice"],"seen":["thanks_light"]})
	if legacy.save(temporary) != OK:
		return false
	GameState.checkpoint_path = temporary
	var ok := GameState.load_checkpoint()=="daytime" and GameState.day_number==5 and GameState.money==73
	ok = ok and GameState.current_map=="street" and GameState.inventory.rice==6 and GameState.has_seen_story_event("thanks_light")
	ok = ok and GameState.respond("rice_run","refused") and not GameState.respond("rice_run","completed")
	GameState.save_checkpoint("daytime")
	ok = ok and GameState.load_checkpoint()=="daytime" and GameState.requests.rice_run=="refused"
	GameState.begin_service()
	GameState.sitting = {"orders":{}}
	GameState.save_checkpoint("night")
	ok = ok and not GameState.has_checkpoint()
	GameState.start_new_game()
	GameState.saving_enabled = false
	GameState.checkpoint_path = _checkpoint_path
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
	return ok and GameState.requests.rice_run=="unaccepted"
