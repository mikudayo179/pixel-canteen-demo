extends "res://counter/house.gd"

# A returning guest uses the regular ticket and clock. No scripted interruptions.
const TIMES := [0.8,7.0,15.0]
var _auto_save := 0.0
const Mainline = preload("res://restaurant/mainline.gd")
var evening: Mainline

func _profiles() -> Dictionary:
	var profiles := super()
	var people: Array = story.edition.guests
	var looks: Dictionary = profiles.cast.duplicate(true)
	var roster: Array = [0] if story.early() else story.edition.rosters[(GameState.day_number-2)%story.edition.rosters.size()]
	# Freeze the cast for the shift. An older Thursday save already has
	# orders against the original roster, even before the first arrival.
	if GameState.sitting.is_empty():
		if story.continuous() and GameState.day_number % 7 == 3 \
				and story.note("tao").met and story.note("lin").met:
			story.run.thursday_visit = GameState.day_number
	var returning: bool = story.run.get("thursday_visit",0)==GameState.day_number
	for i in roster.size():
		var key: String = shift.people[i]
		var spec: Dictionary = people[int(roster[i])]
		# The end stool is the third seat in ordinary service. Keep her ID on
		# Continue, including when she has already settled the old tab.
		if story.paced() and GameState.day_number>=4 and (GameState.day_number-4)%7==0 and key=="violet":
			spec = story.edition.friday
		elif returning and story.edition.thursday.has(key):
			spec = story.edition.thursday[key]
		profiles.cast[key] = looks[spec.appearance].duplicate(true)
		profiles.cast[key].merge(spec,true)
		profiles.cast[key].dialogue = key
		if spec.id=="jiang" and not story.run.log.has("jiang"):
			profiles.cast[key].name = "撑伞的客人"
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
	evening = story.next_service_story()
	if evening and GameState.sitting.is_empty():
		_notice(_evening_note())
	if story.early():
		hud.finish.text = tr("晚些时候")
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
				if data.cast[key].id=="jiang" and not runtime.has("friday"):
					_friday()
				if not shift.orders.has(key):
					# No possible order for this seat. A visitor may still chat briefly.
					runtime.empty[key] = runtime.empty.get(key,0.0)+delta
					if runtime.empty[key]>25:
						_exit_guest(key)
						_save()
					continue
				var order = shift.orders[key]
				# Do not invalidate an occupied stove or a dish on the tray.
				if not story.early() and key not in shift.assigned.values() and key!=shift.carrying:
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
						if story.early():story.run.served_first = true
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

func _friday() -> void:
	runtime.friday = true
	if story.run.ledger.get("jiang") not in ["tab","cash_next"]:
		return
	var amount := int(story.run.ledger.get("due",0))
	if amount<=0:return
	# Repayment is cash, not another dish, order, rating or tip.
	runtime.repaid = true
	story.run.ledger.jiang = "paid"
	GameState.record_sale(amount)
	_notice(tr("她把上次的面钱压在碟子下。") + "  +$%d" % amount)
	_save()

func _after_plate(key: String) -> void:
	states[key] = "eating"
	runtime.meal[key] = 5.0
	_notice(_name_of(key)+"   /   "+tr("正在用餐"))

func _hint() -> String:
	if story.early():
		if states.has("mint") and states.mint=="gone":
			return tr("碗收好了。可以和修一聊聊，或点右上角「晚些时候」。")
		if states.get("mint")=="waiting" and not shift.accepted.has("mint"):
			return tr("点客人接单，也可以先聊两句。第一桌不用赶。")
		if shift.pending("mint") and shift.tray.is_empty() and shift.assigned.is_empty():
			return tr("葱油拌面用炒锅。点下方的炒锅，做好后再点一次取餐。")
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

func _wrist_chat(key: String) -> bool:
	return key in ["mint","amber"] and data.cast.mint.id=="tao" and data.cast.amber.id=="lin" \
		and states.get("mint")=="waiting" and states.get("amber")=="waiting" \
		and shift.assigned.is_empty() and "wrist_chat" not in story.note("tao").seen

func _talk() -> void:
	if selected.is_empty() or heard.has(selected):
		return
	var key := selected
	var profile: Dictionary = data.cast[key]
	var memory := story.note(profile.id)
	var words := ""
	var lines: Array[Dictionary] = []
	# Formal events run in saeki.gd. During open service, new tasks take
	# precedence over a one-time bond line and rotating everyday lines.
	if key=="owner":
		var remarks: Array = story.edition.owner
		if story.early():
			words = "别忙着洗锅。陶叔收摊晚，总要来吃碗面。"
		elif story.edition.counter_notes.has(story.run.get("counter_note","")) and story.run.counter_note not in memory.seen:
			words = story.edition.counter_notes[story.run.counter_note]
			memory.seen.append(story.run.counter_note)
		elif story.run.flags.has("consult_owner") and story.run.get("mainline",{}).get("serial","")=="" and story.run.tasks.has("serial") and "serial" not in memory.seen:
			words = story.edition.owner_task
			memory.seen.append("serial")
		else:
			memory.last = (int(memory.last)+1)%remarks.size()
			words = remarks[memory.last]
	elif _wrist_chat(key):
		for turn in story.edition.wrist_chat:
			var guest: String = turn[0]
			lines.append({"id":guest,"speaker":_name_of(guest),"text":tr(turn[1]),
				"pitch":data.cast[guest].pitch,"tone":0,"event":""})
		words = story.edition.wrist_chat[1][1]
		story.note("tao").seen.append("wrist_chat")
	elif profile.id=="jiang" and runtime.has("repaid"):
		words = "这回我带了两份钱。今天那份，等吃完再给你。"
	elif profile.id=="guest_green" and GameState.day_number==2 and story.run.get("served_first",false):
		words = "昨儿那碗，葱都沉底了。今天我先拌两下。" if story.continuous() else "昨天我第一个来的。今天还是头一个？"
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
	if lines.is_empty():
		lines.append({"id":key,"speaker":_name_of(key),"text":tr(words),"pitch":profile.pitch,"tone":0,"event":""})
	captions.play(lines)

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

func _evening_note() -> String:
	match evening.state.id:
		"noodles":return tr("一闻见葱油味，我又想起上午那碗面。")
		"boxes":
			if GameState.day_number==2:return tr("给师徒三个留好饭。先别收饭盒。")
			return tr("一看见这摞饭盒，我就想起周三那三份饭。")
		"eleven":return tr("那两个小伙子，不知道还跟不跟他们师傅干。")
		"home":return tr("折页收好了。回去得问问以前的同事。")
		"partner":return tr("魏师傅那张折页还在。我给她腾张桌子。")
		"tell":return tr("有件事，我得等客人走了再问修一。")
		"record":return tr("那封旧信，我还想再看一遍。")
		"noodle":return tr("梅姐那笔账，也不知道算清了没有。")
		"lend":return tr("魏师傅要借四个座。我还没回她。")
		"ribs":return tr("魏师傅他们的排骨，我得留三份。")
		"delivery":return tr("我叫了那一声，倒把旁边的人吓着了。")
		"dumpling":return tr("煎饺有点粘锅，得趁热铲。")
		"mei":return tr("门槛那儿，搁把椅子刚刚好。")
		"qiu":return tr("要把饭送到桥那头，得花多少车钱？")
		"depot":return tr("旧港那封信，我还想再看一眼。")
		"close":return tr("洗干净的饭盒，全给我送回来了。")
		"thursday":
			if evening.matches("movie"):return tr("他们约的那场电影，快开场了吧。")
			return tr("冰柜里那层霜，抽屉都快拉不开了。")
		"sunday","return_plate":return tr("邱老板九点定线。我还没给他回话。")
		"after_a","after_b","after_c","payment":return tr("一到六点，我就习惯往门口看。")
	return tr("收店后还有事。")

func _close_prompt() -> void:
	super()
	if pause.visible:
		if story.early():
			pause.get_node("Center/Panel/Padding/Content/Heading").text = tr("晚饭过后")
			pause.title_button.text = tr("留灯等陶叔")
			pause.title_button.disabled = not shift.dining.is_empty() or not shift.tickets().is_empty()
			pause.message_label.text = tr("手头这碗先做完，等客人结了账再收拾。") if pause.title_button.disabled else tr("陶叔常在七点四十来吃面。先收拾一下吧。")
			return
		if evening:
			pause.title_button.text = tr("熄火收店")
			pause.message_label.text += "\n" + _evening_note()
		var pending := not shift.dining.is_empty()
		pause.title_button.disabled = pending
		if pending:
			pause.message_label.text = tr("还有客人在用餐，请等结账后再收店。")

func _go_home() -> void:
	if departing or not shift.dining.is_empty() or (story.early() and not shift.tickets().is_empty()):
		return
	_resume()
	departing = true
	if story.early():
		_closing = true
		if GameState.change_seating(false)!=OK:
			_closing = false
			departing = false
			_notice(tr("暂时无法存档，请检查磁盘。"))
		return
	runtime.closing = true
	_pending = ""
	hud.hide()
	for key in states.keys():
		_exit_guest(key)
	await create_tween().tween_property(dim,"color:a",1.0,0.5).finished
	if not evening:
		_leave(true)
		return
	# Stage stays night until the chapter reaches its next authored pause.
	# A restart opens the story directly and never rebuilds paid tickets.
	var previous := story.run.duplicate(true)
	story.run.mainline = evening.state
	story.run.closing_day = GameState.day_number
	if _save() and GameState.enter_stage()==OK:
		_closing = true
		return
	story.run = previous
	_save()
	departing = false
	hud.show()
	dim.color.a = 0.0
	_notice(tr("暂时无法存档，请检查磁盘。"))
