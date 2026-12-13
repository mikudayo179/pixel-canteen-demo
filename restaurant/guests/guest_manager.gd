extends Node2D

const Guest = preload("res://restaurant/guests/dining_guest.gd")
const GuestOrder = preload("res://restaurant/guests/guest_order.gd")
const GUEST_SCENE := preload("res://restaurant/guests/dining_guest.tscn")
const SEAT_POSITIONS: Array[Vector2] = [
	Vector2(740, 258), Vector2(960, 258), Vector2(740, 400), Vector2(960, 400)
]
const DOOR_POSITION := Vector2(850, 548)
const GUEST_COLORS: Array[Color] = [Color("#658d8b"), Color("#9b718a"), Color("#737fab")]
const PROFILE_DATA_PATH := "res://restaurant/guests/profiles.json"
const RATING_WORDS: Array[String] = ["很失望", "不太满意", "还可以", "满意", "非常满意"]

signal changed
signal notice(message: String)
signal settled

@export var first_arrival_delay: float = 1.0
@export var spawn_interval_seconds: float = 10.0
@export var guest_patience_seconds: float = 60.0

var active_guests: Array[Guest] = []
var seat_assignments: Dictionary[int, Guest] = {}

var _day: int
var _seat_count: int
var _arrival_number: int
var _spawn_left: float
var _refresh_left: float
var _started: bool = false
var _closing: bool = false
var _settled_emitted: bool = false
var _profiles: Array[Dictionary] = []

func start_service(day_number: int) -> void:
	if _started or _closing:
		return
	_started = true
	_day = day_number
	_load_profiles()
	_seat_count = clampi(GameState.table_capacity(), 0, SEAT_POSITIONS.size())
	_spawn_left = first_arrival_delay
	_create_tables()
	changed.emit()

func close_service() -> void:
	if _closing:
		return
	# 打烊后停止进客，已经进门的客人仍然可以继续下单和就餐。
	_closing = true
	changed.emit()
	_emit_settled_if_needed()

func is_settled() -> bool:
	return _closing and active_guests.is_empty()

func force_resolve() -> void:
	# 宽限结束后结算仍未完成的订单。已上菜或已超时的顾客不会重复计数。
	_closing = true
	var unresolved_count := 0
	for guest in active_guests.duplicate():
		if _is_unresolved(guest) and guest.order.fail():
			GameState.record_failed_order()
			unresolved_count += 1
		_remove_guest(guest)
	if unresolved_count > 0:
		notice.emit("打烊：%d 桌客人未用餐就离开了。" % unresolved_count)
	changed.emit()
	_emit_settled_if_needed()

func get_interaction_hint(at_position: Vector2, interaction_range: float = 66.0) -> String:
	var guest := _nearest_guest(at_position, interaction_range)
	if guest == null:
		return ""
	var action := "接单" if guest.phase == Guest.Phase.WAITING else "上菜"
	return "E %s · %d 桌" % [action, guest.seat_index + 1]

func interact_at(at_position: Vector2, held_meal: Dictionary, interaction_range: float = 66.0) -> Dictionary:
	var guest := _nearest_guest(at_position, interaction_range)
	if guest == null:
		return {}
	if guest.phase == Guest.Phase.WAITING:
		guest.phase = Guest.Phase.ORDERED
		guest.show_status(guest.order.request_label())
		changed.emit()
		return _result("ordered", "%d 桌想要%s%s。" % [
			guest.seat_index + 1, guest.order.request_label(), _taste_prompt(guest.order)
		])
	if held_meal.is_empty():
		return _result("empty_handed", "%d 桌在等%s，请先取餐。" % [
			guest.seat_index + 1, guest.order.request_label()
		])
	if not guest.order.matches(held_meal, GameState.active_menu):
		guest.order.wrong_dish_attempts += 1
		return _result("wrong_dish", "%d 桌要的是%s，这道菜仍在你手里。" % [
			guest.seat_index + 1, guest.order.request_label()
		])
	return _serve(guest, held_meal)

func order_lines() -> Array[String]:
	var lines: Array[String] = []
	for seat in range(_seat_count):
		var guest: Guest = seat_assignments.get(seat)
		if guest == null:
			continue
		var label := "%d 桌 · %s" % [seat + 1, guest.guest_name]
		match guest.phase:
			Guest.Phase.ARRIVING:
				lines.append("%s · 入店中" % label)
			Guest.Phase.WAITING:
				lines.append("%s · 待接单 · %d 秒" % [label, ceili(guest.patience_left)])
			Guest.Phase.ORDERED:
				var request := guest.order.recipe_name
				if not guest.order.requested_tag.is_empty():
					request = "%s口味" % guest.order.requested_tag
				lines.append("%d桌 · %s · 预算%d · %d秒" % [
					seat + 1, request, guest.order.budget, ceili(guest.patience_left)
				])
	return lines

func _process(delta: float) -> void:
	if not _started:
		return
	for guest in active_guests.duplicate():
		_update_guest(guest, delta)

	if not _closing:
		_spawn_left -= delta
		if _spawn_left <= 0.0 and _try_spawn_guest():
			var growth := 1.0 + 0.12 * float(maxi(_day - 1, 0))
			_spawn_left = maxf(spawn_interval_seconds / growth, 0.25)

	# 订单栏的剩余时间每秒更新，角色头顶的耐心条逐帧更新。
	_refresh_left -= delta
	if _refresh_left <= 0.0 and not active_guests.is_empty():
		_refresh_left = 1.0
		changed.emit()
	_emit_settled_if_needed()

func _update_guest(guest: Guest, delta: float) -> void:
	match guest.phase:
		Guest.Phase.ARRIVING:
			if guest.advance_movement(delta, guest.move_speed):
				guest.phase = Guest.Phase.WAITING
				guest.show_status("待接单")
				changed.emit()
		Guest.Phase.WAITING, Guest.Phase.ORDERED:
			# 接单不会重置耐心，订单累计的实等时间也包含等待接单的阶段。
			guest.order.advance_wait(minf(delta, guest.patience_left))
			guest.patience_left = maxf(guest.patience_left - delta, 0.0)
			guest.queue_redraw()
			if guest.patience_left <= 0.0:
				_expire_guest(guest)
		Guest.Phase.REACTING:
			guest.reaction_left -= delta
			if guest.reaction_left <= 0.0:
				guest.start_departure(_departure_route(guest.seat_index))
		Guest.Phase.LEAVING:
			if guest.advance_movement(delta, guest.move_speed):
				_remove_guest(guest)
				changed.emit()

func _try_spawn_guest() -> bool:
	var seat := _find_free_seat()
	if seat < 0:
		return false

	var selection := _select_order()
	if selection.is_empty():
		# 没有营业菜单时无法点单；主动放慢重试间隔。
		_spawn_left = 1.0
		return false

	var guest := GUEST_SCENE.instantiate() as Guest
	var profile: Dictionary = selection["profile"]
	var recipe: Dictionary = selection["recipe"]
	var customer_id := "D%d-G%d" % [_day, _arrival_number + 1]
	guest.order = GuestOrder.new(str(selection["id"]), recipe, int(selection["budget"]), profile, customer_id)
	guest.seat_index = seat
	guest.guest_name = str(profile.get("name", "普通食客"))
	guest.profile_id = str(profile.get("id", ""))
	guest.starting_patience = maxf(guest_patience_seconds, 0.01)
	guest.patience_left = guest.starting_patience
	guest.move_speed = float(profile.get("speed", guest.move_speed))
	var color: Color = profile.get("color", GUEST_COLORS[_arrival_number % GUEST_COLORS.size()])

	# 进门即占座，离开房间才腾出座位，避免两位顾客走向同一桌。
	_arrival_number += 1
	active_guests.append(guest)
	seat_assignments[seat] = guest
	add_child(guest)
	guest.start_arrival(DOOR_POSITION, _arrival_route(seat), color)
	GameState.record_arrival()
	changed.emit()
	return true

func _load_profiles() -> void:
	# 口味由 JSON 配置。导出时把 *.json 加入非资源文件过滤器。
	if not FileAccess.file_exists(PROFILE_DATA_PATH):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(PROFILE_DATA_PATH))
	if not data is Array:
		return

	var ids: Array[String] = []
	for row in data:
		if not row is Dictionary:
			continue
		var id: Variant = row.get("id")
		var guest_name: Variant = row.get("name")
		var request: Variant = row.get("request")
		var likes: Variant = row.get("likes", [])
		var avoids: Variant = row.get("avoids", [])
		var color: Variant = row.get("color", "")
		var speed: Variant = row.get("speed")
		if not _is_profile_text(id) or not _is_profile_text(guest_name) or not _is_profile_text(request):
			continue
		if ids.has(id) or not _is_tag_list(likes) or not _is_tag_list(avoids):
			continue
		if avoids.has(request):
			continue

		ids.append(id)
		var profile: Dictionary = {
			"id": id, "name": guest_name, "request": request, "likes": likes, "avoids": avoids,
			"color": Color.from_string(str(color), GUEST_COLORS[0])
		}
		# speed 为可选像素/秒；缺少或无效时由顾客使用默认步速。
		if (speed is float or speed is int) and float(speed) >= 100.0 and float(speed) <= 300.0:
			profile["speed"] = float(speed)
		_profiles.append(profile)

func _is_profile_text(value: Variant) -> bool:
	return value is String and not value.strip_edges().is_empty()

func _is_tag_list(value: Variant) -> bool:
	if not value is Array:
		return false
	for item in value:
		if not _is_profile_text(item):
			return false
	return true

func _select_order() -> Dictionary:
	var recipes: Dictionary = GameState.catalog.recipes
	var menu: Array[String] = []
	var min_price: int = 2147483647
	var max_price: int = 0
	for id in GameState.active_menu:
		if recipes.has(id):
			menu.append(id)
			var price := int(recipes[id].get("price", 0))
			min_price = mini(min_price, price)
			max_price = maxi(max_price, price)
	if menu.is_empty():
		return {}

	var profile: Dictionary = {}
	var budget := min_price + 3 + (_arrival_number % 4) * 4
	var candidates: Array[String] = _affordable_recipes(menu, recipes, budget)
	# 每三位来客尝试安排一位有口味偏好的食客。只挑菜单实际能满足的要求。
	if _arrival_number % 3 == 2 and not _profiles.is_empty():
		budget = max_price + 3
		var rich_menu := _affordable_recipes(menu, recipes, budget)
		var profile_offset: int = floori(float(_arrival_number) / 3.0) + maxi(_day - 1, 0)
		for index in range(_profiles.size()):
			var option := _profiles[(profile_offset + index) % _profiles.size()]
			var matching := _recipes_for_profile(rich_menu, recipes, option)
			if not matching.is_empty():
				profile = option
				candidates = matching
				break
		if profile.is_empty():
			candidates = rich_menu

	var id := candidates[_arrival_number % candidates.size()]
	return {"id": id, "recipe": recipes[id], "budget": budget, "profile": profile}

func _affordable_recipes(menu: Array[String], recipes: Dictionary, budget: int) -> Array[String]:
	var options: Array[String] = []
	for id in menu:
		if int(recipes[id].get("price", 0)) <= budget:
			options.append(id)
	return options

func _recipes_for_profile(menu: Array[String], recipes: Dictionary, profile: Dictionary) -> Array[String]:
	var options: Array[String] = []
	var liked_options: Array[String] = []
	for id in menu:
		var tags: Array = recipes[id].get("tags", [])
		if not tags.has(profile["request"]) or _has_tag(tags, profile["avoids"]):
			continue
		options.append(id)
		if _has_tag(tags, profile["likes"]):
			liked_options.append(id)
	return liked_options if not liked_options.is_empty() else options

func _has_tag(tags: Array, wanted: Array) -> bool:
	for tag in wanted:
		if tags.has(tag):
			return true
	return false

func _serve(guest: Guest, meal: Dictionary) -> Dictionary:
	if not guest.order.complete(str(meal.get("id", ""))):
		return {}
	var rating := guest.order.satisfaction(meal, guest.patience_ratio())
	guest.satisfaction = rating
	var dish: Dictionary = GameState.catalog.recipes.get(str(meal.get("id", "")), {})
	var payment := guest.order.payment_for(int(dish.get("price", 0)), rating)
	var tip := guest.order.tip_for(rating, payment)
	var rating_text := RATING_WORDS[rating - 1]
	var label_color := Color("#bbe0af") if rating >= 4 else Color("#f1bb91")
	# 先退出可上菜状态，再记账和刷新，确保同一桌只能结算一次。
	guest.start_reaction("%d/5 · %s" % [rating, rating_text], label_color)
	GameState.record_service(payment, tip, rating * 20, guest.profile_id)
	changed.emit()
	var message := "%d 桌：%s（%d/5），餐费 %d，另有小费 %d。" % [
		guest.seat_index + 1, rating_text, rating, payment, tip
	]
	var result := _result("served", message, true)
	result["satisfaction"] = rating
	result["payment"] = payment
	result["tip"] = tip
	result["profile_id"] = guest.profile_id
	return result

func _expire_guest(guest: Guest) -> void:
	guest.start_reaction("等太久了", Color("#f4a991"))
	if guest.order.fail():
		GameState.record_failed_order()
	notice.emit("%d 桌等得太久，决定离开食堂。" % (guest.seat_index + 1))
	changed.emit()

func _remove_guest(guest: Guest) -> void:
	active_guests.erase(guest)
	seat_assignments.erase(guest.seat_index)
	guest.queue_free()

func _is_unresolved(guest: Guest) -> bool:
	return guest.phase == Guest.Phase.ARRIVING or guest.phase == Guest.Phase.WAITING or guest.phase == Guest.Phase.ORDERED

func _emit_settled_if_needed() -> void:
	if is_settled() and not _settled_emitted:
		_settled_emitted = true
		settled.emit()

func _find_free_seat() -> int:
	for seat in range(_seat_count):
		if not seat_assignments.has(seat):
			return seat
	return -1

func _nearest_guest(at_position: Vector2, interaction_range: float) -> Guest:
	var nearest: Guest = null
	var best := interaction_range
	for guest in active_guests:
		if guest.phase != Guest.Phase.WAITING and guest.phase != Guest.Phase.ORDERED:
			continue
		var distance := at_position.distance_to(guest.global_position)
		if distance <= best:
			nearest = guest
			best = distance
	return nearest

func _arrival_route(seat: int) -> Array[Vector2]:
	var seat_position := SEAT_POSITIONS[seat]
	return [Vector2(DOOR_POSITION.x, seat_position.y), seat_position]

func _departure_route(seat: int) -> Array[Vector2]:
	return [Vector2(DOOR_POSITION.x, SEAT_POSITIONS[seat].y), DOOR_POSITION]

func _result(outcome: String, message: String, meal_consumed: bool = false) -> Dictionary:
	return {"outcome": outcome, "message": message, "meal_consumed": meal_consumed}

func _taste_prompt(order: GuestOrder) -> String:
	var pieces: Array[String] = []

	if not order.liked_tags.is_empty():
		pieces.append("喜欢%s" % "/".join(order.liked_tags))
	if not order.avoided_tags.is_empty():
		pieces.append("避开%s" % "/".join(order.avoided_tags))
	return "（%s）" % "，".join(pieces) if not pieces.is_empty() else ""

func _create_tables() -> void:
	# 桌面靠座位南侧，给顾客头顶标记和左右两侧的上菜路线留出空间。
	for seat in range(_seat_count):
		var table := StaticBody2D.new()
		table.name = "Table%d" % (seat + 1)
		table.position = SEAT_POSITIONS[seat] + Vector2(0, 47)
		var top := Polygon2D.new()
		top.polygon = PackedVector2Array([Vector2(-34, -14), Vector2(34, -14), Vector2(34, 14), Vector2(-34, 14)])
		top.color = Color("#523846")
		table.add_child(top)
		var inlay := Polygon2D.new()
		inlay.polygon = PackedVector2Array([Vector2(-30, -10), Vector2(30, -10), Vector2(30, 10), Vector2(-30, 10)])
		inlay.color = Color("#745260")
		table.add_child(inlay)
		var label := Label.new()
		label.text = "%d 桌" % (seat + 1)
		label.position = Vector2(-24, -12)
		label.size = Vector2(48, 24)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_size_override("font_size", 13)
		table.add_child(label)
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(68, 28)
		collision.shape = shape
		table.add_child(collision)
		add_child(table)
	queue_redraw()

func _draw() -> void:
	if not _started:
		return
	draw_rect(Rect2(DOOR_POSITION - Vector2(30, 9), Vector2(60, 18)), Color("#553a41"))
	draw_rect(Rect2(DOOR_POSITION - Vector2(26, 5), Vector2(52, 10)), Color("#b3805b"))
