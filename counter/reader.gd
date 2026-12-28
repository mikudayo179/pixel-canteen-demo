extends "res://counter/panel_ui.gd"

# The reader owns presentation and input only. Only the host can move a cursor.
signal advance
signal conceal_changed(hidden: bool)
var band: Panel
var byline: Label
var words: Label
var mark: Panel
var next: Button
var auto_button: Button
var hit: Button
var modal: ColorRect
var scroll: ScrollContainer
var concealed := false
var auto := false
var gate := false
var elapsed := 0.0
var next_blip := 0.0
var pitch := 0.0
var tone := 0
var hold := 0.0
var count := 0
var source := ""
var kind := "line"
var recorded := false
var last_event := -1
var standalone := false
var log_list: VBoxContainer
var sliders := {}
var prior_focus: Control

func _ready() -> void:
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	size = Vector2(1152,648)
	mouse_filter = MOUSE_FILTER_IGNORE
	hit = _quiet(self,Rect2(0,0,1152,648),"")
	for state in ["normal","pressed","hover","focus","disabled"]:
		hit.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	hit.mouse_default_cursor_shape = CURSOR_ARROW
	hit.pressed.connect(step)
	band = _panel(self,Rect2(56,478,1040,152),"101c2b",0)
	band.mouse_filter = MOUSE_FILTER_IGNORE
	for r in [Rect2(0,0,1040,1),Rect2(0,0,58,2)]:
		var rule := _panel(band,r,"60747c" if r.size.x>100 else "e6b36e",0)
		rule.mouse_filter = MOUSE_FILTER_IGNORE
	mark = _panel(band,Rect2(38,21,4,16),"efb568",0)
	mark.mouse_filter = MOUSE_FILTER_IGNORE
	byline = _label(band,Rect2(54,11,840,34),20,"ffce88")
	words = _label(band,Rect2(38,47,938,66),23,"fff3df")
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_theme_constant_override("line_spacing",4)
	words.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	next = _quiet(band,Rect2(976,99,52,44),"▼",tr("继续阅读")+"   E / Enter / Space")
	next.add_theme_color_override("font_color",Color("ffcc80"))
	next.add_theme_font_size_override("font_size",19)
	next.pressed.connect(step)
	var history := _quiet(band,Rect2(666,111,77,34),tr("历史"),tr("阅读记录")+"   L")
	auto_button = _quiet(band,Rect2(743,111,77,34),"",tr("自动阅读")+"   A")
	var vanish := _quiet(band,Rect2(820,111,70,34),tr("隐藏"),tr("隐藏")+"   H")
	var settings := _quiet(band,Rect2(890,111,78,34),tr("设置"),tr("阅读设置")+"   R")
	history.pressed.connect(open_log)
	vanish.pressed.connect(_conceal.bind(true))
	settings.pressed.connect(open_options)
	auto_button.pressed.connect(toggle_auto)
	set_auto(false)
	_refresh_tint()

func _refresh_tint() -> void:
	var tint := Color("101c2b")
	tint.a = GameState.reading.opacity/100.0
	(band.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = tint

func line(who: String, text: String, category := "line", location := "", wait_for_player := false) -> void:
	byline.text = who
	byline.visible = not who.is_empty()
	mark.visible = byline.visible
	words.text = text
	words.vertical_alignment = VERTICAL_ALIGNMENT_TOP if byline.visible else VERTICAL_ALIGNMENT_CENTER
	words.position.y = 46 if byline.visible else 14
	words.size.y = 64 if byline.visible else 95
	words.add_theme_color_override("font_color",Color("c1ded9" if category=="thought" else "fff3df"))
	kind = category
	source = location
	recorded = false
	gate = wait_for_player
	if gate:set_auto(false)
	auto_button.visible = not gate
	elapsed = 0
	next_blip = 0
	hold = 0
	count = words.get_total_character_count()
	words.visible_characters = 0 if GameState.reading.speed>0 and not gate else -1
	if words.visible_characters<0:_remember()
	_refresh_tint()

func _remember() -> void:
	if recorded:return
	recorded = true
	GameState.remember_line(byline.text,words.text,kind,source)

func _complete() -> void:
	words.visible_characters = -1
	_remember()

func can_step() -> bool:
	return not (next.disabled or concealed or modal!=null or not is_visible_in_tree() or not next.visible)

func step() -> void:
	if not can_step() or last_event==Engine.get_process_frames():return
	last_event = Engine.get_process_frames()
	set_auto(false)
	if words.visible_characters>=0:
		_complete()
		return
	advance.emit()

func toggle_auto() -> void:
	if gate or modal!=null:return
	set_auto(not auto)

func set_auto(on: bool) -> void:
	auto = on
	hold = 0
	auto_button.text = tr("停止") if auto else tr("自动")
	auto_button.add_theme_color_override("font_color",Color("ffd18b" if auto else "b6c8cc"))

func _duration() -> float:
	var text := words.text
	var beats := text.count("。")+text.count("？")+text.count("！")+text.count("……")+text.count(",")+text.count("，")
	var latin := float(text.count(" ")) > count*0.07
	return (1.08+count*(0.043 if latin else 0.096)+beats*0.19)*100.0/GameState.reading.pace

func _process(delta: float) -> void:
	if not is_visible_in_tree() or modal!=null or concealed:return
	elapsed += delta
	next.modulate.a = 0.76 + 0.2*sin(elapsed*3.2)
	if words.visible_characters>=0:
		var speed: int = GameState.reading.speed
		if speed==0 or elapsed*speed >= count:
			_complete()
		else:
			words.visible_characters = int(elapsed*speed)
			if pitch>0 and elapsed>=next_blip:
				GameState.sound.blip(pitch,tone)
				next_blip = elapsed+0.105
		return
	if auto and not gate and can_step():
		hold += delta
		if hold>=_duration():
			hold = 0
			last_event = Engine.get_process_frames()
			advance.emit()

func _conceal(on: bool) -> void:
	set_auto(false)
	concealed = on
	modulate.a = 0 if on else 1
	conceal_changed.emit(on)

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or get_tree().paused:return
	var vp := get_viewport()
	var key: int = event.keycode if event is InputEventKey and event.pressed and not event.echo else 0
	var click: int = event.button_index if event is InputEventMouseButton and event.pressed else 0
	if concealed:
		if click or key:_conceal(false)
		vp.set_input_as_handled()
		return
	if modal!=null:
		if key in [KEY_ESCAPE,KEY_L,KEY_R] or click==MOUSE_BUTTON_RIGHT:
			vp.set_input_as_handled()
			dismiss()
		elif scroll!=null and key in [KEY_UP,KEY_DOWN,KEY_PAGEUP,KEY_PAGEDOWN,KEY_HOME,KEY_END]:
			var steps := {KEY_UP:-52,KEY_DOWN:52,KEY_PAGEUP:-370,KEY_PAGEDOWN:370,KEY_HOME:-99999,KEY_END:99999}
			scroll.scroll_vertical += int(steps[key])
			vp.set_input_as_handled()
		elif scroll==null and key in [KEY_TAB,KEY_UP,KEY_DOWN]:
			var handles := sliders.values()
			var active := handles.find(vp.gui_get_focus_owner())
			var direction: int = -1 if key==KEY_UP or event.shift_pressed else 1
			handles[wrapi(active+direction,0,handles.size())].grab_focus()
			vp.set_input_as_handled()
		elif key in [KEY_E,KEY_1,KEY_2,KEY_3,KEY_A,KEY_H,KEY_TAB] or (scroll!=null and key):
			vp.set_input_as_handled()
		return
	if standalone:return
	if key==KEY_H or click==MOUSE_BUTTON_RIGHT:_conceal(true)
	elif key==KEY_L or click==MOUSE_BUTTON_WHEEL_UP:open_log()
	elif key==KEY_R:open_options()
	elif key==KEY_A:toggle_auto()
	elif key in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER,KEY_RIGHT] and next.visible:
		vp.set_input_as_handled()
		step()
		return
	else:return
	vp.set_input_as_handled()

func _overlay(title: String) -> Panel:
	set_auto(false)
	prior_focus = get_viewport().gui_get_focus_owner()
	get_viewport().gui_release_focus()
	modal = ColorRect.new()
	modal.color = Color("040d19bc")
	modal.size = size
	modal.mouse_filter = MOUSE_FILTER_STOP
	modal.z_index = 20
	add_child(modal)
	var card := _panel(modal,Rect2(132,63,888,522),"101e2ffc")
	_label(card,Rect2(38,17,560,42),23,"ffcd89").text = title
	_quiet(card,Rect2(731,17,127,40),tr("返回")+"   Esc").pressed.connect(dismiss)
	_panel(card,Rect2(38,72,810,1),"3c535e",0)
	return card

func dismiss() -> void:
	if modal==null:return
	modal.hide()
	modal.queue_free()
	modal = null
	scroll = null
	sliders.clear()
	if is_instance_valid(prior_focus) and prior_focus.is_visible_in_tree():prior_focus.grab_focus()
	if standalone:hide()

func open_log() -> void:
	if modal!=null:return
	var card := _overlay(tr("阅读记录")+"   ·   "+tr("只读"))
	scroll = ScrollContainer.new()
	scroll.position = Vector2(34,88)
	scroll.size = Vector2(822,390)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	card.add_child(scroll)
	log_list = VBoxContainer.new()
	log_list.custom_minimum_size.x = 790
	log_list.add_theme_constant_override("separation",12)
	scroll.add_child(log_list)
	var where := ""
	for row in GameState.transcript:
		if row.where!=where and not row.where.is_empty():
			var section := _label(log_list,Rect2(),15,"84cabb")
			section.text = row.where
		where = row.where
		var box := HBoxContainer.new()
		log_list.add_child(box)
		box.add_theme_constant_override("separation",12)
		var name_box := _label(box,Rect2(),17,"ffce90")
		name_box.custom_minimum_size.x = 146
		name_box.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_box.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		name_box.text = row.who if row.kind!="choice" else tr("我的选择")
		var label := _label(box,Rect2(),19,"a6ded2" if row.kind in ["choice","thought"] else "f2ebe0")
		label.custom_minimum_size = Vector2(625,32)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.text = row.text
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(scroll):scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)

func open_options() -> void:
	if modal!=null:return
	var card := _overlay(tr("阅读设置"))
	var i := 0
	for key: String in ["speed","pace","opacity","effects"]:
		var y := 108+78*i
		var item: Array = {
			"speed":["逐字显示",0,90,5],"pace":["自动阅读",50,200,10],
			"opacity":["底板不透明度",75,100,1],"effects":["界面与环境音效",0,100,5]}[key]
		_label(card,Rect2(44,y,213,42),19,"eef1e6").text = tr(item[0])
		var control := HSlider.new()
		control.position = Vector2(275,y+4)
		control.size = Vector2(381,34)
		control.min_value = item[1]
		control.max_value = item[2]
		control.step = item[3]
		control.value = GameState.sound.effects*100 if key=="effects" else GameState.reading[key]
		card.add_child(control)
		sliders[key] = control
		var amount := _label(card,Rect2(688,y,152,42),17,"8dd7c7")
		amount.text = _value_text(control.value,key)
		control.value_changed.connect(_adjust.bind(key,amount))
		i += 1
	sliders.speed.grab_focus()
	_label(card,Rect2(44,427,802,54),16,"b0c5cc").text = tr("逐字显示调到最左即为整句。阅读时按 L 回看，H 隐藏，A 切换自动。")

func _value_text(value: float, key: String) -> String:
	if key=="speed":return tr("整句") if value==0 else str(int(value))+" "+tr("字/秒")
	return str(int(value))+"%"

func _adjust(value: float, key: String, amount: Label) -> void:
	if key=="effects":GameState.sound.set_volume(key,value/100)
	else:GameState.reading[key] = int(value)
	amount.text = _value_text(value,key)
	_refresh_tint()
	GameState.save_options()
