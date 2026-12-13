extends Control

signal close_requested
signal cook_requested(recipe_id: String, extra_id: String)

@onready var title_label: Label = $Center/Panel/Padding/Content/Heading/Title
@onready var recipe_list: ItemList = $Center/Panel/Padding/Content/Selection/Recipes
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

func _ready() -> void:
	recipe_list.item_selected.connect(_select_recipe)
	extra_option.item_selected.connect(_on_extra_selected)
	start_button.pressed.connect(_confirm)
	close_button.pressed.connect(func() -> void: close_requested.emit())

func open_for(station_id: String, station_name: String) -> void:
	# 菜单是正式营业前选择好的菜谱，这里只显示该厨具能做的菜。
	title_label.text = "%s · 选择菜谱" % station_name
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
		recipe_list.add_item(str(recipe.get("name", recipe_id)), GameState.catalog.icon(recipe_id))

	_fill_extras()
	show()
	if not _recipe_ids.is_empty():
		recipe_list.select(0)
		_select_recipe(0)
	else:
		_refresh_details()

func close_panel() -> void:
	extra_option.get_popup().hide()
	hide()

func set_feedback(message: String) -> void:
	feedback.text = message

func _fill_extras() -> void:
	extra_option.clear()
	extra_option.add_item("不加配料")
	extra_option.set_item_metadata(0, "")
	for ingredient_id in GameState.catalog.ingredients:
		var id := str(ingredient_id)
		var available: int = int(GameState.inventory.get(id, 0))
		if available <= 0:
			continue
		var details: Dictionary = GameState.catalog.ingredients[id]
		var title := "%s ×%d" % [str(details.get("name", id)), available]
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
		dish_name.text = "暂无可做的菜"
		description.text = "本次营业菜单没有使用这件厨具的菜谱。"
		extra_option.disabled = true
		start_button.disabled = true
		feedback.text = "可去其他厨具查看菜谱。"
		return

	var recipe_id := _recipe_ids[_selected_index]
	var extra_id := _chosen_extra()
	var recipe: Dictionary = GameState.catalog.recipes[recipe_id]
	# 预览使用成品的同一套口味规则，选择辛辣或荤食配料时也会显示标签被替换。
	var preview: Dictionary = GameState.catalog.meal(recipe_id, extra_id, 0)
	var tags: String = "、".join(PackedStringArray(preview.get("tags", [])))
	dish_icon.texture = GameState.catalog.icon(recipe_id)
	dish_name.text = str(preview.get("name", recipe.get("name", recipe_id)))
	description.text = "%s\n烹饪 %.1f 秒 · 基础售价 %d\n口味 · %s" % [
		str(recipe.get("description", "")),
		float(recipe.get("seconds", 0)),
		int(recipe.get("price", 0)),
		tags if not tags.is_empty() else "无"
	]
	extra_option.disabled = false

	# 预览应扣数量与玩家当前库存，确认时食堂脚本会再检查一次库存。
	var costs: Dictionary = GameState.catalog.cost(recipe_id, extra_id)
	for ingredient_id in costs:
		var id := str(ingredient_id)
		var details: Dictionary = GameState.catalog.ingredients.get(id, {})
		_add_ingredient(id, str(details.get("name", id)), int(costs[id]))

	var can_start: bool = GameState.can_consume(costs)
	start_button.disabled = not can_start
	if not can_start:
		feedback.text = "食材不足"
	elif extra_id.is_empty():
		feedback.text = "配料可选，最多添加一种。"
	else:
		feedback.text = "加料提升品质，也可能补充口味标签。"

func _add_ingredient(id: String, title: String, needed: int) -> void:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 8)
	ingredients.add_child(line)

	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(24, 24)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = GameState.catalog.icon(id)
	line.add_child(icon)

	var amount: int = int(GameState.inventory.get(id, 0))
	var label := Label.new()
	label.text = "%s  ×%d（库存 %d）" % [title, needed, amount]
	if amount < needed:
		label.add_theme_color_override("font_color", Color(1.0, 0.56, 0.52))
	line.add_child(label)

func _confirm() -> void:
	if _selected_index >= 0 and _selected_index < _recipe_ids.size():
		cook_requested.emit(_recipe_ids[_selected_index], _chosen_extra())
