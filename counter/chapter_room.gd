extends "res://counter/room.gd"

# The three original seats retain their visual keys. Persistent identities live in chapter.json.
var story := GameState.story
var prompt := preload("res://counter/choice.gd").new()
var tour := Control.new()
var inspect_buttons := {}
var open_button: Button
var decision := ""
var departing := false
var preparing := false
var _thanks_notice := ""

func _profiles() -> Dictionary:
	var profiles := super()
	for key: String in story.book.cast:
		if key == "colleague":
			if GameState.day_number==2:
				profiles.cast[key] = story.book.cast[key].duplicate(true)
				bar.seats.append(80)
		else:
			profiles.cast[key].merge(story.book.cast[key],true)
	profiles.cast.violet.erase("gift")
	profiles.scenes = story.book.scenes
	profiles.greetings = story.book.greetings
	profiles.after = {}
	return profiles

func _ready() -> void:
	$UI.add_child(prompt)
	$UI.add_child(tour)
	$UI.move_child(tour,1)
	tour.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tour.hide()
	prompt.answered.connect(_answer)
	super()
	bar.spare_cup = false
	preparing = GameState.day_number==1 and not GameState.has_seen_story_event("first_open")
	if preparing:
		_build_tour()
		if GameState.has_seen_story_event("bar_handover"):
			_inspect_mode()
		else:
			_play("handover")
	elif opened and not captions.visible:
		_next_event()

func _process(delta: float) -> void:
	if preparing or departing:
		return
	super(delta)
	if prompt.visible:
		hud.hint.hide()

func _build_tour() -> void:
	inspect_buttons = {
		"fridge":hud._button(tour,Rect2(852,418,137,38),tr("冰箱")),
		"tools":hud._button(tour,Rect2(997,418,137,38),tr("厨具")),
		"menu":hud._button(tour,Rect2(135,360,144,38),tr("今晚菜单")),
		"seats":hud._button(tour,Rect2(491,396,151,38),tr("检查座位"))
	}
	for key: String in inspect_buttons:
		inspect_buttons[key].pressed.connect(_inspect.bind(key))
	open_button = hud._button(tour,Rect2(446,545,260,47),tr("挂上营业牌"))
	open_button.pressed.connect(_open_bar)

func _inspect_mode() -> void:
	tour.show()
	hud.clock_label.text = tr("第 1 天    /    17:45    /    接店") + "     $" + str(GameState.money)
	hud.show_actions(false)
	for key: String in story.checked:
		inspect_buttons[key].modulate = Color("80f6c8")
		var button: Button = inspect_buttons[key]
		if not button.text.begins_with("+ "):
			button.text = "+ " + button.text
	open_button.visible = story.checked.size()==4
	hud.hint.visible = not open_button.visible
	hud.hint.text = tr("看一眼冰箱、厨具、菜单和座位。") + "    %d / 4" % story.checked.size()

func _inspect(key: String) -> void:
	if key not in story.checked:
		story.checked.append(key)
		GameState.save_checkpoint("night")
	_inspect_mode()
	if key in ["fridge","menu"]:
		get_tree().paused = true
		pantry.open_panel("bag" if key=="fridge" else "recipes")
	elif key=="tools":
		prompt.present(tr("厨具"),tr("左起是炒锅、烤架、汤锅。炒饭用炒锅，出锅后记得回来取。"))
	else:
		prompt.present(tr("吧台"),tr("三只凳子都稳。老客总爱坐在靠近炒锅的那头。"))

func _open_bar() -> void:
	if not preparing or story.checked.size()!=4:
		return
	tour.hide()
	preparing = false
	GameState.mark_story_event_seen("first_open")
	GameState.minute = 1080
	GameState.save_checkpoint("night")
	hud.hint.show()
	hud.hint.text = tr("请稍等，客人正在入座。")
	GameState.chime("open")

func _entrance(key: String) -> void:
	if key=="colleague":
		cast.owner.look = -1
		cast.cook.look = -1

func _seated() -> void:
	seated += 1
	if seated==shift.people.size():
		opened = true
		_next_event()

func _after_plate(_key: String) -> void:
	_next_event()

func _heard(id: String) -> bool:
	return GameState.has_seen_story_event("bar_"+id)

# Resume by conditions, including when the save was taken between a line and a choice.
func _next_event() -> void:
	var table: Dictionary = story.book.table_event
	if GameState.day_number==int(table.day):
		if not _heard("first_order"):
			_play("first_order")
			return
		if shift.payments.has(table.after_payment) and not _heard(table.id) and cast.has_all(table.required):
			_play(table.id)
			return
		if _heard(table.id) and not _heard("problem"):
			_play("problem")
			return
		if _heard("problem") and story.quest=="unaccepted":
			_offer()
			return
	elif story.quest=="delivered" and not _heard("thanks"):
		_play("thanks")
		return
	elif GameState.day_number==2:
		if story.quest=="refused" and not _heard("independent"):
			_play("independent")
			return
		if story.quest in ["in_progress","carrying"] and not _heard("waiting"):
			_play("waiting")
			return
		if not _heard("visit"):
			_play("visit")
			return
		if _heard("access"):
			_depart()
			return
	hud.show_actions(true)
	hud.hint.show()
	if not _thanks_notice.is_empty():
		_notice(_thanks_notice)
		_thanks_notice = ""
	_save()

func _offer() -> void:
	_clear()
	hud.show_actions(false)
	hud.hint.hide()
	prompt.required = true
	decision = "commit" if _heard("consent") else "ask"
	if decision=="ask":
		prompt.present(tr("义体医生"),tr("她低头捧着茶杯，停了一会儿。"),
			{"pass":tr("不介入"),"ask":tr("先问她")})
	else:
		prompt.present(tr(story.book.quest.name),tr("明天起可调查维修站，送到地下诊所。没有期限。"),
			{"pass":tr("不接下"),"accept":tr("接下委托")})
	_save()

func _answer(id: String) -> void:
	if decision.is_empty():
		return
	prompt.required = false
	decision = ""
	if id=="ask":
		_play("consent")
		return
	story.decide(id=="accept" and _heard("consent"))
	_notice(tr("委托已记入电脑。") if story.quest=="in_progress" else tr("你给她添了茶，没再追问。"))
	_next_event()

func _play(key: String) -> void:
	super(key)
	if opened:
		_save()

func _conversation_ended() -> void:
	for person: Person in cast.values():
		person.speaking = false
	heard[_scene] = true
	GameState.mark_story_event_seen("bar_"+_scene)
	if _scene=="handover":
		GameState.save_checkpoint("night")
		_inspect_mode()
		return
	if _scene=="thanks" and story.thank():
		GameState.chime("happy")
		_thanks_notice = tr("委托完成   +$%d    医生信任 +%d") % [int(story.book.quest.cash),int(story.book.quest.trust)]
	if _scene=="visit" and shift.orders.has("colleague"):
		shift.take("colleague")
		GameState.spend_minutes(10)
	if _scene=="access":
		_save()
	_next_event()
	if _scene in cast and not captions.visible and not prompt.visible:
		_focus(_scene)

func _teaching() -> bool:
	return GameState.day_number==1 and not shift.payments.has("mint")

func _hint() -> String:
	if _teaching():
		if not shift.accepted.has("mint"):
			return tr("点右边戴帽子的拾荒者，接下第一单。")
		if shift.tray.is_empty() and shift.stations.wok.is_idle():
			return tr("点炒锅选蛋炒饭，勾选大米和鸡蛋再开火。")
	if GameState.day_number==2 and shift.pending("colleague") and shift.tray.is_empty() and shift.assigned.is_empty():
		return tr("靠门的旧同事已点单。点他看需求，或按 O 看订单。")
	return super()

func _update_edge() -> void:
	super()
	if captions.visible and _scene=="shared" and shift.payments.has("mint"):
		hud.tray_label.text = tr("蛋炒饭") + "   +$%d" % shift.payments.mint
	elif captions.visible and not _thanks_notice.is_empty():
		hud.tray_label.text = _thanks_notice

func _focus(key: String) -> void:
	if departing or prompt.visible:
		return
	super(key)
	if _teaching() and key!="mint" and key in shift.people:
		hud.action.hide()
		hud.line.text = tr("先把蛋炒饭给拾荒者吧，我还想看看菜单。")

func _act() -> void:
	if _teaching() and selected!="mint":
		return
	super()

func _unhandled_input(event: InputEvent) -> void:
	if departing or prompt.visible:
		return
	if preparing and tour.visible and event is InputEventMouseButton and event.is_action_pressed("point_move") and not pantry.visible:
		var p: Vector2 = event.position/3
		if Rect2(286,85,97,37).has_point(p):
			_inspect("tools")
		elif Rect2(110,127,169,45).has_point(p):
			_inspect("seats")
		return
	super(event)

func _escape() -> void:
	if not departing and not prompt.visible:
		super()

func _close_prompt() -> void:
	if departing or prompt.visible:
		return
	super()
	if pause.visible and _teaching():
		pause.title_button.disabled = true
		pause.message_label.text = tr("请先完成拾荒者的蛋炒饭。可保存后再回来。")
	elif pause.visible:
		pause.title_button.disabled = false

func _go_home() -> void:
	if departing or _teaching():
		return
	_resume()
	_clear()
	if GameState.day_number==2 and not _heard("access"):
		_play("access")
	else:
		_depart()

func _depart() -> void:
	if departing:
		return
	departing = true
	_pending = ""
	hud.show_actions(false)
	hud.hint.show()
	hud.hint.text = tr("客人们陆续起身，店外还下着雨。")
	for index in range(shift.people.size()-1,-1,-1):
		var guest := cast[shift.people[index]]
		guest.leaving = true
		guest.dish = ""
		guest.reached.connect(guest.hide,CONNECT_ONE_SHOT)
		guest.move_to(24)
		await get_tree().create_timer(0.22).timeout
	await cast.mint.reached
	await create_tween().tween_property(dim,"color:a",1.0,0.35).finished
	_leave(true)
