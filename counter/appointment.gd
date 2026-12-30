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
var follow: Button
var result: Panel
var summary: Label
var save_error: Label
var step := "opening"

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
	GameState.sound.change_theme("night")
	GameState.sound.set_weather("clear")
	var cast: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/story/counter.json")).cast
	cast.violet.id = story.tuesday.quest.contact
	cook.setup("cook",cast.cook,Vector2(217,56))
	cook.visual.dialogue = captions
	cook.look = -1
	lin.setup("violet",cast.violet,Vector2(30,85),true,"visit")
	lin.standing = true
	lin.seated.connect(_arrived)
	var hud := $HUD
	var band: Panel = hud._panel(hud,Rect2(0,0,1152,46),"161929",0)
	captions.visibility_changed.connect(func():
		band.visible = not captions.visible or not save_error.text.is_empty())
	var stamp: String = story.tuesday.quest.time if replay else GameState.time_text()
	hud._label(band,Rect2(25,0,830,46),19,"ffda9d").text = tr("周三  %s     /     营业前     ·     序列号") % stamp
	hud._button(band,Rect2(941,5,191,35),tr("返回主菜单") if replay else tr("保存并返回主菜单")).pressed.connect(_title)
	save_error = hud._label(band,Rect2(580,0,355,46),17,"ffda9d")
	meet = hud._button(hud,Rect2(462,553,228,53),tr("迎接林澄  [E]"))
	meet.hide()
	meet.pressed.connect(_greet)
	result = hud._panel(hud,Rect2(284,536,584,86),"211b28fc")
	summary = hud._label(result,Rect2(24,10,365,66),18,"ffe6be")
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.text = tr("已与林澄见面。")
	leave = hud._button(result,Rect2(406,19,158,48),tr("返回主菜单") if replay else tr("返回街区"))
	leave.pressed.connect(_leave)
	if not replay:
		result.position.x = 207
		result.size.x = 738
		summary.size.x = 290
		summary.text = tr("林澄来了。现在谈那枚芯片？")
		leave.position.x = 540
		leave.size.x = 176
		leave.text = tr("回街区  [E]")
		follow = hud._button(result,Rect2(317,19,207,48),tr("接着谈  ·  主线  [1]"))
		follow.pressed.connect(_leave.bind(true))
	result.hide()
	_resume("opening" if replay else story.run.get("visit_step","opening"))

func _resume(saved_step: String) -> void:
	step = saved_step
	if step=="arriving":
		_enter_lin()
		return
	if step in ["greet","memory","warning","result"]:
		lin.show()
		lin.position = Vector2(165,88)
		lin.look = 1
		if step=="greet":
			_arrived()
			return
		cook.position.x = 200
		if step=="result":
			result.show()
		else:
			_play_memories(step=="warning")
		return
	step = "opening"
	captions.dialogue_finished.connect(_enter_lin,CONNECT_ONE_SHOT)
	var opening: Array[Dictionary] = [_memory(394,"林澄")]
	captions.play(opening)

# Reuse the signed Tuesday lines as memories, never as new Wednesday dialogue.
func _memory(number: int, who: String) -> Dictionary:
	var state: Dictionary = GameState.read_progress().get("chapter",{}).get("run",{}) if replay else story.run
	for row in story.night_rows(state):
		if int(row.n)==number and row.has("who"):
			return {"speaker":tr("昨晚  ·  %s") % tr(who),"text":row.en if GameState.language=="en" else row.text}
	return {}

func _enter_lin() -> void:
	captions.reader.set_auto(false)
	step = "arriving"
	GameState.chime("open")
	lin.show()
	lin.move_to(165)

func _arrived() -> void:
	step = "greet"
	lin.look = 1
	lin.highlight = true
	meet.show()

func _greet() -> void:
	if not meet.visible:
		return
	meet.hide()
	step = "memory"
	lin.highlight = false
	cook.move_to(200)
	await cook.reached
	cook.look = -1
	_play_memories()

func _play_memories(resume_warning := false) -> void:
	var lines: Array[Dictionary] = [_memory(392,"林澄")]
	if consulted:
		lines.append(_memory(428,"佐伯修一"))
		if resume_warning:
			lines.pop_front()
	captions.dialogue_finished.connect(_show_result,CONNECT_ONE_SHOT)
	captions.play(lines)

func _show_result() -> void:
	captions.reader.set_auto(false)
	step = "result"
	result.show()

func _unhandled_input(event: InputEvent) -> void:
	# Both _title and _leave can detach this scene during the current event.
	var viewport := get_viewport()
	if event.is_action_pressed("ui_cancel"):
		_title()
	elif result.visible and not replay and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_1:
		_leave(true)
	elif event.is_action_pressed("interact"):
		if captions.is_playing:
			captions.reader.step()
		elif meet.visible:
			_greet()
		elif result.visible:
			_leave()
	elif meet.visible and event is InputEventMouseButton and event.is_action_pressed("point_move"):
		if Rect2(-19,0,38,80).has_point(lin.to_local(event.position)):
			_greet()
	else:
		return
	viewport.set_input_as_handled()

func _title() -> void:
	# Old saves without this cursor still start at the first memory. Replay is read-only.
	if not replay and story.visiting():
		story.run.visit_step = "warning" if step=="memory" and captions.current_line==1 and captions.is_playing else step
		if GameState.save_checkpoint("daytime")!=OK:
			save_error.text = tr("暂时无法存档，请检查磁盘。")
			save_error.get_parent().show()
			return
	get_tree().change_scene_to_file("res://main_menu.tscn")

func _leave(follow_story := false) -> void:
	if replay:
		_title()
		return
	if not story.visiting():
		return
	GameState.mark_story_event_seen("serial_met")
	story.run.erase("visit_step")
	if follow_story:
		story.run.mainline_open = true
	if GameState.save_checkpoint("daytime")!=OK:
		GameState.seen_story_events.erase("serial_met")
		story.run.erase("mainline_open")
		story.run.visit_step = step
		summary.text = tr("暂时无法存档，请检查磁盘。")
		return
	GameState.enter_stage()
