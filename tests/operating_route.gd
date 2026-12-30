extends "res://tests/immersion.gd"

# Keep immersion's zero-order nights intact. Here every day after the first
# closing goes through the market, then a paid ticket, including after credits.
func _run() -> void:
	route = "B"
	await super()

func _wednesday() -> void:
	if not _check(GameState.story.run.get("service_first",false) and first_script_is_current(),"current supper on fresh start"):return
	if not _check(get_tree().current_scene.scene_file_path=="res://counter/block.tscn","current district on Wednesday"):return
	await super()

func first_script_is_current() -> bool:
	var story := GameState.story
	return is_same(story.night_rows(story.run),story.supper)

func _next_shift() -> bool:
	var home = get_tree().current_scene
	if not _check(home.scene_file_path=="res://home/apartment.tscn" and not GameState.story.closing_story(),"current apartment after closing"):return false
	await _press(home.links.bed)
	if not await _until(func():return home.choice.visible,"bed"):return false
	await _press(home.choice.buttons.sleep)
	await _frames(26)
	await _press(get_tree().current_scene.outside)
	await _frames(25)
	var street = get_tree().current_scene
	var day := GameState.day_number
	var money := GameState.money
	if not _check(street.scene_file_path=="res://counter/block.tscn","current street "+str(day)):return false
	await _go(street.player,Vector2(576,98))
	await _frames(24)
	if not _check(street.market.visible,"market "+str(day)):return false
	await _go(street.player,Vector2(579,199))
	await _frames(10)
	var panel = street.prep_panel
	if not _check(panel.visible,"merchant "+str(day)):return false
	var needed := {}
	for id in GameState.active_menu:
		for item in GameState.catalog.cost(id):
			needed[item] = true
	for item in needed:
		if not panel._action_buttons.has(item) or GameState.inventory.get(item,0)>=2:
			continue
		var button: Button = panel._action_buttons[item]
		if button.disabled:continue
		var stock: int = GameState.inventory.get(item,0)
		panel._scroll.ensure_control_visible(button)
		await _frames(4)
		await _press(button)
		if not _check(GameState.inventory.get(item,0)==stock+1,"purchase "+item):return false
	var cost := GameState.daily_cost
	if not _check(money-GameState.money==cost,"market totals"):return false
	_key(KEY_ESCAPE)
	await _frames(8)
	await _go(street.player,Vector2(574,480))
	await _frames(12)
	if not _check(not street.market.visible,"leave market"):return false
	await _go(street.player,Vector2(588,546))
	if not await _until(func():return get_tree().current_scene is Room,"door at night"):return false
	room = get_tree().current_scene
	if not _check(room.scene_file_path=="res://counter/daily.tscn" and room.cast.cook.visual!=null,"current service and cook"):return false
	var shop = get_tree().current_scene
	if not await _until(func():return shop.states.get("mint")=="waiting","first diner"):return false
	var key := "mint"
	if not shop.shift.orders.has(key):
		key = "amber"
		if not await _until(func():return shop.states.get("amber")=="waiting","second diner"):return false
	if not _check(shop.shift.orders.has(key),"food available"):return false
	await _select(key)
	await _press(shop.hud.action)
	var dish: String = shop.shift.orders[key].recipe_id
	var stove: String = shop.shift.tool_for(key)
	var before := GameState.inventory.duplicate()
	await _press(shop.hud.action)
	if not await _until(func():return shop.recipes.visible,"cooking"):return false
	await _press(shop.recipes.start_button)
	if not _check(shop.shift.assigned.get(stove)==key,"correct job"):return false
	var ingredients := GameState.catalog.cost(dish)
	for item in ingredients:
		before[item] -= ingredients[item]
	if not _check(before==GameState.inventory,"exact ingredient cost"):return false
	if not await _until(func():return not shop.bar.jobs[stove].ready_meal.is_empty(),"ready"):return false
	await _press(shop.hud.kitchen[stove])
	if not await _until(func():return shop.shift.carrying==key,"pickup"):return false
	await _press(shop.hud.action)
	if not await _until(func():return GameState.completed_order_count==1,"served and paid"):return false
	await _capture("sale-%02d"%day)
	print("SHIFT ",day," cash=",money," buy=",cost," dish=",dish," sales=",GameState.daily_income," cash=",GameState.money," guest=",shop.data.cast[key].id)
	return _check(GameState.money==money-cost+GameState.daily_income,"cash reconciled")
