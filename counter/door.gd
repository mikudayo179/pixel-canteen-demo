extends "res://counter/panel_ui.gd"

var enter: Button

func _ready() -> void:
	# Let the rain lead into the handover instead of starting the street song.
	GameState.sound.change_theme("")
	GameState.sound.set_weather(GameState.story.tuesday.weather)
	modulate.a = 0.0
	create_tween().tween_property(self,"modulate:a",1.0,0.48)
	var actor := preload("res://counter/person.tscn").instantiate()
	var profiles: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/story/counter.json"))
	actor.setup("cook",profiles.cast.cook,Vector2(405,368))
	actor.standing = true
	actor.look = 1
	actor.scale = Vector2(2.7,2.7)
	add_child(actor)
	var sign := _panel(self,Rect2(54,141,344,123),"1a1929f7")
	_label(sign,Rect2(22,9,310,35),16,"81dfd6").text = tr("第 1 天    /    17:30    /    下层")
	_label(sign,Rect2(22,42,310,61),31,"ffdb9b").text = tr("第一章   /   接过钥匙")
	enter = _button(self,Rect2(643,525,252,49),tr("进入餐馆   [E]"))
	enter.pressed.connect(_enter)
	_button(self,Rect2(944,20,187,37),tr("返回主菜单")).pressed.connect(_back)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") or (event is InputEventMouseButton and event.is_action_pressed("point_move") and Rect2(529,292,489,199).has_point(event.position)):
		_enter()
	elif event.is_action_pressed("ui_cancel"):
		_back()

func _enter() -> void:
	if enter.disabled:
		return
	enter.disabled = true
	GameState.begin_service()
	GameState.minute = 1065 if GameState.story.run.is_empty() else 1050
	GameState.chime("open")
	if GameState.enter_stage() != OK:
		GameState.load_checkpoint()
		enter.disabled = false

func _back() -> void:
	get_tree().change_scene_to_file("res://main_menu.tscn")
