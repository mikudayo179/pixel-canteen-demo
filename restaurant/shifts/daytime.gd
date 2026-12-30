extends Node2D

const PlayerScript = preload("res://restaurant/shared/player.gd")
const Letter = preload("res://restaurant/shared/dialogue_box.gd")
const PrepPanel = preload("res://restaurant/shared/day_prep_panel.gd")
const MERCHANT_DISTANCE: float = 80.0
const MARKET_REACH := 96.0

## 每天白天开始时的体力。
@export_range(1, 30, 1) var max_stamina: int = 8
@export_range(16.0, 96.0, 1.0) var collect_distance: float = 40.0
@export_range(24.0, 128.0, 1.0) var return_distance: float = 48.0

@onready var player: PlayerScript = $Player
@onready var collection_spots: Node2D = $Map/CollectionSpots
@onready var canteen_entrance: Node2D = $Map/CanteenEntrance
@onready var merchant: StaticBody2D = $Map/Merchant
@onready var inventory_label: Label = $HUD/InventoryLabel
@onready var status_label: Label = $HUD/StatusLabel
@onready var prep_panel: PrepPanel = $HUD/PrepPanel

@onready var _usual_hint := player.interaction_hint.position
@onready var market: Node2D = $Market
@onready var vendor: Node2D = $Market/Seller
@onready var exit_gate: Node2D = $Market/Exit

@onready var letter: Letter = $HUD/MorningLetter

var stamina: int = 0
var _transitioning: bool = false

func _ready() -> void:
	GameState.sound.change_theme("day")
	stamina = max_stamina
	player.configure_room($Map)
	player.reached.connect(_on_arrival)
	player.unreachable.connect(_on_panel_changed.bind(tr("无法到达这里")))
	_populate_collection_spots()
	_refresh_hud()
	status_label.text = tr("点击食材采集，向北进市场，按 M 换菜单。向南进食堂开店。")
	var gifts := GameState.claim_morning_gifts()
	if not gifts.is_empty():
		player.controls_enabled = false
		letter.dialogue_finished.connect(_on_panel_closed)
		letter.play(gifts)
	if GameState.last_save_error != OK:
		status_label.text = tr("无法写入存档，本次进度可能丢失。")

	prep_panel.purchased.connect(market.record_purchase)
	prep_panel.closed.connect(market.finish_shopping)
	prep_panel.closed.connect(_on_panel_closed)
	prep_panel.changed.connect(_on_panel_changed)
	prep_panel.title_requested.connect(_return_to_title)
	$HUD/QuickBar/BagButton.pressed.connect(_open_panel.bind("bag"))
	$HUD/QuickBar/RecipesButton.pressed.connect(_open_panel.bind("recipes"))
	$HUD/QuickBar/MenuButton.pressed.connect(_open_panel.bind("menu"))
	$HUD/QuickBar/PauseButton.pressed.connect(_open_panel.bind("pause"))

func _process(_delta: float) -> void:
	if prep_panel.visible or letter.visible or _transitioning:
		player.set_interaction_hint("")
		return
	player.set_interaction_hint(_get_interaction_hint())
	if player.interaction_hint.visible:
		player.interaction_hint.position = _hint_position()

func _hint_position() -> Vector2:
	# Leave the stall sign and hands visible even at the closest approach.
	if market.visible and _is_near(vendor, MARKET_REACH):
		return Vector2(_usual_hint.x,22)
	return _usual_hint

func _unhandled_input(event: InputEvent) -> void:
	if _transitioning or letter.visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key: Key = event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
		match key:
			KEY_ESCAPE:
				get_viewport().set_input_as_handled()
				if prep_panel.visible:
					prep_panel.close_panel()
				elif market.visible:
					_switch_market(false)
				else:
					_open_panel("pause")
				return
			KEY_B, KEY_R, KEY_M:
				get_viewport().set_input_as_handled()
				if prep_panel.panel_kind != "pause":
					_handle_panel_shortcut(key)
				return

	# 打开的界面暂时接管操作，防止购买时移动、采集或切换场景。
	if prep_panel.visible:
		return
	if event.is_action_pressed("point_move") and event is InputEventMouseButton:
		_route_click(event.position)
	elif event.is_action_pressed("interact"):
		player.cancel_walk()
		if market.visible:
			if _is_near(vendor, MARKET_REACH):
				_open_panel("shop")
			elif _is_near(exit_gate, 56):
				_switch_market(false)
		elif _is_near(merchant, MERCHANT_DISTANCE):
			_switch_market(true)
		elif _is_near(canteen_entrance, return_distance):
			_enter_canteen()
		else:
			var spot := _find_nearest_spot()
			if spot != null:
				_collect(spot)

func _route_click(point: Vector2) -> void:
	if market.visible:
		if Rect2(436,92,280,162).has_point(point):
			player.walk_to(vendor.position, vendor, MARKET_REACH)
		elif Rect2(486,458,180,44).has_point(point):
			player.walk_to(exit_gate.position, exit_gate, 56)
		elif Rect2(208,112,736,424).has_point(point):
			player.walk_to(point)
		return
	if Rect2(505,108,142,123).has_point(point):
		player.walk_to(merchant.position, merchant, MERCHANT_DISTANCE)
	elif Rect2(504,504,144,62).has_point(point):
		player.walk_to(canteen_entrance.position, canteen_entrance, return_distance)
	elif Rect2(90,80,972,488).has_point(point):
		for spot: Node2D in collection_spots.get_children():
			if not spot.is_queued_for_deletion() and Rect2(spot.position - Vector2(40,28), Vector2(80,74)).has_point(point):
				player.walk_to(spot.position, spot, collect_distance)
				return
		player.walk_to(point)

func _on_arrival(target: Node2D) -> void:
	if _transitioning or prep_panel.visible:
		return
	if market.visible:
		if target == vendor and _is_near(vendor, MARKET_REACH):
			_open_panel("shop")
		elif target == exit_gate and _is_near(exit_gate, 56):
			_switch_market(false)
	elif target == merchant and _is_near(merchant, MERCHANT_DISTANCE):
		_switch_market(true)
	elif target == canteen_entrance and _is_near(target, return_distance):
		_enter_canteen()
	elif target.get_parent() == collection_spots and _is_near(target, collect_distance):
		_collect(target)

func _switch_market(entering: bool) -> void:
	market.visible = entering
	$Map.visible = not entering
	player.collision_mask = 2 if entering else 1
	player.global_position = Vector2(576, 326 if entering else 274)
	player.configure_room(market if entering else $Map)
	player.set_interaction_hint("")
	status_label.text = tr("点击上方摊主购物。点击下方出口或按 Esc 返回花园。") if entering else tr("向南走到食堂开始营业。")
	GameState.chime("open")
	_refresh_hud()

func _handle_panel_shortcut(key: Key) -> void:
	var kind: String = "bag"
	if key == KEY_R:
		kind = "recipes"
	elif key == KEY_M:
		kind = "menu"
	if prep_panel.visible and prep_panel.panel_kind == kind:
		prep_panel.close_panel()
	else:
		_open_panel(kind)

func _open_panel(kind: String) -> void:
	if _transitioning or letter.visible:
		return
	player.controls_enabled = false
	player.set_interaction_hint("")
	prep_panel.open_panel(kind)

func _on_panel_closed() -> void:
	player.controls_enabled = not _transitioning

func _on_panel_changed(message: String) -> void:
	_refresh_hud()
	status_label.text = message

func _refresh_hud() -> void:
	inventory_label.text = tr("第 %d 天   /   白天备货      体力 %d/%d      铜币 %d      菜单 %d/%d") % [
		GameState.day_number, stamina, max_stamina, GameState.money,
		GameState.active_menu.size(), GameState.MENU_LIMIT
	]

func _is_near(target: Node2D, distance: float) -> bool:
	return player.global_position.distance_squared_to(target.global_position) <= distance * distance

func _get_interaction_hint() -> String:
	if market.visible:
		if _is_near(vendor, MARKET_REACH):
			return tr("[E] 打开商店")
		if _is_near(exit_gate, 56):
			return tr("返回花园")
		return ""
	if _is_near(merchant, MERCHANT_DISTANCE):
		return tr("进入市场")
	if _is_near(canteen_entrance, return_distance):
		return tr("[E] 开始夜间营业")
	var spot := _find_nearest_spot()
	if spot == null:
		return ""
	var ingredient := _ingredient_at(spot)
	var cost: int = int(ingredient["stamina"])
	if stamina < cost:
		return tr("需要 %d 点体力") % cost
	return tr("[E] 采集%s · 体力 %d") % [tr(ingredient["name"]), cost]

func _find_nearest_spot() -> Node2D:
	var nearest: Node2D = null
	var closest: float = collect_distance * collect_distance
	for child in collection_spots.get_children():
		var spot := child as Node2D
		if spot == null or spot.is_queued_for_deletion() or not spot.has_meta("ingredient_id"):
			continue
		var distance: float = player.global_position.distance_squared_to(spot.global_position)
		if distance <= closest:
			nearest = spot
			closest = distance
	return nearest

func _ingredient_at(spot: Node2D) -> Dictionary:
	return GameState.catalog.ingredients[str(spot.get_meta("ingredient_id"))]

func _collect(spot: Node2D) -> void:
	var ingredient_id: String = str(spot.get_meta("ingredient_id"))
	var ingredient := _ingredient_at(spot)
	var cost: int = int(ingredient["stamina"])
	if stamina < cost:
		status_label.text = tr("体力不足：采集%s需要 %d 点，当前只有 %d 点。") % [tr(ingredient["name"]), cost, stamina]
		return
	GameState.chime("pick")
	stamina -= cost
	GameState.add_ingredient(ingredient_id, 1)
	spot.queue_free()
	_refresh_hud()
	if stamina == 0:
		status_label.text = tr("已采集 1 份%s。体力用完了，可以购物或开始营业。") % tr(ingredient["name"])
	else:
		status_label.text = tr("已采集 1 份%s，消耗 %d 点体力。") % [tr(ingredient["name"]), cost]

func _populate_collection_spots() -> void:
	# Natural produce, pond catches and farm pickups only. Processed food is traded.
	var plots := [
		[Vector2(206, 228), ["greens", "chili", "greens"]],
		[Vector2(206, 430), ["mushroom", "mushroom", "mushroom"]],
		[Vector2(718, 228), ["fish", "fish", "fish"]],
		[Vector2(718, 430), ["egg", "egg", "pork"]]
	]
	for plot in plots:
		for column in 3:
			var id: String = plot[1][column]
			_add_collection_spot(id, GameState.catalog.ingredients[id], plot[0] + Vector2(column * 112, 0))
	for spec in [[Vector2(160,364), "菌木"], [Vector2(672,364), "鸡舍与牧场货箱"]]:
		var label := Label.new()
		label.position = spec[0]
		label.text = tr(spec[1])
		label.add_theme_font_size_override("font_size", 18)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		$Map.add_child(label)

func _add_collection_spot(id: String, ingredient: Dictionary, location: Vector2) -> void:
	var spot := Node2D.new()
	spot.set_meta("ingredient_id", id)
	spot.position = location
	collection_spots.add_child(spot)

	var outline := Polygon2D.new()
	outline.polygon = PackedVector2Array([
		Vector2(-16, -20), Vector2(16, -20), Vector2(21, -15), Vector2(21, 15),
		Vector2(16, 20), Vector2(-16, 20), Vector2(-21, 15), Vector2(-21, -15)
	])
	outline.color = Color("#303a2e")
	spot.add_child(outline)

	var backing := Polygon2D.new()
	backing.polygon = outline.polygon
	backing.scale = Vector2(0.85, 0.85)
	var color_hex: String = str(ingredient.get("color", "ac9964"))
	if not color_hex.begins_with("#"):
		color_hex = "#" + color_hex
	backing.color = Color.from_string(color_hex, Color("#ac9964")).darkened(0.4)
	spot.add_child(backing)

	var icon := Sprite2D.new()
	icon.texture = GameState.catalog.icon(id)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if icon.texture != null:
		var longest: float = maxf(icon.texture.get_width(), icon.texture.get_height())
		if longest > 0.0:
			icon.scale = Vector2.ONE * (32.0 / longest)
	spot.add_child(icon)

	var caption := Label.new()
	caption.position = Vector2(-50.0, 22.0)
	caption.size = Vector2(100.0, 24.0)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.text = tr(ingredient["name"])
	caption.add_theme_font_size_override("font_size", 14)
	caption.add_theme_color_override("font_color", Color("#fff3d6"))
	caption.add_theme_color_override("font_outline_color", Color("#253025"))
	caption.add_theme_constant_override("outline_size", 4)
	spot.add_child(caption)

func _enter_canteen() -> void:
	for id in GameState.active_menu:
		if GameState.is_recipe_unlocked(id) and GameState.catalog.portions(id) > 0:
			GameState.chime("open")
			_change_scene("res://restaurant/shifts/nighttime.tscn")
			return
	_open_panel("menu")
	prep_panel.show_notice(tr("库存不足，选择有余料的菜或先补货。"))

func _return_to_title() -> void:
	_change_scene("res://main_menu.tscn")

func _change_scene(path: String) -> void:
	_transitioning = true
	player.controls_enabled = false
	var error := get_tree().change_scene_to_file(path)
	if error != OK:
		_transitioning = false
		player.controls_enabled = not prep_panel.visible
		var message: String = tr("无法切换场景：%s") % error_string(error)
		status_label.text = message
		if prep_panel.visible:
			prep_panel.show_notice(message)
