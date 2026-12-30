extends "res://tests/counter_story.gd"

# Targeted operating states, not a substitute for a new-game playthrough.
const Daily = preload("res://counter/daily.gd")
const StoryRoom = preload("res://counter/mainline.gd")
var shop: Daily

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://service_story_%d_%d.cfg" % [OS.get_process_id(),Time.get_ticks_usec()]
	GameState.checkpoint_path = _checkpoint_path
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			_capture_dir = arg.trim_prefix("--capture=")
	if not await _two_stoves():return
	if not await _rush_delivery():return
	if not await _runner_boxes():return
	if not await _tao(false):return
	if not await _tao(true):return
	if not await _reserve():return
	if not await _skipped(0):return
	if not await _skipped(4):return
	if not await _prepared_only():return
	if not await _read_ahead():return
	for branch in [false,true]:
		if not await _pickup(branch) or not await _pickup(branch,false) or not await _fans(branch):return
	if not await _late_pickup() or not await _last_piece():return
	print("SERVICE_STORY_PASS ",_assertions)
	_exit(0)

func _open_shift(tofu: int, page := "boxes", line := 0, day := 3) -> bool:
	GameState.start_edition()
	GameState.saving_enabled = true
	GameState.day_number = day
	for event in ["prologue","bar_handover","tuesday_end","first_open","serial_unlocked","serial_met"]:
		GameState.mark_story_event_seen(event)
	GameState.story.run.tasks.serial = true
	GameState.story.note("tao").met = true
	GameState.story.note("lin").met = true
	GameState.story.run.mainline = {"service_version":1,"id":page,"flags":{"read":true},"line":line,"seen":[],"serial":"reported"}
	GameState.inventory.tofu = tofu
	GameState.begin_service()
	return await _enter_shop()

func _enter_shop() -> bool:
	if not _check(GameState.enter_stage()==OK,"load dinner service"):return false
	await get_tree().scene_changed
	await _frames(10)
	shop = get_tree().current_scene as Daily
	room = shop
	if not _check(shop!=null and shop.evening!=null,"daily shift keeps its mainline cursor"):return false
	if shop.boxes:
		var diners := shop.get_node("Stage/Diners") as Node2D
		return _check(shop.boxes.is_greater_than(shop.bar) and diners.is_greater_than(shop.boxes)
			and shop.boxes.z_index==0 and shop.bar.z_index==diners.z_index,"tabletop props behind all diners")
	return true

func _restore_shift(label: String) -> bool:
	var records := [GameState.inventory.duplicate(),GameState.money,GameState.daily_consumed.duplicate(),
		GameState.completed_order_count,GameState.daily_arrivals]
	if not _check(shop._save() and GameState.load_checkpoint()=="night","resume "+label):return false
	if not await _enter_shop():return false
	return _check([GameState.inventory,GameState.money,GameState.daily_consumed,GameState.completed_order_count,
		GameState.daily_arrivals]==records,"no duplicate debit or credit on "+label)

func _take(key: String) -> bool:
	await _select(key)
	await _press(shop.hud.action)
	return _check(shop.shift.pending(key),"accept "+key)

func _cook(key: String, extra := "") -> bool:
	var tool := shop.shift.tool_for(key)
	await _press(shop.hud.kitchen[tool])
	if not await _until(func():return shop.recipes.visible,"walk to "+tool):return false
	if not extra.is_empty():
		var opts := shop.recipes.extra_option
		for i in opts.item_count:
			if opts.get_item_metadata(i)==extra:
				opts.select(i)
				opts.item_selected.emit(i)
				break
		if not _check(opts.get_item_metadata(opts.selected)==extra,"available "+extra+" selected"):return false
	await _press(shop.recipes.start_button)
	return _check(shop.shift.assigned.get(tool)==key and not shop.recipes.visible,"cook "+key)

func _tray(key: String) -> bool:
	var tool := shop.shift.tool_for(key)
	if not await _until(func():return not shop.bar.jobs[tool].ready_meal.is_empty(),"ready "+key):return false
	await _press(shop.hud.kitchen[tool])
	return await _until(func():return shop.shift.carrying==key,"pick up "+key)

func _hand_over(key: String) -> bool:
	await _select(key)
	await _press(shop.hud.action)
	if not await _until(func():return shop.states[key]=="eating","handoff "+key):return false
	return _check(shop.shift.dining.has(key) and not shop.shift.payments.has(key) and shop.shift.tray.is_empty()
		and not shop.captions.visible and not shop.prompt.visible,"the meal starts before payment or dialogue")

func _rush_delivery() -> bool:
	if not await _open_shift(4):return false
	if not await _until(func():return shop.seated==3,"three seats before fast input"):return false
	if not await _take("mint") or not await _take("violet"):return false
	if not await _cook("mint","tofu") or not await _cook("violet"):return false
	var left := GameState.inventory.duplicate()
	var balance := GameState.money
	if not await _until(func():return not shop.bar.jobs.grill.ready_meal.is_empty(),"second station ready"):return false
	if not await _tray("mint"):return false
	if not _check(shop.selected=="mint" and shop.hud.action.visible,"pickup selects actual recipient"):return false
	await _press(shop.hud.action)
	if not _check(shop._delivering(),"first handoff in flight"):return false
	await _press(shop.hud.kitchen.grill)
	await _press(shop.hud.kitchen.grill)
	if not await _until(func():return shop.shift.carrying=="violet","one pickup after release"):return false
	if not _check(shop.shift.dining.has("mint") and shop.shift.payments.is_empty() and GameState.money==balance,"first meal served once before payment"):return false
	await _press(shop.hud.action)
	await _select("amber")
	if not _check(shop._delivering() and shop.selected=="amber","inspect another guest without revoking delivery"):return false
	await _press(shop.hud.finish)
	if not _check(shop.pause.visible and shop.pause.title_button.disabled,"cannot discard confirmed meal at close"):return false
	await _press(shop.pause.resume_button)
	if not await _restore_shift("confirmed delivery in motion"):return false
	if not await _until(func():return shop.runtime.get("packed",false),"automatic completion after continue"):return false
	if not _check(shop.shift.tray.is_empty() and shop.shift.dining.size()==2 and GameState.inventory==left and GameState.money==balance,"no second debit or early credit"):return false
	if not await _until(func():return shop.shift.payments.size()==2,"both customers settle"):return false
	var paid: int = shop.shift.payments.mint+shop.shift.payments.violet
	if not await _restore_shift("both paid"):return false
	await _frames(100)
	return _check(GameState.money==balance+paid and GameState.inventory==left and GameState.completed_order_count==2,"two sales survive payment and exit")

func _runner_boxes() -> bool:
	if not await _open_shift(4,"mei",0,7):return false
	if not await _until(func():return shop.seated==3,"runner and adjacent guests seated"):return false
	await _frames(3)
	if not _check(shop.feature=="meal_runner" and shop.boxes.visible and shop.boxes.kind=="pickup","two cases on the counter"):return false
	await _capture("runner-boxes")
	if not await _restore_shift("waiting for takeout"):return false
	if not _check(shop.boxes.visible and shop.boxes.kind=="pickup","cases remain until handoff"):return false
	await _frames(18)
	await _capture("runner-resumed")
	if not await _take("mint") or not await _cook("mint") or not await _tray("mint"):return false
	if not _check(shop.boxes.visible,"tray pickup leaves the cases on the counter"):return false
	if not await _hand_over("mint"):return false
	await _frames(3)
	if not _check(shop.cast.mint.standing and not shop.boxes.visible,"runner takes both cases"):return false
	await _capture("runner-served")
	if not await _until(func():return shop.cast.mint.diner_art.track.name=="collect_right","lift cases after rising"):return false
	if not await _restore_shift("runner has the cases"):return false
	if not _check(shop.cast.mint.diner_art.track.name=="loadwait_right","restored with both cases in hand"):return false
	return _check(not shop.boxes.visible,"handed over cases do not reappear")

func _two_stoves() -> bool:
	if not await _open_shift(4):return false
	if not await _until(func():return shop.seated==3,"Tao and Lin share the room with an apprentice"):return false
	await _frames(2)
	if not _check(shop.data.cast.violet.id=="apprentice_short" and shop.boxes.visible and shop.boxes.inspected==0,"lunch boxes before delivery"):return false
	await _select("violet")
	if not _check("三盒" in shop.hud.line.text,"customer asks to share a dish"):return false
	await _capture("boxes-request")
	if not await _take("mint") or not await _take("violet"):return false
	if not await _cook("mint","tofu") or not await _cook("violet"):return false
	if not _check(GameState.inventory.tofu==2 and shop.shift.assigned.size()==2 and not shop.captions.visible,"two paid ingredients and two active burners"):return false
	if not await _restore_shift("two burners"):return false
	if not _check(shop.shift.assigned.size()==2 and not shop.runtime.get("packed",false),"cooking is not a completed delivery"):return false
	await _select("amber")
	await _press(shop.hud.chat)
	if not _check(shop.captions.visible,"chose to listen to Lin"):return false
	var before := _timers()
	await _frames(150)
	if not _check(before==_timers(),"heat, patience, dining timers and clock are paused"):return false
	await _capture("talk-two-stoves")
	await _read()
	if not _check(shop.selected=="amber" and not shop.captions.visible and shop.shift.assigned.size()==2,"return to the same guest and jobs"):return false
	if not await _tray("mint"):return false
	if not _check(shop.shift.tray.extra=="tofu","garnish retained in the tray"):return false
	if not await _restore_shift("loaded tray"):return false
	await _select("violet")
	await _press(shop.hud.chat)
	var carrying := shop.shift.tray.duplicate()
	var minutes := GameState.minute
	if not _check(shop.captions.visible,"optional chat while carrying a meal"):return false
	await _frames(65)
	await _read()
	if not _check(shop.selected=="violet" and carrying==shop.shift.tray and GameState.minute==minutes and not shop.captions.visible,"focus and loaded tray survive chat"):return false
	if not _check(not shop.hud.action.visible and shop.shift.carrying=="mint" and not shop.captions.visible,"wrong target never receives Tao's meal"):return false
	if not await _hand_over("mint"):return false
	if not _check(GameState.story.note("tao").tofu.extra and "老佐" in shop.hud.hint.text,"Tao notices the extra piece"):return false
	await _capture("tao-extra")
	if not await _tray("violet"):return false
	await _select("violet")
	if not _check("分装" in shop.hud.action.text,"one plate serves all three boxes"):return false
	await _capture("boxes-tray")
	if not await _hand_over("violet"):return false
	if not _check(shop.boxes.inspected==1 and shop.runtime.packed and "辣椒" in shop.hud.hint.text,"chillies visible at handoff"):return false
	await _capture("boxes-packed")
	if not await _restore_shift("just served"):return false
	if not _check(shop.runtime.packed and shop.boxes.inspected==1 and shop.shift.dining.has("violet"),"boxes stay packed on resume"):return false
	if not await _until(func():return shop.shift.payments.size()==2,"Tao and the apprentice pay separately"):return false
	if not _check(GameState.completed_order_count==2 and GameState.story.note("apprentice_short").last_box_paid==3,"one charge per order"):return false
	if not await _restore_shift("settled meals"):return false
	await _frames(90)
	if not _check(not shop.captions.visible and not shop.prompt.visible and GameState.completed_order_count==2 and shop.states.mint=="gone" and shop.states.violet=="gone","no queued interruption or repeat payment"):return false
	return await _closing(true)

func _timers() -> Array:
	return [shop.bar.jobs.pot.job.duplicate(),shop.bar.jobs.grill.job.duplicate(),shop._seconds,
		GameState.minute,shop.shift.orders.amber.wait_elapsed,shop.runtime.meal.duplicate()]

func _closing(packed: bool) -> bool:
	var ledger := [GameState.inventory.duplicate(),GameState.money,GameState.completed_order_count]
	await _press(shop.hud.finish)
	await _press(shop.pause.title_button)
	if not await _until(func():return get_tree().current_scene is StoryRoom,"closing leads to a story"):return false
	var scene := get_tree().current_scene as StoryRoom
	await _frames(22)
	if not _check(scene.flow.state.id=="boxes" and scene.flow.matches("packed")==packed,"handoff flag at closing"):return false
	if not _check(scene.flow.page.has("items")!=packed,"no second packing operation"):return false
	await _capture("closing-packed" if packed else "closing-reservation")
	for step in 32:
		if scene._interlude():break
		_key(KEY_E)
		await _frames(3)
	if not _check(scene._interlude() and [GameState.inventory,GameState.money,GameState.completed_order_count]==ledger,"end of the night does not charge or fulfill an order"):return false
	await _press(scene.buttons[0])
	await _frames(24)
	if not _check(GameState.stage=="home","return home"):return false
	GameState.advance_day()
	GameState.begin_service()
	if not await _enter_shop():return false
	if not _check(shop.evening.state.id=="eleven" and ("辣椒" in shop.evening.lines[0])==packed,"next visit only asks about real chillies"):return false
	await _press(shop.hud.finish)
	await _press(shop.pause.title_button)
	if not await _until(func():return get_tree().current_scene is StoryRoom,"next night with no further orders"):return false
	scene = get_tree().current_scene as StoryRoom
	await _frames(22)
	await _capture("eleven-packed" if packed else "eleven-reservation")
	return _check(scene.flow.state.id=="eleven" and ("辣椒" in scene.words.text)==packed,"correct first line on screen")

func _tao(extra: bool) -> bool:
	if not await _open_shift(4):return false
	if not await _until(func():return shop.states.get("mint")=="waiting","Tao returns"):return false
	if not await _take("mint"):return false
	if not await _cook("mint","tofu" if extra else ""):return false
	if not await _tray("mint") or not await _hand_over("mint"):return false
	var observation: Dictionary = GameState.story.note("tao").tofu
	if not _check(observation.extra==extra and observation.day==3 and ("少块" in shop.hud.hint.text)!=extra,"response follows chosen garnish"):return false
	await _frames(28)
	var gesture := "spoon_left" if extra else "indicate_left"
	if not _check(shop.cast.mint.tao_art.track.name==gesture,"tofu reaction "+gesture):return false
	await _capture("tao-added" if extra else "tao-missing")
	if not await _until(func():return shop.shift.payments.has("mint"),"pay Tao's bill"):return false
	if not await _restore_shift("Tao's memory"):return false
	# Visit on the following Thursday with the same persistent ID.
	GameState.day_number = 10
	GameState.reset_day()
	GameState.begin_service()
	if not await _enter_shop():return false
	if not await _until(func():return shop.states.get("mint")=="waiting","Tao returns next Thursday"):return false
	await _select("mint")
	await _capture("tao-remembered" if extra else "tao-reminder")
	return _check(shop.data.cast.mint.id=="tao" and shop.hud.line.text==("上回那碗就好。" if extra else "上回少的那块，今儿给我补上。"),"greeting remembers actual serving")

func _reserve() -> bool:
	if not await _open_shift(1):return false
	if not await _until(func():return shop.states.get("mint")=="waiting","last tofu reserved"):return false
	if not _check(not shop.runtime.can_add and shop.shift.orders.violet.recipe_id=="pan_tofu","no extra portion promised to Tao"):return false
	if not await _take("mint"):return false
	await _press(shop.hud.kitchen.pot)
	if not await _until(func():return shop.recipes.visible,"preview reserved tofu"):return false
	var opts := shop.recipes.extra_option
	for i in opts.item_count:
		if opts.get_item_metadata(i)=="tofu":
			opts.select(i)
			opts.item_selected.emit(i)
	if not _check(shop.recipes.start_button.disabled and "预留" in shop.recipes.feedback.text and GameState.inventory.tofu==1,"last piece protected in preview"):return false
	await _press(shop.recipes.close_button)
	var result := shop.shift.start("pot","noodle_soup","tofu")
	if not _check(not result.is_empty() and GameState.inventory.tofu==1,"an extra cannot use another ticket's tofu"):return false
	if not await _cook("mint") or not await _tray("mint") or not await _hand_over("mint"):return false
	return _check(not GameState.story.note("tao").has("tofu") and "少块" not in shop.hud.hint.text,"no complaint when the ingredient is reserved")

func _skipped(stock: int) -> bool:
	if not await _open_shift(stock):return false
	if stock==0:
		if not await _until(func():return shop.states.get("violet")=="waiting","no tofu, still a visit"):return false
		await _select("violet")
		await _capture("boxes-out-of-stock")
		if not _check("没豆腐" in shop.hud.line.text and not shop.shift.orders.has("violet"),"unavailable dish never turns into a different order"):return false
	elif not _check(shop.states.is_empty(),"close before anyone arrives"):return false
	if not await _closing(false):return false
	if not _check(get_tree().current_scene.flow.matches("short_pantry")==(stock==0),"no ingredients distinct from never served"):return false
	return _check(not GameState.story.note("apprentice_short").has("packed_day") and GameState.run_completed_orders==0 and GameState.inventory.tofu==stock,"zero deliveries, zero invented payments")

func _read_ahead() -> bool:
	if not await _open_shift(4,"boxes",3):return false
	return _check(shop.feature.is_empty() and shop.evening.state.line==3,"reading ahead does not restart the order")

func _late_pickup() -> bool:
	if not await _open_shift(4,"payment",0,18):return false
	if not await _until(func():return shop.states.get("amber")=="waiting","a second ticket comes first"):return false
	if not await _take("amber") or not await _cook("amber") or not await _tray("amber") or not await _hand_over("amber"):return false
	if not await _take("mint") or not await _cook("mint") or not await _tray("mint"):return false
	await _select("mint")
	var now := GameState.minute
	if not _check(now>1095 and "上一班" in shop.hud.line.text and "两分钟" in shop.hud.line.text,"later service means the next bus"):return false
	await _capture("pickup-later")
	await _press(shop.hud.chat)
	if not await _until(func():return shop.states.mint=="eating","late handoff"):return false
	return _check(shop.runtime.held and GameState.minute==now+2,"two minutes from actual pickup, never reset the clock")

func _pickup(delayed: bool, reload_after := true) -> bool:
	var posted := func():
		return GameState.transcript.filter(func(entry):return entry.kind=="choice" and entry.text in ["找盖子拖两分","递饭，退钱"])
	var tag := "wait" if delayed else "deliver"
	if not await _open_shift(4,"payment",0,18):return false
	var count: int = posted.call().size()
	if not await _until(func():return shop.states.get("mint")=="waiting","the runner is at the counter"):return false
	await _frames(2)
	if not _check(shop.data.cast.mint.id=="meal_runner" and shop.boxes.kind=="offer","same pickup position and offer prop"):return false
	await _select("mint")
	if not _check("赶车" in shop.hud.line.text and not shop.runtime.has("held"),"customer's intention precedes either action"):return false
	await _capture("pickup-request")
	if delayed:
		await _press(shop.hud.chat)
		if not _check(shop.captions.visible,"the customer can speak before the order"):return false
		await _read()
		if not _check(shop.heard.has("mint") and not shop.runtime.has("held"),"chat is not authorization"):return false
	if not await _take("mint") or not await _cook("mint") or not await _tray("mint"):return false
	await _select("mint")
	if not _check(shop.hud.action.visible and shop.hud.chat.visible and "退钱" in shop.hud.action.text and "两分" in shop.hud.chat.text and "杯底" in shop.hud.line.text,"both handoff actions and the time cost visible"):return false
	if not _check(GameState.time_text()=="18:15" and "18:15" in shop.hud.clock_label.text,"runner reaches pickup time before choosing"):return false
	await _capture("pickup-fork-"+tag)
	await _select("owner")
	if not _check(shop.hud.chat.text=="交谈" and shop.shift.carrying=="mint" and not shop.runtime.has("held"),"deselecting does not answer or leak buttons"):return false
	if not await _restore_shift("unanswered pickup"):return false
	await _select("mint")
	if not _check(shop.hud.chat.visible and not shop.runtime.has("held"),"saved tray still needs the choice"):return false
	var money := GameState.money
	if not _check(posted.call().size()==count,"no logged choice for chat, focus, cancel or tray restore"):return false
	var actual: String = shop.hud.chat.text if delayed else shop.hud.action.text
	await _press(shop.hud.chat if delayed else shop.hud.action)
	if not await _until(func():return shop.states.mint=="eating","handoff commits once "+tag):return false
	if not _check(shop.runtime.held==delayed and shop.cast.mint.standing and shop.cast.mint.dish.is_empty() and GameState.money==money and not shop.captions.visible,"handoff does not book the money under the cup"):return false
	await _frames(3)
	var pickup_time := "18:17" if delayed else "18:15"
	if not _check(GameState.time_text()==pickup_time and pickup_time in shop.hud.clock_label.text and shop.markers.mint.text=="取餐中","takeaway label and exact time "+pickup_time):return false
	await _capture("pickup-result-"+tag)
	if not _check(posted.call().size()==count+1 and posted.call().back().text==actual,"delivered choice in current log "+tag):return false
	if reload_after:
		if not await _restore_shift("committed pickup"):return false
		if not _check(posted.call().is_empty(),"loading starts a new read-only history"):return false
	if not _check(shop.runtime.held==delayed and shop.cast.mint.standing and shop.cast.mint.dish.is_empty(),"restored takeaway stays a takeaway"):return false
	if not await _until(func():return shop.shift.payments.has("mint"),"one ticket paid "+tag):return false
	await _frames(3)
	if delayed and not _check("已付款" in shop.markers.mint.text and "★" not in shop.markers.mint.text,"no congratulatory stars over a missed bus"):return false
	if not _check(shop._feedback("mint")=="饭钱结清了。" and (not delayed or not shop.cast.mint.smiling),"pickup does not review the taste or smile after missing the bus"):return false
	if not _check(GameState.completed_order_count==1 and GameState.money==money+shop.shift.payments.mint,"ledger only counts the meal "+tag):return false
	await _press(shop.hud.finish)
	await _press(shop.pause.title_button)
	if not await _until(func():return get_tree().current_scene is StoryRoom,"pickup follow-up at closing"):return false
	var scene := get_tree().current_scene as StoryRoom
	await _frames(22)
	await _capture("pickup-story-"+tag)
	if not reload_after:
		if not _check(posted.call().size()==count+1 and posted.call().back().text==actual,"only delivered choice in story history "+tag):return false
		_key(KEY_L)
		await _frames(6)
		if not _check(scene.reading.modal!=null,"read actual pickup decision after closing"):return false
		await _capture("pickup-log-"+tag)
		_key(KEY_ESCAPE)
		await _frames(3)
	return _check(scene.flow.matches("served_runner") and scene.flow.matches("sold")==delayed and scene.flow.state.id==("sell" if delayed else "stop"),"one decision, no repeated fork "+tag)

func _fans(lent: bool) -> bool:
	if not await _open_shift(4,"lend",0,6):return false
	await _press(shop.hud.finish)
	await _press(shop.pause.title_button)
	if not await _until(func():return get_tree().current_scene is StoryRoom,"offer the side table"):return false
	var scene := get_tree().current_scene as StoryRoom
	await _frames(22)
	for i in 15:
		if scene.buttons[0].visible:break
		_key(KEY_E)
		await _frames(3)
	if not _check(scene.flow.state.id=="lend" and scene.buttons[1].visible,"a real choice about seats"):return false
	await _press(scene.buttons[0 if lent else 1])
	await _frames(22)
	if not _check(scene.flow.state.id==("uniform" if lent else "football"),"table consequence follows the decision"):return false
	var label := "takeaway" if lent else "dine"
	await _capture("table-"+label)
	for i in 20:
		if scene._interlude():break
		_key(KEY_E)
		await _frames(3)
	if not _check(scene._interlude(),"dinner follows the side-table scene"):return false
	await _press(scene.buttons[0])
	await _frames(24)
	GameState.advance_day()
	GameState.begin_service()
	if not await _enter_shop():return false
	if not await _until(func():return shop.seated==3,"the counter still seats three"):return false
	if not _check(shop.evening.state.id=="ribs" and shop.data.cast.mint.id==("fan_box" if lent else "fan_four") and shop.shift.orders.size()==3,"guest identity changes, not available stools"):return false
	await _select("mint")
	await _capture("fans-order-"+label)
	if not await _take("mint") or not await _cook("mint") or not await _tray("mint") or not await _hand_over("mint"):return false
	if not _check(shop.cast.mint.standing==lent and shop.cast.mint.dish.is_empty()==lent,"visible takeout vs. a seated meal"):return false
	await _frames(3)
	if not _check(shop.markers.mint.text==("取餐中" if lent else "用餐中"),"fan's marker matches the meal"):return false
	await _capture("fans-meal-"+label)
	if not await _restore_shift("football fan "+label):return false
	return _check(shop.cast.mint.standing==lent and shop.cast.mint.dish.is_empty()==lent,"fan's meal survives a reload")

func _last_piece() -> bool:
	if not await _open_shift(2):return false
	if not await _until(func():return shop.seated==3,"Tao arrives while one extra is available"):return false
	if not _check(shop.runtime.can_add,"one extra at opening"):return false
	if not await _take("amber") or not await _cook("amber","tofu") or not await _tray("amber") or not await _hand_over("amber"):return false
	await _select("mint")
	if not _check("老样子" not in shop.hud.line.text,"no stale promise after Lin takes the last piece"):return false
	if not _check(GameState.inventory.tofu==1 and not shop.shift.spare_for("mint","tofu"),"Lin took the last spare piece"):return false
	if not await _take("mint") or not await _cook("mint") or not await _tray("mint") or not await _hand_over("mint"):return false
	return _check(not GameState.story.note("tao").has("tofu") and "少块" not in shop.hud.hint.text,"no blame for tofu used by Lin")

func _prepared_only() -> bool:
	if not await _open_shift(4):return false
	if not await _until(func():return shop.states.get("violet")=="waiting","the order is possible tonight"):return false
	if not await _take("violet") or not await _cook("violet") or not await _tray("violet"):return false
	if not await _restore_shift("apprentice's unfinished service"):return false
	if not _check(shop.shift.carrying=="violet" and not shop.runtime.get("packed",false),"a ready dish alone does not complete the handoff"):return false
	if not await _closing(false):return false
	return _check(GameState.inventory.tofu==3 and GameState.run_completed_orders==0 and not GameState.story.note("apprentice_short").has("packed_day"),"unserved meal costs one portion but generates no bill or chilli story")
