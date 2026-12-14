extends "res://tests/restaurant_smoke.gd"

# Push viewport events through both the real GUI and the world's unhandled input.
func _click(point: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	get_viewport().push_input(motion, true)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.global_position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		get_viewport().push_input(event, true)

func _go(actor: CharacterBody2D, point: Vector2) -> void:
	_click(point)
	for i in 320:
		await _frames(1)
		if not is_instance_valid(actor) or not actor.walking():
			break
	await _frames(3)

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://pointer_check_%d.cfg" % Time.get_ticks_usec()
	GameState.checkpoint_path = _checkpoint_path
	get_tree().change_scene_to_file("res://main_menu.tscn")
	await get_tree().scene_changed
	await _frames(3)
	var menu := get_tree().current_scene as Menu
	_click(menu.new_game_button.get_global_rect().get_center())
	await get_tree().scene_changed
	var day := get_tree().current_scene as Day
	await _frames(4)
	var actor := day.player
	if not _check(GameState.sound.theme == "day" and GameState.sound.fades.day > 0, "day music fades in"):
		return
	_click(Vector2(872, 322))
	await _frames(5)
	if not _check(actor.walking(), "ground click starts walking"):
		return
	Input.action_press("move_left")
	await _frames(4)
	Input.action_release("move_left")
	if not _check(not actor.walking(), "keyboard overrides route"):
		return
	_click(Vector2(206, 228))
	await _frames(3)
	await _go(actor, Vector2(576, 96))
	print(actor.position, " ", day.status_label.text)
	if not _check(actor.position.distance_to(Vector2(576, 96)) < 20 and day.stamina == 8, "new route detours around the gate without gathering"):
		return
	await _go(actor, Vector2(206, 228))
	if not _check(day.stamina < 8 and GameState.inventory.greens == 4, "click harvests once"):
		return
	_click(day.get_node("HUD/QuickBar/BagButton").get_global_rect().get_center())
	await _frames(5)
	var prep := day.prep_panel
	if not _check(prep.visible and prep.panel_kind == "bag", "bag button opens"):
		return
	_click(prep._bag_slots.fish.get_global_rect().get_center())
	await _frames(3)
	if not _check(prep._detail_title.text == "Fish" and prep._detail_source.text.to_lower().contains("pond"), "fish source on grid selection"):
		return
	var origin := actor.position
	_click(Vector2(950, 480))
	await _frames(10)
	if not _check(actor.position == origin and not actor.walking(), "panel consumes ground clicks"):
		return
	_key(KEY_ESCAPE)
	await _go(actor, Vector2(576, 184))
	if not _check(day.market.visible, "market from garden"):
		return
	await _go(actor, Vector2(576, 200))
	if not _check(prep.visible and prep.panel_kind == "shop", "vendor opens shop"):
		return
	var rice: int = GameState.inventory.rice
	var stock: int = GameState.market_stock.rice
	_click(prep._action_buttons.rice.get_global_rect().get_center())
	await _frames(3)
	if not _check(GameState.inventory.rice == rice + 1 and GameState.market_stock.rice == stock - 1, "rice purchase updates both stocks"):
		return
	_key(KEY_ESCAPE)
	await _go(actor, Vector2(576, 480))
	if not _check(not day.market.visible and day.collection_spots.get_child_count() == 11, "market return retains picked plot"):
		return
	await _go(actor, Vector2(576, 536))
	var night := get_tree().current_scene as Night
	if not _check(night != null, "enter night by click"):
		return
	if not await _until(func() -> bool: return not night.ticket_board.tickets.is_empty(), "first ticket"):
		return
	if not _check(GameState.sound.theme == "night" and GameState.sound.fades.night == 1.0 and GameState.sound.fades.day == 0.0,
			"crossfade completes on night entry"):
		return
	while night.phase != Night.ServicePhase.FINISHED:
		var guest: Guest
		for diner in night.guest_manager.active_guests:
			if diner.phase == Guest.Phase.WAITING:
				guest = diner
				break
		if not guest:
			await _frames(4)
			continue
		if not await _serve_by_click(night, guest):
			return
	if not _check(GameState.completed_order_count == 9 and GameState.daily_failed_orders == 0,
			"all nine diners served by pointer at normal pace"):
		return
	_click(night.finish_button.get_global_rect().get_center())
	await get_tree().scene_changed
	await _frames(3)
	var summary := get_tree().current_scene as Summary
	_click(summary.restart_button.get_global_rect().get_center())
	await get_tree().scene_changed
	day = get_tree().current_scene as Day
	if not _check(GameState.day_number == 2 and day.letter.visible and GameState.market_stock.rice == stock,
			"next morning mail arrives and market restocks"):
		return
	await _frames(4)
	for i in 5:
		if not day.letter.visible:
			break
		_click(day.letter.next_button.get_global_rect().get_center())
		await _frames(3)
	if not _check(day.player.controls_enabled and not day.player.walking(), "dismissed mail without click-through"):
		return
	print("POINTER_SHIFT_PASS ", _assertions)
	_exit(0)

func _serve_by_click(night: Night, guest: Guest) -> bool:
	var actor := night.player
	var click := guest.position
	if GameState.completed_order_count % 2 == 0:
		for index in night.ticket_board.tickets.size():
			if night.ticket_board.tickets[index].seat == guest.seat_index:
				click = night.ticket_board.global_position + night.ticket_board._origin(index) + Vector2(75, 18)
	await _go(actor, click)
	if not _check(guest.phase == Guest.Phase.ORDERED, "accept by ticket or diner click " + guest.order.customer_id):
		return false
	var id := guest.order.recipe_id
	var tool = night.stations[GameState.catalog.recipes[id].station]
	await _go(actor, tool.position)
	var panel := night.recipe_panel
	if not _check(panel.visible and panel._recipe_ids.has(id), "click station opens cookbook"):
		return false
	var index: int = panel._recipe_ids.find(id)
	var rect: Rect2 = panel.recipe_list.get_item_rect(index)
	_click(panel.recipe_list.global_position + rect.get_center())
	await _frames(4)
	_click(panel.start_button.get_global_rect().get_center())
	await _frames(4)
	if not _check(not panel.visible and tool.job.get("recipe_id") == id, "click recipe and start"):
		return false
	if not await _until(func() -> bool: return tool.can_time_heat(), "heat window"):
		return false
	await _go(actor, tool.position)
	if not await _until(func() -> bool: return not tool.ready_meal.is_empty(), "meal ready"):
		return false
	await _go(actor, tool.position)
	if not _check(night.held_meals.size() == 1 and tool.is_idle(), "pick up from stove"):
		return false
	await _go(actor, guest.position + Vector2(0, 47))
	if not _check(guest.order.outcome == "completed" and night.held_meals.is_empty(), "serve by table click"):
		return false
	return true
