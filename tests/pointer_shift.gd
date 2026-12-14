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
	actor = night.player
	var guest: Guest = night.guest_manager.seat_assignments[night.ticket_board.tickets[0].seat]
	await _go(actor, night.ticket_board.global_position + Vector2(75, 30))
	if not _check(guest.phase == Guest.Phase.ORDERED, "click ticket to take order"):
		return
	var id := guest.order.recipe_id
	var tool = night.stations[GameState.catalog.recipes[id].station]
	await _go(actor, tool.position)
	var panel := night.recipe_panel
	if not _check(panel.visible and panel._recipe_ids.has(id), "click station opens cookbook"):
		return
	var index: int = panel._recipe_ids.find(id)
	var rect: Rect2 = panel.recipe_list.get_item_rect(index)
	_click(panel.recipe_list.global_position + rect.get_center())
	await _frames(4)
	_click(panel.start_button.get_global_rect().get_center())
	await _frames(4)
	if not _check(not panel.visible and tool.job.get("recipe_id") == id, "click recipe and start"):
		return
	if not await _until(func() -> bool: return tool.can_time_heat(), "heat window"):
		return
	await _go(actor, tool.position)
	if not await _until(func() -> bool: return not tool.ready_meal.is_empty(), "meal ready"):
		return
	await _go(actor, tool.position)
	if not _check(night.held_meals.size() == 1 and tool.is_idle(), "pick up from stove"):
		return
	await _go(actor, guest.position + Vector2(0, 47))
	if not _check(guest.order.outcome == "completed" and night.held_meals.is_empty(), "serve by table click"):
		return
	print("POINTER_SHIFT_PASS ", _assertions)
	_exit(0)
