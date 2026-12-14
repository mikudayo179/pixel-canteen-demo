extends "res://tests/restaurant_smoke.gd"

# Standard opening hours, real movement and ticket handoff. No teleporting,
# changing spawn rates or shortening deadlines. Use --fixed-fps 30 for a fast replay.
var elapsed := 0.0
var peak_tables := 0
var night: Night
var deliberate := false

func _process(delta: float) -> void:
	elapsed += delta
	if is_instance_valid(night):
		peak_tables = maxi(peak_tables, night.guest_manager.active_guests.size())
	if elapsed > 400.0:
		_check(false, "replay exceeded 400 simulation seconds")

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://shift_check_%d.cfg" % Time.get_ticks_usec()
	GameState.checkpoint_path = _checkpoint_path
	for argument: String in OS.get_cmdline_user_args():
		if argument == "--deliberate":
			deliberate = true
		if argument.begins_with("--capture="):
			_capture_dir = argument.trim_prefix("--capture=")
	get_tree().change_scene_to_file("res://main_menu.tscn")
	await get_tree().scene_changed
	var menu := get_tree().current_scene as Menu
	menu.new_game_button.pressed.emit()
	await get_tree().scene_changed
	var day := get_tree().current_scene as Day
	await _walk(day.player, Vector2(430, 324))
	await _walk(day.player, Vector2(430, 430))
	_key(KEY_E)
	await _walk(day.player, Vector2(430, 324))
	await _walk(day.player, Vector2(576, 324))
	await _walk(day.player, Vector2(576, 254))
	_key(KEY_E)
	await _frames(2)
	if not _check(day.market.visible, "enter the market"):
		return
	await _walk(day.player, Vector2(576, 282))
	_key(KEY_E)
	await _frames(2)
	if not _check(day.prep_panel.panel_kind == "shop", "walk to shop"):
		return
	for id in ["seasoning", "seasoning", "rice", "egg"]:
		day.prep_panel._action_buttons[id].pressed.emit()
	_key(KEY_ESCAPE)
	_key(KEY_ESCAPE)
	_key(KEY_M)
	await _frames(3)
	if not _check(day.prep_panel.panel_kind == "menu" and GameState.inventory["seasoning"] == 6, "harvest and purchases"):
		return
	day.prep_panel._action_buttons["veg_rice"].pressed.emit()
	day.prep_panel._action_buttons["mapo_tofu"].pressed.emit()
	_key(KEY_ESCAPE)
	await _walk(day.player, Vector2(576, 530))
	_key(KEY_E)
	await get_tree().scene_changed
	night = get_tree().current_scene as Night
	var open_time := elapsed
	while night.phase != Night.ServicePhase.FINISHED:
		var target: Guest = null
		for guest in night.guest_manager.active_guests:
			if guest.phase == Guest.Phase.WAITING:
				target = guest
				break
		if target == null:
			await _frames(3)
			continue
		if deliberate:
			await _frames(165)
		await _fulfill(target)
		if get_tree() == null:
			return
	var shift_time := elapsed - open_time
	_key(KEY_ENTER)
	await get_tree().scene_changed
	var report := get_tree().current_scene as Summary
	if not _check(report != null and GameState.completed_order_count >= 6 and GameState.daily_failed_orders == 0, "no missed tickets at default pace"):
		return
	if not _check(GameState.completed_order_count == GameState.daily_arrivals and GameState.money == 25 - GameState.daily_cost + GameState.daily_income, "all payments reconcile"):
		return
	await _capture("10-first-shift")
	print("STOCK_VALUE ", GameState.catalog.market_value(GameState.daily_consumed))
	print("SHIFT_METRICS seconds=%.1f guests=%d peak=%d food=%d tips=%d purchases=%d wallet=%d average=%.1f" % [
		shift_time, GameState.daily_arrivals, peak_tables, GameState.daily_income - GameState.daily_tips,
		GameState.daily_tips, GameState.daily_cost, GameState.money,
		float(GameState.daily_satisfaction_total) / GameState.completed_order_count])
	report.restart_button.pressed.emit()
	await get_tree().scene_changed
	if not _check(GameState.day_number == 2 and get_tree().current_scene is Day, "next morning"):
		return
	if GameState._audio.playing:
		await GameState._audio.finished
	print("FIRST_SHIFT_PASS")
	_exit(0)

func _fulfill(guest: Guest) -> void:
	var seat := guest.position - Vector2(54, 0)
	var player := night.player
	await _walk(player, Vector2(600, player.position.y))
	await _walk(player, Vector2(600, seat.y))
	await _walk(player, seat)
	_key(KEY_E)
	await _frames(2)
	if not _check(guest.phase == Guest.Phase.ORDERED, "accept " + guest.order.customer_id):
		return
	var id := guest.order.recipe_id
	var recipe: Dictionary = GameState.catalog.recipes[id]
	var tool = night.stations[recipe.station]
	var point: Vector2 = tool.position + Vector2(76, 0)
	await _walk(player, Vector2(600, seat.y))
	var aisle := Vector2(600, clampf(point.y, 226, 408))
	var corner := Vector2(point.x, aisle.y)
	await _walk(player, aisle)
	await _walk(player, corner)
	await _walk(player, point)
	_key(KEY_E)
	await _frames(2)
	var panel = night.recipe_panel
	if not _check(panel.visible and panel._recipe_ids.has(id), "walk to " + recipe.station):
		return
	var index: int = panel._recipe_ids.find(id)
	panel.recipe_list.select(index)
	panel.recipe_list.item_selected.emit(index)
	if guest.order.customer_id == "D1-G1":
		for i in panel.extra_option.item_count:
			if panel.extra_option.get_item_metadata(i) == "chili":
				panel.extra_option.select(i)
				panel.extra_option.item_selected.emit(i)
				break
		await _capture("07-pairing")
	panel.start_button.pressed.emit()
	if not _check(not panel.visible, "start dish"):
		return
	if not await _until(func() -> bool: return tool.can_time_heat(), "timing cue"):
		return
	_key(KEY_SPACE)
	if guest.order.customer_id == "D1-G1":
		await _capture("08-heat")
	if not await _until(func() -> bool: return not tool.ready_meal.is_empty(), "ready"):
		return
	_key(KEY_E)
	await _walk(player, corner)
	await _walk(player, aisle)
	await _walk(player, Vector2(600, seat.y))
	await _walk(player, seat)
	_key(KEY_E)
	await _frames(3)
	if not _check(guest.order.outcome == "completed", "deliver " + id):
		return
	if guest.order.customer_id == "D1-G1":
		await _capture("09-rating")

func _walk(player: CharacterBody2D, target: Vector2) -> void:
	for frame in 160:
		var offset := target - player.position
		if offset.length() < 4.0:
			break
		var direction: String
		if absf(offset.x) > absf(offset.y):
			direction = "move_right" if offset.x > 0 else "move_left"
		else:
			direction = "move_down" if offset.y > 0 else "move_up"
		Input.action_press(direction)
		await get_tree().process_frame
		Input.action_release(direction)
	if player.position.distance_to(target) >= 6.0:
		_check(false, "blocked from %s to %s" % [player.position, target])
