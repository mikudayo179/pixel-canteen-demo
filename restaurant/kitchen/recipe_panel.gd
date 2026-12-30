extends Control

signal close_requested
signal cook_requested(recipe_id: String, extra_id: String)

@onready var title_label: Label = $Center/Panel/Padding/Content/Heading/Title
@onready var recipe_list: ItemList = $Center/Panel/Padding/Content/Selection/Side/Recipes
@onready var dish_icon: TextureRect = $Center/Panel/Padding/Content/Selection/Details/RecipeHeader/Icon
@onready var dish_name: Label = $Center/Panel/Padding/Content/Selection/Details/RecipeHeader/Name
@onready var description: Label = $Center/Panel/Padding/Content/Selection/Details/Description
@onready var ingredients: VBoxContainer = $Center/Panel/Padding/Content/Selection/Details/Ingredients
@onready var extra_option: OptionButton = $Center/Panel/Padding/Content/Selection/Details/Extra
@onready var feedback: Label = $Center/Panel/Padding/Content/Buttons/Feedback
@onready var start_button: Button = $Center/Panel/Padding/Content/Buttons/Start
@onready var close_button: Button = $Center/Panel/Padding/Content/Heading/Close

var _recipe_ids: Array[String] = []
var _selected_index: int = -1
var _orders: Dictionary = {}
var picks := {}
var fixed_extra := "*"
var salt_options := HBoxContainer.new()
var salt_level := 0
var guest_name := ""
var choose_salt := false
var preview_order: Callable
@onready var tickets: Label = $Center/Panel/Padding/Content/Selection/Side/Tickets

func _ready() -> void:
	salt_options.hide()
	extra_option.get_parent().add_child(salt_options)
	salt_options.add_theme_constant_override("separation",10)
	var group := ButtonGroup.new()
	var chosen := StyleBoxFlat.new()
	chosen.bg_color = Color("28554b")
	chosen.border_color = Color("85ddbb")
	chosen.set_border_width_all(2)
	for label in ["少盐","正常","多盐"]:
		var option := Button.new()
		option.text = tr(label)
		option.custom_minimum_size.y = 42
		option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		option.toggle_mode = true
		option.button_group = group
		option.add_theme_stylebox_override("pressed",chosen)
		option.add_theme_stylebox_override("hover_pressed",chosen)
		option.pressed.connect(_season.bind(salt_options.get_child_count()+1))
		salt_options.add_child(option)
	recipe_list.item_selected.connect(_select_recipe)
	extra_option.item_selected.connect(_on_extra_selected)
	start_button.pressed.connect(_confirm)
	close_button.pressed.connect(func() -> void: close_requested.emit())

func _season(level: int) -> void:
	salt_level = level
	_refresh_details()

func open_for(station_id: String, station_name: String, orders: Dictionary) -> void:
	picks.clear()
	# Scripted bowls have only one valid recipe. Keep just the actual decision.
	var fixed := fixed_extra!="*"
	$Center/Panel.custom_minimum_size = Vector2(494,0) if fixed else Vector2(850,540)
	recipe_list.get_parent().visible = not fixed
	extra_option.visible = not fixed
	description.visible = not fixed
	ingredients.get_node("../IngredientTitle").visible = not fixed
	ingredients.visible = not fixed
	salt_options.visible = choose_salt
	salt_level = 0
	for button: Button in salt_options.get_children():
		button.set_pressed_no_signal(false)
	_orders = orders
	var tickets_text := PackedStringArray()
	for table: int in _orders:
		var order = _orders[table]
		tickets_text.append("#%d   %s\n       %s" % [table, order.request_label(), order.preference_hint()])
	tickets.text = "\n".join(tickets_text)
	# 菜单是正式营业前选择好的菜谱，这里只显示该厨具能做的菜。
	title_label.text = guest_name+"   ·   "+station_name if fixed else tr("%s · 选择菜谱") % station_name
	_recipe_ids.clear()
	recipe_list.clear()
	_selected_index = -1

	for recipe_id in GameState.active_menu:
		var recipe: Dictionary = GameState.catalog.recipes.get(recipe_id, {})
		if recipe.is_empty() or str(recipe.get("station", "")) != station_id:
			continue
		if int(recipe.get("unlock_day", 1)) > GameState.day_number:
			continue
		_recipe_ids.append(recipe_id)
		recipe_list.add_item(tr(recipe.get("name", recipe_id)), GameState.catalog.icon(recipe_id))

	_fill_extras()
	show()
	if not _recipe_ids.is_empty():
		var first := 0
		for order in _orders.values():
			if order.requested_tag == "" and _recipe_ids.has(order.recipe_id):
				first = _recipe_ids.find(order.recipe_id)
				break
		recipe_list.select(first)
		_select_recipe(first)
	else:
		_refresh_details()

func close_panel() -> void:
	extra_option.get_popup().hide()
	_orders.clear()
	hide()

func set_feedback(message: String) -> void:
	feedback.text = message

func _fill_extras() -> void:
	extra_option.clear()
	extra_option.add_item(tr("不加配料"))
	extra_option.set_item_metadata(0, "")
	for ingredient_id in GameState.catalog.ingredients:
		var id := str(ingredient_id)
		var available: int = int(GameState.inventory.get(id, 0))
		if available <= 0:
			continue
		var details: Dictionary = GameState.catalog.ingredients[id]
		var title := "%s ×%d   /   %s" % [tr(details.get("name", id)), available,
				GameState.catalog.tag_names(details["tags"])]
		var icon: Texture2D = GameState.catalog.icon(id)
		if icon == null:
			extra_option.add_item(title)
		else:
			extra_option.add_icon_item(icon, title)
		extra_option.set_item_metadata(extra_option.item_count - 1, id)

	extra_option.select(0)

func _select_recipe(index: int) -> void:
	_selected_index = index
	# 更换菜谱时重选配料，避免误把上次的加料带到下一道菜。
	extra_option.select(0)
	if fixed_extra!="*":
		for i in extra_option.item_count:
			if extra_option.get_item_metadata(i)==fixed_extra:
				extra_option.select(i)
	_refresh_details()

func _on_extra_selected(_index: int) -> void:
	_refresh_details()

func _chosen_extra() -> String:
	if extra_option.selected < 0:
		return ""
	return str(extra_option.get_item_metadata(extra_option.selected))

func _refresh_details() -> void:
	for child in ingredients.get_children():
		ingredients.remove_child(child)
		child.queue_free()

	if _selected_index < 0 or _selected_index >= _recipe_ids.size():
		dish_icon.texture = null
		dish_name.text = tr("暂无可做的菜")
		description.text = tr("本次营业菜单没有使用这件厨具的菜谱。")
		extra_option.disabled = true
		start_button.disabled = true
		feedback.text = tr("可去其他厨具查看菜谱。")
		return

	var recipe_id := _recipe_ids[_selected_index]
	var extra_id := _chosen_extra()
	var recipe: Dictionary = GameState.catalog.recipes[recipe_id]
	# 预览使用成品的同一套口味规则，选择辛辣或荤食配料时也会显示标签被替换。
	var preview: Dictionary = GameState.catalog.meal(recipe_id, extra_id, 0)
	var tags: String = GameState.catalog.tag_names(preview["tags"])
	dish_icon.texture = GameState.catalog.icon(recipe_id)
	dish_name.text = str(preview.get("name", recipe.get("name", recipe_id)))
	var value := GameState.catalog.market_value(GameState.catalog.cost(recipe_id, extra_id))
	var pair: String = recipe.get("pairing", "")
	var pairing := tr(GameState.catalog.ingredients[pair]["name"]) if GameState.catalog.ingredients.has(pair) else "-"
	description.text = tr("%d 秒   ·   售价 $%d   ·   原料市价 $%d") % [int(recipe["seconds"]), int(recipe["price"]), value]
	description.text += "\n" + tags + "\n" + tr("招牌搭配：%s   ·   基础品质 %d") % [
			pairing, GameState.catalog.quality_for(recipe_id, extra_id, false)]
	extra_option.disabled = fixed_extra!="*"

	# 预览应扣数量与玩家当前库存，确认时食堂脚本会再检查一次库存。
	var costs: Dictionary = GameState.catalog.cost(recipe_id, extra_id)
	var compact := PackedStringArray()
	for ingredient_id in costs:
		var id := str(ingredient_id)
		var details: Dictionary = GameState.catalog.ingredients.get(id, {})
		if costs.size()>3:
			compact.append("%s ×%d [%d]" % [tr(details.name),int(costs[id]),GameState.inventory.get(id,0)])
		else:
			_add_ingredient(id, tr(details.get("name", id)), int(costs[id]))
	if not compact.is_empty():
		var list := Label.new()
		list.text = tr("自动备料  [库存]") + "\n" + "    ".join(compact.slice(0,3)) + "\n" + "    ".join(compact.slice(3))
		list.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ingredients.add_child(list)

	var can_start: bool = GameState.can_consume(costs)
	start_button.disabled = not can_start
	if not can_start:
		feedback.text = tr("食材不足")
	else:
		var matches := PackedStringArray()
		for table: int in _orders:
			var order = _orders[table]
			if order.matches(preview, GameState.active_menu):
				var marker := ""
				for tag: String in order.liked_tags:
					if tag in preview.tags:
						marker = tr(" 喜欢")
				for tag: String in order.avoided_tags:
					if tag in preview.tags:
						marker = tr(" 忌口")
				matches.append("#%d" % table + marker)
		feedback.text = tr("可上桌：") + "   ".join(matches)
		if matches.is_empty():
			if GameState.story.active:
				start_button.disabled = true
				feedback.text = tr("这道菜暂时没有客人点。")
			else:
				feedback.text = tr("暂无匹配的已接订单。可提前制作。")
	if can_start and preview_order.is_valid():
		var plan: Dictionary = preview_order.call(recipe_id,extra_id)
		if plan.has("reason"):
			feedback.text = plan.reason
			start_button.disabled = true
		else:
			feedback.text = tr("本锅给 #%d") % plan.table
			if recipe_id=="noodle_soup" and extra_id.is_empty():
				var tofu := int(plan.left.get("tofu",0))
				feedback.text += "  ·  " + (tr("可加豆腐") if tofu>0 else tr("没有多余豆腐"))
	if _first_bowl():
		if recipe_id!="egg_rice" or not can_start:
			start_button.disabled = true
			feedback.text = tr("先做拾荒者的蛋炒饭。") if can_start else tr("食材不足")
		elif not (picks.get("rice",false) and picks.get("egg",false)):
			start_button.disabled = true
			feedback.text = tr("勾选大米和鸡蛋后开火。")
	if fixed_extra!="*" and fixed_extra!=extra_id:
		start_button.disabled = true
		feedback.text = tr("食材不足")
	elif choose_salt and salt_level==0 and can_start:
		start_button.disabled = true
		feedback.text = tr("请选择盐量")
	elif fixed_extra!="*" and not start_button.disabled:
		feedback.text = tr("已备好食材") + "   ·   " + tr("%.1f 秒") % recipe.seconds
	feedback.modulate = Color.WHITE if can_start else Color("#ff9189")

func _first_bowl() -> bool:
	return GameState.story.run.is_empty() and GameState.story.active and GameState.day_number==1 and GameState.completed_order_count==0

func _pick_ingredient(checked: bool,id: String) -> void:
	picks[id] = checked
	_refresh_details()

func _add_ingredient(id: String, title: String, needed: int) -> void:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 8)
	ingredients.add_child(line)
	if _first_bowl() and id in ["rice","egg"]:
		var pick := CheckBox.new()
		pick.name = id
		pick.button_pressed = picks.get(id,false)
		pick.toggled.connect(_pick_ingredient.bind(id))
		line.add_child(pick)

	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(24, 24)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = GameState.catalog.icon(id)
	line.add_child(icon)

	var amount: int = int(GameState.inventory.get(id, 0))
	var label := Label.new()
	label.text = tr("%s  ×%d（库存 %d）") % [title, needed, amount]
	if amount < needed:
		label.add_theme_color_override("font_color", Color(1.0, 0.56, 0.52))
	line.add_child(label)

func _confirm() -> void:
	if visible and not start_button.disabled and _selected_index >= 0 and _selected_index < _recipe_ids.size():
		cook_requested.emit(_recipe_ids[_selected_index], _chosen_extra())
