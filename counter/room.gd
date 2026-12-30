extends Node2D

const Person = preload("res://counter/person.gd")
const ActorScene = preload("res://counter/person.tscn")
const Service = preload("res://counter/service.gd")
const StationScene = preload("res://restaurant/kitchen/cooking_station.tscn")
const Bar = preload("res://assets/maps/diner/countertop.gd")
const Dialogue = preload("res://counter/captions.gd")
const Hud = preload("res://counter/hud.gd")
const Picker = preload("res://restaurant/kitchen/recipe_panel.gd")
const Pantry = preload("res://restaurant/shared/day_prep_panel.gd")
const Pause = preload("res://restaurant/kitchen/night_pause.gd")

@onready var bar: Bar = $Stage/Counter
@onready var hud: Hud = $UI/Edge
@onready var captions: Dialogue = $UI/Dialogue
@onready var recipes: Picker = $UI/Recipes
@onready var pantry: Pantry = $UI/Pantry
@onready var pause: Pause = $UI/Pause
@onready var dim: ColorRect = $UI/Dim
var data: Dictionary
var cast: Dictionary[String, Person] = {}
var shift := Service.new()
var selected := ""
var heard := {}
var seated := 0
var opened := false
var _spawned := 0
var _seconds := 0.0
var _notice_until := 0.0
var _active_tool := ""
var _pending := ""
var _scene := ""
var _hover := ""
var _closing := false

func _service_music() -> void:
	GameState.sound.change_theme("night")

func _ready() -> void:
	GameState.begin_service()
	_service_music()
	data = _profiles()
	for key: String in Bar.TOOLS:
		if not GameState.is_station_unlocked(key):
			continue
		var station := StationScene.instantiate()
		station.station_id = key
		station.display_name = GameState.Catalog.STATION_NAMES[key]
		station.collision_layer = 0
		station.collision_mask = 0
		$Kitchens.add_child(station)
		station.meal_ready.connect(_ready_dish)
		bar.jobs[key] = station
	shift.setup(data.cast,bar.jobs)
	_add_person("owner",Vector2(94,58))
	_add_person("cook",Vector2(217,56))
	cast.cook.visual.service = shift
	cast.cook.visual.dialogue = captions
	bar.draw.connect(_draw_hands)
	cast.cook.reached.connect(_arrived)
	cast.owner.reached.connect(_owner_arrived)
	hud.tool_clicked.connect(_use_tool)
	hud.inspect_requested.connect(_focus)
	hud.dismissed.connect(_clear)
	hud.action_requested.connect(_act)
	hud.talk_requested.connect(_talk)
	hud.close_requested.connect(_close_prompt)
	hud.bag_requested.connect(_inventory)
	hud.orders_requested.connect(_tickets)
	captions.dialogue_finished.connect(_conversation_ended)
	captions.line_started.connect(_line_started)
	captions.visibility_changed.connect(func():
		hud.modulate.a = 0.0 if captions.visible else 1.0)

	recipes.cook_requested.connect(_start)
	recipes.close_requested.connect(_close_recipes)
	pantry.closed.connect(_unlock)
	pause.escape_pressed.connect(_escape)
	pause.resume_requested.connect(_resume)
	pause.title_button.pressed.disconnect(pause._request_title)
	pause.title_button.pressed.connect(_go_home)
	var leave := Button.new()
	leave.name = "SaveAndExit"
	leave.custom_minimum_size.y = 38
	leave.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	leave.text = tr("保存并返回主菜单")
	leave.pressed.connect(_title)
	pause.title_button.get_parent().add_child(leave)
	recipes.process_mode = Node.PROCESS_MODE_ALWAYS
	pantry.process_mode = Node.PROCESS_MODE_ALWAYS
	hud.hint.text = tr("请稍等，客人正在入座。")
	hud.show_actions(false)
	if not GameState.sitting.is_empty():
		_restore_seats()
		dim.color.a = 0
	else:
		create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(dim,"color:a",0.0,0.55)

func _draw_hands() -> void:
	cast.cook.visual.draw_hands(bar,cast.cook.position)

func _profiles() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://assets/story/counter.json"))

func _add_person(key: String, at: Vector2, guest := false) -> void:
	var person := ActorScene.instantiate() as Person
	person.setup(key,data.cast[key],at,guest)
	person.name = key
	cast[key] = person
	if guest:
		person.at_counter = true
		$Stage/Diners.add_child(person)
		person.seated.connect(_seated)
	else:
		$Stage/Staff.add_child(person)

func _process(delta: float) -> void:
	_seconds += delta
	if _spawned < shift.people.size() and _seconds >= [0.4,1.8,3.25,4.65][_spawned]:
		var key: String = shift.people[_spawned]
		_add_person(key,Vector2(28,86),true)
		GameState.record_arrival()
		cast[key].move_to(bar.seats[_spawned])
		GameState.chime("open")
		_spawned += 1
		_entrance(key)
	_update_edge()

func _entrance(key: String) -> void:
	if key == "violet" and not GameState.has_seen_story_event("bar_cups"):
		cast.owner.alert = true
		cast.owner.look = -1
		cast.mint.look = -1
		cast.amber.look = -1
		bar.spare_cup = true
		cast.owner.move_to(73)

func _update_edge() -> void:
	hud.clock_label.text = tr("第 %d 天") % GameState.day_number + "    /    %s     /     %s       $%d" % [GameState.time_text(),tr("营业中") if opened else tr("入席"),GameState.money]
	hud.tray_label.text = "" if shift.tray.is_empty() else tr("托盘") + "   " + shift.tray.name
	for key in bar.jobs:
		var tool = bar.jobs[key]
		var label := tr(GameState.Catalog.STATION_NAMES[key])
		if not tool.ready_meal.is_empty():
			label = tr("取餐")
		elif tool.can_time_heat():
			label = tr("火候")
		elif not tool.job.is_empty():
			label = tr("制作中")
		var stove: Button = hud.kitchen[key]
		if not stove.has_meta("action_label") or stove.get_meta("action_label")!=label:
			stove.set_meta("action_label",label)
			var ready: bool = not tool.ready_meal.is_empty()
			if not ready and not tool.can_time_heat():
				hud._skin(stove)
			else:
				stove.add_theme_stylebox_override("normal",hud._style("164a48" if ready else "6a4029","7cd4bb" if ready else "ffbc72",1))
		stove.text = label
	if GameState.last_save_error!=OK:
		hud.hint.text = tr("暂时无法存档，请检查磁盘。")
		hud.hint.modulate = Color("ffb5a3")
	elif opened and not captions.visible:
		if _seconds >= _notice_until:
			hud.hint.text = _hint()
			hud.hint.modulate = Color.WHITE
		else:
			hud.hint.modulate.a = clampf((_notice_until-_seconds)/0.35,0.0,1.0)

func _owner_arrived() -> void:
	cast.owner.alert = false
	if cast.owner.position.x < 80:
		cast.owner.pose = Person.Pose.TURN_AWAY

func _seated() -> void:
	seated += 1
	if seated == shift.people.size():
		if not GameState.has_seen_story_event("bar_cups"):
			_play("cups")
		else:
			bar.spare_cup = true
			opened = true
			hud.show_actions(true)
			_save()

func _hint() -> String:
	if shift.payments.size() == shift.orders.size():
		return tr("招待完了，随时可以收店。")
	if not shift.tray.is_empty():
		return tr("点客人上菜") + "    /    " + _name_of(shift.carrying)
	for key in bar.jobs:
		if not bar.jobs[key].ready_meal.is_empty():
			return tr("点厨具取餐，再点顾客上菜。")
	if not shift.tickets().is_empty():
		return tr("接好单后，点击右侧对应厨具。")
	return tr("点一位客人听听，或看看前任老板。")

func _notice(value: String) -> void:
	hud.hint.modulate = Color.WHITE
	hud.hint.text = value
	_notice_until = _seconds+3.2

func _name_of(key: String) -> String:
	return data.cast[key].name if key=="cook" and not GameState.story.run.is_empty() else tr(data.cast[key].name)

func _hit(point: Vector2) -> String:
	# A seated customer is in front of the staff. The upper row of faces is
	# always exposed, even when the cook is delivering across the counter.
	var p := point / 3
	# The worktop and ready dishes draw over the cook's apron.
	for i in 3:
		var tool: String = Bar.TOOLS[i]
		var top := 79 if not bar.jobs[tool].is_idle() else 89
		if Rect2(Bar.CENTERS[i]-15,top,31,121-top).has_point(p):
			return tool
	if bar.jobs.has("prep") and Rect2(267,82,20,36).has_point(p):
		return "prep"
	for key: String in shift.people + ["owner","cook"]:
		if not cast.has(key) or not cast[key].profile.interactable:
			continue
		var at := cast[key].position
		if Rect2(at - Vector2(21,3),Vector2(42,84 if cast[key].guest else 53)).has_point(p):
			return key
	return ""

func _unhandled_input(event: InputEvent) -> void:
	if captions.visible:
		if event.is_action_pressed("interact"):
			captions.reader.step()
		return
	if not opened or get_tree().paused:
		return
	if event is InputEventMouseMotion:
		_hover = _hit(event.position)
		_highlight()
	elif event is InputEventMouseButton and event.is_action_pressed("point_move"):
		var key := _hit(event.position)
		if cast.has(key):
			_focus(key)
		elif key in Bar.TOOLS:
			_use_tool(key)
		else:
			_clear()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_B: _inventory()
			KEY_O: _tickets()
			KEY_1, KEY_2, KEY_3, KEY_4: _use_tool(Bar.TOOLS[event.physical_keycode-KEY_1])
			KEY_SPACE:
				for key in bar.jobs:
					if bar.jobs[key].can_time_heat():
						_use_tool(key)
						break

func _highlight() -> void:
	for key: String in cast:
		cast[key].highlight = key == selected or key == _hover
	bar.highlighted = _hover
	if selected in shift.orders and not shift.payments.has(selected):
		bar.highlighted = shift.tool_for(selected)

func _clear() -> void:
	selected = ""
	_hover = ""
	hud.clear()
	_highlight()

func _delivering() -> bool:
	return shift.house and not _pending.is_empty() and _pending==shift.carrying

func _cancel_walk() -> void:
	# Browsing another order or opening a menu must not revoke a handoff.
	if not _delivering():
		_pending = ""

func _focus(key: String) -> void:
	if not opened or captions.visible or not cast.has(key) or not cast[key].profile.interactable:
		return
	_cancel_walk()
	selected = key
	var title := _name_of(key)
	var greeting: Array = data.greetings[cast[key].profile.dialogue]
	var words: String = greeting[1 if GameState.language == "en" else 0]
	var action := ""
	if data.after.has(key):
		var follow: Array = data.after[key]
		if heard.has(follow[0]):
			words = follow[2 if GameState.language=="en" else 1]
	if cast[key].guest:
		title = "#%d   %s" % [shift.people.find(key)+1,title]
		if shift.payments.has(key):
			title += "    /    %s    %d/5    +$%d" % [tr("已付款"),shift.ratings[key],shift.payments[key]]
		elif not shift.orders.has(key):
			words = tr("剩余材料不够，先聊聊吧。")
		elif shift.pending(key):
			title += "    /    " + tr("还在等餐")
			words = _order_text(key)
			action = tr("上菜") if not shift.tray.is_empty() else tr("烹饪")
			if key == shift.carrying or key in shift.assigned.values():
				if shift.tray.is_empty():
					action = tr("取餐") if not bar.jobs[shift.assigned.find_key(key)].ready_meal.is_empty() else tr("制作中")
		else:
			title += "    /    " + tr("等候点单")
			action = tr("接单")
	hud.focus_person(title,words,action,heard.has(key))
	_highlight()
	cast[key].look = signi(int(cast.cook.position.x-cast[key].position.x))
	if shift.pending(key) and not shift.tray.is_empty() and shift.carrying!=key and shift.house:
		GameState.chime("miss")
	else:
		GameState.sound.blip(data.cast[key].pitch,0)

func _order_text(key: String) -> String:
	var order = shift.orders[key]
	var tool := shift.tool_for(key)
	var job = shift.assigned.find_key(key)
	var detail := tr(GameState.Catalog.STATION_NAMES[tool])
	if job != null:
		var station = bar.jobs[job]
		detail = tr(GameState.Catalog.STATION_NAMES[job]) + "   /   " + (tr("取餐") if not station.ready_meal.is_empty() else tr("制作中"))
	elif key == shift.carrying:
		detail = tr("托盘")
	elif order.requested_tag != "":
		detail += "   /   " + order.recipe_name
	return "%s   %s\n%s" % [order.request_label(),order.preference_hint(),detail]

# Meals picked up at the door do not spend forty minutes dining in.
func _minutes_for(_key: String, ordinary: int) -> int:
	return ordinary

func _act() -> void:
	var key := selected
	if not shift.orders.has(key) or shift.payments.has(key):
		return
	if not shift.accepted.has(key):
		shift.take(key)
		GameState.spend_minutes(_minutes_for(key, 10))
		_save()
		_focus(key)
		return
	if shift.tray.is_empty():
		var job = shift.assigned.find_key(key)
		_use_tool(shift.tool_for(key) if job == null else job)
		shift.preferred = key
		return
	_clear()
	_pending = key
	cast.cook.move_to(maxf(cast.owner.position.x+34,cast[key].position.x+18))

func _arrived() -> void:
	var key := _pending
	_pending = ""
	if key in Bar.TOOLS:
		_at_tool(key)
	elif key in shift.people:
		var meal: String = shift.tray.get("id","")
		if not shift.serve(key):
			_save()
			GameState.chime("miss")
			_notice(tr("口味不符，菜还在手里。"))
			return
		cast.cook.visual.perform("served",meal,cast[key].get_instance_id())
		cast[key].delivery = cast.cook.visual
		cast[key].dish = shift.orders[key].delivered_recipe_id
		cast[key].pose = Person.Pose.EAT
		cast[key].moment = 0
		cast.cook.look = -1
		if shift.payments.has(key):
			_notice("%s    •    %d/5     +$%d" % [_name_of(key),shift.ratings[key],shift.payments[key]])
		GameState.spend_minutes(_minutes_for(key, 40))
		_after_plate(key)
		_save()

func _after_plate(key: String) -> void:
	if key == "violet" and not GameState.has_seen_story_event("bar_toast"):
		_play("toast")

func _use_tool(key: String) -> void:
	if not bar.jobs.has(key) or not opened or captions.visible or get_tree().paused:
		return
	_clear()
	shift.preferred = ""
	_pending = key
	var x: int = Bar.CENTERS[Bar.TOOLS.find(key)]
	cast.cook.move_to(x-6)

func _at_tool(key: String) -> void:
	var tool = bar.jobs[key]
	if not tool.ready_meal.is_empty():
		if not shift.collect(key):
			GameState.chime("miss")
			_notice(tr("请先交付托盘里的餐品。"))
		else:
			cast.cook.visual.perform("collect")
			_notice(_hint())
	elif not tool.job.is_empty():
		var timed: bool = tool.try_heat_timing()
		if timed:
			GameState.chime("heat")
			cast.cook.visual.perform("heat")
		_notice(tr("火候恰好！") if timed else tr("餐品还在制作。"))
	elif shift.tickets().is_empty():
		_notice(tr("客人点单后再开火。"))
	else:
		_active_tool = key
		get_tree().paused = true
		recipes.open_for(key,tr(GameState.Catalog.STATION_NAMES[key]),shift.tickets())
	_save()

func _start(id: String, extra: String) -> void:
	var problem := shift.start(_active_tool,id,extra)
	if problem != "":
		GameState.chime("miss")
		recipes.set_feedback(problem)
		return
	cast.cook.visual.perform("start")
	GameState.spend_minutes(_minutes_for(shift.assigned[_active_tool], 15))
	_save()
	_close_recipes()
	_notice(tr("点亮的刻度之间点击，可提高品质。"))

func _close_recipes() -> void:
	recipes.close_panel()
	_unlock()

func _ready_dish(tool: Node) -> void:
	_save()
	GameState.chime("ready")
	_notice(tr(GameState.Catalog.STATION_NAMES[tool.station_id]) + "    /    " + tr("点厨具取餐，再点顾客上菜。"))
	if shift.pending(selected) and selected in shift.assigned.values():
		if shift.tray.is_empty() and shift.assigned[tool.station_id] == selected:
			hud.action.text = tr("取餐")
		hud.line.text = _order_text(selected)
	if hud.orders.visible:
		_refresh_tickets()

func _talk() -> void:
	if selected != "":
		_play(cast[selected].profile.dialogue)

func _play(key: String) -> void:
	_scene = key
	_pending = ""
	_clear()
	hud.hint.hide()
	hud.show_actions(false)
	var lines: Array[Dictionary] = []
	var scene_key := "after_" + key if heard.has("toast") and data.scenes.has("after_" + key) else key
	for row: Array in data.scenes[scene_key]:
		var id: String = row[0]
		lines.append({"id":id, "speaker": _name_of(id), "text":row[2 if GameState.language=="en" else 1],
				"pitch":data.cast[id].pitch, "tone":int(id=="amber"), "event":row[3] if row.size()>3 else ""})
	captions.play(lines)

func _line_started(row: Dictionary) -> void:
	var voice: Person = cast[row.id]
	var lines := captions.dialogue_lines
	var next := mini(captions.current_line+1,lines.size()-1)
	if next == captions.current_line and next > 0:
		next -= 1
	var listener: Person = cast[lines[next].id]
	voice.look = signi(int(listener.position.x-voice.position.x))
	for person: Person in cast.values():
		person.speaking = person == voice
		if person.diner_art:person.diner_art.line_started(row,person.speaking)
		if person != voice:
			person.look = signi(int(voice.position.x-person.position.x))
	if voice == cast.owner and voice.pose == Person.Pose.TURN_AWAY:
		voice.pose = Person.Pose.IDLE
		voice.look = 1
	if row.event == "return":
		cast.owner.move_to(94)
	elif row.event == "train":
		var flicker := create_tween()
		for i in 2:
			flicker.tween_property(dim,"color:a",0.42,0.11)
			flicker.tween_property(dim,"color:a",0.0,0.18)

func _conversation_ended() -> void:
	for person: Person in cast.values():
		person.speaking = false
		person.look = 0
	heard[_scene] = true
	GameState.mark_story_event_seen("bar_" + _scene)
	opened = true
	_save()
	hud.show_actions(true)
	hud.hint.show()
	if _scene in cast:
		_focus(_scene)

func _tickets() -> void:
	if not opened or captions.visible:
		return
	var closing := hud.orders.visible
	_cancel_walk()
	_clear()
	if closing:
		return
	hud.hint.hide()
	hud.orders.show()
	_refresh_tickets()

func _refresh_tickets() -> void:
	for i in shift.people.size():
		var id: String = shift.people[i]
		var status := tr("已付款") if shift.payments.has(id) else tr("等候点单")
		if not shift.orders.has(id):
			status = tr("尚无订单")
		if shift.pending(id):
			status = _order_text(id)
		hud.order_rows[i].text = "#%d   %s\n%s" % [i+1,_name_of(id),status]

func _inventory() -> void:
	if not opened or captions.visible:
		return
	_cancel_walk()
	_clear()
	get_tree().paused = true
	pantry.open_panel("bag")

func _unlock() -> void:
	get_tree().paused = false

func _escape() -> void:
	if recipes.visible:
		if recipes.extra_option.get_popup().visible:
			recipes.extra_option.get_popup().hide()
		else:
			_close_recipes()
	elif pantry.visible:
		pantry.close_panel()
	elif pause.visible:
		_resume()
	elif captions.visible:
		if captions.reader.modal:captions.reader.dismiss()
		elif captions.reader.concealed:captions.reader._conceal(false)
		else:captions.reader.set_auto(false)
	elif hud.active.visible or hud.orders.visible:
		_clear()
	elif opened:
		_close_prompt()

func _close_prompt() -> void:
	if not opened or captions.visible:
		return
	_cancel_walk()
	_clear()
	get_tree().paused = true
	pause.open_menu()
	pause.get_node("Center/Panel/Padding/Content/Heading").text = tr("今晚收店")
	pause.message_label.custom_minimum_size.x = 523
	pause.message_label.text = tr("已上菜 %d / %d    ·    餐费 $%d    ·    小费 $%d    ·    采购 $%d") % [
			GameState.completed_order_count, shift.orders.size(), GameState.daily_income-GameState.daily_tips, GameState.daily_tips, GameState.daily_cost]
	if shift.payments.size() < shift.orders.size():
		pause.message_label.text += "\n" + tr("回家后，未上桌的餐点不会保留。")
	pause.resume_button.text = tr("继续留在店里")
	pause.title_button.text = tr("收店回家")
	_save()

func _resume() -> void:
	GameState.save_options()
	pause.close_menu()
	_unlock()

func _go_home() -> void:
	_leave(true)

func _title() -> void:
	_leave(false)

func _leave(home: bool) -> void:
	if _closing or not _save():
		return
	_closing = true
	GameState.save_options()
	_unlock()
	var result := GameState.go_home() if home else get_tree().change_scene_to_file("res://main_menu.tscn")
	if result != OK:
		_closing = false
		GameState.load_checkpoint()
		get_tree().paused = true
		pause.message_label.text = error_string(result)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready() and not _closing:
		_save()

func _save() -> bool:
	# Before seating finishes the safe restart point is the entrance.
	if not opened or _closing:
		return false
	var state := shift.snapshot()
	state.heard = heard.duplicate()
	state.owner_x = cast.owner.destination
	state.cook_x = cast.cook.position.x
	state.conversation = _scene if captions.visible else ""
	_save_room(state)
	GameState.sitting = state
	if GameState.save_checkpoint("night") != OK:
		_notice(tr("暂时无法存档，请检查磁盘。"))
		pause.message_label.text = hud.hint.text
		return false
	return true

func _save_room(_state: Dictionary) -> void:
	pass

func _restore_seats() -> void:
	var state := GameState.sitting
	heard = state.heard.duplicate()
	opened = true
	_spawned = shift.people.size()
	seated = _spawned
	bar.spare_cup = true
	cast.owner.position.x = state.owner_x
	cast.owner.destination = state.owner_x
	cast.cook.position.x = state.cook_x
	_owner_arrived()
	for i in shift.people.size():
		var key: String = shift.people[i]
		_add_person(key,Vector2(bar.seats[i],90 if key=="amber" else 88),true)
		if shift.payments.has(key):
			cast[key].dish = shift.orders[key].delivered_recipe_id
			cast[key].pose = Person.Pose.EAT
	hud.show_actions(true)
	if not state.conversation.is_empty():
		_play(state.conversation)
