extends "res://counter/house.gd"

# Regular service has its own clock. Story roles cannot appear in this queue.
const TIMES := [0.8,7.0,15.0]
var _auto_save := 0.0

func _profiles() -> Dictionary:
	var profiles := super()
	var people: Array = story.edition.guests
	var looks: Dictionary = profiles.cast.duplicate(true)
	var roster: Array = story.edition.rosters[(GameState.day_number-2)%story.edition.rosters.size()]
	for i in shift.people.size():
		var key: String = shift.people[i]
		var spec: Dictionary = people[int(roster[i])]
		profiles.cast[key] = looks[spec.appearance].duplicate(true)
		profiles.cast[key].merge(spec,true)
		profiles.cast[key].dialogue = key
		var guest: Dictionary = profiles.cast[key]
		profiles.greetings[key] = [guest.first,guest.first]
	return profiles

func _add_person(key: String, at: Vector2, guest := false) -> void:
	super(key,at,guest)
	if cast[key].diner_art:
		cast[key].diner_art.bind(states,runtime,captions)

func _service_music() -> void:
	GameState.sound.begin_prep(GameState.day_number)

func _ready() -> void:
	super()
	opened = true
	hud.show_actions(true)
	if runtime.is_empty():
		runtime = {"empty":{},"meal":{},"owner":9.0,"round":0,"closing":false,"visits":{}}
	_save()

func _process(delta: float) -> void:
	if departing or _closing or not is_node_ready():
		return
	if captions.visible or prompt.visible:
		_update_edge()
		return
	_seconds += delta
	_auto_save += delta
	if not runtime.closing:
		for i in mini(shift.people.size(),bar.seats.size()):
			var key: String = shift.people[i]
			if _seconds>=TIMES[i] and not states.has(key):
				_enter_guest(key,true)
				GameState.chime("open")
				_save()
				break
		if _seconds>170.0 or GameState.minute>=1379:
			runtime.closing = true
	for key: String in states.keys():
		match states[key]:
			"waiting":
				if not shift.orders.has(key):
					# No possible order for this seat. A visitor may still chat briefly.
					runtime.empty[key] = runtime.empty.get(key,0.0)+delta
					if runtime.empty[key]>25:
						_exit_guest(key)
						_save()
					continue
				var order = shift.orders[key]
				# Do not invalidate an occupied stove or a dish on the tray.
				if key not in shift.assigned.values() and key!=shift.carrying:
					order.advance_wait(delta)
					if order.wait_elapsed>=data.cast[key].patience:
						order.fail()
						GameState.record_failed_order()
						GameState.chime("unhappy")
						_notice(_name_of(key)+"   /   "+tr("等得太久，先走了。"))
						_exit_guest(key)
						_save()
			"eating","rated":
				runtime.meal[key] -= delta
				if runtime.meal[key]<=0:
					if states[key]=="eating":
						cast[key].dish = ""
						cast[key].pose = Person.Pose.IDLE
						shift.settle(key)
						cast[key].smiling = shift.ratings[key]>=4
						states[key] = "rated"
						runtime.meal[key] = 2.4
						if selected==key:
							_clear()
						_notice(_name_of(key)+"    /    "+_feedback(key)+"   +$%d" % shift.payments[key])
					else:
						_exit_guest(key)
					_save()
	runtime.owner -= delta
	if runtime.owner<=0:
		var path := [110,92,79,98]
		cast.owner.move_to(path[runtime.round%path.size()])
		runtime.round += 1
		runtime.owner = 12.0
	if _auto_save>=6:
		_auto_save = 0
		_save()
	_update_edge()

func _after_plate(key: String) -> void:
	states[key] = "eating"
	runtime.meal[key] = 5.0
	_notice(_name_of(key)+"   /   "+tr("正在用餐"))

func _hint() -> String:
	if states.size()==shift.people.size() and states.values().count("gone")==states.size():
		return tr("客人都走了，点右上角暂停收店。")
	if states.is_empty():
		return tr("已开店  /  等客人入座，点击客人接单。")
	if shift.tickets().is_empty() and shift.dining.is_empty():
		return tr("点击客人接单或交谈。可以同时接多单。")
	if shift.tickets().is_empty():
		return tr("客人正在用餐。")
	return super()

func _feedback(key: String) -> String:
	return tr("正合口味。") if shift.ratings[key]>=4 else tr("谢谢招待。")

func _focus(key: String) -> void:
	if key=="cook":
		return
	super(key)
	if selected!=key or key.is_empty():
		return
	if key=="owner":
		hud.line.text = tr("他抬头看了一眼吧台。")
	elif states[key]=="waiting" and not shift.accepted.has(key):
		hud.line.text = tr("今天想点") + "   ·   "+shift.orders[key].request_label() if shift.orders.has(key) else tr("剩余材料不够，先聊聊吧。")
	elif states[key]=="rated":
		hud.line.text = _feedback(key)
	hud.chat.visible = not heard.has(key) and states.get(key) not in ["eating","rated"]

func _talk() -> void:
	if selected.is_empty() or heard.has(selected):
		return
	var key := selected
	var profile: Dictionary = data.cast[key]
	var memory := story.note(profile.id)
	var words := ""
	# Formal events run in saeki.gd. During open service, new tasks take
	# precedence over a one-time bond line and rotating everyday lines.
	if key=="owner":
		var remarks: Array = story.edition.owner
		if story.run.flags.has("consult_owner") and story.run.tasks.has("serial") and "serial" not in memory.seen:
			words = story.edition.owner_task
			memory.seen.append("serial")
		else:
			memory.last = (int(memory.last)+1)%remarks.size()
			words = remarks[memory.last]
	elif not memory.met:
		words = profile.first
	elif GameState.relationships.get(profile.id,0)>=2 and "bond" not in memory.seen:
		memory.seen.append("bond")
		words = profile.bond
	else:
		memory.last = (int(memory.last)+1)%profile.talk.size()
		words = profile.talk[memory.last]
	memory.met = true
	memory.day = GameState.day_number
	runtime.visits[key] = words
	_scene = key
	_pending = ""
	_clear()
	hud.hint.hide()
	hud.show_actions(false)
	captions.play([{"id":key,"speaker":_name_of(key),"text":tr(words),"pitch":profile.pitch,"tone":0,"event":""}])

func _conversation_ended() -> void:
	for person in cast.values():
		person.speaking = false
	heard[_scene] = true
	hud.show_actions(true)
	_focus(_scene)
	_save()

func _act() -> void:
	var key := selected
	var ordering := not shift.accepted.has(key)
	super()
	if ordering and shift.accepted.has(key):
		var memory := story.note(data.cast[key].id)
		memory.day = GameState.day_number
		memory.met = true
		_save()

func _close_prompt() -> void:
	super()
	if pause.visible:
		var pending := not shift.dining.is_empty()
		pause.title_button.disabled = pending
		if pending:
			pause.message_label.text = tr("还有客人在用餐，请等结账后再收店。")

func _go_home() -> void:
	if departing or not shift.dining.is_empty():
		return
	_resume()
	departing = true
	runtime.closing = true
	_pending = ""
	hud.hide()
	for key in states.keys():
		_exit_guest(key)
	await create_tween().tween_property(dim,"color:a",1.0,0.5).finished
	_leave(true)
