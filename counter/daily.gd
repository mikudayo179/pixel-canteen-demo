extends "res://counter/house.gd"

# A returning guest uses the regular ticket and clock. No scripted interruptions.
const TIMES := [0.8,7.0,15.0]
var _auto_save := 0.0
const Mainline = preload("res://restaurant/mainline.gd")
var evening: Mainline
const Boxes = preload("res://assets/maps/story/story_props.gd")
var boxes: Boxes
var feature := ""
var featured_seat := ""
var delay_plate := false
var _next_tool := ""

func _takeaway(key: String) -> bool:
	return key==featured_seat and feature in ["meal_runner","fan_box"]

func _minutes_for(key: String, ordinary: int) -> int:
	if not _takeaway(key):return ordinary
	if ordinary==40:return 2 if delay_plate else 0
	if feature=="meal_runner":return 5 if ordinary==10 else 10
	return ordinary

func _update_orders() -> void:
	super()
	if not shift.tray.is_empty():
		var label := tr("上菜中") if _delivering() else tr("托盘")
		hud.tray_label.text = "%s  %s  →  %s" % [label,shift.tray.name,_name_of(shift.carrying)]
		hud.tray_label.clip_text = true
	for tool: String in shift.assigned:
		var key: String = shift.assigned[tool]
		var button: Button = hud.kitchen[tool]
		var station = bar.jobs[tool]
		if not station.ready_meal.is_empty():
			button.text = "#%d %s" % [shift.people.find(key)+1,tr("取餐")]
		elif not station.can_time_heat():
			button.text = "#%d  %d%%" % [shift.people.find(key)+1,int(station.progress_ratio()*100)]
	if _takeaway(featured_seat) and states.get(featured_seat)=="eating" and markers[featured_seat].visible:
		_mark(featured_seat,tr("取餐中"))
	elif runtime.get("held",false) and states.get(featured_seat)=="rated" and markers[featured_seat].visible:
		_mark(featured_seat,tr("已付款")+"  +$%d" % shift.payments[featured_seat])

func _pickup_choice(key: String) -> bool:
	return not key.is_empty() and key==featured_seat and feature=="meal_runner" and evening.state.id=="payment" and key==shift.carrying and shift.pending(key)

func _visit_seat() -> String:
	# Eighteen-fifteen regulars use the first free stool. Never evict Lin or Tao.
	if feature=="apprentice_short" or story.run.get("thursday_visit",0)==GameState.day_number:
		return "amber" if GameState.day_number%7==4 else "violet"
	return "mint"

# Freeze the visit with the real tickets. Never retrofit another guest into
# a saved order or replace the two regulars / Friday tab.
func _visit() -> String:
	if not GameState.sitting.is_empty():
		return GameState.sitting.get("runtime",{}).get("visit","")
	if not evening or evening.state.line!=0 or not evening.state.seen.is_empty():return ""
	match evening.state.id:
		"boxes":return "" if evening.matches("old_boxes") else "apprentice_short"
		"partner":return "fan_four"
		"ribs":return "fan_box" if evening.matches("lent") else "fan_four"
		"home","record":return "courier"
		"mei","noodle","payment":return "meal_runner"
	return ""

func _special(id: String) -> Dictionary:
	var spec: Dictionary = story.edition.guests[1].duplicate(true)
	spec.id = id
	spec.erase("request")
	match id:
		"apprentice_short":
			spec.name = "小个子"
			spec.dish = "pan_tofu"
			spec.reserved_dish = true
			spec.first = "两个人在这儿吃。那盒带回去，师傅的。"
			spec.talk = ["我俩带了饭。就缺一盘刚出锅的。"]
			spec.bond = spec.first
		"fan_box":
			spec.name = "拎空盒的熟客"
			spec.dish = "scallion"
			spec.first = "这碗给我带走。今儿换我去车站等老四。"
		"fan_four":
			spec.name = "老四"
			spec.dish = "noodle_soup"
			spec.first = "他们让我先吃自己的。你说这叫什么话。"
		"courier":
			spec.name = "送货的"
			spec.dish = "scallion"
			spec.first = "肩带得先松下面那片。上头先解，这一车都得翻。"
		"meal_runner":
			spec.name = "提饭的人"
			spec.dish = "pan_tofu"
			spec.first = "六点一刻来提。晚两分钟，我得追车跑。"
	if id!="apprentice_short":
		spec.budget = 23
		spec.talk = [spec.first]
		spec.bond = spec.first
	return spec

func _profiles() -> Dictionary:
	evening = story.next_service_story()
	feature = _visit()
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
		elif not feature.is_empty() and key==_visit_seat():
			featured_seat = key
			spec = _special(feature)
		profiles.cast[key] = looks[spec.appearance].duplicate(true)
		profiles.cast[key].merge(spec,true)
		profiles.cast[key].dialogue = key
		if key==featured_seat:profiles.cast[key].erase("request")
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
	recipes.preview_order = shift.plan_order
	if feature in ["apprentice_short","meal_runner","fan_box"]:
		boxes = Boxes.new()
		# Tabletop props draw over the counter and behind the seated guests.
		bar.add_child(boxes)
		boxes.position = Vector2(bar.seats[shift.seat_index(featured_seat)]-29,114)
		boxes.hide()
	if evening and GameState.sitting.is_empty():
		_notice(_evening_note())
	if story.early():
		hud.finish.text = tr("晚些时候")
	hud.show_actions(true)
	if runtime.is_empty():
		runtime = {"empty":{},"meal":{},"owner":9.0,"round":0,"closing":false,"visits":{}}
	if feature in ["fan_box","meal_runner"] and states.get(featured_seat) in ["eating","rated"]:
		cast[featured_seat].standing = true
		cast[featured_seat].dish = ""
		if runtime.get("held",false):cast[featured_seat].smiling = false
	runtime.visit = feature
	if not runtime.has("can_add") and data.cast.mint.id=="tao":
		runtime.can_add = shift.orders.has("mint") and shift.orders.mint.recipe_id=="noodle_soup" and shift.spare_for("mint","tofu")
	# The snapshot still owns a full tray until the cook actually arrives.
	var handoff: String = GameState.sitting.get("handoff","")
	if not handoff.is_empty() and handoff==shift.carrying and states.get(handoff)=="waiting" and shift.pending(handoff):
		delay_plate = GameState.sitting.get("delay_plate",false) and _pickup_choice(handoff)
		_pending = handoff
		cast.cook.move_to(maxf(cast.owner.position.x+34,cast[handoff].position.x+18))
	_save()

func _save_room(state: Dictionary) -> void:
	super(state)
	if _delivering():
		state.handoff = _pending
		state.delay_plate = delay_plate

func _use_tool(key: String) -> void:
	if not bar.jobs.has(key) or get_tree().paused or captions.visible or not opened:
		return
	var tool = bar.jobs[key]
	# A lit window belongs to the time of the click. Walking across the
	# whole counter first used to turn a good hit into a missed one.
	if tool.can_time_heat() and tool.try_heat_timing():
		GameState.chime("heat")
		_notice(tr("火候恰好！"))
		_save()
		return
	if _delivering() or (not cast.cook.visual.held_meal().is_empty() and shift.tray.is_empty()):
		if not tool.ready_meal.is_empty():
			_next_tool = key
			_notice(tr("送到后取餐") + "  /  " + _name_of(shift.assigned[key]))
		elif tool.is_idle() and shift.tickets().size()>int(_delivering()):
			_next_tool = key
		return
	if _pending==key:
		return
	if not tool.ready_meal.is_empty() and not shift.tray.is_empty():
		_focus(shift.carrying)
		return
	_next_tool = ""
	super(key)

func _at_tool(key: String) -> void:
	var collecting: bool = not bar.jobs[key].ready_meal.is_empty() and shift.tray.is_empty()
	super(key)
	if collecting and not shift.carrying.is_empty():
		_focus(shift.carrying)

func _ready_dish(tool: Node) -> void:
	super(tool)
	if shift.tray.is_empty():
		_notice(_name_of(shift.assigned[tool.station_id])+"  /  "+tr("点厨具取餐，再按「上菜」。"))
	else:
		_notice(_hint())

func _process(delta: float) -> void:
	if departing or _closing or not is_node_ready():
		return
	if captions.visible or prompt.visible:
		_update_edge()
		return
	if not _next_tool.is_empty() and _pending.is_empty() and cast.cook.visual.held_meal().is_empty():
		var tool := _next_tool
		_next_tool = ""
		var preferred := shift.preferred
		_use_tool(tool)
		shift.preferred = preferred
	if boxes:
		var shown: bool = states.get(featured_seat)=="waiting" or (feature=="apprentice_short" and states.get(featured_seat)=="eating")
		if shown!=boxes.visible:
			boxes.visible = shown
			if shown:
				if feature=="apprentice_short":
					boxes.present("lunch",int(runtime.get("packed",false)))
				elif feature=="meal_runner" and evening.state.id=="payment":
					boxes.present("offer",int(runtime.has("held")))
				else:boxes.present("pickup",0)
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
				if data.cast[key].id in ["tao","lin"] and not runtime.has("mail_"+key):
					story.notebook.mail.seated(data.cast[key].id)
					runtime["mail_"+key] = true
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
						if key==featured_seat and runtime.get("packed",false):
							story.note(feature).last_box_paid = GameState.day_number
						if story.early():story.run.served_first = true
						cast[key].smiling = shift.ratings[key]>=4 and not (key==featured_seat and runtime.get("held",false))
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
	if story.notebook.mail.enabled():story.run.mail.paid_day = GameState.day_number
	GameState.record_sale(amount)
	_notice(tr("她把上次的面钱压在碟子下。") + "  +$%d" % amount)
	_save()

func _start(id: String, extra: String) -> void:
	# Re-evaluate when the stove commits the ingredients. Lin can have
	# ordered the last spare piece since the seating plan was drawn.
	var spare: bool = data.cast.mint.id=="tao" and id=="noodle_soup" and shift.pending("mint") and shift.spare_for("mint","tofu")
	var station := _active_tool
	super(id,extra)
	if shift.assigned.get(station)=="mint" and not recipes.visible:
		runtime.can_add = spare
		_save()

func _after_plate(key: String) -> void:
	if selected==key:
		_clear()
	states[key] = "eating"
	if shift.pending(selected):
		# A different ticket can be inspected mid-walk. Once the tray is
		# empty, replace its wrong-recipient warning with its own action.
		var next_tool := _next_tool
		_focus(selected)
		_next_tool = next_tool
	runtime.meal[key] = 5.0
	var plate: Dictionary = shift.dining[key]
	var id: String = data.cast[key].id
	if id=="tao" and plate.id=="noodle_soup" and runtime.get("can_add",false):
		var extra: bool = plate.extra=="tofu"
		story.note("tao").tofu = {"day":GameState.day_number,"extra":extra}
		if cast[key].tao_art:cast[key].tao_art.notice_tofu(extra)
		if extra:
			_notice(tr("陶叔捞起豆腐。『老佐！……没事，你吃你的。』") if cast.has("owner") else tr("陶叔捞起豆腐，冲我竖了下拇指。"))
		else:
			_notice(tr("『老板，少块东西。』我一抬头，陶叔指了指豆腐盘。"))
		return
	if key==featured_seat and feature=="meal_runner":
		cast[key].standing = true
		cast[key].dish = ""
		var runner := story.note(feature)
		runner.pickup_day = GameState.day_number
		if evening.state.id=="payment":
			# Neither focus, selecting a plate, nor cancellation commits the answer.
			runtime.held = delay_plate
			# This fork can be answered at service instead of in the reading scene.
			# Only an actual handoff belongs in the read-only history.
			GameState.remember_line("",_pickup_label(delay_plate),"choice",tr("佐伯食堂"))
			boxes.present("offer",1)
			_notice(tr("『车都走了。』他看着我，把找好的零钱推了回来。") if delay_plate else tr("他接过饭盒往车站跑。杯底下只剩一圈水。"))
		else:
			_notice(tr("他接过盒子，肩带一甩，正赶上车。"))
		return
	if key==featured_seat and feature=="fan_box":
		cast[key].standing = true
		cast[key].dish = ""
		_notice(tr("他扣好饭盒。『下回要验件，提前跟老四说声啊。』"))
		return
	if key==featured_seat and feature=="fan_four":
		_notice(tr("老四一边吃，一边伸长了筷子往旁边够。"))
		return
	if key==featured_seat and feature=="apprentice_short" and plate.id=="pan_tofu":
		runtime.packed = true
		story.note(feature).packed_day = GameState.day_number
		boxes.present("lunch",1)
		_notice(tr("我把豆腐分进三盒。他们带的两只辣椒，压在师傅那盒底下。"))
		return
	_notice(_name_of(key)+"   /   "+tr("正在用餐"))

func _hint() -> String:
	if _delivering():
		return tr("上菜中")+"  /  "+_name_of(shift.carrying)
	if not shift.tray.is_empty():
		return tr("选中顾客，确认上菜")+"  /  "+_name_of(shift.carrying)
	for tool: String in shift.assigned:
		if not bar.jobs[tool].ready_meal.is_empty():
			return _name_of(shift.assigned[tool])+"  /  "+tr("点厨具取餐，再按「上菜」。")
	if not shift.assigned.is_empty():
		return tr("亮起时点火候，也可以先接下一单。")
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
	if _takeaway(key):return tr("饭钱结清了。")
	return tr("正合口味。") if shift.ratings[key]>=4 else tr("谢谢招待。")

func _focus(key: String) -> void:
	if key=="cook":
		return
	super(key)
	if selected!=key or key.is_empty():
		return
	_next_tool = ""
	if key==shift.carrying:
		hud.heading.text = "#%d   %s    /    %s" % [shift.people.find(key)+1,_name_of(key),tr("已端起")]
		hud.line.text = shift.tray.name
	if _takeaway(key) and states.get(key)=="eating":
		hud.line.text = tr("取餐中")
	elif key=="owner":
		hud.line.text = tr("他抬头看了一眼吧台。")
	elif states[key]=="waiting" and not shift.accepted.has(key):
		hud.line.text = tr("今天想点") + "   ·   "+shift.orders[key].request_label() if shift.orders.has(key) else tr("剩余材料不够，先聊聊吧。")
		if key==featured_seat and feature=="apprentice_short":
			hud.line.text = tr("煎盘豆腐，分三盒。师傅那份扎紧点。") if shift.orders.has(key) else (tr("没豆腐了？那我们改天跟师傅一块来。") if GameState.inventory.get("tofu",0)==0 else tr("今天煎不了？那我们改天跟师傅一块来。"))
		elif key==featured_seat and shift.orders.has(key):
			hud.line.text = shift.orders[key].recipe_name+"  ·  "+tr(data.cast[key].first)
			if feature=="meal_runner" and GameState.minute>1095:
				hud.line.text = shift.orders[key].recipe_name+tr("带走。这班车马上到了。")
			if feature=="meal_runner" and evening.state.id=="payment":
				hud.line.text = shift.orders[key].recipe_name+tr("带走。『我赶车，今儿谁也不见。』\n上回我替人牵线，问过他才收的钱。")
		elif data.cast[key].id=="tao" and runtime.get("can_add",false) and shift.spare_for(key,"tofu"):
			hud.line.text = tr("老样子。") if not story.note("tao").has("tofu") else (tr("上回那碗就好。") if story.note("tao").tofu.extra else tr("上回少的那块，今儿给我补上。"))
	elif key==featured_seat and shift.carrying==key and boxes:
		hud.action.text = tr("分装上菜") if feature=="apprentice_short" else tr("递饭盒")
	elif states[key]=="rated":
		hud.line.text = _feedback(key)
	hud.chat.visible = not heard.has(key) and states.get(key) not in ["eating","rated"]
	if _pickup_choice(key):
		hud.line.text = tr("『我赶车，今天不见。』杯底还压着钱。\n工头朝我比了个二。『让我跟他说两分钟。』")
		if GameState.minute>1095:
			hud.line.text = tr("『上一班没赶上。这回不见，我得走。』\n工头点点杯底的钱。『让我跟他说两分钟。』")
		hud.chat.show()
		hud.chat.text = _pickup_label(true)
		hud.action.text = _pickup_label(false)

func _pickup_label(waiting: bool) -> String:
	return tr("找盖子拖两分" if waiting else "递饭，退钱")

func _wrist_chat(key: String) -> bool:
	return key in ["mint","amber"] and data.cast.mint.id=="tao" and data.cast.amber.id=="lin" \
		and states.get("mint")=="waiting" and states.get("amber")=="waiting" \
		and shift.assigned.is_empty() and "wrist_chat" not in story.note("tao").seen

func _talk() -> void:
	if selected.is_empty() or captions.visible or not _pending.is_empty():
		return
	if _pickup_choice(selected):
		delay_plate = true
		super._act()
		return
	if heard.has(selected):return
	var key := selected
	if key!="owner" and states.get(key)!="waiting":return
	var profile: Dictionary = data.cast[key]
	var memory := story.note(profile.id)
	var words := ""
	var lines: Array[Dictionary] = []
	var comeback := ""
	if not story.early() and shift.assigned.is_empty() and shift.tray.is_empty() and shift.carrying.is_empty():
		if story.notebook.mail.enabled():
			comeback = story.notebook.mail.visit(profile.id,runtime.get("repaid",false))
		elif profile.id!="jiang" or not runtime.has("repaid"):
			# A legacy photo answer is not a reply about Friday. Leave its
			# old vignette available for another visit, outside repayment.
			comeback = story.notebook.reply(story.run,profile.id)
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
		elif comeback!="":
			words = comeback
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
		var repayment: Dictionary = story.notebook.mail.topics["02"].visit
		var possible := shift.orders.has(key) and (key in shift.assigned.values() or shift.carrying==key or GameState.can_consume(GameState.catalog.cost(shift.orders[key].recipe_id)))
		words = repayment.meal if possible else repayment.empty
		if story.notebook.mail.enabled() and comeback!="":words = comeback
	elif profile.id=="guest_green" and GameState.day_number==2 and story.run.get("served_first",false):
		if story.run.has("notebook"):story.run.notebook.visits["green_stir"] = "heard"
		words = "昨儿那碗，葱都沉底了。今天我先拌两下。" if story.continuous() else "昨天我第一个来的。今天还是头一个？"
	elif comeback!="":
		# Leave any unspoken bond line and rotation for another visit.
		words = comeback
	elif not memory.met:
		words = profile.first
	elif GameState.relationships.get(profile.id,0)>=2 and "bond" not in memory.seen:
		memory.seen.append("bond")
		words = profile.bond
	else:
		memory.last = (int(memory.last)+1)%profile.talk.size()
		words = profile.talk[memory.last]
	if key==featured_seat and feature=="meal_runner" and GameState.minute>1095:
		words = "下一班就到。这回我可得赶上。"
	if not story.notebook.mail.enabled() and comeback!="" and words!=comeback:
		# Legacy only. Saeki's task hint and the wrist exchange take priority.
		if lines.is_empty():
			lines.append({"id":key,"speaker":_name_of(key),"text":tr(words),"pitch":profile.pitch,"tone":0,"event":""})
		lines.append({"id":key,"speaker":_name_of(key),"text":tr(comeback),"pitch":profile.pitch,"tone":0,"event":""})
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
	# Dialogue pauses the kitchen nodes too. Room timers alone do not stop a pot.
	for tool in bar.jobs.values():tool.set_process(false)
	captions.play(lines)
	if story.notebook.mail.enabled() and comeback!="" and words==comeback and captions.visible:
		story.notebook.mail.heard(profile.id)
		heard[key] = true
		_save()

func _conversation_ended() -> void:
	captions.reader.set_auto(false)
	for tool in bar.jobs.values():tool.set_process(true)
	for person in cast.values():
		person.speaking = false
	heard[_scene] = true
	hud.show_actions(true)
	_focus(_scene)
	_save()

func _act() -> void:
	if not _pending.is_empty():return
	delay_plate = false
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
			if runtime.get("packed",false):return tr("他们的第三盒，师傅拿到了吗？")
			return tr("林澄说，今晚有人带三只饭盒来。")
		"eleven":return tr("那两个小伙子，不知道还跟不跟他们师傅干。")
		"six":return tr("那张合照里，两份饭还冒着热气。")
		"father","tickets","safe_msg":return tr("我等修一腾出手，想单独跟他说句话。")
		"wash","no_wash":return tr("空箱先留着，许平还要来取。")
		"payment":
			if runtime.has("held"):return tr("我开过的收条，得翻出来看看。") if runtime.held else tr("隔壁那间的租，还差一截。")
			return tr("两班人的肉订了一季。杯底又有人压钱了。")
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
		"after_a","after_b","after_c":return tr("一到六点，我就习惯往门口看。")
	return tr("收店后还有事。")

func _close_prompt() -> void:
	super()
	if pause.visible:
		if _delivering():
			pause.title_button.disabled = true
			pause.message_label.text = tr("正在上菜，继续营业后送到。")
			return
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
	if departing or _delivering() or not shift.dining.is_empty() or (story.early() and not shift.tickets().is_empty()):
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
	if runtime.get("packed",false) and feature=="apprentice_short" and evening.state.id=="boxes":
		evening.state.flags.packed = true
	elif feature=="apprentice_short" and evening.state.id=="boxes" and states.has(featured_seat) and not shift.orders.has(featured_seat):
		evening.state.flags.short_pantry = true
	if runtime.has("held") and evening.state.id=="payment":
		# Same authored fork as a closed kitchen or a daytime read. The ledger
		# records only the actual sale, never the money under the cup.
		evening.state.line = evening.lines.size()-1
		evening.next(0 if runtime.held else 1)
		evening.state.flags.served_runner = true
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
