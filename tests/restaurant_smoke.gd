extends Node

const Day = preload("res://restaurant/shifts/daytime.gd")
const Night = preload("res://restaurant/shifts/nighttime.gd")
const Guest = preload("res://restaurant/guests/dining_guest.gd")
const Menu = preload("res://main_menu.gd")
const Summary = preload("res://restaurant/shifts/day_summary.gd")
const GuestOrder = preload("res://restaurant/guests/guest_order.gd")

var _capture_dir: String = ""
var _assertions := 0
var _checkpoint_path: String

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	# 把测试驱动留在树上，实际场景照常通过 SceneTree 切换。
	get_tree().current_scene = null
	_checkpoint_path = "user://restaurant_smoke_%s.cfg" % str(Time.get_ticks_usec())
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--capture="):
			_capture_dir = argument.trim_prefix("--capture=")
	GameState.checkpoint_path = _checkpoint_path
	GameState.set_language("en")
	if not _test_recipe_logic():
		return
	if not _check(get_tree().change_scene_to_file("res://main_menu.tscn") == OK, "main menu loads"):
		return
	await get_tree().scene_changed
	var menu := get_tree().current_scene as Menu
	if not _check(menu != null and menu.continue_button.disabled, "new isolated run has no prior save"):
		return
	await _capture("00-title")
	menu._switch_language()
	if not _check(tr("炒锅") == "炒锅" and tr("鸡蛋") == "鸡蛋", "Chinese labels remain available"):
		return
	await _capture("00-chinese")
	menu._switch_language()
	if not _check(tr("炒锅") == "Wok" and tr("鸡蛋") == "Egg", "English labels restored"):
		return
	_legacy_start()
	await get_tree().scene_changed
	await _capture("01-preparation")

	for number in range(1, 4):
		if not await _play_day(number):
			return

	var day := get_tree().current_scene as Day
	if not _check(day != null and GameState.day_number == 4, "three full days finished; day four is playable"):
		return
	if not _check(GameState.recorded_days == 3 and GameState.run_completed_orders >= 4, "cumulative statistics cover all three days"):
		return
	var saved_money: int = GameState.money
	var saved_menu: Array[String] = GameState.active_menu.duplicate()
	var saved_rice: int = int(GameState.inventory.get("rice", 0))
	var saved_income: int = GameState.run_total_income
	GameState.money = 0
	GameState.day_number = 1
	GameState.inventory.clear()
	GameState.active_menu.clear()
	GameState.relationships.clear()
	if not _check(get_tree().change_scene_to_file("res://main_menu.tscn") == OK, "main menu reopens"):
		return
	await get_tree().scene_changed
	menu = get_tree().current_scene as Menu
	if not _check(menu != null and not menu.continue_button.disabled, "continue reads isolated checkpoint"):
		return
	menu.continue_button.pressed.emit()
	await get_tree().scene_changed
	if not _check(GameState.day_number == 4 and GameState.money == saved_money
			and GameState.active_menu == saved_menu and GameState.inventory["rice"] == saved_rice
			and GameState.run_total_income == saved_income, "checkpoint restores day, inventory, menu, gold and totals"):
		return
	if not _check(GameState.relationships.values().any(func(value: int) -> bool: return value > 0), "guest affinity is saved"):
		return
	if not await _sold_out_case():
		return
	# Fixed FPS advances gameplay faster than the audio device. Drain the last cue
	# before the test destroys the audio player.
	print("CANTEEN_SMOKE_PASS: %d assertions; 3 complete shifts." % _assertions)
	_exit(0)

# Keep exercising the archived top-down restaurant without adding it to the live menu.
func _legacy_start() -> void:
	GameState.start_new_game()
	GameState.saving_enabled = true
	GameState.save_checkpoint("daytime")
	get_tree().change_scene_to_file("res://restaurant/shifts/daytime.tscn")

func _play_day(number: int) -> bool:
	var day := get_tree().current_scene as Day
	if not _check(day != null and GameState.day_number == number and day.stamina == 8, "day %d enters prep and restores stamina" % number):
		return false
	if not _check(GameState.daily_arrivals == 0 and GameState.completed_order_count == 0
			and GameState.daily_failed_orders == 0 and GameState.daily_income == 0,
			"day %d resets daily counters" % number):
		return false
	if not _check(day.collection_spots.get_child_count() == 12 and GameState.catalog.recipes.size() >= 8,
			"day %d has renewable collectables and full catalog" % number):
		return false
	if number == 1:
		var original_stock := GameState.inventory.duplicate()
		GameState.inventory.clear()
		day._enter_canteen()
		if not _check(day.prep_panel.visible and day.prep_panel.panel_kind == "menu" and not day._transitioning,
				"no producible dish blocks opening and shows the menu"):
			return false
		day.prep_panel.close_panel()
		GameState.inventory.assign(original_stock)
		var old_position: Vector2 = day.player.position
		Input.action_press("move_right")
		await _frames(18)
		Input.action_release("move_right")
		if not _check(day.player.position.x > old_position.x and day.player.character_sprite.frame % 4 == 3,
				"movement and facing work using gameplay input"):
			return false
		day.player.global_position = Vector2(112, 280)
		Input.action_press("move_left")
		await _frames(18)
		Input.action_release("move_left")
		if not _check(day.player.position.x >= 105.0, "collision stops movement at outer wall"):
			return false
		var greens: Node2D = day.collection_spots.get_child(0)
		day.player.global_position = greens.global_position + Vector2(0, -26)
		var greens_before: int = GameState.inventory["greens"]
		_key(KEY_E)
		await _frames(2)
		if not _check(GameState.inventory["greens"] == greens_before + 1 and day.stamina == 7, "E collects an ingredient and spends stamina"):
			return false
		_key(KEY_B)
		await _frames(2)
		if not _check(day.prep_panel.visible and not day.player.controls_enabled, "bag keyboard entry locks movement"):
			return false
		var slots := day.prep_panel._bag_slots
		if not _check(slots.size() == 9 and slots.rice.get_parent().get_child_count() == 15, "pantry has 9 stacks and 6 empty slots"):
			return false
		slots.fish.mouse_entered.emit()
		await _frames(2)
		await _capture("pantry")
		if not _check(day.prep_panel._detail_title.text == "Fish" and day.prep_panel._detail_source.text.contains("Pond"),
				"hover reads item and source from catalog"):
			return false
		_key(KEY_ESCAPE)
		await _frames(2)
		if not _check(not day.prep_panel.visible and day.player.controls_enabled, "Escape closes bag and restores movement"):
			return false
		day.player.global_position = day.merchant.global_position + Vector2(0, 58)
		_key(KEY_E)
		await _frames(2)
		if not _check(day.market.visible, "market room entered through garden gate"):
			return false
		await _capture("market")
		day.player.global_position = day.vendor.global_position + Vector2(0, 76)
		_key(KEY_E)
		await _frames(2)
		if not _check(day.prep_panel.panel_kind == "shop", "merchant opens actual shop"):
			return false
		await _capture("02-shop")
		var old_money: int = GameState.money
		var chili_before: int = GameState.inventory["chili"]
		var chili_button: Button = day.prep_panel.get("_action_buttons")["chili"]
		chili_button.pressed.emit()
		if not _check(GameState.inventory["chili"] == chili_before + 1 and GameState.money == old_money - 4
				and day.stamina == 7 and GameState.daily_cost == 4, "shop pays once and never spends stamina"):
			return false
		if not _check(not GameState.buy_ingredient("fish", 99) and GameState.money == old_money - 4,
				"bulk purchase over stock leaves wallet untouched"):
			return false
		GameState.market_stock.chili = 0
		if not _check(not GameState.buy_ingredient("chili") and GameState.money == old_money - 4
				and GameState.inventory.chili == chili_before + 1, "sold out item never charges"):
			return false
		_key(KEY_ESCAPE)
		_key(KEY_ESCAPE)
		if not _check(not day.market.visible and day.stamina == 7 and day.collection_spots.get_child_count() == 11, "market trip preserves garden and energy"):
			return false
		_key(KEY_M)
		await _frames(3)
		await _capture("02-menu")
		var menu_buttons: Dictionary = day.prep_panel.get("_action_buttons")
		var remove: Button = menu_buttons["veg_rice"]
		var add: Button = menu_buttons["mapo_tofu"]
		remove.pressed.emit()
		add.pressed.emit()
		if not _check(GameState.active_menu.has("mapo_tofu") and not GameState.active_menu.has("veg_rice"),
				"actual menu buttons update the night menu"):
			return false
		_key(KEY_ESCAPE)
	elif number == 2:
		if not _check(GameState.is_recipe_unlocked("pepper_pork"), "day 2 unlocks extra dish"):
			return false
	else:
		if not _check(GameState.table_capacity() == 4 and GameState.is_recipe_unlocked("tofu_soup")
				and GameState.is_station_unlocked("prep") and GameState.is_recipe_unlocked("chilled_tofu"),
				"day 3 increases seats and unlocks a station and dishes"):
			return false
		_key(KEY_M)
		await _frames(2)
		var buttons: Dictionary = day.prep_panel.get("_action_buttons")
		var remove: Button = buttons["mapo_tofu"]
		var add: Button = buttons["chilled_tofu"]
		remove.pressed.emit()
		add.pressed.emit()
		if not _check(GameState.active_menu.has("chilled_tofu"), "unlocked cold-table dish can be sold"):
			return false
		_key(KEY_ESCAPE)

	day.player.global_position = day.canteen_entrance.global_position + Vector2(0, -28)
	_key(KEY_E)
	await get_tree().scene_changed
	var night := get_tree().current_scene as Night
	if not _check(night != null and night.stations.size() == 4 and night.stations.has("prep"),
			"night %d instantiates the 3 base stations and the unlockable cold table" % number):
		return false
	if number < 3 and not _check(not GameState.is_station_unlocked("prep")
			and not GameState.is_recipe_unlocked("chilled_tofu"), "cold table and recipe remain locked before day 3"):
		return false
	var manager = night.guest_manager
	manager.start_service(number)
	if number == 1:
		var inventory := GameState.inventory.duplicate()
		GameState.inventory.clear()
		GameState.add_ingredient("rice", 1)
		GameState.add_ingredient("egg", 1)
		var selection: Dictionary = manager._select_order()
		if not _check(selection.get("id") == "egg_rice" and manager._try_spawn_guest(),
				"only in-stock food can be ordered"):
			return false
		if not _check(manager._select_order().is_empty() and GameState.inventory["egg"] == 1,
				"one egg cannot be promised to two tables or charged on reservation"):
			return false
		GameState.inventory.assign(inventory)
	manager.spawn_interval_seconds = 0.30
	if not await _until(func() -> bool:
		return manager.seat_assignments.size() == GameState.table_capacity()
	, "night %d seats fill through real arrivals" % number):
		return false
	if not _check(not manager._try_spawn_guest() and GameState.daily_arrivals == GameState.table_capacity(),
			"night %d full house refuses extra arrivals" % number):
		return false
	if not await _until(func() -> bool:
		return manager.seat_assignments[0].phase == Guest.Phase.WAITING
	, "guest walks to first table and waits for order"):
		return false
	var regular: Guest = manager.seat_assignments[0]
	if not _check(regular.order.customer_id == "D%d-G1" % number and regular.order.outcome == "open",
			"guest id and independent order state reset correctly"):
		return false
	night.player.global_position = regular.global_position - Vector2(56, 0)
	_key(KEY_E)
	await _frames(2)
	if not _check(regular.phase == Guest.Phase.ORDERED and regular.order.requested_tag.is_empty()
			and not night.ticket_board.tickets.is_empty(), "nearby E takes ordinary order and lists it"):
		return false

	if number == 1:
		await _capture("03-service")
		_key(KEY_ESCAPE)
		await _frames(2)
		await _capture("volume")
		var effects: HSlider = night.pause_panel.resume_button.get_parent().get_node("Volume/effects")
		var music: HSlider = effects.get_node("../music")
		var old_gain := GameState.sound.effects
		music.value = 0
		if not _check(GameState.sound.tracks.night.volume_db <= -90 and GameState.sound.effects == old_gain,
				"music slider mutes just the score"):
			return false
		music.value = 55
		effects.value = 0
		if not _check(GameState.sound.effects == 0 and GameState.sound.tracks.night.volume_db > -90,
				"effects slider independent while paused"):
			return false
		effects.value = 80
		var clock_before_pause: float = night.get("_service_left")
		await _frames(15)
		if not _check(night.pause_panel.visible and get_tree().paused
				and night.get("_service_left") == clock_before_pause, "pause holds gameplay clock"):
			return false
		_key(KEY_ESCAPE)
		await _frames(2)
		if not _check(not get_tree().paused and night.player.controls_enabled, "Escape resumes night controls"):
			return false
		var station = night.stations["wok"]
		night.player.global_position = station.global_position + Vector2(70, 0)
		_key(KEY_E)
		await _frames(2)
		if not _check(night.recipe_panel.visible and not night.player.controls_enabled, "cook panel opens through E and stops movement"):
			return false
		_key(KEY_ESCAPE)
		await _frames(2)
		var egg_before: int = GameState.inventory["egg"]
		var rice_before: int = GameState.inventory["rice"]
		GameState.inventory["egg"] = 0
		if not _check(not night.start_cooking("wok", "egg_rice")
				and GameState.inventory["rice"] == rice_before and station.is_idle(), "missing ingredient aborts whole cook"):
			return false
		GameState.inventory["egg"] = egg_before
		night.player.global_position = station.global_position + Vector2(70, 0)
		_key(KEY_E)
		await _frames(2)
		var wait_before := regular.order.wait_elapsed
		var time_before := night._service_left
		await _frames(30)
		if not _check(get_tree().paused and wait_before == regular.order.wait_elapsed and time_before == night._service_left,
				"recipe comparison holds the guest and service clock together"):
			return false
		if not _check(night.recipe_panel.tickets.text.contains("#1") and night.recipe_panel.tickets.text.contains("Spicy"),
				"cook panel shows table and preference"):
			return false
		await _capture("04-cooking")
		var extras: OptionButton = night.recipe_panel.extra_option
		if not _check(extras != null, "cooking panel exposes the extra ingredient selector"):
			return false
		var chili_index := -1
		for index in range(extras.item_count):
			if str(extras.get_item_metadata(index)) == "chili":
				chili_index = index
		if not _check(chili_index > 0, "chili appears as a real selectable add-in"):
			return false
		extras.select(chili_index)
		extras.item_selected.emit(chili_index)
		if not _check(night.recipe_panel.feedback.text.contains("likes it") and night.recipe_panel.description.text.contains("$11"),
				"pairing preview reflects taste and replacement value"):
			return false
		night.recipe_panel.start_button.pressed.emit()
		if not _check(not night.recipe_panel.visible and not station.job.is_empty()
				and station.job["extra_id"] == "chili", "confirm starts actual job with selected extra"):
			return false
		if not _check(not night.start_cooking("wok", "egg_rice") and GameState.inventory["rice"] == rice_before - 1,
				"busy wok cannot start duplicate job"):
			return false
		if not _check(night.start_cooking("grill", "grilled_fish") and night.start_cooking("pot", "mushroom_soup")
				and not night.stations["grill"].job.is_empty() and not night.stations["pot"].job.is_empty(),
				"all three stations cook in parallel"):
			return false
		var elapsed_before: float = station.job.elapsed
		_key(KEY_ESCAPE)
		await _frames(10)
		if not _check(station.job.elapsed == elapsed_before and get_tree().paused, "pause freezes active station jobs"):
			return false
		_key(KEY_ESCAPE)
		if not await _until(func() -> bool: return station.can_time_heat(), "wok reaches optional heat window"):
			return false
		night.player.global_position = station.global_position + Vector2(70, 0)
		_key(KEY_SPACE)
		if not _check(bool(station.job["timed_well"]), "Space hits heat window"):
			return false
		var all_ready := func() -> bool:
			return (not station.ready_meal.is_empty() and not night.stations["grill"].ready_meal.is_empty()
				and not night.stations["pot"].ready_meal.is_empty())
		if not await _until(all_ready, "all three timers yield ready dishes"):
			return false
		await _capture("ready")
		if not _check(night.ticket_board.tickets[0].stage == "Ready", "matching completed job shown on board"):
			return false
		if not _check(night.held_meals.is_empty(), "cooking never automatically transfers food"):
			return false
		_key(KEY_E)
		await _frames(2)
		if not _check(night.held_meals.size() == 1 and night.get_held_meal()["tags"].has("辛辣")
				and night.get_held_meal()["quality"] == 95, "pickup retains actual added tag and timed quality"):
			return false
		if not _check(night.ticket_board.tickets[0].stage == "Tray", "pickup updates card"):
			return false
		night.pickup_meal("grill")
		night.player.global_position = regular.global_position - Vector2(56, 0)
		_key(KEY_E)
		await _frames(2)
		if not _check(night.held_meals.size() == 2 and GameState.completed_order_count == 0
				and regular.order.wrong_dish_attempts == 1, "wrong dish retains plate and does not charge"):
			return false
		night.choose_held_meal(0)
		_key(KEY_E)
		await _frames(2)
		if not _check(GameState.completed_order_count == 1 and GameState.daily_income >= 16 and GameState.daily_tips > 0,
				"correct high-quality delivery credits income and tip"):
			return false

		var special: Guest = manager.seat_assignments[2]
		if not await _until(func() -> bool: return special.phase == Guest.Phase.WAITING, "special guest reaches seat"):
			return false
		night.player.global_position = special.global_position - Vector2(56, 0)
		_key(KEY_E)
		await _frames(2)
		if not _check(special.phase == Guest.Phase.ORDERED and not special.order.requested_tag.is_empty(), "special guest orders by taste"):
			return false
		var special_recipe: String = special.order.recipe_id
		var special_station: String = GameState.catalog.recipes[special_recipe]["station"]
		if special_station == "grill":
			night.choose_held_meal(0)
		elif special_station == "pot":
			night.pickup_meal("pot")
		else:
			if not _check(night.start_cooking("wok", special_recipe), "prepare selected taste match"):
				return false
			if not await _until(func() -> bool: return not night.stations["wok"].ready_meal.is_empty(), "special meal finishes"):
				return false
			night.pickup_meal("wok")
		_key(KEY_E)
		await _frames(2)
		print("SPECIAL ", special.profile_id, " rating ", special.satisfaction, " affinity ", GameState.relationships, " pending ", GameState.pending_gifts)
		if not _check(GameState.pending_gifts.has(special.profile_id) and GameState.claim_morning_gifts().is_empty(),
				"special order queues a gift without a night interruption"):
			return false
		if not _check(GameState.completed_order_count == 2 and not GameState.relationships.is_empty(),
				"special guest can be served; positive rating earns a relationship increase"):
			return false
	else:
		var recipe: String = regular.order.recipe_id
		var station_id: String = GameState.catalog.recipes[recipe]["station"]
		if not _check(night.start_cooking(station_id, recipe), "day %d normal order can be cooked" % number):
			return false
		if not await _until(func() -> bool: return not night.stations[station_id].ready_meal.is_empty(), "day %d cook completes" % number):
			return false
		night.pickup_meal(station_id)
		_key(KEY_E)
		await _frames(2)
		if not _check(GameState.completed_order_count == 1, "day %d new guest service counts exactly once" % number):
			return false

	if not _check(regular.order.outcome == "completed" and regular.order.delivered_recipe_id == regular.order.recipe_id
			and regular.order.wait_elapsed > 0.0 and regular.satisfaction > 0, "completed order retains actual wait, dish and rating"):
		return false
	if number == 3:
		if not _check(night.start_cooking("prep", "chilled_tofu"), "unlocked prep table actually starts a job"):
			return false
		if not await _until(func() -> bool: return not night.stations["prep"].ready_meal.is_empty(), "unlocked prep table produces a dish"):
			return false
		await _capture("06-day-three")
	if number == 3:
		var fourth = manager.seat_assignments.get(3)
		if not _check(fourth != null and manager.seat_assignments.size() == 4, "four places occupied on day three"):
			return false
	var timeout_guest: Guest = null
	for guest: Guest in manager.active_guests:
		if guest.phase == Guest.Phase.WAITING or guest.phase == Guest.Phase.ORDERED:
			timeout_guest = guest
			break
	if not _check(timeout_guest != null, "a waiting guest remains to test timeout"):
		return false
	var failures: int = GameState.daily_failed_orders
	timeout_guest.patience_left = 0.01
	await _frames(4)
	if not _check(GameState.daily_failed_orders == failures + 1 and timeout_guest.phase == Guest.Phase.REACTING and timeout_guest.order.outcome == "failed",
			"patience expires once and guest begins departure"):
		return false
	var have_open_orders := func() -> bool:
		return GameState.daily_arrivals > GameState.completed_order_count + GameState.daily_failed_orders
	if not await _until(have_open_orders, "at least one unfilled order when clock expires"):
		return false
	var before_close: int = GameState.daily_arrivals
	night.set("_service_left", 0.01)
	await _frames(6)
	if not _check(night.phase == Night.ServicePhase.DRAINING and GameState.daily_arrivals == before_close,
			"business clock stops new arrivals while remaining orders drain"):
		return false
	night.set("_closing_left", 0.01)
	await _frames(6)
	if not _check(night.phase == Night.ServicePhase.FINISHED and manager.seat_assignments.is_empty()
			and GameState.completed_order_count + GameState.daily_failed_orders == before_close,
			"grace period expires every outstanding order exactly once"):
		return false
	night.finish_button.pressed.emit()
	await get_tree().scene_changed
	var summary := get_tree().current_scene as Summary
	if not _check(summary != null and summary.balance_label.text.find("Net profit") >= 0
			and summary.ingredients_label.text.find("Average rating") >= 0, "real settlement shows profit and ratings"):
		return false
	if number == 1:
		await _capture("05-settlement")
	var before_gift: int = GameState.inventory.seasoning
	summary.restart_button.pressed.emit()
	await get_tree().scene_changed
	var morning := get_tree().current_scene as Day
	if number == 1:
		if not _check(morning.letter.visible and not morning.player.controls_enabled
				and GameState.has_seen_story_event("thanks_light") and GameState.inventory.seasoning == before_gift + 1,
				"morning letter grants the special guest's gift once"):
			return false
		await _frames(70)
		await _capture("morning")
		morning.letter.next_button.pressed.emit()
		if not _check(morning.player.controls_enabled and GameState.load_checkpoint() == "daytime"
				and GameState.claim_morning_gifts().is_empty() and GameState.inventory.seasoning == before_gift + 1,
				"reloading after morning mail cannot duplicate a reward"):
			return false
	elif not _check(not morning.letter.visible, "no repeated gift popup"):
		return false
	print("DAY %d COMPLETE" % number)
	return true

func _sold_out_case() -> bool:
	GameState.saving_enabled = false
	GameState.inventory.clear()
	GameState.active_menu.assign(["egg_rice"])
	get_tree().change_scene_to_file("res://restaurant/shifts/nighttime.tscn")
	await get_tree().scene_changed
	var night := get_tree().current_scene as Night
	night.held_meals.append(GameState.catalog.meal("egg_rice", "chili", 80))
	var guests := night.guest_manager
	if not _check(guests._try_spawn_guest() and not guests._try_spawn_guest(),
			"one leftover can supply one ticket when the pantry is empty"):
		return false
	var guest: Guest = guests.seat_assignments[0]
	if not await _until(func() -> bool: return guest.phase == Guest.Phase.WAITING, "last guest reaches the table"):
		return false
	night.player.position = guest.position + Vector2(0, 76)
	_key(KEY_E)
	_key(KEY_E)
	await _frames(2)
	if not _check(GameState.completed_order_count == 1 and night.held_meals.is_empty(), "front of table accepts order and delivery"):
		return false
	guests._spawn_left = 0.1
	if not await _until(func() -> bool: return night.phase == Night.ServicePhase.FINISHED, "empty pantry and tray end the shift"):
		return false
	return _check(not guests._try_spawn_guest() and GameState.daily_failed_orders == 0, "closed shop rejects arrivals without penalties")

func _test_recipe_logic() -> bool:
	var catalog := GameState.catalog
	for id: String in catalog.recipes:
		var recipe: Dictionary = catalog.recipes[id]
		var signature: String = recipe["pairing"]
		if not _check(catalog.ingredients.has(signature)
				and catalog.quality_for(id, signature, false) > catalog.quality_for(id, "", false)
				and catalog.market_value(catalog.cost(id)) < recipe["price"], "valid pairing and base margin for " + id):
			return false
	if not _check(catalog.cost("egg_rice", "egg")["egg"] == 2 and catalog.cost("egg_rice")["egg"] == 1,
			"double ingredient does not mutate base recipe"):
		return false
	var fan := GuestOrder.new("egg_rice", catalog.recipes["egg_rice"], 19, {"likes": ["辛辣"]})
	if not _check(fan.satisfaction(catalog.meal("egg_rice", "chili", 80), 0.9) >
			fan.satisfaction(catalog.meal("egg_rice", "", 80), 0.9), "same quality, different taste response"):
		return false
	var meat_rice := GameState.catalog.meal("egg_rice", "pork", 90)
	var spicy_rice := GameState.catalog.meal("egg_rice", "chili", 85)
	if not _check(meat_rice["tags"].has("荤食") and not meat_rice["tags"].has("素食"),
			"extra meat changes the dietary tag"):
		return false
	var order := GuestOrder.new("mapo_tofu", GameState.catalog.recipes["mapo_tofu"], 24, {"request": "辛辣"})
	if not _check(order.matches(spicy_rice, ["egg_rice", "mapo_tofu"])
			and not order.matches(meat_rice, ["egg_rice", "mapo_tofu"]), "taste order accepts matching tags without exact dish ID"):
		return false
	var good_meal := GameState.catalog.meal("egg_rice", "", 85)
	var base_meal := GameState.catalog.meal("egg_rice", "", 60)
	var observed := [
		order.satisfaction(good_meal, 1.0),
		order.satisfaction(base_meal, 1.0),
		order.satisfaction(base_meal, 0.5),
		order.satisfaction(base_meal, 0.1)
	]
	order.wrong_dish_attempts = 1
	observed.append(order.satisfaction(base_meal, 0.1))
	return _check(observed == [5, 4, 3, 2, 1] and order.payment_for(20, 1) == 10,
			"all 5 satisfaction grades are reachable; worst rating halves payment")

func _capture(file_name: String) -> void:
	if _capture_dir.is_empty():
		return
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var result := image.save_png(_capture_dir.path_join(file_name + ".png"))
	if result != OK:
		push_warning("Could not write capture: " + error_string(result))

func _until(condition: Callable, message: String) -> bool:
	for attempt in range(1000):
		if condition.call():
			return _check(true, message)
		await get_tree().process_frame
	return _check(false, message)

func _frames(count: int) -> void:
	for frame in range(count):
		await get_tree().process_frame

func _key(keycode: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = true
	Input.parse_input_event(event)
	var released := event.duplicate() as InputEventKey
	released.pressed = false
	Input.parse_input_event(released)
	Input.flush_buffered_events()

func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error("CANTEEN_SMOKE_FAIL: " + message)
		_exit(1)
		return false
	_assertions += 1
	print("PASS · " + message)
	return true

func _exit(code: int) -> void:
	GameState.sound.stop_all()
	if DisplayServer.get_name() != "headless":
		# Let the real audio thread retire streams after accelerated frame replays.
		get_tree().paused = true
		var until := Time.get_ticks_msec() + 170
		while Time.get_ticks_msec() < until:
			await get_tree().process_frame
	if not _checkpoint_path.is_empty():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_checkpoint_path))
	get_tree().quit(code)
