extends "res://counter/panel_ui.gd"

var heading: Label
var body: Label
var forward: Button
var pages: Array
var leaving := false

func _ready() -> void:
	GameState.sound.change_theme("day")
	pages = GameState.story.edition.prologue
	var paper := _panel(self,Rect2(76,380,1000,200),"12172afa")
	heading = _label(paper,Rect2(32,18,840,34),19,"73ded4")
	body = _label(paper,Rect2(32,56,900,79),22,"ffe2b4")
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	forward = _button(paper,Rect2(740,143,223,41),tr("下一页   [E]"))
	forward.pressed.connect(_next)
	_show_page()

func _show_page() -> void:
	var state := GameState.story.run
	if state.page>=pages.size():
		leaving = true
		GameState.mark_story_event_seen("prologue")
		GameState.enter_stage()
		return
	heading.text = "0%d   /   " % (state.page+1) + tr(pages[state.page][0]).replace("{name}",state.name)
	body.text = tr(pages[state.page][1])
	body.modulate.a = 0.1
	create_tween().tween_property(body,"modulate:a",1.0,0.35)
	if state.page==pages.size()-1:
		forward.text = tr("前往食堂   [E]")
	GameState.save_checkpoint("daytime")

func _next() -> void:
	if not leaving:
		GameState.story.run.page += 1
		_show_page()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_next()
	elif event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://main_menu.tscn")
