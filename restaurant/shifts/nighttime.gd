extends Node2D

const PlayerScript = preload("res://restaurant/shared/player.gd")
const Station = preload("res://restaurant/kitchen/cooking_station.gd")
const RecipePanel = preload("res://restaurant/kitchen/recipe_panel.gd")
const PausePanel = preload("res://restaurant/kitchen/night_pause.gd")
const Guest = preload("res://restaurant/guests/dining_guest.gd")
const GuestManager = preload("res://restaurant/guests/guest_manager.gd")
const DialogueBox = preload("res://restaurant/shared/dialogue_box.gd")

const STATION_RANGE: float = 90.0
const OPEN_MINUTE: int = 17 * 60
const CLOSE_MINUTE: int = 22 * 60

enum ServicePhase { OPEN, DRAINING, FINISHED }

## 正常营业的实际秒数，画面时钟从 17:00 走到 22:00。
@export_range(5.0, 600.0, 1.0) var service_seconds: float = 220.0
## 打烊后不再接待新客，给已到店的顾客额外留出准备时间。
@export_range(5.0, 120.0, 1.0) var closing_seconds: float = 42.0

@onready var player: PlayerScript = $Player
@onready var kitchen: Node2D = $Room/Kitchen
@onready var guest_manager: GuestManager = $Room/GuestManager
@onready var title_label: Label = $HUD/TitleLabel
@onready var clock_label: Label = $HUD/ClockLabel
@onready var money_label: Label = $HUD/MoneyLabel
@onready var status_label: Label = $HUD/StatusLabel
@onready var ticket_board: Control = $HUD/OrdersPanel/Cards
@onready var held_title: Label = $HUD/HeldTitle
@onready var held_select: OptionButton = $HUD/HeldSelect
@onready var finish_button: Button = $HUD/FinishButton
@onready var recipe_panel: RecipePanel = $HUD/RecipePanel
@onready var pause_panel: PausePanel = $HUD/PausePanel
@onready var dialogue_box: DialogueBox = $HUD/DialogueBox

var stations: Dictionary[String, Station] = {}
var held_meals: Array[Dictionary] = []
var selected_meal_index: int = 0
var phase: ServicePhase = ServicePhase.OPEN

var _service_left: float = 0.0
var _closing_left: float = 0.0
var _active_station: Station
var _story_event_id: String = ""
var _leaving: bool = false

func _ready() -> void:
	GameState.sound.change_theme("night")
	# 只记一次进入营业阶段，白天买菜的支出会保留下来。
	GameState.begin_service()
	title_label.text = tr("第 %d 天 · 夜间食堂") % GameState.day_number
	_service_left = service_seconds

	for child in kitchen.get_children():
		var station := child as Station
		if station != null:
			stations[station.station_id] = station
			station.meal_ready.connect(_on_meal_ready)

	recipe_panel.close_requested.connect(_close_recipe_panel)
	recipe_panel.cook_requested.connect(_on_recipe_confirmed)
	pause_panel.escape_pressed.connect(_on_escape_pressed)
	pause_panel.resume_requested.connect(_resume_service)
	pause_panel.title_requested.connect(_return_to_title)
	dialogue_box.dialogue_finished.connect(_on_dialogue_finished)
	held_select.item_selected.connect(choose_held_meal)
	held_select.get_popup().about_to_popup.connect(_on_held_popup_opened)
	held_select.get_popup().popup_hide.connect(_on_held_popup_closed)
	finish_button.pressed.connect(finish_service)

	guest_manager.changed.connect(_refresh_hud)
	guest_manager.notice.connect(_show_notice)
	guest_manager.settled.connect(_on_guests_settled)
	guest_manager.kitchen_stock = _kitchen_stock
	guest_manager.sold_out.connect(_sold_out)
	guest_manager.start_service(GameState.day_number)
	player.configure_room($Room)
	player.reached.connect(_click_arrived)
	player.unreachable.connect(_show_notice.bind(tr("无法到达这里")))

	_refresh_held_meals()
	_refresh_hud()

func _kitchen_stock() -> Array:
	var plates: Array = held_meals.duplicate()
	for station in stations.values():
		if not station.job.is_empty():
			plates.append(GameState.catalog.meal(station.job["recipe_id"], station.job["extra_id"], 0))
		elif not station.ready_meal.is_empty():
			plates.append(station.ready_meal)
	return plates

func _sold_out() -> void:
	close_service()
	_show_notice(tr("菜单已售罄。按 Enter 结算，明天再补货。"))

func _process(delta: float) -> void:
	if _leaving:
		return

	if phase == ServicePhase.OPEN:
		_service_left = maxf(0.0, _service_left - delta)
		if _service_left <= 0.0:
			close_service()
	elif phase == ServicePhase.DRAINING:
		_closing_left = maxf(0.0, _closing_left - delta)
		if _closing_left <= 0.0:
			guest_manager.force_resolve()
			_mark_finished()
		elif guest_manager.is_settled():
			_mark_finished()

	_update_clock()
	var hint := _get_interaction_hint()
	$HUD/ActionHint.text = hint
	player.set_interaction_hint("")

func _unhandled_input(event: InputEvent) -> void:
	if _leaving or get_tree().paused or recipe_panel.visible or pause_panel.visible or dialogue_box.visible or held_select.get_popup().visible:
		return

	if phase == ServicePhase.FINISHED:
		if event.is_action_pressed("ui_accept"):
			get_viewport().set_input_as_handled()
			finish_service()
		return

	if event.is_action_pressed("point_move") and event is InputEventMouseButton:
		_route_click(event.position)
	elif event.is_action_pressed("swap_plate"):
		choose_held_meal(selected_meal_index + 1)
	elif event.is_action_pressed("time_heat"):
		var station := _nearest_station()
		if station != null and not station.job.is_empty():
			_time_heat(station)
	elif event.is_action_pressed("interact"):
		player.cancel_walk()
		_handle_interaction(_nearest_station())

func _route_click(point: Vector2) -> void:
	if not Rect2(80, 64, 992, 520).has_point(point):
		return
	var seat: int = ticket_board.seat_at(point)
	if seat >= 0:
		var diner: Guest = guest_manager.seat_assignments.get(seat)
		if diner:
			player.walk_to(diner.position, diner, 64)
		return
	for tool in stations.values():
		if Rect2(tool.position - Vector2(60, 34), Vector2(120, 102)).has_point(point):
			player.walk_to(tool.position, tool, STATION_RANGE)
			return
	for diner in guest_manager.active_guests:
		if diner.phase not in [Guest.Phase.WAITING, Guest.Phase.ORDERED]:
			continue
		if Rect2(diner.position - Vector2(45, 54), Vector2(90, 120)).has_point(point):
			var at := diner.position
			if point.y >= at.y + 26:
				at.y += 47
			player.walk_to(at, diner, 64)
			return
	if not $HUD/OrdersPanel.get_global_rect().has_point(point):
		player.walk_to(point)

func _click_arrived(target: Node2D) -> void:
	if phase == ServicePhase.FINISHED or _leaving or get_tree().paused:
		return
	if target is Station and player.position.distance_to(target.position) <= STATION_RANGE:
		if target.can_time_heat():
			_time_heat(target)
		else:
			_handle_interaction(target)
	elif target is Guest and target.phase in [Guest.Phase.WAITING, Guest.Phase.ORDERED]:
		# Never hand the plate to the next guest at the same table.
		if guest_manager._nearest_guest(player.position, 66.0) == target:
			_handle_interaction(null)

func _time_heat(station: Station) -> void:
	if station.try_heat_timing():
		_show_notice(tr("火候恰好，成品品质提高。"))
	else:
		_show_notice(tr("火候正好时点击厨具或按空格。"))

func _handle_interaction(station: Station) -> void:
	if station != null:
		if not station.ready_meal.is_empty():
			pickup_meal(station.station_id)
		elif station.is_idle():
			if GameState.is_station_unlocked(station.station_id):
				_open_recipe_panel(station)
			else:
				_show_notice("%s  /  %s" % [tr(station.display_name), tr(station.locked_hint)])
		else:
			_show_notice(tr("这道菜还在制作，进度条结束后可取餐。"))
		return

	var result: Dictionary = guest_manager.interact_at(player.global_position, get_held_meal())
	if result.is_empty():
		return

	if bool(result.get("meal_consumed", false)) and not held_meals.is_empty():
		held_meals.remove_at(selected_meal_index)
		selected_meal_index = mini(selected_meal_index, maxi(held_meals.size() - 1, 0))
		_refresh_held_meals()

	match result.get("outcome"):
		"served":
			var rating := int(result.get("satisfaction", 3))
			GameState.chime("happy" if rating >= 4 else ("unhappy" if rating <= 2 else "serve"))
		"ordered":
			GameState.chime("pick")
		_:
			GameState.chime("miss")
	_show_notice(str(result.get("message", "")))
	_refresh_hud()
	_try_guest_dialogue(result)

func start_cooking(station_id: String, recipe_id: String, extra_id: String = "") -> bool:
	var station: Station = stations.get(station_id)
	if phase == ServicePhase.FINISHED or station == null or not station.is_idle():
		return false
	if not GameState.is_station_unlocked(station_id) or not GameState.active_menu.has(recipe_id):
		return false

	var recipe: Dictionary = GameState.catalog.recipes.get(recipe_id, {})
	if recipe.is_empty() or str(recipe.get("station", "")) != station_id:
		return false
	if int(recipe.get("unlock_day", 1)) > GameState.day_number:
		return false
	if not extra_id.is_empty() and not GameState.catalog.ingredients.has(extra_id):
		return false

	# 配料和主料一起检查并扣除，任何一项不足都不开始制作。
	var cost: Dictionary = GameState.catalog.cost(recipe_id, extra_id)
	if not GameState.consume_ingredients(cost):
		return false

	GameState.chime("cook")
	station.start_job(recipe_id, extra_id, float(recipe.get("seconds", 1.0)))
	_show_notice(tr("%s开始制作%s。火候正好时点击厨具或按空格。") % [tr(station.display_name), tr(recipe.get("name", recipe_id))])
	_refresh_hud()
	return true

func pickup_meal(station_id: String) -> bool:
	var station: Station = stations.get(station_id)
	if phase == ServicePhase.FINISHED or station == null or station.ready_meal.is_empty():
		return false

	var meal := station.take_meal()
	GameState.chime("pick")
	held_meals.append(meal)
	_update_orders()
	selected_meal_index = held_meals.size() - 1
	_refresh_held_meals()
	_show_notice(tr("已取餐：%s。点击餐桌或靠近按 E 上菜。") % str(meal.get("name", tr("餐品"))))
	return true

func choose_held_meal(index: int) -> void:
	if held_meals.is_empty():
		selected_meal_index = 0
		return
	selected_meal_index = posmod(index, held_meals.size())
	held_select.select(selected_meal_index)

func get_held_meal() -> Dictionary:
	if held_meals.is_empty():
		return {}
	return held_meals[selected_meal_index]

func _refresh_held_meals() -> void:
	held_select.clear()
	held_select.disabled = held_meals.is_empty() or phase == ServicePhase.FINISHED
	if held_meals.is_empty():
		held_select.add_item(tr("手中没有餐品"))
		held_select.select(0)
		return

	for i in held_meals.size():
		var meal := held_meals[i]
		var meal_name := tr("%s · 品质 %d/100") % [str(meal.get("name", tr("餐品"))), int(meal.get("quality", 0))]
		var icon: Texture2D = GameState.catalog.icon(str(meal.get("id", "")))
		if icon == null:
			held_select.add_item(meal_name)
		else:
			held_select.add_icon_item(icon, meal_name)
	held_select.select(selected_meal_index)

func _on_held_popup_opened() -> void:
	# 选择当前手中的餐品时，不让移动键或交互键同时操作角色。
	player.controls_enabled = false
	player.set_interaction_hint("")

func _on_held_popup_closed() -> void:
	if phase != ServicePhase.FINISHED and not _leaving and not recipe_panel.visible and not pause_panel.visible and not dialogue_box.visible:
		player.controls_enabled = true

func _open_recipe_panel(station: Station) -> void:
	_active_station = station
	player.controls_enabled = false
	player.set_interaction_hint("")
	var orders: Dictionary = {}
	for guest in guest_manager.active_guests:
		if guest.phase == Guest.Phase.ORDERED:
			orders[guest.seat_index + 1] = guest.order
	recipe_panel.open_for(station.station_id, tr(station.display_name), orders)
	# Let players compare combinations without losing patience or the heat window.
	get_tree().paused = true

func _close_recipe_panel() -> void:
	get_tree().paused = false
	recipe_panel.close_panel()
	_active_station = null
	player.controls_enabled = true

func _on_recipe_confirmed(recipe_id: String, extra_id: String) -> void:
	if _active_station == null:
		return
	if start_cooking(_active_station.station_id, recipe_id, extra_id):
		_close_recipe_panel()
	else:
		recipe_panel.set_feedback(tr("无法开始。请确认食材、厨具与当前菜单。"))

func _nearest_station() -> Station:
	var closest: Station
	var best_distance: float = STATION_RANGE
	for station in stations.values():
		var distance: float = player.global_position.distance_to(station.global_position)
		if distance <= best_distance:
			closest = station
			best_distance = distance
	return closest

func _get_interaction_hint() -> String:
	if phase == ServicePhase.FINISHED or recipe_panel.visible or held_select.get_popup().visible:
		return ""

	var station := _nearest_station()
	if station != null:
		if not station.ready_meal.is_empty():
			return tr("[E] 取餐")
		if station.can_time_heat():
			return tr("[空格] 把握火候")
		if not station.job.is_empty():
			return tr("烹饪中")
		if not GameState.is_station_unlocked(station.station_id):
			return tr(station.locked_hint)
		return tr("[E] 查看菜谱") + "  /  " + tr(station.display_name)

	var hint := guest_manager.get_interaction_hint(player.global_position, not held_meals.is_empty())
	if hint != "":
		return hint
	if phase == ServicePhase.DRAINING:
		return tr("完成剩余订单")
	if not held_meals.is_empty():
		return tr("点击餐桌或按 E 上菜")
	for tool in stations.values():
		if not tool.ready_meal.is_empty():
			return tr("到%s按 E 取餐") % tr(tool.display_name)
	for guest in guest_manager.active_guests:
		if guest.phase == Guest.Phase.ORDERED:
			return tr("点击厨具或按 E")
	return tr("点击餐桌或按 E 接单")

func close_service() -> void:
	if phase != ServicePhase.OPEN:
		return

	# 关门后，最后一批顾客仍然能点单或取餐。
	phase = ServicePhase.DRAINING
	_closing_left = closing_seconds
	_show_notice(tr("食堂打烊，不再接待新客。请完成店内剩余订单。"))
	guest_manager.close_service()
	if guest_manager.is_settled():
		_mark_finished()

func _on_guests_settled() -> void:
	if phase == ServicePhase.DRAINING:
		_mark_finished()

func _mark_finished() -> void:
	if phase == ServicePhase.FINISHED:
		return

	phase = ServicePhase.FINISHED
	for tool in stations.values():
		tool.set_process(false)
	if recipe_panel.visible:
		_close_recipe_panel()
	held_select.get_popup().hide()
	held_select.disabled = true
	held_select.hide()
	player.controls_enabled = false
	held_title.hide()
	finish_button.show()
	_show_notice(tr("今晚营业结束。按 Enter 或点击结算。"))
	_refresh_hud()

func finish_service() -> void:
	if phase != ServicePhase.FINISHED or _leaving or get_tree().paused:
		return

	_leaving = true
	player.controls_enabled = false
	var result := get_tree().change_scene_to_file("res://restaurant/shifts/day_summary.tscn")
	if result != OK:
		_leaving = false
		player.controls_enabled = true
		_show_notice(tr("无法打开结算：%s") % error_string(result))

func _refresh_hud() -> void:
	_update_clock()
	_update_orders()
	money_label.text = tr("余额 %d　今晚收入 %d　小费 %d") % [
		GameState.money, GameState.daily_income, GameState.daily_tips
	]

func _update_clock() -> void:
	if phase == ServicePhase.FINISHED:
		clock_label.text = tr("营业结束")
	elif phase == ServicePhase.DRAINING:
		clock_label.text = tr("22:00　打烊 · 剩余 %d 秒") % ceili(_closing_left)
	else:
		var ratio := 1.0 - _service_left / maxf(service_seconds, 1.0)
		var minute := OPEN_MINUTE + floori((CLOSE_MINUTE - OPEN_MINUTE) * ratio)
		var hour := floori(float(minute) / 60.0)
		clock_label.text = tr("%02d:%02d　营业中") % [hour, minute % 60]

func _update_orders() -> void:
	var dishes := []
	for dish in held_meals:
		dishes.append({"meal": dish, "stage": tr("托盘")})
	for tool in stations.values():
		if not tool.ready_meal.is_empty():
			dishes.append({"meal": tool.ready_meal, "stage": tr("待取")})
	for tool in stations.values():
		if not tool.job.is_empty():
			var meal := GameState.catalog.meal(tool.job.recipe_id, tool.job.extra_id, 0)
			dishes.append({"meal": meal, "stage": tr("制作中")})
	ticket_board.refresh(guest_manager.active_guests, dishes)

func _on_meal_ready(station: Node) -> void:
	if phase == ServicePhase.FINISHED:
		return
	var cooker := station as Station
	if cooker != null:
		GameState.chime("ready")
		_update_orders()
		_show_notice(tr("%s的%s已出锅，点击厨具或靠近按 E 取餐。") % [
			tr(cooker.display_name), str(cooker.ready_meal.get("name", tr("餐品")))
		])

func _show_notice(message: String) -> void:
	if not message.is_empty():
		status_label.text = message

func _on_escape_pressed() -> void:
	if _leaving or phase == ServicePhase.FINISHED:
		return
	if recipe_panel.extra_option.get_popup().visible:
		recipe_panel.extra_option.get_popup().hide()
	elif held_select.get_popup().visible:
		held_select.get_popup().hide()
	elif recipe_panel.visible:
		_close_recipe_panel()
	elif pause_panel.visible:
		_resume_service()
	elif not dialogue_box.visible:
		player.controls_enabled = false
		player.set_interaction_hint("")
		get_tree().paused = true
		pause_panel.open_menu()

func _resume_service() -> void:
	pause_panel.close_menu()
	get_tree().paused = false
	player.controls_enabled = true

func _return_to_title() -> void:
	if _leaving:
		return

	_leaving = true
	# 先解除暂停再切换，确保标题菜单进入后可以操作。
	get_tree().paused = false
	var result := get_tree().change_scene_to_file("res://main_menu.tscn")
	if result != OK:
		_leaving = false
		get_tree().paused = true
		pause_panel.show_error(tr("无法返回标题：%s") % error_string(result))

func _try_guest_dialogue(result: Dictionary) -> void:
	# 顾客管理器可选地返回对话数据，普通顾客没有这个字段。
	var data: Variant = result.get("dialogue_lines", [])
	if not data is Array or data.is_empty():
		return
	var event_id := str(result.get("story_event_id", ""))
	if GameState.has_seen_story_event(event_id):
		return

	var lines: Array[Dictionary] = []
	for line in data:
		if line is Dictionary:
			lines.append(line)
	if lines.is_empty():
		return

	_story_event_id = event_id
	player.controls_enabled = false
	get_tree().paused = true
	dialogue_box.play(lines)

func _on_dialogue_finished() -> void:
	GameState.mark_story_event_seen(_story_event_id)
	_story_event_id = ""
	get_tree().paused = false
	player.controls_enabled = true
