extends "res://counter/panel_ui.gd"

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
	var strip := _panel(self, Rect2(0,0,1152,46), "101c2bf5",0)
	_panel(strip,Rect2(0,45,1152,1),"415462",0).mouse_filter = MOUSE_FILTER_IGNORE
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
	var tools := ["wok","grill","pot"]
	if GameState.is_station_unlocked("prep"):
		tools.push_front("prep")
	for i in tools.size():
		var key: String = tools[i]
		var bounds := Rect2(809+84*i,368,80,35) if tools.size()==4 else Rect2(864+96*i,368,86,35)
		var button := _button(self,bounds,tr(GameState.Catalog.STATION_NAMES[key]))
		button.add_theme_font_size_override("font_size",15)
		button.pressed.connect(tool_clicked.emit.bind(key))
		button.tooltip_text = tr(GameState.Catalog.STATION_NAMES[key])
		kitchen[key] = button
	active = _panel(self,Rect2(80,524,992,110),"132334fa")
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
	var guests := ["mint","amber","violet"]
	if not GameState.story.run.is_empty() and GameState.day_number==1:
		guests = ["mint","violet","amber"]
	if GameState.story.run.is_empty() and GameState.story.active and GameState.day_number==2:
		guests.append("colleague")
	var width := 936.0 / guests.size()
	for i in guests.size():
		var ticket := _button(orders,Rect2(14+i*width,14,width-7,87),"")
		ticket.add_theme_font_size_override("font_size",14 if guests.size()==4 else 16)
		ticket.pressed.connect(inspect_requested.emit.bind(guests[i]))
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
