extends Label

const ICONS := preload("res://assets/street_stats.svg")
const ICON_X := [42, 327, 544, 830, 978]
const MINT := Color("76e4c5")
const GOLD := Color("ffca83")

var stamina := 0
var capacity := 1
var clock := Label.new()
var energy := Label.new()
var wallet := Label.new()
var menu := Label.new()
var sky := Label.new()

func _ready() -> void:
	# Keep the existing label for the map name. Use fixed columns so buying
	# supplies or changing maps never moves the clock or the energy meter.
	for item in [[clock,1], [energy,2], [wallet,3], [menu,4]]:
		var label: Label = item[0]
		label.position.x = ICON_X[item[1]] + 34
		label.size.y = size.y
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.mouse_filter = MOUSE_FILTER_IGNORE
		label.add_theme_font_size_override("font_size", 19)
		add_child(label)
	sky.position = Vector2(207,0)
	sky.size = Vector2(84,62)
	sky.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sky.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	sky.mouse_filter = MOUSE_FILTER_IGNORE
	sky.add_theme_font_size_override("font_size",15)
	sky.add_theme_color_override("font_color",Color("9ec4cf"))
	add_child(sky)
	clock.add_theme_color_override("font_color", Color("c1d9e8"))
	wallet.add_theme_color_override("font_color", GOLD)
	menu.add_theme_color_override("font_color", Color("ffe7cc"))

func refresh(current: int, maximum: int) -> void:
	stamina = current
	capacity = maximum
	text = GameState.place_name("daytime", GameState.current_map)
	sky.text = tr({"clear":"晴","overcast":"阴","rain":"雨"}.get(GameState.story.weather(),""))
	# Never let weather crowd out a long translated place name.
	var used := get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,get_theme_font_size("font_size")).x
	sky.visible = GameState.current_map=="street" and used<128 and not GameState.story.run.is_empty()
	clock.text = tr("第 %d 天") % GameState.day_number + "  /  " + GameState.time_text()
	energy.text = tr("体力 %d/%d") % [current, maximum]
	energy.add_theme_color_override("font_color", MINT if current > 1 else GOLD)
	wallet.text = "$%d" % GameState.money
	menu.text = tr("菜单 %d/%d") % [GameState.active_menu.size(), GameState.MENU_LIMIT]
	queue_redraw()

func _draw() -> void:
	for i in ICON_X.size():
		draw_texture_rect_region(ICONS, Rect2(ICON_X[i], 20, 24, 24), Rect2(24*i, 0, 24, 24))
	for x in [308, 798, 946]:
		draw_rect(Rect2(x, 20, 2, 24), Color("304150"))
	for i in capacity:
		var left := roundi(88.0 * i / capacity)
		var right := roundi(88.0 * (i + 1) / capacity)
		var gap := 3 if capacity < 16 else 1
		var color := MINT if stamina > 1 else GOLD
		draw_rect(Rect2(696 + left, 26, right - left - gap, 12), color if i < stamina else Color("344657"))
	draw_rect(Rect2(0, 62, 1152, 2), Color("32445a"))
