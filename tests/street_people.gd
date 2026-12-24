extends "res://tests/counter_story.gd"

# Day two in the playable edition. Exercise both overlays and the actual buttons.
var day: Street
var frames := ""
var take := ""
var tick := 0
var window := Rect2i()

func _record() -> void:
	if take.is_empty():
		return
	var frame := get_viewport().get_texture().get_image().get_region(window)
	if frame.save_png(frames.path_join("%s-%03d.png" % [take,tick])) != OK:
		push_error("Cannot write "+take)
	tick += 1

func _film(label: String, stall := false) -> void:
	tick = 0
	take = label
	window = Rect2i(504,118,144,144) if stall else Rect2i(350,252,144,144)

func _open_day() -> void:
	GameState.start_edition("陆闻")
	GameState.mark_story_event_seen("prologue")
	GameState.mark_story_event_seen("tuesday_end")
	GameState.day_number = 2
	GameState.reset_day()
	GameState.inventory.rice = 0
	GameState.saving_enabled = true
	GameState.enter_stage()
	await get_tree().scene_changed
	day = get_tree().current_scene as Street
	await _frames(18)

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://street_people_%d.cfg" % Time.get_ticks_usec()
	GameState.checkpoint_path = _checkpoint_path
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg == "--en": GameState.set_language("en")
		if arg.begins_with("--capture="): _capture_dir = arg.trim_prefix("--capture=")
		if arg.begins_with("--steps="): frames = arg.trim_prefix("--steps=")
	if not frames.is_empty():
		DirAccess.make_dir_recursive_absolute(frames)
		RenderingServer.frame_post_draw.connect(_record)
	await _open_day()
	if not _check(day.scene_file_path=="res://counter/block.tscn" and day.neighbor.wants_rice(),"day two and quest marker"): return
	await _capture("street-idle")
	_film("wave")
	_click(day.neighbor.position)
	if not await _until(func():return day.neighbor.track.name=="wave_down" and day.neighbor.track.index==2,"wave on approach"): return
	await _capture("street-wave")
	if not await _until(func():return day.choice.visible,"offer opens"): return
	if not await _until(func():return day.neighbor.track.name=="talk_down","finish wave before dialogue gesture"): return
	await _capture("street-offer")
	await _frames(38)
	take = ""
	_key(KEY_ESCAPE)
	await _frames(3)
	if not _check(day.neighbor.track.name=="idle_down" and GameState.requests.rice_run=="unaccepted","dismiss without accepting"): return
	_key(KEY_E)
	await _frames(4)
	await _press(day.choice.buttons.accepted)
	if not _check(not day.neighbor.wants_rice() and GameState.requests.rice_run=="accepted","accept without giving rice"): return
	await _go(day.player,day.merchant.position)
	var seller = day.market.actor
	if not _check(day.market.visible and seller.track.name=="greet_down","greet on market entry"): return
	await _frames(10)
	_film("greet",true)
	if not await _until(func():return seller.track.index==3 and seller.track.name=="greet_down","hand visible after entrance fade"): return
	await _capture("market-greet")
	await _frames(22)
	take = ""
	if not _check(seller.track.name=="idle_down" and not day.neighbor.is_visible_in_tree(),"one greeting and no hidden neighbor"): return
	await _go(day.player,day.vendor.position)
	if not _check(day.prep_panel.panel_kind=="shop","shop opened"): return
	var money := GameState.money
	_key(KEY_ESCAPE)
	await _frames(3)
	if not _check(seller.track.name=="idle_down" and GameState.money==money,"browsing gives no parcel"): return
	await _go(day.player,day.exit_gate.position)
	await _go(day.player,day.neighbor.position)
	await _press(day.choice.buttons.completed)
	if not _check(day.neighbor.wants_rice() and day.neighbor.track.name=="idle_down" and GameState.money==money,"missing rice keeps marker and empty hands"): return
	await _go(day.player,day.merchant.position)
	await _go(day.player,day.vendor.position)
	var price := int(GameState.catalog.ingredients.rice.buy_price)
	var stock: int = GameState.market_stock.rice
	var time := GameState.minute
	for n in 2:
		await _press(day.prep_panel._action_buttons.rice)
	if not _check(GameState.money==money-2*price and GameState.market_stock.rice==stock-2 and GameState.minute==time+10 and GameState.inventory.rice==2,"two purchases at original cost and time"): return
	if not _check(seller.track.name!="pack_down","no handoff behind panel"): return
	_key(KEY_B)
	await _frames(5)
	if not _check(day.prep_panel.panel_kind=="bag" and seller.track.name!="pack_down","bag shortcut keeps handoff queued"): return
	_key(KEY_ESCAPE)
	_film("pack",true)
	if not await _until(func():return seller.track.name=="pack_down" and seller.track.index==3,"single handoff after overlay closes"): return
	if not _check(day.player.interaction_hint.position.y>0,"shop hint below counter"): return
	await _capture("market-parcel")
	await _frames(26)
	take = ""
	if not _check(seller.track.name=="idle_down","empty counter restored"): return
	await _go(day.player,day.exit_gate.position)
	if not _check(not seller.is_visible_in_tree() and day.neighbor.wants_rice(),"return to street with marker"): return
	await _go(day.player,day.neighbor.position)
	await _frames(6)
	_film("receive")
	await _press(day.choice.buttons.completed)
	if not await _until(func():return day.neighbor.track.name=="receive_down" and day.neighbor.track.index==3,"rice held after successful handoff"): return
	if not _check(day.player.interaction_hint.get_global_rect().get_center().x>day.player.position.x,"talk hint away from crops"): return
	await _capture("street-rice")
	if not _check(not day.neighbor.wants_rice() and GameState.money==money-2*price+5 and GameState.inventory.rice==1,"single reward and rice cost"): return
	await _frames(26)
	take = ""
	if not _check(day.neighbor.track.name=="idle_down" and not GameState.respond("rice_run","completed"),"empty hands and no duplicate reward"): return
	day = await _reload_at_title() as Street
	if not _check(day.neighbor.track.name=="idle_down" and GameState.requests.rice_run=="completed" and not day.neighbor.wants_rice(),"reload without replaying handoff"): return
	await _open_day()
	await _go(day.player,day.neighbor.position)
	await _press(day.choice.buttons.refused)
	await _frames(28)
	if not _check(day.neighbor.track.name=="idle_down" and GameState.requests.rice_run=="refused" and not day.neighbor.wants_rice(),"refusal without props"): return
	print("STREET_PEOPLE_PASS ",_assertions," ",GameState.language)
	_exit(0)
