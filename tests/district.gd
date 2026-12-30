extends "res://tests/street_people.gd"

const District = preload("res://counter/block.gd")
const Art = preload("res://assets/maps/district/district_art.gd")
const NORTH := Rect2(505,108,142,123)
const SOUTH := Rect2(504,504,144,62)
const SPAWN := Vector2(576,274)
const SLOTS := [206,318,430,718,830,942]

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://district_%d.cfg" % Time.get_ticks_usec()
	GameState.checkpoint_path = _checkpoint_path
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg=="--en":GameState.set_language("en")
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
	await _open_day()
	if not _check(day.player.position==Vector2(576,324) and day.neighbor.position==Vector2(403,327),"fresh scene and neighbor"):return
	if not _capture_dir.is_empty():
		await _proofs()
		if not await _layers():return
	if not await _clearance():return
	if not await _routes():return
	if not await _harvest():return
	if not await _meeting():return
	print("DISTRICT_PASS ",_assertions," ",GameState.language)
	_exit(0)

func _proofs() -> void:
	var hidden := []
	for node in day.get_node("Map").find_children("*","Label",true,false)+[day.neighbor,day.player,day.get_node("HUD")]:
		if node.visible:
			node.hide()
			hidden.append(node)
	await _capture("01-street")
	var marks := Node2D.new()
	day.add_child(marks)
	marks.draw.connect(func():
		for rect in [NORTH,District.STAIR_SIGN,SOUTH,Rect2(373,273,60,78)]:
			marks.draw_rect(rect,Color("ffe499"),false,2)
		for key in District.SITES:
			var site: Array = District.SITES[key]
			marks.draw_rect(site[0],Color("fff3d0"),false,2)
			marks.draw_circle(site[1],5,Color("ff986b"))
		for x in SLOTS:
			marks.draw_rect(Rect2(x-40,200,80,74),Color("adf5df"),false,2)
		for point in [SPAWN,day.neighbor.position,day.merchant.position,day.canteen_entrance.position]:
			marks.draw_circle(point,6,Color("ff986b"))
	)
	await _capture("02-targets")
	marks.hide()
	marks.queue_free()
	day.player.show()
	day.neighbor.show()
	var start := day.player.position
	# At the return point the north stair hint would give away the direction.
	day.set_process(false)
	day.player.set_interaction_hint("")
	day.player.position = SPAWN
	await _capture("03-wayfinding")
	day.player.position = start
	day.set_process(true)
	for node in hidden:node.show()
	await _capture("04-hud")

func _layers() -> bool:
	var dest := _capture_dir.path_join("layers")
	DirAccess.make_dir_recursive_absolute(dest)
	var vp := SubViewport.new()
	vp.size = Vector2i(384,216)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var parts := {"Paving":preload("res://assets/maps/district/sites.gd").new()}
	for id in ["Shadows","Home","Transit","Stairs","Repair","Clinic","Diner"]:
		parts[id] = Art.new(id)
	for spot in day.collection_spots.get_children():
		var id: String = spot.get_meta("ingredient_id")
		for full in [false,true]:
			var slot := Art.new("Tray",id)
			slot.position = (spot.position/3.0).round()
			if full:slot.add_child(Art.new("Goods",id))
			parts[id+("-full" if full else "-empty")] = slot
	for id in parts:
		var part = parts[id]
		vp.add_child(part)
		await RenderingServer.frame_post_draw
		var frame := vp.get_texture().get_image()
		if not _check(frame.get_used_rect().has_area() and frame.save_png(dest.path_join(id+".png"))==OK,"layer "+id):return false
		part.hide()
	vp.queue_free()
	return true

func _clearance() -> bool:
	var actor := day.player
	var start := actor.position
	_click(Vector2(310,324))
	var passed := false
	for tick in 100:
		await _frames(1)
		var offset := (actor.position-day.neighbor.position).abs()
		if offset.x<22 and offset.y<26:return _check(false,"walked through neighbor")
		if offset.x<4 and not passed:
			passed = true
			if not _check(day.neighbor._marker_blocked,"marker clear of passing face"):return false
			await _capture("14-passing")
		if not actor.walking():break
	if not _check(passed and actor.position.x<320,"crossing remains open"):return false
	Input.action_press("move_up")
	await _frames(24)
	Input.action_release("move_up")
	await _frames(2)
	if not _check(actor.position.y>=291 and actor.position.y<300,"keyboard stops at rack"):return false
	for point in [Vector2(318,228),Vector2(830,228),day.neighbor.position,day.canteen_entrance.position]:
		var free := actor._navigation.restore_position(point,SPAWN)
		if not _check(point!=free and actor._navigation.restore_position(free,SPAWN)==free,"restore outside fixture "+str(point)):return false
	for tray in [Vector2(312,149),Vector2(838,149)]:
		actor.position = tray
		var spot := day._find_nearest_spot()
		if not _check(spot!=null and day._get_interaction_hint().contains(tr(day._ingredient_at(spot).name)),"tray wins over north door "+str(tray)):return false
	actor.position = Vector2(318,228)
	if not day._save():return false
	day = await _reload_at_title() as Street
	if not _check(day and day.player.position.distance_to(Vector2(318,228))<=day.collect_distance
			and not District.RACKS[0].has_point(day.player.position),"loaded on pavement beside tray"):return false
	day.player.walk_to(Vector2(576,128))
	if not await _until(func():return not day.player.walking(),"cross above stairs"):return false
	var foot := day.player.position
	if not _check(absf(foot.x-576)<1 and foot.y-18>=District.STAIR_SIGN.end.y and foot.y+18<159,"between sign and stair"):return false
	await _capture("15-crossing")
	await _go(day.player,District.STAIR_SIGN.get_center())
	if not _check(day.market.visible,"sign goes to market"):return false
	await _frames(20)
	await _go(day.player,day.exit_gate.position)
	await _frames(20)
	day.player.position = start
	return true

func _routes() -> bool:
	var start := GameState.minute
	await _go(day.player,NORTH.get_center())
	if not _check(day.market.visible and GameState.minute==start+10,"click stairs"):return false
	await _frames(20)
	await _go(day.player,day.exit_gate.position)
	await _frames(20)
	if not _check(day.player.position==SPAWN and GameState.minute==start+20 and not day.market.visible,"return to crossing"):return false
	await _capture("05-market-return")
	for key in ["home","transit","repair","clinic"]:
		await _go(day.player,District.SITES[key][0].get_center())
		if not _check(day.choice.visible and day.choice.title.text==tr(District.SITES[key][2]),"walk "+key):return false
		_key(KEY_ESCAPE)
		await _frames(3)
		await _capture("06-"+key)
		_key(KEY_E)
		await _frames(3)
		if not _check(day.choice.visible and day.choice.title.text==tr(District.SITES[key][2]),"interact "+key):return false
		if key=="home":
			var foot := day.player.position
			await _press(day.choice.buttons.home)
			await _frames(20)
			var apt = get_tree().current_scene
			if not _check(apt is Home,"inside apartment"):return false
			apt._leave_home()
			await _frames(21)
			day = get_tree().current_scene
			if not _check(day.player.position==foot and foot.y+18<168,"home return on paving"):return false
			await _capture("07-home-return")
		else:
			_key(KEY_ESCAPE)
			await _frames(3)
	return _check(GameState.minute==start+20 and GameState.current_map=="street","walking costs no time, transit stays closed")

func _harvest() -> bool:
	for i in [0,3,1,4,2,5]:
		var point := Vector2(SLOTS[i],228)
		if not _check(day.collection_spots.get_children().any(func(spot):return spot.position==point),"original spot "+str(i)):return false
		# Independent full stamina for every interaction.
		day.stamina = day.max_stamina
		await _go(day.player,point)
		if not _check(point in GameState.harvested and day.collection_spots.get_child_count()==6-GameState.harvested.size(),"harvest "+str(i)):return false
		for rack in District.RACKS:
			if not _check(not rack.has_point(day.player.position),"harvest from aisle"):return false
		if i==3:
			await _capture("08-partial")
			var pos := day.player.position
			day = await _reload_at_title()
			if not _check(day and day.player.position==pos and day.collection_spots.get_child_count()==4,"resume with two empty slots"):return false
			await _capture("09-resume")
	await _go(day.player,SPAWN)
	await _capture("10-empty")
	return _check(day.get_node("Map/Block").get_child_count()==13,"all six empty trays retained")

func _meeting() -> bool:
	GameState.start_edition()
	GameState.advance_day()
	GameState.story.morning_home = false
	GameState.story.run.tasks.serial = GameState.story.tuesday.quest.duplicate()
	for event in ["prologue","bar_handover","SC-1-02","tuesday_end","serial_unlocked"]:
		GameState.mark_story_event_seen(event)
	GameState.player_position = Vector2(274,122)
	GameState.saving_enabled = true
	GameState.enter_stage()
	await get_tree().scene_changed
	await _frames(20)
	day = get_tree().current_scene
	if not _check(day.player.position==Vector2(274,122) and GameState.story.visit_pending(),"Wednesday old coordinate"):return false
	await _capture("11-wednesday")
	for lamp in [Vector2(488,522),Vector2(660,522)]:
		await _go(day.player,lamp)
		if not _check(day.choice.visible and day.choice.buttons.has("wait_for_lin"),"lamp opens appointment"):return false
		if not _check(day.choice.panel.get_global_rect().end.y<day.player.position.y-18,"doorstep visible"):return false
		var before := day.player.position
		_key(KEY_ESCAPE)
		await _frames(3)
		if not _check(not day.choice.visible and day.choice.position.y==0 and day.player.position==before,"cancel restores choice layout and position"):return false
	await _go(day.player,SOUTH.get_center())
	if not _check(day.choice.visible and day.choice.buttons.has("wait_for_lin"),"no side quest needed"):return false
	var doorstep := day.player.position
	if not _check(doorstep.y+18<495,"feet on pavement above awning"):return false
	if not _check(day.get_node("Map/CanteenEntrance/EntranceLabel").text==tr("见林澄") and day.choice.text.text.contains(tr("继续备货")),"door identifies appointment and cancel"):return false
	await _capture("12-meeting")
	await _press(day.choice.buttons.wait_for_lin)
	await _frames(25)
	var scene = get_tree().current_scene
	if not _check(scene.scene_file_path=="res://counter/mainline.tscn" and scene.flow.state.id=="noodles","straight to noodles"):return false
	scene._street()
	await _frames(24)
	day = get_tree().current_scene
	if not _check(day and day.story_button.visible and not GameState.story.visit_pending(),"street after meeting"):return false
	if not _check(day.player.position==doorstep and day._is_near(day.canteen_entrance,day.return_distance),"arrive back at the diner, not the morning spawn"):return false
	if not _check(day.get_node("Map/CanteenEntrance/EntranceLabel").text==tr("进店"),"regular service now"):return false
	await _capture("13-business")
	_key(KEY_J)
	await _frames(24)
	if not _check(get_tree().current_scene.scene_file_path=="res://counter/mainline.tscn","J continues"):return false
	get_tree().current_scene._street()
	await _frames(24)
	day = get_tree().current_scene
	if not _check(day.player.position==doorstep and GameState.minute==650,"J round trip holds position and time"):return false
	_click(SOUTH.get_center())
	return await _until(func():return get_tree().current_scene is Room,"same entrance opens for business")
