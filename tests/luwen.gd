extends "res://tests/counter_story.gd"

# This fixture drives actual scenes; Tuesday cue checks also run on the full saeki route.
var arrivals := 0
var walk_dir := ""
var walk_shot := 0

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://luwen_check_%d.cfg" % Time.get_ticks_usec()
	GameState.checkpoint_path = _checkpoint_path
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			_capture_dir = arg.trim_prefix("--capture=")
		if arg.begins_with("--walk-capture="):
			walk_dir = arg.trim_prefix("--walk-capture=")
	GameState.start_new_game()
	GameState.set_language("zh")
	GameState.saving_enabled = true
	if not _stride_timing(): return
	if not await _street(): return
	if not await _kitchen(): return
	if not await _home(): return
	print("LUWEN_PASS ",_assertions)
	_exit(0)

func _stride_timing() -> bool:
	# Check playback against distance, including short pauses and a loop boundary.
	for view in ["side","home"]:
		var track := preload("res://restaurant/pixel_track.gd").new(view)
		for action: String in track.view.events:
			if not "move_" in action: continue
			for fps: int in [30,60,120]:
				track.select(action,true)
				var count: int = track.clip.cells.size()
				var step := float(track.clip.stride)/count
				var origin := int(track.clip.entry)
				var distance := 0.0
				var visited := {}
				var aligned := true
				for tick in range(fps*2):
					var dx := 0.0 if tick%17==0 else 113.0/fps
					track.select(action)
					track.advance(1.0/fps,dx)
					distance += dx
					var exact := distance/step
					var offset := (track.index-origin+count)%count
					var drift := fposmod(exact-offset,count)
					if drift > 1.00001 and drift < count-0.00001:
						aligned = false
					visited[track.cell] = true
				if not _check(aligned and visited.size()==count,"%s %s stride at %d fps" % [view,action,fps]):return false
	return true

func _street() -> bool:
	GameState.enter_stage()
	await get_tree().scene_changed
	await _frames(5)
	var day := get_tree().current_scene as Street
	var player = day.player
	var sprite: Sprite2D = player.character_sprite
	if not _check(sprite.hframes==4 and sprite.vframes==5 and sprite.scale==Vector2(2,2),"street cell grid and scale"): return false
	for i in 4:
		var key: String = ["move_down","move_up","move_left","move_right"][i]
		Input.action_press(key)
		await _frames(4)
		Input.action_release(key)
		if not _check(sprite.frame>=4 and sprite.frame%4==i,"walk facing %d" % i): return false
		await _frames(2)
		if not _check(sprite.frame==i,"stop facing %d" % i): return false
	var origin: Vector2 = player.position
	Input.action_press("move_right")
	Input.action_press("move_down")
	var directions := {}
	for frame in 4:
		await _frames(1)
		directions[sprite.frame%4] = true
	Input.action_release("move_right")
	Input.action_release("move_down")
	if not _check(player.position.x>origin.x and player.position.y>origin.y and sprite.frame%4 in [0,3],"diagonal movement"): return false
	if not _check(directions.size()==1,"stable facing on a straight diagonal"):return false
	await _frames(3)
	_click(Vector2(680,324))
	await _frames(6)
	if not _check(player.walking() and sprite.frame%4==3 and sprite.frame>=4,"click route drives walk"): return false
	player.controls_enabled = false
	origin = player.position
	Input.action_press("move_up")
	await _frames(5)
	Input.action_release("move_up")
	if not _check(player.position==origin and sprite.frame==3 and not player.walking(),"disabled motion cancels route"): return false
	player.set_interaction_hint("E")
	if not _check(player.interaction_hint.visible and player.interaction_hint.text=="E","interaction label independent"): return false
	player.controls_enabled = true
	return true

func _kitchen() -> bool:
	GameState.mark_story_event_seen("bar_cups")
	GameState.begin_service()
	GameState.enter_stage()
	await get_tree().scene_changed
	room = get_tree().current_scene as Room
	if not await _until(func(): return room.opened,"counter opened"): return false
	var cook := room.cast.cook
	var art := cook.visual
	if not _check(art!=null and room.cast.values().filter(func(p): return p.visual!=null).size()==1,"cook is the only new body"): return false
	room._play("owner")
	await _frames(3)
	if not _check(art.track.name=="talk_left","speaker mouth"): return false
	await _capture("talk")
	await _press(room.captions.next_button)
	if not _check(art.track.name=="listen_left","listener nod"): return false
	await _read()
	for key in ["mint","amber"]:
		await _select(key)
		await _press(room.hud.action)
	await _press(room.hud.kitchen.wok)
	if not await _until(func(): return room.recipes.visible,"at wok"): return false
	if not _check(art.track.name.begins_with("idle"),"recipe panel has no cooking gesture"): return false
	room._start("not_a_recipe","")
	if not _check(room.recipes.visible and art.track.name.begins_with("idle"),"failed start stays idle"): return false
	await _press(room.recipes.start_button)
	if not _check(art.track.name=="cook_start_right","actual start"): return false
	await _capture("start")
	if not await _until(func():return room.bar.jobs.wok.can_time_heat(),"heat window"): return false
	await _press(room.hud.kitchen.wok)
	if not _check(room.bar.jobs.wok.job.timed_well and art.track.name=="heat_right","successful heat"): return false
	await _capture("heat-action")
	if not await _until(func():return not room.bar.jobs.wok.ready_meal.is_empty(),"meal ready"): return false
	if not _check(art.held_meal()=="" and art.track.name.begins_with("idle"),"ready does not pick up"): return false
	await _press(room.hud.kitchen.wok)
	if not _check(art.track.name=="pickup_left" and art.held_meal()=="egg_rice","collection only on success"): return false
	await _capture("pickup")
	await _frames(10)
	if not _check(art.track.name=="carry_idle_left","settle on tray"): return false
	room._close_prompt()
	var clock := art.track.elapsed
	var frame := art.track.cell
	await _frames(22)
	if not _check(get_tree().paused and clock==art.track.elapsed and frame==art.track.cell,"pause freezes pose"): return false
	room._resume()
	await _frames(3)
	if not _check(art.track.elapsed!=clock,"resume advances pose"): return false
	var inventory := GameState.inventory.duplicate()
	var wallet := GameState.money
	var minute := GameState.minute
	room = await _reload_at_title() as Room
	cook = room.cast.cook
	art = cook.visual
	if not _check(art.track.name=="carry_idle_left" and art.held_meal()=="egg_rice" and inventory==GameState.inventory and wallet==GameState.money and minute==GameState.minute,"tray restored without transaction"): return false
	await _capture("resumed")
	room._play("owner")
	await _frames(3)
	art.caption({"expressions":{"player":"解释"}},true)
	await _frames(3)
	if not _check(cook.speaking and art.track.name=="carry_talk_left" and art.held_meal()=="egg_rice","speech keeps tray"): return false
	await _capture("tray-talk")
	art.end_caption()
	await _press(room.captions.next_button)
	if not _check(art.track.name=="carry_listen_left" and art.held_meal()=="egg_rice","reply keeps tray"):return false
	await _read()
	cook.reached.connect(func(): arrivals+=1)
	await _select("amber")
	await _press(room.hud.action)
	if not _check(art.track.name=="carry_walk_left","carrying while walking"): return false
	await _capture("carry")
	if not await _until(func():return arrivals==1,"one arrival for rejected order"):return false
	if not _check(room.shift.orders.amber.wrong_dish_attempts==1 and art.held_meal()=="egg_rice" and art.track.name.begins_with("carry_idle") and wallet==GameState.money,"wrong order retains tray and wallet"):return false
	await _capture("wrong")
	await _select("mint")
	await _press(room.hud.action)
	if not await _until(func():return arrivals==2,"one arrival on delivery"):return false
	var guest := room.cast.mint
	if not _check(art.track.name=="serve_left" and guest.pose==guest.Pose.EAT and art.transferring(guest.get_instance_id()) and room.shift.tray.is_empty(),"single plate during handoff"):return false
	await _frames(4)
	await _capture("serve")
	await _frames(6)
	if not _check(not art.transferring(guest.get_instance_id()) and art.held_meal()=="" and guest.dish=="egg_rice","plate released to diner"):return false
	await _frames(6)
	await _capture("served")
	if not _check(art.track.name=="idle_left" and GameState.completed_order_count==1 and arrivals==2,"paid once, empty hands"):return false
	return true

func _walk_frame() -> void:
	await get_tree().process_frame
	if walk_dir.is_empty():return
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var path := walk_dir.path_join("step-%03d.png" % walk_shot)
	if image.save_png(path)!=OK:
		push_error("Could not write "+path)
	walk_shot += 1

func _walk_home(home: Home) -> bool:
	var art := home.cook.visual
	for i in 6:await _walk_frame()
	for dir in ["left","right","left"]:
		var start := home.cook.position.x
		var length := 84.0 if dir=="left" else 150.0
		var steps := {}
		var distance := 0.0
		Input.action_press("move_"+dir)
		for i in 300:
			await _walk_frame()
			distance = absf(home.cook.position.x-start)
			if art.track.name=="walk_"+dir:
				steps[art.track.cell] = true
			if distance>=length:break
		Input.action_release("move_"+dir)
		for i in 7:await _walk_frame()
		if not _check(distance>=length and steps.size()==16,"full stride on repeated move_to "+dir):return false
		if not _check(art.track.name=="idle_"+dir,"rest after "+dir):return false
	return true

func _home() -> bool:
	GameState.go_home()
	await get_tree().scene_changed
	await _frames(5)
	var home := get_tree().current_scene as Home
	var art := home.cook.visual
	if not await _walk_home(home):return false
	for prop in ["radio","pc"]:
		await _press(home.links[prop])
		if not await _until(func():return home.terminal.visible or home.choice.visible,"arrived at "+prop):return false
		if not _check(art.track.name==("use_pc_right" if prop=="pc" else "inspect_left"),"home interaction "+prop): return false
		await _capture(prop)
		_key(KEY_ESCAPE)
		await _frames(3)
		if not _check(art.track.name.begins_with("idle") and art.activity.is_empty(),"close "+prop): return false
	GameState.start_chapter()
	GameState.stage = "home"
	GameState.enter_stage()
	await get_tree().scene_changed
	home = get_tree().current_scene as Home
	await _frames(15)
	await _press(home.links.photo)
	if not await _until(func():return home.choice.visible,"inspect photo"):return false
	await _capture("photo")
	if not _check(home.cook.visual.track.name=="inspect_photo_left" and home.cook.look==-1,"look up at photo in apartment"):return false
	_key(KEY_ESCAPE)
	await _frames(3)
	return _check(home.cook.visual.track.name=="idle_left" and home.cook.visual.activity.is_empty(),"close photo")
