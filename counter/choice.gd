extends "res://counter/panel_ui.gd"

signal answered(id: String)
var required := false
var title: Label
var text: Label
var panel: Panel
var close: Button
var buttons := {}
var opened_frame := -1
var concealed := false
var reader: Control
var help: Button
var left_side := false

func _review() -> void:
	if not required:return
	if reader==null:
		reader = preload("res://counter/reader.gd").new()
		reader.standalone = true
		add_child(reader)
		reader.band.hide()
		reader.hit.hide()
	reader.show()
	move_child(reader,-1)
	reader.open_log()

func reviewing() -> bool:
	return reader!=null and reader.visible

func _ready() -> void:
	hide()
	size = Vector2(1152,648)
	panel = _panel(self,Rect2(56,478,1040,152),"101c2bf4",0)
	_panel(panel,Rect2(0,0,58,2),"dbac72",0)
	title = _label(panel,Rect2(38,11,898,34),20,"ffce88")
	text = _label(panel,Rect2(38,48,944,86),22,"fff3df")
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_constant_override("line_spacing",4)
	close = _quiet(panel,Rect2(958,9,66,38),"×","Esc")
	close.pressed.connect(finish.bind(""))
	help = _quiet(panel,Rect2(888,111,108,34),tr("历史")+"   L")
	help.pressed.connect(_review)

func present(heading: String, body: String, options: Dictionary = {}) -> void:
	for button: Button in buttons.values():
		button.hide()
		button.queue_free()
	buttons.clear()
	close.visible = not required
	help.visible = required
	title.text = heading
	title.visible = not heading.is_empty()
	text.vertical_alignment = VERTICAL_ALIGNMENT_TOP if title.visible else VERTICAL_ALIGNMENT_CENTER
	text.position.y = 46 if title.visible else 14
	text.size.y = 65 if title.visible else 95
	text.text = body
	for id: String in options:
		var button := _button(self,Rect2(),"")
		_option(button,buttons.size(),options[id].replace("「","").replace("」",""))
		button.pressed.connect(finish.bind(id))
		buttons[id] = button
	# Reserve extra rows for translated options. No implied default answer.
	var bottom := 463.0
	var width := 540.0 if GameState.language=="en" or not required else 456.0
	for i in range(buttons.size()-1,-1,-1):
		var b: Button = buttons.values()[i]
		var height := 50.0
		var w := b.get_theme_font("font").get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x
		if w>width-42:height = 68.0
		b.position = Vector2(56 if left_side else 1096-width,bottom-height)
		b.size = Vector2(width,height)
		bottom -= height+7
	opened_frame = Engine.get_process_frames()
	show()
	GameState.chime("open")

func finish(id := "") -> void:
	if not visible or concealed or reviewing() or (required and id.is_empty()):return
	hide()
	answered.emit(id)

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or reviewing():return
	var key: int = event.keycode if event is InputEventKey and event.pressed and not event.echo else 0
	if concealed or (required and (key==KEY_H or (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT))):
		if key or (event is InputEventMouseButton and event.pressed):
			concealed = not concealed
			modulate.a = 0.0 if concealed else 1.0
		get_viewport().set_input_as_handled()
		return
	if required and (key==KEY_L or (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_WHEEL_UP)):
		_review()
		get_viewport().set_input_as_handled()
		return
	if key in [KEY_1,KEY_2,KEY_3] and key-KEY_1<buttons.size():
		get_viewport().set_input_as_handled()
		if Engine.get_process_frames()!=opened_frame:finish(buttons.keys()[key-KEY_1])
	elif key in [KEY_UP,KEY_DOWN] and not buttons.is_empty():
		var i := buttons.values().find(get_viewport().gui_get_focus_owner())
		i = 0 if i<0 else wrapi(i+(1 if key==KEY_DOWN else -1),0,buttons.size())
		buttons.values()[i].grab_focus()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel") or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		finish()
