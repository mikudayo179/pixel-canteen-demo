extends "res://counter/house.gd"

# The cursor denotes the first unconfirmed event. Skipped branches have no effects.
var target := ""
var script_rows: Array
var props := preload("res://assets/maps/diner/props.gd").new()
var serving_first := false
var ending := false
var auto_button: Button
var save_button: Button
var autoplay: bool:
	get:return captions.reader.auto
var ticket: Panel
var diner_name: Label
var dish_title: Label
var timing: ProgressBar
var meal_icon := TextureRect.new()
var _redirect_until := 0.0

const THRESHOLD := Vector2(31,85)
const COUNTER_END := Vector2(53,56)
const KEYS := Vector2(181,56)
const HANDOVER_OWNER := Vector2(245,58)

func _profiles() -> Dictionary:
	var profiles := super()
	profiles.scenes.handover = story.edition.handover
	var identities := {"mint":["tao","陶叔","清淡"],"amber":["jiang","江岚","鲜美"],"violet":["lin","林澄","鲜美"]}
	for key in identities:
		var values: Array = identities[key]
		profiles.cast[key].merge({"id":values[0],"name":values[1],"kind":"story","likes":[values[2]],"dish":"noodle_soup"},true)
	if story.continuous():
		for i in 2:
			var guest: Dictionary = story.edition.guests[i]
			var key: String = ["green","red"][i]
			profiles.cast[key] = profiles.cast[guest.appearance].duplicate(true)
			profiles.cast[key].merge(guest,true)
	return profiles

func _add_person(key: String, at: Vector2, guest := false) -> void:
	# The customer aisle and kitchen meet at the open end of the counter.
	var arrival := not GameState.has_seen_story_event("first_open")
	if arrival and key=="cook":
		at = KEYS if _heard("handover") else THRESHOLD
	elif arrival and key=="owner":
		at = HANDOVER_OWNER
	super(key,at,guest)
	if cast[key].diner_art:
		cast[key].diner_art.bind(states,runtime,captions)
	if arrival and key in ["cook","owner"]:
		cast[key].look = 1 if key=="cook" else -1
		if at==THRESHOLD:
			cast[key].z_index = 1
	if cast[key].tao_art:
		var art := cast[key].tao_art
		props.tao_art = art
		if states.has(key):
			art.restore(states[key],script_rows,story.run.cursor,_selected)
			if states[key]=="door":
				cast[key].position.x = 56
				cast[key].destination = 56
		else:
			art.at_door()
	if cast[key].jiang_art:
		var art := cast[key].jiang_art
		props.jiang_art = art
		art.arrive()
		if states.has(key):
			for i in story.run.cursor:
				var past: Dictionary = script_rows[i]
				if past.has("gestures") and _selected(past):
					art.remember_pose(past)
			if script_rows[story.run.cursor].has("text"):
				art.restored()
			if states[key]=="door":
				# The generic restored door position would put the hand 18 px
				# away from the bucket and change the last step into her seat.
				cast[key].position.x = 55 if runtime.has("till") else 56
				cast[key].destination = cast[key].position.x
	if cast[key].lin_art:
		props.lin_art = cast[key].lin_art
		if states.has(key):
			# Old saves already contain the cursor and choices. Reconstruct
			# the case and bowl without running stage actions a second time.
			props.lin_art.enter_with_case()
			for i in story.run.cursor:
				var past: Dictionary = script_rows[i]
				if past.has("gestures") and _selected(past):
					props.lin_art.remember_pose(past)
			props.lin_art.restoring = script_rows[story.run.cursor].has("text")

# Match actions, not translated text or line numbers. A save cursor points at
# the next unconfirmed row, so only earlier selected actions have taken effect.
const MUSIC_CUES := {"bucket":"jiang", "exit amber":"night", "chip":"case",
	"exit violet":"", "unlock":"closing"}

func _service_music() -> void:
	if not GameState.has_seen_story_event("first_open"):
		GameState.sound.begin_prep(GameState.day_number)
		return
	for i in range(int(story.run.cursor) - 1, -1, -1):
		var row: Dictionary = script_rows[i]
		if MUSIC_CUES.has(row.get("act","")) and _selected(row):
			GameState.sound.change_theme(MUSIC_CUES[row.act])
			return
	GameState.sound.change_theme("night")

func _ready() -> void:
	script_rows = story.night_rows(story.run)
	serving_first = story.continuous() and story.run.get("service_first",false)
	super()
	$Stage.add_child(props)
	$Stage.move_child(props,$Stage/Diners.get_index())
	props.state = runtime
	props.owner_art = cast.owner.owner_art
	props.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cast.cook.visual.stage = runtime
	var reading := Control.new()
	reading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$UI.add_child(reading)
	auto_button = captions.reader.auto_button
	save_button = hud._button(reading,Rect2(1008,12,118,32),tr("存档退出"))
	save_button.add_theme_font_size_override("font_size",15)
	save_button.hide()
	save_button.pressed.connect(_title)
	if not preparing and story.can_play():
		opened = true
		if props.owner_art:
			props.owner_art.restore(script_rows,story.run.cursor,_selected)
			# Earlier saves kept the cook at the original serving position.
			if runtime.has("till") and states.get("amber") in ["door","gone"] and not states.has("violet") and cast.cook.position.x<bar.seats[1]:
				cast.cook.position.x = bar.seats[1]
				cast.cook.destination = bar.seats[1]
		if runtime.has("outside") and serving_first:props.window_caption({})
		if states.has("amber") and cast.has("amber"):
			cast.amber.standing = runtime.has("till") or states.amber=="door"
		_run_script()

func _inspect_mode() -> void:
	hud.show()
	super()
	if story.paced():
		open_button.visible = true
		open_button.text = tr("开门做晚饭")
		hud.hint.visible = true
		hud.hint.position.y = 488
		hud.hint.text = tr("想看哪里就点哪里。准备好了，直接开门。")

func _inspect(key: String) -> void:
	if key in ["fridge","menu"]:
		super(key)
		return
	if key not in story.checked:
		story.checked.append(key)
		GameState.save_checkpoint("night")
	_inspect_mode()
	if key=="tools":
		if story.paced():
			prompt.present(tr("厨具"),tr("接单后点亮起的厨具。做好了再点它取餐，点客人上菜。"))
			return
		prompt.present(tr("厨具"),tr("用下方的汤锅按钮开火。面煮好后，在同一处取餐、上菜。"))
	else:
		prompt.present(tr("吧台"),tr("三张凳子。尽头靠墙的那张，椅面磨得发亮。"))

func _open_bar() -> void:
	if not preparing or not _heard("handover") or (not story.paced() and story.checked.size()!=4) or not GameState.has_seen_story_event("prologue"):
		return
	# The handover unlocks service. Optional inspections keep their own history.
	GameState.mark_story_event_seen("SC-1-02")
	if not story.can_play():
		return
	tour.hide()
	preparing = false
	GameState.mark_story_event_seen("first_open")
	if story.paced() and not story.continuous():
		GameState.chime("open")
		if GameState.change_seating(true)!=OK:
			GameState.seen_story_events.erase("first_open")
			preparing = true
			_inspect_mode()
			hud.hint.text = tr("暂时无法存档，请检查磁盘。")
		return
	GameState.sound.change_theme("night")
	GameState.chime("open")
	GameState.minute = 1080 if story.continuous() else int(story.tuesday.at)
	if story.continuous():
		opened = true
		cast.owner.move_to(94)
		cast.cook.move_to(217)
		_run_script()
		return
	GameState.transition(tr("佐伯食堂"))
	cast.owner.position = Vector2(94,58)
	cast.owner.destination = 94
	cast.cook.position = Vector2(217,56)
	cast.cook.destination = 217
	cast.cook.look = -1
	cast.owner.look = 1
	opened = true
	_run_script()

func _process(delta: float) -> void:
	if preparing or ending:
		if preparing and cast.cook.position.y <= COUNTER_END.y:
			cast.cook.z_index = 0
		return
	hud.modulate.a = 0.0 if captions.visible or prompt.visible else 1.0
	save_button.visible = (captions.visible and not captions.reader.concealed and captions.reader.modal==null) or (prompt.visible and not prompt.concealed and not prompt.reviewing())
	_seconds += delta
	_update_edge()

func _selected(row: Dictionary) -> bool:
	if row.has("requires_choice") and story.run.choices.get(row.requires_choice)!="B":
		return false
	if not row.has("when"):return true
	var args: PackedStringArray = row.when.split(":")
	return story.run.choices.get(args[0])==args[1]

func _run_script() -> void:
	if ending or not story.can_play():
		return
	_pending = ""
	target = ""
	_redirect_until = 0
	ticket.hide()
	_clear()
	hud.show_actions(false)
	hud.hint.hide()
	var run := story.run
	while run.cursor < script_rows.size():
		var row: Dictionary = script_rows[run.cursor]
		if not _selected(row):
			run.cursor += 1
			continue
		if row.has("choice"):
			if row.choice=="window":
				runtime.outside = true
				props.window_caption({})
			captions.reader.set_auto(false)
			decision = row.choice
			prompt.left_side = decision in ["order","parcel","cache"]
			prompt.required = true
			var options := {}
			for option in row.options:
				options[option.value] = _local(option.en if GameState.language=="en" else option.label)
			var context: String = row.get("prompt_en" if GameState.language=="en" else "prompt","")
			var speaker := ""
			# Rebuild from the last selected row also on a direct load at a choice.
			if context.is_empty():
				for i in range(run.cursor-1,-1,-1):
					var prev: Dictionary = script_rows[i]
					if not prev.has("text") or not _selected(prev):continue
					context = _local(prev.en if GameState.language=="en" else prev.text)
					if prev.has("alias"):speaker = tr(prev.alias)
					elif not prev.get("who","").is_empty():speaker = _name_of(prev.who)
					break
			prompt.present(speaker,context,options)
			GameState.remember_line(speaker,context)
			_save()
			return
		if row.has("text"):
			var who: String = row.get("who","")
			var speaker := _name_of(who) if who!="" else ""
			if row.has("alias"):speaker = tr(row.alias)
			var words := _local(row.en if GameState.language=="en" else row.text)
			_scene = "tuesday"
			captions.play([{"id":who,"speaker":speaker,"text":words,
				"pitch":data.cast.get(who,{}).get("pitch",0.9),"tone":int(who=="amber"),"event":""}])
			_save()
			return
		var action: PackedStringArray = row.act.split(" ")
		if row.act in ["last_call","close_shop"]:
			captions.reader.set_auto(false)
			decision = row.act
			prompt.left_side = false
			prompt.required = true
			if decision=="last_call":
				prompt.present(tr("只剩一锅热汤"),tr("陶叔走了。雨棚下有人朝店里张望。"),{"last":tr("再接一碗"),"stay":tr("先理理食材")})
			else:
				prompt.present(tr("打烊"),tr("雨还没停。修一把最后两只碗扣在架子上。"),{"last":tr("关灯回家"),"stay":tr("看看余料")})
			_save()
			return
		if action[0] in ["serve","cook"]:
			captions.reader.set_auto(false)
			target = action[1]
			shift.take(target)
			meal_icon.texture = GameState.catalog.icon(shift.orders[target].recipe_id)
			recipes.fixed_extra = action[2] if action.size()>2 else ""
			recipes.choose_salt = target=="mint"
			recipes.guest_name = tr(row.alias) if row.has("alias") else _name_of(target)
			if serving_first and target=="mint":
				recipes.guest_name += "  ·  " + tr("少盐")
			diner_name.text = recipes.guest_name
			dish_title.text = GameState.catalog.meal(shift.orders[target].recipe_id,recipes.fixed_extra,0).name
			hud.bag.show()
			hud.finish.show()
			_notice_until = 0
			_update_edge()
			_save()
			return
		# Keep the cursor on the bowl until the diner has finished. On reload
		# replay only the meal animation, never delivery, stock or settlement.
		if action[0]=="finish" and action[1] in ["green","red"]:
			locked = true
			_save()
			await get_tree().create_timer(3.3 if serving_first else 5.0,false).timeout
			locked = false
		if action[0]=="end":
			_end_night()
			return
		run.cursor += 1
		if MUSIC_CUES.has(row.act):
			GameState.sound.change_theme(MUSIC_CUES[row.act])
		var delay := _stage(action)
		if delay>0:
			locked = true
			_save()
			await get_tree().create_timer(delay,false).timeout
			locked = false

func _local(text: String) -> String:
	return text.replace("{name}",tr("陆闻"))

func _answer(id: String) -> void:
	if decision in ["last_call","close_shop"]:
		if id=="stay":
			get_tree().paused = true
			pantry.open_panel("bag")
			pantry.closed.connect(_run_script,CONNECT_ONE_SHOT)
		else:
			if decision=="last_call":GameState.minute = maxi(GameState.minute,1320)
			story.run.cursor += 1
			decision = ""
			prompt.required = false
			_run_script()
		return
	if decision.is_empty():
		return
	var row: Dictionary = script_rows[story.run.cursor]
	for option in row.options:
		if option.value==id:
			GameState.remember_line("",_local(option.en if GameState.language=="en" else option.label),"choice")
			story.run.choices[decision] = id
			if option.has("flag"):
				story.run.flags[option.flag] = true
			story.run.cursor += 1
			decision = ""
			prompt.required = false
			_run_script()
			return

func _line_started(row: Dictionary) -> void:
	if _scene=="handover":
		hud.hide()
		super(row)
		if row.event=="approach":
			locked = true
			captions.next_button.disabled = true
			cast.cook.reached.connect(_at_keys,CONNECT_ONE_SHOT)
			cast.cook.move_to(KEYS.x,COUNTER_END)
		if cast.owner.owner_art:
			var label := "倾听"
			if row.id=="owner":
				label = "招呼" if captions.current_line==0 else "交代"
				if captions.current_line==captions.dialogue_lines.size()-1:label = "淡答"
			cast.owner.owner_art.caption({"expressions":{"saeki":label}},row.id=="owner",cast.owner.look)
		return
	var cue: Dictionary = script_rows[story.run.cursor]
	props.window_caption(cue)
	for person in cast.values():
		person.speaking = row.id==person.role
		if person.lin_art:
			person.lin_art.caption(cue,person.speaking)
		if person.jiang_art:
			person.jiang_art.caption(cue,person.speaking)
		if person.tao_art:
			person.tao_art.caption(cue,person.speaking)
		if person.visual and person.profile.get("id")=="player":
			# Stop the preparation loop once a diner sits down to order.
			person.visual.taking_orders = seated>0
			person.visual.caption(cue,person.speaking)
		if cast.has(row.id) and not person.speaking:
			person.look = signi(int(cast[row.id].position.x-person.position.x))
	if cast.has(row.id):
		var speaker := cast[row.id]
		speaker.look = -1 if row.id=="cook" else signi(int(cast.cook.position.x-speaker.position.x))
		if row.id=="cook" and cue.has("look_at"):
			for other in cast.values():
				if other.profile.get("id","")==cue.look_at:
					speaker.look = signi(int(other.position.x-speaker.position.x))
					break
		if row.id in shift.people:
			story.note(speaker.profile.id).met = true
	if row.id=="amber" and story.run.flags.has("no_recommendations") and int(script_rows[story.run.cursor].n)<196:
		cast.amber.look = -1
	if props.owner_art:
		props.owner_art.caption(cue,cast.owner.speaking,cast.owner.look)

func _at_keys() -> void:
	locked = false
	cast.cook.look = 1
	captions.next_button.disabled = false

func _conversation_ended() -> void:
	if cast.owner.owner_art:
		cast.owner.owner_art.end_caption()
	if _scene=="handover":
		captions.reader.set_auto(false)
		GameState.minute = 1065
		super()
		return
	for person in cast.values():
		person.speaking = false
		if person.lin_art:
			person.lin_art.end_caption()
		if person.jiang_art:
			person.jiang_art.end_caption()
		if person.tao_art:
			person.tao_art.end_caption()
		if person.visual:
			person.visual.end_caption()
	story.run.cursor += 1
	_run_script()

# The script allows one guest at a time. Use one ticket for the entire job,
# with the same pot and delivery controls as normal service.
func _build_orders() -> void:
	hud.bag.position.x = 907
	hud.finish.text = tr("暂停")
	hud.tray_label.hide()
	hud.show_actions(false)
	ticket = hud._panel(hud,Rect2(288,532,576,90),"101e2dfc")
	hud._panel(ticket,Rect2(0,0,4,88),"e3af69",0).mouse_filter = Control.MOUSE_FILTER_IGNORE
	ticket.hide()
	# The kitchen pauses this scene before its next frame, so clear the ticket immediately.
	recipes.visibility_changed.connect(func():
		if recipes.visible:
			ticket.hide())
	meal_icon.texture_filter = Control.TEXTURE_FILTER_NEAREST
	meal_icon.position = Vector2(20,19)
	meal_icon.size = Vector2(48,48)
	ticket.add_child(meal_icon)
	diner_name = hud._label(ticket,Rect2(86,10,264,28),17,"ffc47e")
	dish_title = hud._label(ticket,Rect2(86,36,264,37),21,"fff0d8")
	for button: Button in [hud.kitchen.pot,hud.kitchen.wok,hud.kitchen.grill,hud.action]:
		button.reparent(ticket,false)
		button.position = Vector2(367,20)
		button.size = Vector2(188,50)
		button.add_theme_font_size_override("font_size",18)
		button.add_theme_stylebox_override("normal",hud._style("164a48" if button==hud.action else "1e3140","7cd4bb" if button==hud.action else "516674",1))
		button.add_theme_stylebox_override("hover",hud._style("a4552b","ffcc83",2))
		button.add_theme_stylebox_override("disabled",hud._style("3b3036","624136",1))
		button.add_theme_color_override("font_disabled_color",Color("edd0a6"))
	hud.action.text = tr("上菜")
	hud.action.add_theme_color_override("font_color",Color("c9ffea"))
	timing = ProgressBar.new()
	timing.show_percentage = false
	timing.position = Vector2(4,84)
	timing.size = Vector2(570,4)
	timing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	timing.add_theme_stylebox_override("background",hud._style("41313b","41313b",0))
	timing.add_theme_stylebox_override("fill",hud._style("92dcc2","92dcc2",0))
	ticket.add_child(timing)

func _update_orders() -> void:
	if target.is_empty():
		ticket.hide()
		return
	hud.hint.hide()
	ticket.visible = not locked and not captions.visible and not prompt.visible and not recipes.visible
	var station := shift.tool_for(target)
	var pot: Button = hud.kitchen[station]
	var stove = bar.jobs[station]
	var carrying := shift.carrying==target
	for key in ["pot","wok","grill"]:
		hud.kitchen[key].visible = not carrying and key==station
	hud.action.visible = carrying
	hud.action.disabled = _pending==target
	# The generic station callback may still have "Collect" on this shared
	# button. The ticket owns its verb, including on resume.
	if carrying:
		hud.action.text = tr("上菜中") if _pending==target else tr("上菜")
		diner_name.text = recipes.guest_name + "   /   " + tr("已端起")
	else:
		diner_name.text = recipes.guest_name
		if _seconds<_redirect_until:
			diner_name.text += "  →  " + tr(GameState.Catalog.STATION_NAMES[station])
	timing.visible = not stove.job.is_empty()
	timing.value = 100.0*stove.progress_ratio()
	pot.disabled = not _pending.is_empty() or (timing.visible and not stove.can_time_heat())
	if not stove.ready_meal.is_empty():
		pot.text = tr("取餐")
		pot.disabled = not _pending.is_empty()
	elif stove.is_idle() and (station!="pot" or (serving_first and not recipes.choose_salt)):
		pot.text = tr(GameState.Catalog.STATION_NAMES[station]) + " · " + tr("开火")
	elif stove.is_idle():
		pot.text = tr("汤锅 · 选盐量") if recipes.choose_salt else tr("汤锅 · 烹饪")
	elif stove.can_time_heat():
		pot.text = tr("把握火候")
	elif stove.job.get("timed_well",false):
		pot.text = tr("火候恰好！")
	elif stove.progress_ratio()<0.5:
		pot.text = tr("留意火候")

func _focus(key: String) -> void:
	if key!=target or key.is_empty() or locked:
		return
	selected = key
	_highlight()

func _tickets() -> void:
	_focus(target)

func _act() -> void:
	if not target.is_empty() and shift.carrying==target and _pending=="":
		selected = target
		super()

func _hint() -> String:
	return ""

func _ready_dish(tool: Node) -> void:
	# The two walk-ins have a single fixed order. The ticket changes directly
	# from heat to serve, without opening a menu or asking for a second pickup.
	if target in ["green","red"] and shift.assigned.get(tool.station_id)==target:
		if shift.collect(tool.station_id,false):
			cast.cook.visual.perform("collect")
	super(tool)
	_update_orders()

func _use_tool(key: String) -> void:
	if target.is_empty() or not shift.tray.is_empty() or locked or not _pending.is_empty():
		return
	if key!=shift.tool_for(target):
		_redirect_until = _seconds+1.6
		return
	_redirect_until = 0
	super(key)

func _at_tool(key: String) -> void:
	# Only Tao has a seasoning decision. The later two soups have fixed
	# ingredients on the current night. Older tables keep their prompts.
	if (target in ["green","red"] or (serving_first and target in ["amber","violet"])) and bar.jobs[key].is_idle() and shift.tray.is_empty():
		var error := shift.start(key,shift.orders[target].recipe_id,recipes.fixed_extra)
		if not error.is_empty():
			hud.hint.show()
			_notice(error)
			return
		cast.cook.visual.perform("start")
		GameState.spend_minutes(15)
		_save()
		return
	super(key)

func _start(id: String, extra: String) -> void:
	if target.is_empty() or extra!=recipes.fixed_extra or id!="noodle_soup":
		return
	if target=="mint" and recipes.salt_level<1:
		return
	super(id,extra)
	if recipes.visible:
		return
	if target=="mint":
		story.run.choices.salt = ["","A","B","C"][recipes.salt_level]
	if script_rows[story.run.cursor].act.begins_with("cook "):
		story.run.cursor += 1
		_run_script()
	_save()

func _after_plate(key: String) -> void:
	states[key] = "eating"
	if key=="amber":
		runtime.erase("crack")
		runtime.erase("white")
	story.run.cursor += 1
	_run_script()

func _close_prompt() -> void:
	if not opened or captions.visible or locked or prompt.visible:
		return
	super()
	pause.title_button.disabled = true
	pause.message_label.text = tr("首夜尚未结束。可保存进度，稍后继续。")

func _go_home() -> void:
	pass

# Stage cues and timing are independent from captions, including on Continue.
func _stage(action: PackedStringArray) -> float:
	var key := action[1] if action.size()>1 else ""
	if props.owner_art:
		var event := "open" if action[0]=="seat" and key=="amber" else ("still" if action[0]=="pause" else action[0])
		props.owner_art.stage(event)
	match action[0]:
		"enter":
			runtime.erase("outside")
			if story.continuous():props.window_caption({})
			if key=="violet":
				runtime.cooler = true
			_enter_guest(key,false)
			if cast[key].lin_art:
				cast[key].lin_art.enter_with_case()
			cast[key].move_to(56)
			# Saeki hands over the first order as Tao steps inside.
			return 0.0 if serving_first and key=="mint" else 0.38
		"seat":
			_seat(key)
			# An order appears after the diner sits, not halfway down to the stool.
			var settle := 0.12
			if story.continuous():
				settle = 1.1 if key in ["mint","amber"] else 0.95
			return absf(cast[key].position.x-bar.seats[shift.seat_index(key)])/85.0+settle
		"first_bite":
			# Delivery still owns the bowl. Leave the first reaction until it lands.
			return 0.8
		"tuck":
			# Put the cloth away while the next diner enters.
			if props.owner_art:
				props.owner_art.caption({"gestures":{"saeki":"tuck"}},false,1)
		"bell":
			GameState.chime("open")
		"water":
			props.slide(story.run.choices.salt=="C")
			cast.owner.move_to(205)
			return 0.55 if story.run.choices.salt=="C" else 1.0
		"pass_by":
			runtime.erase("outside")
			props.window_caption({})
		"refill":
			props.slide(true)
			cast.owner.move_to(94)
			return 0.65
		"box":
			cast.owner.move_to(94)
			runtime.box = true
			runtime.kit = true
		"glance":
			cast.owner.alert = true
		"outside":
			cast.owner.alert = false
			runtime.outside = true
			if story.continuous():
				props.window_caption({})
				return 0.0 if serving_first else 1.35
		"lull":
			return 1.25
		"bucket":
			cast.owner.move_to(77)
			runtime.bucket = true
			runtime.umbrella = true
			if story.continuous():return 0.2
		"pause":
			cast.owner.alert = true
			cast.owner.look = 1
			return 0.45
		"fold":
			cast.owner.alert = false
			cast.owner.move_to(94)
			runtime.erase("wipe")
		"finish":
			states[key] = "finished"
			if cast[key].tao_art:
				cast[key].tao_art.finish_meal(cast[key].dish)
			cast[key].dish = ""
			cast[key].pose = Person.Pose.IDLE
			cast[key].look = -1
			return 0.35
		"till":
			cast.amber.alert = false
			cast.amber.standing = true
			if cast.amber.jiang_art:
				cast.amber.jiang_art.rise()
			runtime.till = true
		"credit","cash":
			cast[key].alert = false
			shift.settle(key,action[0]=="credit")
			states[key] = "paid"
			if key in ["green","red"]:
				story.note(data.cast[key].id).met = true
				if key=="green":story.run.served_first = true
				cast[key].smiling = shift.ratings[key]>=4
				hud.hint.text = _name_of(key) + "   ·   " + tr("谢谢招待。") + "   +$%d" % shift.payments[key]
				_notice_until = _seconds+1.4
				hud.hint.show()
				return 0.68 if serving_first else 1.25
			if key=="mint":
				runtime.erase("kit")
				runtime.erase("water")
			if key=="amber":
				story.run.ledger.jiang = "cash_next" if story.run.flags.has("no_free_favours") else "tab"
				story.run.log.jiang = GameState.time_text()
				if story.paced():
					story.run.ledger.due = int(GameState.catalog.recipes.noodle_soup.price)
			else:
				story.run.log[data.cast[key].id] = GameState.time_text()
		"door":
			seated = maxi(0,seated-1)
			states[key] = "door"
			runtime.erase("umbrella")
			# Leave room for Saeki to lean over the end stool. Lu Wen
			# steps back during the existing walk to collect the umbrella.
			if key=="amber" and props.owner_art:
				cast.cook.move_to(bar.seats[1])
			cast[key].standing = true
			cast[key].move_to(55)
			return absf(cast[key].position.x-55)/85.0+0.1
		"exit":
			hud.hint.hide()
			if key=="mint" and story.paced():runtime.erase("box")
			if key=="violet":
				runtime.erase("cooler")
			var seconds := absf(cast[key].position.x-18)/85.0
			_exit_guest(key)
			# Start the next entrance in the back lane while the previous
			# walk-in is still walking out in front of the stools.
			if serving_first and key in ["green","red"]:
				return maxf(0.35,seconds-0.78)
			return seconds + (0.55 if story.continuous() and not serving_first else 0.05)
		"wipe":
			if props.owner_art:cast.cook.look = -1
			cast.owner.move_to(134)
			runtime.wipe = true
			return 0.55
		"tap":
			cast.cook.move_to(210)
			runtime.tap = true
		"stop":
			runtime.erase("tap")
		"chase":
			cast.cook.move_to(48)
			return 1.65
		"return":
			cast.cook.move_to(207)
		"unlock":
			story.run.tasks.serial = story.tuesday.quest.duplicate()
			GameState.mark_story_event_seen("serial_unlocked")
			runtime.erase("chip")
			runtime.erase("return_chip")
		"dim":
			create_tween().tween_property(dim,"color:a",0.35,1.2)
		_:
			runtime[action[0]] = true
	return 0

func _end_night() -> void:
	ending = true
	if props.owner_art:props.owner_art.stage("end")
	locked = true
	hud.hide()
	auto_button.hide()
	save_button.hide()
	props.state.chair = true
	props.state.erase("ledger")
	cast.owner.move_to(75)
	cast.cook.move_to(320)
	await get_tree().create_timer(1.45).timeout
	await create_tween().tween_property(dim,"color:a",1.0,1.1).finished
	GameState.mark_story_event_seen("tuesday_end")
	_closing = true
	GameState.go_home()
