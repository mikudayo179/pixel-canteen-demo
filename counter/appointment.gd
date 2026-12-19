extends Node2D

# This room has no shift, orders, or guest spawner. A replay reads only the saved choice.
@onready var captions := $Dialogue
@onready var lin := $Stage/Lin
@onready var cook := $Stage/Cook
var story := GameState.story
var replay := false
var consulted := false
var meet: Button
var leave: Button
var result: Panel
var summary: Label

func _ready() -> void:
	replay = not GameState.saving_enabled
	if replay:
		var progress := GameState.read_progress()
		if not story.can_revisit(progress):
			_title.call_deferred()
			return
		consulted = progress.chapter.run.flags.has("consult_owner")
	elif story.visiting():
		consulted = story.run.flags.has("consult_owner")
	else:
		_title.call_deferred()
		return
	GameState.sound.change_theme("day")
	GameState.sound.set_weather("clear")
	var cast: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://restaurant/counter.json")).cast
	cast.violet.coat = "e6dcce"
	cast.violet.shade = "898397"
	cook.setup("cook",cast.cook,Vector2(217,56))
	cook.look = -1
	lin.setup("violet",cast.violet,Vector2(30,85),true)
	lin.standing = true
	lin.seated.connect(_arrived)
	var hud := $HUD
	var band: Panel = hud._panel(hud,Rect2(0,0,1152,46),"161929",0)
	var stamp: String = story.tuesday.quest.time if replay else GameState.time_text()
	hud._label(band,Rect2(25,0,830,46),19,"ffda9d").text = tr("周三  %s     /     营业前     ·     序列号") % stamp
	hud._button(band,Rect2(941,5,191,35),tr("返回主菜单") if replay else tr("保存并返回主菜单")).pressed.connect(_title)
	meet = hud._button(hud,Rect2(462,553,228,53),tr("迎接林澄  [E]"))
	meet.hide()
	meet.pressed.connect(_greet)
	result = hud._panel(hud,Rect2(284,536,584,86),"211b28fc")
	summary = hud._label(result,Rect2(24,10,365,66),18,"ffe6be")
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.text = tr("已与林澄见面。委托待续。")
	leave = hud._button(result,Rect2(406,19,158,48),tr("返回主菜单") if replay else tr("返回街区"))
	leave.pressed.connect(_leave)
	result.hide()
	captions.dialogue_finished.connect(_enter_lin,CONNECT_ONE_SHOT)
	captions.play([_memory(394,"林澄")])

# Reuse the signed Tuesday lines as memories, never as new Wednesday dialogue.
func _memory(number: int, who: String) -> Dictionary:
	for row in story.tuesday.events:
		if int(row.n)==number and row.has("who"):
			return {"speaker":tr("昨晚  ·  %s") % tr(who),"text":row.en if GameState.language=="en" else row.text}
	return {}

func _enter_lin() -> void:
	GameState.chime("open")
	lin.show()
	lin.move_to(165)

func _arrived() -> void:
	lin.look = 1
	lin.highlight = true
	meet.show()

func _greet() -> void:
	if not meet.visible:
		return
	meet.hide()
	lin.highlight = false
	cook.move_to(200)
	await cook.reached
	cook.look = -1
	var lines: Array[Dictionary] = [_memory(392,"林澄")]
	if consulted:
		lines.append(_memory(428,"佐伯修一"))
	captions.dialogue_finished.connect(result.show,CONNECT_ONE_SHOT)
	captions.play(lines)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_title()
	elif event.is_action_pressed("interact"):
		if captions.is_playing:
			captions._advance_dialogue()
		elif meet.visible:
			_greet()
		elif result.visible:
			_leave()
	elif meet.visible and event is InputEventMouseButton and event.is_action_pressed("point_move"):
		if Rect2(-19,0,38,80).has_point(lin.to_local(event.position)):
			_greet()
	else:
		return
	get_viewport().set_input_as_handled()

func _title() -> void:
	get_tree().change_scene_to_file("res://main_menu.tscn")

func _leave() -> void:
	if replay:
		_title()
		return
	if not story.visiting():
		return
	GameState.mark_story_event_seen("serial_met")
	if GameState.save_checkpoint("daytime")!=OK:
		GameState.seen_story_events.erase("serial_met")
		summary.text = tr("暂时无法存档，请检查磁盘。")
		return
	GameState.enter_stage()
