extends Node

const Catalog = preload("res://restaurant/catalog.gd")
const Checkpoint = preload("res://restaurant/checkpoint.gd")
const MENU_LIMIT := 4
const DEFAULT_MENU := ["egg_rice", "grilled_fish", "mushroom_soup", "veg_rice"]

var language := "en"
var catalog := Catalog.new()
var last_save_error := OK
var sound := preload("res://restaurant/soundscape.gd").new()

var inventory: Dictionary[String, int] = {}
var market_stock: Dictionary[String, int] = {}
var active_menu: Array[String] = []
var relationships: Dictionary[String, int] = {}
var pending_gifts: Dictionary = {}
var day_number: int = 1
var money: int = 0
var stage: String = "daytime"
var saving_enabled: bool = false
var checkpoint_path: String = Checkpoint.PATH

# 每天的采购和营业合用一份账本。收入包含小费，成本以当日采购现金支出计。
var daily_income: int = 0
var daily_tips: int = 0
var daily_cost: int = 0
var daily_consumed: Dictionary[String, int] = {}
var daily_arrivals: int = 0
var daily_failed_orders: int = 0
var daily_satisfaction_total: int = 0
var completed_order_count: int = 0
var total_order_count: int = 0

# 保留早期剧情和旧场景需要的字段。新版经营入口使用完整背包。
var material_a_count: int = 0
var material_b_count: int = 0
var seen_story_events: Array[String] = []
var run_completed_orders: int = 0
var run_total_orders: int = 0
var run_total_income: int = 0
var recorded_days: int = 0
var last_recorded_day: int = 0

func _ready() -> void:
	_load_english()
	add_child(sound)
	start_new_game()

# Keep the original labels as the Chinese source. No font files are taken from the OS.
func set_language(code: String) -> void:
	language = code
	TranslationServer.set_locale(code)

func _load_english() -> void:
	var map: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://restaurant/english.json"))
	var translation := Translation.new()
	translation.locale = "en"
	for key: String in map:
		translation.add_message(key, map[key])
	TranslationServer.add_translation(translation)
	set_language("en")

func chime(event: String) -> void:
	sound.play(event)

func start_new_game() -> void:
	day_number = 1
	money = 25
	inventory.clear()
	active_menu.assign(DEFAULT_MENU)
	relationships.clear()
	pending_gifts.clear()
	seen_story_events.clear()
	run_completed_orders = 0
	run_total_orders = 0
	run_total_income = 0
	recorded_days = 0
	last_recorded_day = 0
	reset_day()

	# 第一晚即使还没掌握采集或购物，也有足够的基础材料开张。
	for id: String in catalog.ingredients:
		add_ingredient(id, 4 if id in ["rice", "egg", "fish", "mushroom", "seasoning"] else 3)

func reset_day() -> void:
	stage = "daytime"
	market_stock.clear()
	for id: String in catalog.ingredients:
		market_stock[id] = int(catalog.ingredients[id].get("market_stock", 8))
	daily_income = 0
	daily_tips = 0
	daily_cost = 0
	daily_consumed.clear()
	daily_arrivals = 0
	daily_failed_orders = 0
	daily_satisfaction_total = 0
	completed_order_count = 0
	total_order_count = 0
	material_a_count = 0
	material_b_count = 0

func advance_day() -> void:
	record_current_day()
	day_number += 1
	reset_day()

func begin_service() -> void:
	stage = "night"

func record_current_day() -> void:
	if day_number <= last_recorded_day:
		return
	run_completed_orders += completed_order_count
	run_total_orders += total_order_count
	run_total_income += daily_income
	last_recorded_day = day_number
	recorded_days += 1

func add_ingredient(id: String, quantity: int) -> void:
	if quantity > 0 and catalog.ingredients.has(id):
		inventory[id] = int(inventory.get(id, 0)) + quantity

func buy_ingredient(id: String, quantity: int = 1) -> bool:
	if not catalog.ingredients.has(id) or quantity < 1 or quantity > 99 or quantity > int(market_stock.get(id, 0)):
		return false
	var cost: int = int(catalog.ingredients[id]["buy_price"]) * quantity
	if not try_spend(cost):
		return false
	add_ingredient(id, quantity)
	market_stock[id] -= quantity
	daily_cost += cost
	return true

func can_consume(cost: Dictionary) -> bool:
	if cost.is_empty():
		return false
	for id: String in cost:
		var needed: int = int(cost[id])
		if not catalog.ingredients.has(id) or needed < 1 or int(inventory.get(id, 0)) < needed:
			return false
	return true

func consume_ingredients(cost: Dictionary) -> bool:
	# 所有食材一次检查，缺少任何一种就不扣除库存。
	if not can_consume(cost):
		return false
	for id: String in cost:
		var quantity: int = int(cost[id])
		inventory[id] -= quantity
		daily_consumed[id] = int(daily_consumed.get(id, 0)) + quantity
	return true

func is_recipe_unlocked(id: String) -> bool:
	if not catalog.recipes.has(id):
		return false
	var recipe: Dictionary = catalog.recipes[id]
	return day_number >= int(recipe["unlock_day"]) and is_station_unlocked(str(recipe["station"]))

func is_station_unlocked(id: String) -> bool:
	# 三种基础厨具开局开放，冷拌台在第三天解锁。
	return Catalog.STATION_NAMES.has(id) and (id != "prep" or day_number >= 3)

func table_capacity() -> int:
	return 4 if day_number >= 3 else 3

func record_arrival() -> void:
	daily_arrivals += 1
	total_order_count += 1

func record_failed_order() -> void:
	daily_failed_orders += 1

func record_service(payment: int, tip: int, satisfaction: int, profile_id: String, favorite := false) -> int:
	completed_order_count += 1
	daily_satisfaction_total += clampi(satisfaction, 0, 100)
	record_sale(maxi(payment, 0), maxi(tip, 0))
	if not profile_id.is_empty() and satisfaction >= 70:
		# The rating already includes quality, delays and avoided flavours.
		var points := (2 if satisfaction >= 90 else 1) + int(favorite)
		relationships[profile_id] = int(relationships.get(profile_id, 0)) + points
		return points
	return 0

func queue_gift(profile: Dictionary) -> void:
	var gift: Dictionary = profile.get("gift", {})
	var id: String = profile.id
	if gift.is_empty() or relationships.get(id, 0) < int(gift.points):
		return
	if not has_seen_story_event("thanks_" + id) and not pending_gifts.has(id):
		pending_gifts[id] = {"day": day_number, "item": gift.item, "name": profile.name}

func claim_morning_gifts() -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	if stage != "daytime":
		return lines
	for id: String in pending_gifts.keys():
		var gift: Dictionary = pending_gifts[id]
		if int(gift.day) >= day_number:
			continue
		pending_gifts.erase(id)
		var event_id := "thanks_" + id
		if has_seen_story_event(event_id) or not catalog.ingredients.has(gift.item):
			continue
		add_ingredient(gift.item, 1)
		mark_story_event_seen(event_id)
		lines.append({"speaker": tr("早安来信 · %s") % tr(gift.name),
				"text": tr("谢谢昨晚的招待！送你一份食材。\n\n%s × 1    ·    好感 %d") % [
					tr(catalog.ingredients[gift.item].name), relationships.get(id, 0)]})
	# Save the item and its receipt together before the player can spend it.
	if not lines.is_empty():
		save_checkpoint("daytime")
	return lines

func record_sale(amount: int, tip: int = 0) -> void:
	var payment: int = amount + tip
	money += payment
	daily_income += payment
	daily_tips += tip

func try_spend(amount: int) -> bool:
	if amount < 0 or money < amount:
		return false
	money -= amount
	return true

func has_seen_story_event(event_id: String) -> bool:
	return not event_id.is_empty() and seen_story_events.has(event_id)

func mark_story_event_seen(event_id: String) -> void:
	if not event_id.is_empty() and not seen_story_events.has(event_id):
		seen_story_events.append(event_id)

func has_checkpoint() -> bool:
	return not get_checkpoint_phase().is_empty()

func get_checkpoint_phase() -> String:
	return "" if Checkpoint.read(checkpoint_path).is_empty() else "daytime"

func save_checkpoint(phase: String) -> Error:
	# 独立测试场景和非白天检查点都不写入正式进度。
	if not saving_enabled or phase != "daytime":
		return OK
	last_save_error = Checkpoint.write({
		"day": day_number, "money": money, "inventory": inventory, "menu": active_menu,
		"relationships": relationships, "seen": seen_story_events, "gifts": pending_gifts,
		"run_completed_orders": run_completed_orders, "run_total_orders": run_total_orders,
		"run_total_income": run_total_income, "recorded_days": recorded_days,
		"last_recorded_day": last_recorded_day
	}, checkpoint_path)
	return last_save_error

func load_checkpoint() -> String:
	var data: Dictionary = Checkpoint.read(checkpoint_path)
	if data.is_empty():
		return ""
	reset_day()
	day_number = int(data["day"])
	money = int(data["money"])
	inventory.clear()
	var saved_inventory: Dictionary = data["inventory"]
	for id: String in catalog.ingredients:
		inventory[id] = maxi(0, int(saved_inventory.get(id, 0)))

	active_menu.clear()
	for value: Variant in data["menu"]:
		if value is String and is_recipe_unlocked(value) and not active_menu.has(value) and active_menu.size() < MENU_LIMIT:
			active_menu.append(value)
	if active_menu.is_empty():
		active_menu.assign(DEFAULT_MENU)

	relationships.clear()
	var saved_relationships: Dictionary = data["relationships"]
	for id: String in saved_relationships:
		relationships[id] = maxi(0, int(saved_relationships[id]))
	pending_gifts = data.get("gifts", {}).duplicate(true)
	seen_story_events.clear()
	for value: Variant in data.get("seen", []):
		if value is String:
			seen_story_events.append(value)
	run_completed_orders = int(data.get("run_completed_orders", 0))
	run_total_orders = int(data.get("run_total_orders", 0))
	run_total_income = int(data.get("run_total_income", 0))
	recorded_days = int(data.get("recorded_days", 0))
	last_recorded_day = int(data.get("last_recorded_day", 0))
	saving_enabled = true
	last_save_error = OK
	return "daytime"
