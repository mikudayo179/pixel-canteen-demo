extends Node

const Catalog = preload("res://restaurant/catalog.gd")
const Checkpoint = preload("res://restaurant/checkpoint.gd")
const MENU_LIMIT := 4
const DEFAULT_MENU := ["egg_rice", "grilled_fish", "mushroom_soup", "veg_rice"]

var language := "en"
var catalog := Catalog.new()
var last_save_error := OK
var _audio: AudioStreamPlayer
var _sounds := {}

var inventory: Dictionary[String, int] = {}
var market_stock: Dictionary[String, int] = {}
var active_menu: Array[String] = []
var relationships: Dictionary[String, int] = {}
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
	_prepare_audio()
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

# Short two-note cues generated in memory. Playback begins after player input.
func chime(event: String) -> void:
	if DisplayServer.get_name() == "headless" or _audio == null or not _sounds.has(event):
		return
	_audio.stream = _sounds[event]
	_audio.play()

func _exit_tree() -> void:
	if is_instance_valid(_audio):
		_audio.stop()
		_audio.stream = null

func _prepare_audio() -> void:
	_audio = AudioStreamPlayer.new()
	_audio.volume_db = -12
	add_child(_audio)
	var notes := {"pick": [659, 880], "cook": [392, 523], "ready": [880, 1175],
			"serve": [784, 1047], "miss": [330, 247], "open": [523, 784]}
	for event: String in notes:
		var stream := AudioStreamWAV.new()
		stream.format = AudioStreamWAV.FORMAT_8_BITS
		stream.mix_rate = 22050
		var samples := PackedByteArray()
		for hz: int in notes[event]:
			for i in 2646:
				var t := i / 22050.0
				var envelope := minf(1.0, t * 250.0) * pow(1.0 - t / 0.12, 2)
				samples.append(int(84.0 * envelope * sin(TAU * hz * t)) & 255)
		stream.data = samples
		_sounds[event] = stream


func start_new_game() -> void:
	day_number = 1
	money = 25
	inventory.clear()
	active_menu.assign(DEFAULT_MENU)
	relationships.clear()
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

func record_service(payment: int, tip: int, satisfaction: int, profile_id: String) -> void:
	completed_order_count += 1
	daily_satisfaction_total += clampi(satisfaction, 0, 100)
	record_sale(maxi(payment, 0), maxi(tip, 0))
	if not profile_id.is_empty() and satisfaction >= 70:
		relationships[profile_id] = int(relationships.get(profile_id, 0)) + (2 if satisfaction >= 90 else 1)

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
		"relationships": relationships, "seen": seen_story_events,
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
