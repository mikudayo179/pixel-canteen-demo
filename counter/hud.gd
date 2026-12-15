extends Control

signal tool_clicked(key: String)
signal inspect_requested(key: String)
signal action_requested
signal talk_requested
signal dismissed
signal close_requested
signal orders_requested
signal bag_requested

var clock_label: Label
var tray_label: Label
var hint: Label
var active: Panel
var heading: Label
var line: Label
var chat: Button
var action: Button
var orders: Panel
var order_rows: Array[Button] = []
var finish: Button
var kitchen: Dictionary = {}
var orders_button: Button
var bag: Button

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	var strip := _panel(self, Rect2(0,0,1152,46), "141524f5",0)
	clock_label = _label(strip,Rect2(24,0,547,45),18,"ffe4b0")
	tray_label = _label(strip,Rect2(466,0,320,45),16,"91e7d7")
	bag = _button(strip,Rect2(790,5,104,35),tr("随身背包"))
	bag.pressed.connect(func(): bag_requested.emit())
	orders_button = _button(strip,Rect2(902,5,113,35),tr("查看订单"))
	orders_button.pressed.connect(func(): orders_requested.emit())
	finish = _button(strip,Rect2(1023,5,114,35),tr("收店"))
	finish.pressed.connect(func(): close_requested.emit())
	hint = _label(self,Rect2(46,566,1060,52),19,"ffe6b7")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_outline_color",Color("#100f1afa"))
	hint.add_theme_constant_override("outline_size",7)
	for i in 3:
		var key: String = ["wok","grill","pot"][i]
		var button := _button(self,Rect2(864+96*i,368,86,35),tr(GameState.Catalog.STATION_NAMES[key]))
		button.add_theme_font_size_override("font_size",15)
		button.pressed.connect(tool_clicked.emit.bind(key))
		kitchen[key] = button
	active = _panel(self,Rect2(80,524,992,110),"211c29fa")
	heading = _label(active,Rect2(24,8,550,35),19,"ffd089")
	line = _label(active,Rect2(24,42,571,60),17,"f5e9d9")
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	chat = _button(active, Rect2(610,34,129,44),tr("交谈"))
	action = _button(active, Rect2(752,34,155,44),"")
	var back := _button(active,Rect2(925,34,44,44),"×")
	back.pressed.connect(func(): dismissed.emit())
	chat.pressed.connect(func(): talk_requested.emit())
	action.pressed.connect(func(): action_requested.emit())
	active.hide()
	orders = _panel(self,Rect2(95,521,962,115),"151f2afa")
	for i in 3:
		var ticket := _button(orders,Rect2(14+i*312,14,305,87),"")
		ticket.add_theme_font_size_override("font_size",16)
		ticket.pressed.connect(inspect_requested.emit.bind(["mint","amber","violet"][i]))
		order_rows.append(ticket)
	orders.hide()

func focus_person(title: String, words: String, choice: String, repeat: bool) -> void:
	orders.hide()
	hint.hide()
	active.show()
	heading.text = title
	line.text = words
	action.visible = choice != ""
	action.text = choice
	chat.text = tr("再听听") if repeat else tr("交谈")
	chat.position.x = 610 if action.visible else 763

func show_actions(enabled: bool) -> void:
	for button: Button in [bag,orders_button,finish]:
		button.visible = enabled
	for button: Button in kitchen.values():
		button.visible = enabled

func clear() -> void:
	active.hide()
	orders.hide()
	hint.show()

func _panel(parent: Control, rect: Rect2, color: String, border := 2) -> Panel:
	var node := Panel.new()
	node.position = rect.position
	node.size = rect.size
	node.add_theme_stylebox_override("panel", _style(color,"ab7451",border))
	parent.add_child(node)
	return node

func _label(parent: Control, rect: Rect2, font_size: int, color: String) -> Label:
	var field := Label.new()
	field.position = rect.position
	field.size = rect.size
	field.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	field.add_theme_color_override("font_color",Color(color))
	field.add_theme_font_size_override("font_size",font_size)
	parent.add_child(field)
	return field

func _style(fill: String, edge: String, border: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(fill)
	style.border_color = Color(edge)
	style.set_border_width_all(border)
	return style

func _button(parent: Control, rect: Rect2, caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size",17)
	button.add_theme_color_override("font_color",Color("#ffe6b8"))
	button.add_theme_stylebox_override("normal",_style("342634","935637",1))
	button.add_theme_stylebox_override("hover",_style("693933","f6ae62",2))
	button.add_theme_stylebox_override("pressed",_style("734233","f5d186",2))
	button.position = rect.position
	button.size = rect.size
	parent.add_child(button)
	return button
