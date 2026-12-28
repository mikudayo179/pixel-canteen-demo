extends "res://counter/panel_ui.gd"

var forward: Button
var pages: Array
var leaving := false
var lines: Array[Label] = []
var reveal: Tween
var last_step := -1

func _ready() -> void:
	GameState.sound.change_theme("")
	pages = GameState.story.edition.prologue
	for i in 3:
		var line := _label(self,Rect2(36,0,1080,61),24 if GameState.language=="en" else 27,"eee6d9")
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		line.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		lines.append(line)
	forward = _button(self,Rect2(868,555,240,58),"")
	forward.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	forward.add_theme_stylebox_override("hover",StyleBoxEmpty.new())
	forward.add_theme_stylebox_override("pressed",StyleBoxEmpty.new())
	forward.add_theme_color_override("font_color",Color("b2a793"))
	forward.add_theme_color_override("font_hover_color",Color("ffe6bb"))
	forward.pressed.connect(_next)
	_show_page()

func _show_page() -> void:
	var state := GameState.story.run
	if reveal:
		reveal.kill()
	if state.page >= pages.size():
		leaving = true
		GameState.mark_story_event_seen("prologue")
		GameState.enter_stage()
		return
	# Each screen waits for input. Continuing a save restores the same thought.
	var text: String = pages[state.page][1 if GameState.language=="en" else 0]
	GameState.remember_line("",text,"thought")
	var rows := text.split("\n")
	reveal = create_tween().set_parallel()
	for i in lines.size():
		var line := lines[i]
		line.visible = i < rows.size()
		if line.visible:
			line.text = rows[i]
			line.position.y = 264.0 + (i - (rows.size()-1)*0.5)*59
			line.add_theme_color_override("font_color",Color("ffd49b" if rows[i].begins_with("“") else "eee6d9"))
			line.modulate.a = 0.0
			reveal.tween_property(line,"modulate:a",1.0,0.48).set_delay(0.32*i)
	forward.text = tr("前往食堂") + "   ›" if state.page==pages.size()-1 else (tr("下一页   [E]") if state.page==0 else "▼")
	forward.modulate.a = 0.0
	reveal.tween_property(forward,"modulate:a",1.0,0.24).set_delay(0.32*rows.size())
	GameState.save_checkpoint("daytime")

func _next() -> void:
	if not leaving and last_step!=Engine.get_process_frames():
		last_step = Engine.get_process_frames()
		GameState.story.run.page += 1
		_show_page()

func _unhandled_input(event: InputEvent) -> void:
	if (event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_SPACE) or event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or event.is_action_pressed("point_move"):
		_next()
	elif event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://main_menu.tscn")
