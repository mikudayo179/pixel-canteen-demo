extends Node2D

const PlayerScript = preload("res://player.gd")
const PrepPanel = preload("res://day_prep_panel.gd")
const MERCHANT_DISTANCE: float = 80.0
const PLOT_COLUMNS: int = 3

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

var stamina: int = 0
var _transitioning: bool = false

func _ready() -> void:
	stamina = max_stamina
	_populate_collection_spots()
	_refresh_hud()
	status_label.text = tr("靠近食材按 E 采集，按 M 换菜单。备好后向下走，到食堂按 E 开店。")
	if GameState.last_save_error != OK:
		status_label.text = tr("无法写入存档，本次进度可能丢失。")

	prep_panel.closed.connect(_on_panel_closed)
	prep_panel.changed.connect(_on_panel_changed)
	prep_panel.title_requested.connect(_return_to_title)
	$HUD/QuickBar/BagButton.pressed.connect(_open_panel.bind("bag"))
	$HUD/QuickBar/RecipesButton.pressed.connect(_open_panel.bind("recipes"))
	$HUD/QuickBar/MenuButton.pressed.connect(_open_panel.bind("menu"))
	$HUD/QuickBar/PauseButton.pressed.connect(_open_panel.bind("pause"))

func _process(_delta: float) -> void:
	if prep_panel.visible or _transitioning:
		player.set_interaction_hint("")
		return
	player.set_interaction_hint(_get_interaction_hint())

func _unhandled_input(event: InputEvent) -> void:
	if _transitioning:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key: Key = event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
		match key:
			KEY_ESCAPE:
				get_viewport().set_input_as_handled()
				if prep_panel.visible:
					prep_panel.close_panel()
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
	if not event.is_action_pressed("interact"):
		return

	if _is_near(merchant, MERCHANT_DISTANCE):
		get_viewport().set_input_as_handled()
		_open_panel("shop")
		return
	if _is_near(canteen_entrance, return_distance):
		get_viewport().set_input_as_handled()
		_enter_canteen()
		return

	var spot := _find_nearest_spot()
	if spot != null:
		get_viewport().set_input_as_handled()
		_collect(spot)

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
	if _transitioning:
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
	if _is_near(merchant, MERCHANT_DISTANCE):
		return tr("[E] 打开商店")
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
	# 左右两块地各有一份相同的材料；新的一天从新场景重建采集点。
	var index: int = 0
	for key in GameState.catalog.ingredients.keys():
		var id: String = str(key)
		var ingredient: Dictionary = GameState.catalog.ingredients[id]
		var row: int = floori(float(index) / PLOT_COLUMNS)
		var column: int = index % PLOT_COLUMNS
		var y: float = 220.0 if row == 0 else 382.0 + 78.0 * (row - 1)
		var x: float = 206.0 + 112.0 * column
		_add_collection_spot(id, ingredient, Vector2(x, y))
		_add_collection_spot(id, ingredient, Vector2(x + 514.0, y))
		index += 1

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
			_change_scene("res://nighttime.tscn")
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
