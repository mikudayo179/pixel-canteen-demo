extends Control

signal closed
signal purchased
signal changed(message: String)
signal title_requested


var autosave := false
var panel_kind: String = ""
var _inset := Control.new()
var _menu_strip := HBoxContainer.new()
var _heading: Label
var _subtitle: Label
var _note: Label
var _scroll: ScrollContainer
var _rows: VBoxContainer
var _stock_labels: Dictionary = {}
var _action_buttons: Dictionary = {}
var _bag_slots: Dictionary = {}
var _detail_icon: TextureRect
var _detail_title: Label
var _detail_tags: Label
var _detail_source: Label
var _detail_stock: Label

func _ready() -> void:
	_build_layout()
	hide()

func open_panel(kind: String) -> void:
	panel_kind = kind
	var paused := kind == "pause"
	_inset.anchor_left = 0.25 if paused else 0.12
	_inset.anchor_right = 1.0 - _inset.anchor_left
	_inset.anchor_top = 0.16 if paused else 0.09
	_inset.anchor_bottom = 1.0 - _inset.anchor_top
	_menu_strip.visible = kind == "menu"
	_rows.add_theme_constant_override("separation", 18 if paused else 7)
	_note.text = ""
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	_stock_labels.clear()
	_action_buttons.clear()
	_bag_slots.clear()

	match kind:
		"shop":
			_heading.text = tr("食材商店")
			_populate_shop()
		"bag":
			_heading.text = tr("食材背包")
			_build_bag()
		"recipes":
			_heading.text = tr("菜谱")
			_populate_recipes(false)
		"menu":
			_heading.text = tr("今晚菜单")
			_populate_recipes(true)
		"pause":
			_heading.text = tr("暂停")
			_populate_pause()

	_refresh_rows()
	show()
	_scroll.set_deferred("scroll_vertical", 0)

func close_panel() -> void:
	hide()
	panel_kind = ""
	closed.emit()

func show_notice(message: String) -> void:
	_note.text = message

func _build_layout() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var dim := ColorRect.new()
	dim.color = Color("05091ac9")
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE

	add_child(_inset)
	_inset.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var panel := PanelContainer.new()
	_inset.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame := _card_style(Color("10192b"), Color("405570"))
	frame.border_width_top = 3
	frame.shadow_size = 10
	frame.shadow_color = Color("04081699")
	panel.add_theme_stylebox_override("panel", frame)
	var padding := MarginContainer.new()
	padding.add_theme_constant_override("margin_left", 26)
	padding.add_theme_constant_override("margin_right", 26)
	padding.add_theme_constant_override("margin_top", 20)
	padding.add_theme_constant_override("margin_bottom", 20)
	panel.add_child(padding)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 9)
	padding.add_child(column)

	var header := HBoxContainer.new()
	column.add_child(header)
	_heading = _label("", 28, Color("#ffe2a4"))
	_heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_heading)
	var close_button := _button(tr("关闭 · Esc"))
	header.add_child(close_button)
	close_button.pressed.connect(close_panel)

	_subtitle = _label("", 17, Color("#b7cbdf"))
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_subtitle)
	_menu_strip.add_theme_constant_override("separation", 8)
	column.add_child(_menu_strip)
	for i in GameState.MENU_LIMIT:
		var slot := _button("")
		slot.clip_text = true
		slot.expand_icon = true
		slot.texture_filter = TEXTURE_FILTER_NEAREST
		slot.add_theme_constant_override("icon_max_width", 26)
		slot.custom_minimum_size.y = 40
		slot.size_flags_horizontal = SIZE_EXPAND_FILL
		slot.add_theme_font_size_override("font_size", 15)
		slot.add_theme_stylebox_override("normal", _card_style(Color("194443"), Color("4a9688")))
		slot.pressed.connect(_remove_slot.bind(i))
		_menu_strip.add_child(slot)

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_scroll)

	_rows = VBoxContainer.new()
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_rows)

	_note = _label("", 16, Color("#ffcf85"))
	_note.custom_minimum_size.y = 22.0
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_note)

func _build_bag() -> void:
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 28)
	_rows.add_child(body)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	body.add_child(grid)
	var ids := GameState.catalog.ingredients.keys()
	var capacity := maxi(15, ceili(ids.size() / 5.0) * 5)
	for index in capacity:
		var slot := Button.new()
		slot.custom_minimum_size = Vector2(88, 88)
		grid.add_child(slot)
		var id: String = ids[index] if index < ids.size() else ""
		var empty := id.is_empty()
		slot.focus_mode = Control.FOCUS_NONE if empty else Control.FOCUS_ALL
		slot.disabled = empty
		slot.add_theme_stylebox_override("disabled", _card_style(Color("#131d2d"), Color("#263649")))
		slot.add_theme_stylebox_override("hover", _card_style(Color("#3b516b"), Color("#ffbc6a")))
		slot.add_theme_stylebox_override("pressed", _card_style(Color("#21354e"), Color("#ffcc78")))
		if empty:
			continue
		slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_bag_slots[id] = slot
		var quantity := int(GameState.inventory.get(id, 0))
		var icon := TextureRect.new()
		icon.texture = GameState.catalog.icon(id)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.position = Vector2(20, 12)
		icon.size = Vector2(48, 48)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if quantity == 0:
			icon.modulate.a = 0.32
		slot.add_child(icon)
		var count := _label("×%d" % quantity, 16, Color("9bdacb" if quantity>0 else "e9ad87"))
		count.position = Vector2(4, 58)
		count.size = Vector2(76, 24)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		slot.add_child(count)
		slot.mouse_entered.connect(_inspect_slot.bind(id))
		slot.focus_entered.connect(_inspect_slot.bind(id))
		slot.pressed.connect(_inspect_slot.bind(id))

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 8)
	body.add_child(info)
	_detail_icon = TextureRect.new()
	_detail_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_detail_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_detail_icon.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_detail_icon.custom_minimum_size = Vector2(64, 64)
	info.add_child(_detail_icon)
	_detail_title = _label("", 25, Color("#ffe5a2"))
	_detail_stock = _label("", 16, Color("#d7e2ed"))
	_detail_tags = _label("", 17, Color("#a8dcd8"))
	_detail_source = _label("", 17, Color("#a8dcd8"))
	for field in [_detail_title, _detail_stock, _detail_tags, _detail_source]:
		field.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(field)
	_note.text = tr("选择一格查看来源与口味")
	if not ids.is_empty():
		_inspect_slot(ids[0])

func _inspect_slot(id: String) -> void:
	if panel_kind != "bag" or not _bag_slots.has(id):
		return
	var item: Dictionary = GameState.catalog.ingredients[id]
	_detail_icon.texture = GameState.catalog.icon(id)
	_detail_title.text = tr(item.name)
	_detail_stock.text = tr("库存 %d  ·  市价 $%d") % [GameState.inventory.get(id, 0), item.buy_price]
	_detail_tags.text = tr("属性") + "\n" + GameState.catalog.tag_names(item.tags)
	var source: String = item.get("source", "市场")
	var location := tr(source) if source == "市场" else tr("%s  /  市场") % tr(source)
	_detail_source.text = tr("获取地点") + "\n" + location
	for key in _bag_slots:
		var selected: bool = key == id
		_bag_slots[key].add_theme_stylebox_override("normal", _card_style(
				Color("#314457") if selected else Color("#1e3046"),
				Color("#ffce79") if selected else Color("#364d69")))

func _populate_shop() -> void:
	for key in GameState.catalog.ingredients.keys():
		var id: String = str(key)
		var ingredient: Dictionary = GameState.catalog.ingredients[id]
		var row := _add_row(id, tr(ingredient["name"]), _tag_caption(ingredient))
		var stock := _label("", 16, Color("#bcd1de"))
		stock.custom_minimum_size.x = 162.0
		row.add_child(stock)
		_stock_labels[id] = stock
		var buy_button := _button("")
		buy_button.custom_minimum_size.x = 150.0
		buy_button.pressed.connect(_buy_ingredient.bind(id))
		row.add_child(buy_button)
		_action_buttons[id] = buy_button

func _populate_recipes(for_menu: bool) -> void:
	for key in GameState.catalog.recipes.keys():
		var id: String = str(key)
		if not GameState.story.run.is_empty() and GameState.day_number==1 and id not in GameState.active_menu:
			continue
		var recipe: Dictionary = GameState.catalog.recipes[id]
		var needs: PackedStringArray = []
		var ingredients: Dictionary = recipe["ingredients"]
		for ingredient_key in ingredients.keys():
			var ingredient_id: String = str(ingredient_key)
			var ingredient: Dictionary = GameState.catalog.ingredients.get(ingredient_id, {})
			needs.append("%s×%d" % [tr(ingredient.get("name", ingredient_id)), ingredients[ingredient_key]])
		var station: String = str(GameState.Catalog.STATION_NAMES.get(recipe["station"], recipe["station"]))
		var detail: String = tr("%s  ·  %s  ·  %.1f 秒  ·  售价 %d") % [
			" + ".join(needs), tr(station), float(recipe["seconds"]), int(recipe["price"])
		]
		var portions := GameState.catalog.portions(id)
		if portions>0:
			detail += tr("  ·  可做 %d 份") % portions
		else:
			var missing := PackedStringArray()
			for item: String in ingredients:
				if GameState.inventory.get(item,0)<ingredients[item]:
					missing.append(tr(GameState.catalog.ingredients[item].name))
			detail += "  ·  " + tr("缺 %s") % " / ".join(missing)
		var tags: String = _tag_caption(recipe)
		if not tags.is_empty():
			detail += "\n" + tags
		var description: String = tr(recipe.get("description", ""))
		if not description.is_empty() and not for_menu:
			detail += "\n" + description
		var row := _add_row(id, tr(recipe["name"]), detail)
		if for_menu:
			var menu_button := _button("")
			menu_button.custom_minimum_size.x = 150.0
			menu_button.pressed.connect(_toggle_recipe.bind(id))
			row.add_child(menu_button)
			_action_buttons[id] = menu_button
		elif not GameState.is_recipe_unlocked(id):
			row.add_child(_label(tr("第 %d 天解锁") % int(recipe["unlock_day"]), 16, Color("#bcd1de")))

func _tag_caption(entry: Dictionary) -> String:
	var tags: PackedStringArray = []
	for tag in entry.get("tags", []):
		tags.append(tr(tag))
	if tags.is_empty():
		return ""
	return " / ".join(tags)

func _populate_pause() -> void:
	var controls := _label(tr("WASD / 方向键移动  ·  E 互动\nB 背包  ·  R 菜谱  ·  M 今晚菜单"), 18, Color("#c1d9e8"))
	controls.add_theme_constant_override("line_spacing", 7)
	controls.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rows.add_child(controls)
	var volume := preload("res://restaurant/audio_controls.gd").new()
	volume.theme = preload("res://restaurant/title_theme.tres")
	_rows.add_child(volume)
	var resume := _button(tr("继续准备"))
	resume.custom_minimum_size.y = 46
	resume.add_theme_stylebox_override("normal", _card_style(Color("863e2b"), Color("ed9b59")))
	resume.pressed.connect(close_panel)
	_rows.add_child(resume)
	var title_button := _button(tr("保存并返回主菜单") if autosave else tr("返回标题"))
	title_button.custom_minimum_size.y = 42
	title_button.pressed.connect(func():
		if not autosave and title_button.text != tr("确认返回标题"):
			title_button.text = tr("确认返回标题")
			return
		title_requested.emit()
	)
	_rows.add_child(title_button)

func _add_row(id: String, row_title: String, detail: String) -> HBoxContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _card_style(Color("#1a293f"), Color("#2e435d")))
	_rows.add_child(card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.custom_minimum_size.y = 45.0
	card.add_child(row)

	var icon := TextureRect.new()
	icon.texture = GameState.catalog.icon(id)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(32.0, 32.0)
	row.add_child(icon)

	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.alignment = BoxContainer.ALIGNMENT_CENTER
	details.add_theme_constant_override("separation", 2)
	row.add_child(details)
	details.add_child(_label(row_title, 19, Color("#fff3d6")))
	if not detail.is_empty():
		var caption := _label(detail, 15, Color("#bcd1de"))
		caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		details.add_child(caption)
	return row

func _remove_slot(index: int) -> void:
	if panel_kind == "menu" and index < GameState.active_menu.size():
		_toggle_recipe(GameState.active_menu[index])

func _refresh_menu_strip() -> void:
	for i in _menu_strip.get_child_count():
		var slot := _menu_strip.get_child(i) as Button
		slot.disabled = i >= GameState.active_menu.size()
		if slot.disabled:
			slot.text = "—"
			slot.icon = null
			slot.tooltip_text = ""
		else:
			var id: String = GameState.active_menu[i]
			var dish := tr(GameState.catalog.recipes[id].name)
			slot.text = dish + "  ×"
			slot.icon = GameState.catalog.icon(id)
			slot.tooltip_text = tr("移出菜单") + "  ·  " + dish

func _refresh_rows() -> void:
	match panel_kind:
		"shop":
			_subtitle.text = tr("余额 %d  ·  点击购买，每次购入 1 份") % GameState.money
		"bag":
			_subtitle.text = tr("备货库存  ·  铜币 %d") % GameState.money
		"recipes":
			_subtitle.text = tr("查看食材、厨具、制作时间和售价")
		"menu":
			_refresh_menu_strip()
			_subtitle.text = tr("已选 %d / %d  ·  至少保留 1 道菜") % [GameState.active_menu.size(), GameState.MENU_LIMIT]
		"pause":
			if autosave:
				_subtitle.text = tr("已自动保存") if GameState.last_save_error == OK else tr("暂时无法存档，请检查磁盘。")
			else:
				_subtitle.text = tr("返回标题后，本日未结算的准备进度会丢失。")

	for key in _stock_labels:
		var stock: Label = _stock_labels[key]
		stock.add_theme_color_override("font_color",Color("8fd8c5" if GameState.inventory.get(key,0)>0 else "ecb88c"))
		stock.text = tr("持有 %d  /  余货 %d") % [GameState.inventory.get(key, 0), GameState.market_stock.get(key, 0)]

	for key in _action_buttons:
		var button: Button = _action_buttons[key]
		if panel_kind == "shop":
			var ingredient: Dictionary = GameState.catalog.ingredients[key]
			var price: int = int(ingredient["buy_price"])
			var sold_out := int(GameState.market_stock.get(key, 0)) <= 0
			button.disabled = sold_out or GameState.money < price
			button.add_theme_color_override("font_disabled_color",Color("9dabbc" if sold_out else "efad82"))
			button.add_theme_color_override("font_color",Color("ffcf89"))
			var action: String = tr("余额不足") if button.disabled else tr("购买")
			button.text = "%s · $%d" % [tr("售罄") if sold_out else action, price]
		else:
			var recipe: Dictionary = GameState.catalog.recipes[key]
			var selected: bool = key in GameState.active_menu
			button.disabled = not GameState.is_recipe_unlocked(str(key))
			if button.disabled:
				button.text = tr("第 %d 天解锁") % int(recipe["unlock_day"])
			else:
				button.text = tr("移出菜单") if selected else tr("加入菜单")
				# Recipes already on the menu match their pinned slot.
				var fill := Color("194443") if selected else Color("293c53")
				var border := Color("4a9688") if selected else Color("506785")
				button.add_theme_stylebox_override("normal", _card_style(fill, border))

func _buy_ingredient(id: String) -> void:
	var ingredient: Dictionary = GameState.catalog.ingredients[id]
	if not GameState.buy_ingredient(id):
		show_notice(tr("余额不足。"))
		_refresh_rows()
		return
	var message: String = tr("已购买 1 份%s，花费 %d 铜币。") % [tr(ingredient["name"]), int(ingredient["buy_price"])]
	GameState.chime("pick")
	purchased.emit()
	show_notice(message)
	_refresh_rows()
	changed.emit(message)

func _toggle_recipe(id: String) -> void:
	if not GameState.is_recipe_unlocked(id):
		return
	var recipe: Dictionary = GameState.catalog.recipes[id]
	var verb: String
	if id in GameState.active_menu:
		if GameState.active_menu.size() <= 1:
			show_notice(tr("菜单至少需要保留 1 道菜。"))
			return
		GameState.active_menu.erase(id)
		verb = tr("已移出")
	else:
		if GameState.active_menu.size() >= GameState.MENU_LIMIT:
			show_notice(tr("菜单最多可以放入 %d 道菜。") % GameState.MENU_LIMIT)
			return
		GameState.active_menu.append(id)
		verb = tr("已加入")
	var message: String = "%s  /  %s" % [verb, tr(recipe["name"])]
	GameState.chime("pick")
	show_notice(message)
	_refresh_rows()
	changed.emit(message)

func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _button(value: String) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(118.0, 34.0)
	button.size_flags_vertical = SIZE_SHRINK_CENTER
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_stylebox_override("focus",_card_style(Color("00000000"),Color("ffce88")))
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Color("#fff3d6"))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_disabled_color", Color("#91a1b8"))
	button.add_theme_stylebox_override("normal", _card_style(Color("#293c53"), Color("#506785")))
	button.add_theme_stylebox_override("hover", _card_style(Color("#3c5771"), Color("#ffb768")))
	button.add_theme_stylebox_override("pressed", _card_style(Color("#1e2e47"), Color("#ffb768")))
	button.add_theme_stylebox_override("disabled", _card_style(Color("#162338"), Color("#293951")))
	return button

func _card_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.corner_detail = 1
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	return style
