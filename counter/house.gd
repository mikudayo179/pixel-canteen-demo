extends "res://counter/chapter_room.gd"

# Visual keys are seat slots. The profile ID persists across visits and dates.
var states := {}
var markers := {}
var cards := {}
var badges := {}
var runtime := {}
var locked := false

func _profiles() -> Dictionary:
	var profiles: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://restaurant/counter.json"))
	profiles.scenes = story.book.scenes.duplicate(true)
	profiles.after = {}
	profiles.cast.cook.name = story.run.name
	profiles.cast.cook.id = "player"
	profiles.cast.owner.name = "佐伯修一"
	profiles.cast.owner.id = "saeki"
	profiles.cast.violet.erase("gift")
	profiles.cast.violet.erase("request")
	return profiles

func _ready() -> void:
	super()
	_build_orders()

func _build_orders() -> void:
	for i in shift.people.size():
		var key: String = shift.people[i]
		var card := hud._button(hud,Rect2(144+288*i,478,274,38),"")
		card.add_theme_font_size_override("font_size",15)
		card.pressed.connect(_focus.bind(key))
		card.hide()
		cards[key] = card
		var progress := ProgressBar.new()
		progress.show_percentage = false
		progress.position = Vector2(4,33)
		progress.size = Vector2(266,4)
		progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(progress)
		badges[key] = progress
	for key: String in shift.people+["owner"]:
		var marker := hud._label(hud,Rect2(0,0,126,31),18,"ffe093")
		marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		marker.add_theme_color_override("font_outline_color",Color("181421"))
		marker.add_theme_constant_override("outline_size",6)
		marker.hide()
		markers[key] = marker
	hud.finish.text = tr("暂停") if GameState.day_number==1 else tr("收店")
	for key in hud.kitchen:
		hud.kitchen[key].clip_text = true

func _next_event() -> void:
	pass

func _teaching() -> bool:
	return false

func _seated() -> void:
	for key in states:
		if states[key]=="walking" and cast[key].pose==Person.Pose.IDLE:
			states[key] = "waiting"
			seated += 1
			_save()

func _enter_guest(key: String, sit: bool) -> void:
	if states.has(key):
		return
	_add_person(key,Vector2(28,86),true)
	GameState.record_arrival()
	states[key] = "door"
	cast[key].standing = true
	if sit:
		_seat(key)

func _seat(key: String) -> void:
	states[key] = "walking"
	cast[key].standing = false
	cast[key].move_to(bar.seats[shift.people.find(key)])

func _exit_guest(key: String) -> void:
	if not cast.has(key):
		return
	if selected==key:
		_clear()
	var person := cast[key]
	if states[key] not in ["door","walking"]:
		seated = maxi(0,seated-1)
	states[key] = "gone"
	cast.erase(key)
	person.leaving = true
	person.dish = ""
	person.reached.connect(person.queue_free,CONNECT_ONE_SHOT)
	person.move_to(18)

func _focus(key: String) -> void:
	if locked or (key in shift.people and states.get(key) not in ["waiting","eating","rated"]):
		return
	super(key)
	if selected!=key:
		return
	if states.get(key)=="eating":
		hud.line.text = tr("正在用餐")
		hud.action.hide()
	if key in shift.people and shift.pending(key) and not shift.tray.is_empty() and shift.carrying!=key:
		hud.line.text = tr("这份餐属于") + "  " + _name_of(shift.carrying)
		hud.action.hide()

func _act() -> void:
	if locked or states.get(selected)!="waiting":
		return
	super()

func _update_edge() -> void:
	super()
	_update_orders()

func _update_orders() -> void:
	var show_orders := opened and not locked and not captions.visible and not prompt.visible
	for key in markers:
		var mark: Label = markers[key]
		mark.hide()
		if key=="owner":
			if show_orders and (GameState.day_number>1 or story.early()) and not heard.has(key):
				var new_task: bool = story.run.flags.has("consult_owner") and "serial" not in story.note("saeki").seen and not story.run.get("mainline",{}).has("serial")
				_mark(key,"?" if new_task else "•••")
			continue
		var card: Button = cards[key]
		card.hide()
		if not show_orders or not cast.has(key):
			continue
		var state: String = states[key]
		if state=="rated":
			_mark(key,"★ %d   +$%d" % [shift.ratings[key],shift.payments[key]])
		elif state=="eating":
			_mark(key,tr("用餐中"))
		elif state=="waiting":
			if shift.pending(key):
				var order = shift.orders[key]
				_mark(key,order.request_label())
				card.show()
				card.icon = GameState.catalog.icon(order.recipe_id)
				var tool = shift.assigned.find_key(key)
				var status := tr("待做")
				if tool!=null:
					status = tr("取餐") if not bar.jobs[tool].ready_meal.is_empty() else tr("制作中")
				elif shift.carrying==key:
					status = tr("上菜")
				if GameState.language=="en":
					card.text = "#%d  %s  ·  %s" % [shift.people.find(key)+1,order.recipe_name,status]
				else:
					card.text = "#%d  %s  /  %s  ·  %s" % [shift.people.find(key)+1,_name_of(key),order.recipe_name,status]
				badges[key].visible = GameState.day_number>1
				badges[key].value = 100.0*(1.0-order.wait_elapsed/float(data.cast[key].get("patience",120)))
			elif not heard.has(key) and (not story.note(data.cast[key].id).met or (
					GameState.relationships.get(data.cast[key].id,0)>=2 and "bond" not in story.note(data.cast[key].id).seen)):
				_mark(key,"!")
			else:
				_mark(key,tr("接单") if shift.orders.has(key) else "•••")
	if hud.orders.visible:
		_refresh_tickets()

func _mark(key: String, text: String) -> void:
	var marker: Label = markers[key]
	marker.text = text
	marker.add_theme_font_size_override("font_size",14 if text.length()>9 else 18)
	marker.position = cast[key].position*3-Vector2(63,39)
	marker.show()

func _refresh_tickets() -> void:
	var pending := 0
	for i in shift.people.size():
		var key: String = shift.people[i]
		var row := hud.order_rows[i]
		row.visible = shift.pending(key)
		if row.visible:
			row.text = "#%d   %s\n%s" % [i+1,_name_of(key),_order_text(key)]
			row.position.x = 14+312*pending
			pending += 1
	if pending==0:
		hud.orders.hide()
		hud.hint.show()
		_notice(tr("暂无待做订单。"))

func _save_room(state: Dictionary) -> void:
	state.conversation = ""
	state.states = states.duplicate()
	state.runtime = runtime.duplicate(true)
	state.seconds = _seconds

func _restore_seats() -> void:
	var state := GameState.sitting
	states = state.states.duplicate()
	runtime = state.runtime.duplicate(true)
	_seconds = state.seconds
	heard = state.heard.duplicate()
	opened = true
	cast.owner.position.x = state.owner_x
	cast.owner.destination = state.owner_x
	if cast.owner.owner_art:
		_owner_arrived()
	cast.cook.position.x = state.cook_x
	cast.cook.destination = state.cook_x
	for key: String in states:
		if states[key]=="gone":
			continue
		var at_door: bool = states[key]=="door"
		var x: float = 38 if at_door else bar.seats[shift.people.find(key)]
		_add_person(key,Vector2(x,90 if key=="amber" else 88),true)
		cast[key].standing = at_door
		if states[key]=="walking":
			states[key] = "waiting"
		if not at_door:
			seated += 1
		if states[key]=="rated":
			cast[key].smiling = shift.ratings[key]>=4
		if states[key]=="eating":
			cast[key].dish = shift.orders[key].delivered_recipe_id
			cast[key].pose = Person.Pose.EAT
	hud.show_actions(true)

func _escape() -> void:
	if locked:
		return
	super()

func _unhandled_input(event: InputEvent) -> void:
	if not locked:
		super(event)
