extends Node

const Chapter = preload("res://restaurant/chapter.gd")
var story := Chapter.new()
const Catalog = preload("res://restaurant/catalog.gd")
const Checkpoint = preload("res://restaurant/checkpoint.gd")
const MENU_LIMIT := 4
const DEFAULT_MENU := ["egg_rice", "grilled_fish", "mushroom_soup", "veg_rice"]

# The three stages have one playable route. Older scene files remain available for regression tests.
const SCENES := {"daytime":"res://counter/street.tscn", "night":"res://counter/room.tscn", "home":"res://home/home.tscn"}
const PHASES := {"daytime":"DAY", "night":"NIGHT", "home":"HOME"}
const REQUEST_STATES := ["unaccepted","accepted","in_progress","completed","refused"]
const DAILY := ["daily_income","daily_tips","daily_cost","daily_arrivals","daily_failed_orders",
	"daily_satisfaction_total","completed_order_count","total_order_count"]
var world: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/maps/world.json"))
var phase: String:
	get: return PHASES.get(stage, "")
var current_scene: String:
	get:
		if story.active:
			if stage == "home" or story.morning_home:
				return "res://home/apartment.tscn"
			if not story.run.is_empty():
				if not has_seen_story_event("prologue"):
					return "res://counter/prologue.tscn"
				if story.in_mainline():
					return Chapter.Mainline.SCENE
				if story.visiting():
					return Chapter.VISIT_SCENE
				if stage=="night":
					return "res://counter/saeki.tscn" if day_number==1 and not story.early() else "res://counter/daily.tscn"
			if stage == "night":
				return "res://counter/chapter_room.tscn"
			if day_number == 1:
				return "res://counter/door.tscn"
			return "res://counter/block.tscn"
		return SCENES.get(stage,"")
var current_map := "street"
var unlocked_maps: Array[String] = ["street","underground"]
var stamina := -1
var player_position := Vector2.ZERO
var harvested: Array[Vector2] = []
var requests := {}
var sitting := {}
var home_x := 203.0
var minute := 480
var language := "en"
var catalog := Catalog.new()
var last_save_error := OK
# Local reading preferences and a bounded, session-only transcript. Neither
# contains a story cursor. Replay / Continue start with a fresh transcript.
var reading := {"speed":0, "pace":100, "opacity":92}
var transcript: Array[Dictionary] = []

func remember_line(who: String, text: String, kind := "line", where := "") -> void:
	if text.is_empty():return
	var row := {"who":who, "text":text, "kind":kind, "where":where}
	if not transcript.is_empty() and transcript.back()==row:return
	transcript.append(row)
	if transcript.size()>300:transcript.pop_front()

func read_preferences(config: ConfigFile) -> void:
	for key in reading:
		var value = config.get_value("reading",key,reading[key])
		if value is int or value is float:
			var bounds: Array = {"speed":[0,90],"pace":[50,200],"opacity":[75,100]}[key]
			reading[key] = clampi(int(value),bounds[0],bounds[1])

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
	# The project theme loads before font imports on a fresh checkout.
	# Attach the CJK fallback at runtime, keeping the platform font first.
	var theme: Theme = preload("res://restaurant/restaurant_theme.tres")
	theme.default_font.fallbacks = [preload("res://assets/fonts/NotoSansSC-Regular.woff")]
	_load_english()
	add_child(sound)
	if OS.get_name() == "Windows":
		get_tree().auto_accept_quit = false
	var config := ConfigFile.new()
	if config.load("user://bar_story_settings.cfg") == OK:
		read_preferences(config)
		for key in ["music","effects"]:
			sound.set_volume(key,clampf(config.get_value("options",key,sound.get(key)),0,1))
		if OS.get_name() == "Windows" and config.get_value("options","fullscreen",false):
			get_window().mode = Window.MODE_FULLSCREEN
	start_new_game()

var _quitting := false

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready() and not get_tree().auto_accept_quit:
		# Let the current scene handle its existing close-time checkpoint first.
		quit_game.call_deferred()

func quit_game() -> void:
	if _quitting:
		return
	_quitting = true
	get_tree().paused = true
	sound.stop_all()
	# Wait for the mixer to retire active Ogg playbacks before tearing down.
	var until := Time.get_ticks_msec() + 180
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
	get_tree().quit()

func save_options() -> void:
	if checkpoint_path != Checkpoint.PATH:
		return
	var config := ConfigFile.new()
	store_preferences(config)
	config.save("user://bar_story_settings.cfg")

func store_preferences(config: ConfigFile) -> void:
	config.set_value("options","fullscreen",get_window().mode == Window.MODE_FULLSCREEN)
	for key in ["music","effects"]:
		config.set_value("options",key,sound.get(key))
	for key in reading:
		config.set_value("reading",key,reading[key])

# Keep the original labels as the Chinese source. No font files are taken from the OS.
func set_language(code: String) -> void:
	language = code
	TranslationServer.set_locale(code)
	var title: String = ProjectSettings.get_setting("application/config/name")
	get_window().title = "层间食堂 · " + title if code == "zh" else title

func _load_english() -> void:
	var map: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/story/english.json"))
	var translation := Translation.new()
	translation.locale = "en"
	for key: String in map:
		translation.add_message(key, map[key])
	TranslationServer.add_translation(translation)
	set_language("zh" if OS.get_name()=="Windows" else "en")

func chime(event: String) -> void:
	sound.play(event)

func start_chapter() -> void:
	start_new_game()
	story.active = true
	minute = 1050

func start_edition() -> void:
	start_chapter()
	story.begin()
	catalog.add_house(story.edition)
	inventory.clear()
	active_menu.assign(["noodle_soup","scallion","pan_tofu"])
	for id in catalog.ingredients:
		inventory[id] = int(story.edition.stock.get(id,0))
		market_stock[id] = int(catalog.ingredients[id].get("market_stock",8))

func start_new_game() -> void:
	transcript.clear()
	catalog = Catalog.new()
	story = Chapter.new()
	last_save_error = OK
	requests.clear()
	for id: String in world.requests:
		requests[id] = "unaccepted"
	unlocked_maps.assign(["street","underground"])
	day_number = 1
	money = int(story.book.opening.cash)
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
		add_ingredient(id, int(story.book.opening.stock.get(id,0)))

func reset_day() -> void:
	stage = "daytime"
	minute = 480
	current_map = "street"
	stamina = -1
	player_position = Vector2.ZERO
	home_x = 203.0
	harvested.clear()
	sitting.clear()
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
	if stage != "night":
		stage = "night"
		minute = 1080
		sitting.clear()

func time_text() -> String:
	return "%02d:%02d" % [minute / 60,minute % 60]

func place_name(at: String, map_id: String) -> String:
	if at == "daytime":
		return tr(world.maps[map_id].name)
	return tr("夜间餐馆") if at == "night" else tr("深夜住所")

# Only explicit actions advance the clock. Cooking and movement run on real frame time.
func spend_minutes(amount: int) -> void:
	minute = mini(minute + amount, 1079 if stage == "daytime" else 1379)

func transition(place: String) -> void:
	if story.run.is_empty():
		return
	sound.set_weather(story.weather())
	var veil := CanvasLayer.new()
	veil.layer = 20
	var shade := ColorRect.new()
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.color = Color("101627")
	shade.size = Vector2(1152,648)
	veil.add_child(shade)
	var caption := Label.new()
	caption.size = shade.size
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.text = tr("第 %d 天") % day_number+"    /    "+time_text()+"    ·    "+place
	caption.add_theme_font_size_override("font_size",24)
	caption.modulate = Color("ffdc97")
	shade.add_child(caption)
	add_child(veil)
	var tween := create_tween()
	tween.tween_interval(0.13)
	tween.tween_property(shade,"modulate:a",0.0,0.42)
	tween.tween_callback(veil.queue_free)

func enter_stage() -> Error:
	var result := get_tree().change_scene_to_file(current_scene)
	if result == OK:
		var where := place_name(stage,current_map)
		if story.morning_home:
			where = tr("清晨住所") if minute==480 else tr("住所")
		elif story.in_mainline():
			where = tr("层间食堂")
		elif story.visiting():
			where = tr("佐伯食堂")
		elif day_number==1 and stage=="daytime":
			where = tr("餐馆门口") if has_seen_story_event("prologue") else tr("下层城区")
		# The opening uses its own black screen, then the bell and the doorway.
		var arriving := story.active and not story.run.is_empty() and day_number == 1 and not has_seen_story_event("first_open")
		if arriving:
			sound.set_weather(story.weather())
		else:
			transition(where)
		save_checkpoint(stage)
	return result

# Same shop, different roster. Never restore a daily ticket as a scripted meal.
func change_seating(early: bool) -> Error:
	var previous := sitting
	var before := minute
	var was_early := story.early()
	sitting = {}
	story.run.early = early
	minute = 1080 if early else int(story.tuesday.at)
	var result := save_checkpoint("night")
	if result == OK:
		result = get_tree().change_scene_to_file(current_scene)
	if result != OK:
		sitting = previous
		minute = before
		story.run.early = was_early
		save_checkpoint("night")
	return result

func go_home() -> Error:
	if stage != "night":
		return ERR_INVALID_PARAMETER
	daily_failed_orders = maxi(0, total_order_count - completed_order_count)
	record_current_day()
	stage = "home"
	if story.active:
		story.on_return()
	minute = 1380
	if story.notebook.mail.enabled():
		story.notebook.sync(story)
		story.notebook.mail.homecoming(story.notebook)
	sitting.clear()
	return enter_stage()

func sleep_until_morning() -> Error:
	if stage != "home":
		return ERR_INVALID_PARAMETER
	advance_day()
	story.morning_home = story.active
	story.notebook.mail.morning()
	return enter_stage()

func visit_apartment(inside: bool) -> Error:
	if not story.active or stage != "daytime" or day_number==1:
		return ERR_INVALID_PARAMETER
	var leaving := story.morning_home and not inside
	story.morning_home = inside
	if leaving:story.notebook.mail.leave_home()
	return enter_stage()

func visit(map_id: String) -> void:
	current_map = map_id
	for id: String in requests:
		if requests[id] == "accepted" and world.requests[id].condition.visit == map_id:
			requests[id] = "in_progress"

func respond(id: String, choice: String) -> bool:
	if requests.get(id) == "unaccepted" and choice in ["accepted","refused"]:
		requests[id] = choice
	elif requests.get(id) == "in_progress" and choice == "completed":
		var request: Dictionary = world.requests[id]
		if not consume_ingredients(request.condition.items):
			return false
		requests[id] = choice
		money += int(request.reward.money)
		if request.story:
			mark_story_event_seen(id)
	else:
		return false
	return true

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
	var progress := read_progress()
	return "" if progress.is_empty() else str(progress.get("stage","daytime"))

func read_progress() -> Dictionary:
	# Load the last V3 morning only until the new slot exists. Never overwrite that file.
	var path := checkpoint_path
	if path == Checkpoint.PATH and not FileAccess.file_exists(path):
		path = Checkpoint.CHAPTER if FileAccess.file_exists(Checkpoint.CHAPTER) else (Checkpoint.PREVIOUS if FileAccess.file_exists(Checkpoint.PREVIOUS) else Checkpoint.LEGACY)
	var data := Checkpoint.read(path)
	if data.is_empty() or not world.maps.has(data.get("map","street")):
		return {}
	if not Chapter.valid(data.get("chapter",{}),data.get("stage","daytime"),data.day):
		return {}
	var edition: Dictionary = data.get("chapter",{}).get("run",{})
	var slots := ["mint","amber","violet"]
	if data.day==1 and edition.get("paced",false)==true and edition.get("continuous",false)==true:
		slots.append_array(["green","red"])
	var saved_catalog := Catalog.new()
	if not edition.is_empty():
		saved_catalog.add_house(story.edition)
		var paced: bool = edition.get("paced",false)==true
		var limit: int = story.night_rows(edition).size()
		if edition.cursor < 0 or edition.cursor >= limit or edition.page<0 or edition.page>(story.edition.prologue.size() if paced else 5):
			return {}
		if data.day>1 and "tuesday_end" not in data.seen:
			return {}
		if not data.sitting.is_empty():
			if not data.sitting.get("states") is Dictionary or not data.sitting.get("runtime") is Dictionary or not data.sitting.get("seconds") is float:
				return {}
			for slot in data.sitting.states:
				if slot not in slots:
					return {}
			if data.day==1 and (not data.seen.has("SC-1-02") or not data.seen.has("prologue") or not data.seen.has("bar_handover") or (not paced and data.chapter.checked.size()!=4)):
				return {}
	if not data.get("sitting",{}).is_empty():
		if not Checkpoint.valid_sitting(data.sitting,saved_catalog.recipes):
			return {}
		if not data.get("chapter",{}).is_empty():
			var dialogue: String = data.sitting.conversation
			if dialogue!="" and not story.book.scenes.has(dialogue):
				return {}
			for key in data.sitting.orders:
				if key not in slots and not (key=="colleague" and data.day==2):
					return {}
			if data.day!=2 and dialogue in ["access","visit","colleague"]:
				return {}
	return data

func save_checkpoint(at: String) -> Error:
	if not saving_enabled or at != stage or not SCENES.has(at):
		return OK
	var ledger := {}
	for key: String in DAILY:
		ledger[key] = get(key)
	last_save_error = Checkpoint.write({
		"chapter":story.save(), "stage":stage, "map":current_map, "maps":unlocked_maps, "minute":minute,
		"stamina":stamina, "position":player_position, "harvested":harvested, "stock":market_stock,
		"home_x":home_x, "requests":requests, "sitting":sitting, "ledger":ledger, "consumed":daily_consumed,
		"day": day_number, "money": money, "inventory": inventory, "menu": active_menu,
		"relationships": relationships, "seen": seen_story_events, "gifts": pending_gifts,
		"run_completed_orders": run_completed_orders, "run_total_orders": run_total_orders,
		"run_total_income": run_total_income, "recorded_days": recorded_days,
		"last_recorded_day": last_recorded_day
	}, checkpoint_path)
	return last_save_error

func load_checkpoint() -> String:
	var data := read_progress()
	if data.is_empty():
		return ""
	start_new_game()
	story.restore(data.get("chapter",{}))
	if not story.run.is_empty():
		catalog.add_house(story.edition)
	stage = data.get("stage","daytime")
	current_map = data.get("map","street")
	for id: String in data.get("maps",[]):
		if world.maps.has(id) and id not in unlocked_maps:
			unlocked_maps.append(id)
	minute = data.get("minute",480)
	stamina = data.get("stamina",-1)
	player_position = data.get("position",Vector2.ZERO)
	harvested.assign(data.get("harvested",[]))
	home_x = data.get("home_x",203.0)
	for key: String in DAILY:
		set(key, data.get("ledger",{}).get(key,0))
	for item: String in catalog.ingredients:
		market_stock[item] = data.get("stock",{}).get(item,market_stock.get(item,8))
	daily_consumed.assign(data.get("consumed",{}))
	for id: String in requests:
		var status: String = data.get("requests",{}).get(id,"unaccepted")
		if status in REQUEST_STATES:
			requests[id] = status
	sitting = data.get("sitting",{})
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
	return stage
