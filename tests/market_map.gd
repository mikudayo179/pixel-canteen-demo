extends "res://tests/street_people.gd"

const MarketArt = preload("res://assets/maps/district/market_layer.gd")
const ENTRY := Vector2(576,326)
const STREET := Vector2(576,274)

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://market_map_%d.cfg" % Time.get_ticks_usec()
	GameState.checkpoint_path = _checkpoint_path
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg=="--en":GameState.set_language("en")
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
	await _open_day()
	# Make J available upstairs. One remaining bag tests a genuine sale to zero.
	GameState.story.run.tasks.serial = GameState.story.tuesday.quest.duplicate()
	for event in ["bar_handover","SC-1-02","serial_unlocked","serial_met"]:
		GameState.mark_story_event_seen(event)
	GameState.market_stock.rice = 1
	GameState.enter_stage()
	await get_tree().scene_changed
	day = get_tree().current_scene
	await _frames(16)
	if not _check(day.story_button.visible,"story available above"):return
	var start := GameState.minute
	await _go(day.player,day.merchant.position)
	if not _check(day.market.visible and day.player.position==ENTRY and not day.story_button.visible,"arrive from street"):return
	var seller = day.market.actor
	if not await _until(func():return seller.track.name=="greet_down" and seller.track.index==3,"greeting"):return
	if not _capture_dir.is_empty():
		seller.set_process(false)
		day.get_node("HUD").hide()
		day.market.get_node("Captions").hide()
		seller.modulate.a = 0
		day.player.hide()
		await _capture("01-hall")
		seller.modulate.a = 1
		day.player.show()
		await _capture("02-no-labels")
		day.market.get_node("Captions").show()
		day.get_node("HUD").show()
		await _capture("03-greet")
		seller.set_process(true)
	await _frames(32)
	if not _check(seller.track.name=="idle_down" and not day.neighbor.is_visible_in_tree(),"only the vendor"):return
	_key(KEY_J)
	await _frames(4)
	if not _check(get_tree().current_scene==day and day.market.visible,"J disabled below"):return
	if not _geometry():return
	day.player.position = Vector2(576,448)
	await _frames(3)
	var captions := day.market.get_node("Captions")
	if not _check(captions.at_exit and day.player.interaction_hint.text==tr("[E] 返回街区"),"single exit prompt"):return
	day.player.position = ENTRY
	await _frames(3)
	if not _check(not captions.at_exit,"restore exit sign when leaving"):return
	await _go(day.player,day.vendor.position)
	if not _check(day.prep_panel.visible and day.prep_panel.panel_kind=="shop" and day.player.position.y>252 and absf(day.player.position.x-576)<10,"mat to shop"):return
	await _capture("04-shop")
	var money := GameState.money
	_key(KEY_ESCAPE)
	await _frames(4)
	if not _check(seller.track.name=="idle_down" and GameState.money==money and not day.market._purchased,"browsing without purchase"):return
	await _capture("05-browse")
	_key(KEY_E)
	await _frames(5)
	await _press(day.prep_panel._action_buttons.rice)
	if not _check(GameState.market_stock.rice==0 and GameState.inventory.rice==1 and seller.track.name=="idle_down","purchase last bag, handoff waits"):return
	_key(KEY_ESCAPE)
	if not await _until(func():return seller.track.name=="pack_down" and seller.track.index==3,"handoff"):return
	await _capture("06-parcel")
	await _frames(30)
	if not _check(seller.track.name=="idle_down" and not day.market._purchased,"counter clear"):return
	await _go(day.player,day.exit_gate.position)
	await _frames(24)
	if not _check(day.player.position==STREET and day.story_button.visible and GameState.minute==start+25,"return and costs"):return
	await _capture("07-street")
	await _go(day.player,day.merchant.position)
	await _frames(46)
	if not _check(day.player.position==ENTRY and GameState.market_stock.rice==0,"stock persists across stairs"):return
	await _capture("08-reentry")
	for x in [294,858]:
		for y in [226,310,392]:
			await _go(day.player,Vector2(x,y))
			if not _check(not day.prep_panel.visible and not Rect2(x-50,185,100,250).has_point(day.player.position),"display only %d %d"%[x,y]):return
	await _go(day.player,ENTRY)
	await _go(day.player,day.vendor.position)
	if not _check(day.prep_panel.visible and day.prep_panel._action_buttons.rice.disabled and day.prep_panel._action_buttons.rice.text.contains(tr("售罄")),"sold out in panel"):return
	await _capture("09-sold")
	_key(KEY_ESCAPE)
	await _frames(6)
	if not _check(seller.track.name=="idle_down","no repeated parcel"):return
	day = await _reload_at_title()
	if not _check(day and day.market.visible and GameState.market_stock.rice==0 and not day.market._purchased,"reload sold stock"):return
	# Recreate a pre-fix save in the gap between the counter and back wall.
	day.player.position = Vector2(576,128)
	if not day._save():return
	day = await _reload_at_title()
	if not _check(day and day.market.visible and day.player.position==ENTRY and GameState.market_stock.rice==0,"resume clear of awning"):return
	await _go(day.player,Vector2(400,156))
	if not _check(day.player.position.x<430,"left aisle accessible"):return
	await _go(day.player,Vector2(576,124))
	if not _check(day.prep_panel.visible and day.player.position.y>252,"approach sign from in front"):return
	_key(KEY_ESCAPE)
	await _frames(5)
	await _capture("10-awning")
	if not _capture_dir.is_empty() and not await _export_layers():return
	print("MARKET_MAP_PASS ",_assertions," ",GameState.language)
	_exit(0)

func _geometry() -> bool:
	for row in [["Fixtures/Produce",294,310,100,250],["Fixtures/Catch",858,310,100,250],["Seller/Counter",576,200,256,104]]:
		var shape: CollisionShape2D = day.market.get_node(row[0])
		if not _check(shape.global_position==Vector2(row[1],row[2]) and shape.shape.size==Vector2(row[3],row[4]),row[0]):return false
	if not _check(day.market.get_node("Stall").get_index()<day.vendor.get_index() and day.vendor.get_index()<day.market.get_node("Front").get_index(),"counter depth"):return false
	return _check(day.exit_gate.position==Vector2(576,480),"south stairs")

func _export_layers() -> bool:
	var dest := _capture_dir.path_join("layers")
	DirAccess.make_dir_recursive_absolute(dest)
	var vp := SubViewport.new()
	vp.size = Vector2i(1152,648)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	for id in day.market.LAYERS:
		var part := MarketArt.new(id)
		vp.add_child(part)
		await RenderingServer.frame_post_draw
		var frame := vp.get_texture().get_image()
		var rect := frame.get_used_rect()
		if not _check(rect.has_area() and rect.position.y>=64 and rect.end.y<=584 and frame.save_png(dest.path_join(id+".png"))==OK,id):return false
		if id=="Front" and not _check(rect.position.y>=218,"hands clear"):return false
		part.hide()
	vp.queue_free()
	return true
