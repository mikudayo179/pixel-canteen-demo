extends "res://tests/counter_story.gd"

const Apartment = preload("res://home/apartment.gd")
const Block = preload("res://counter/block.gd")
const Door = preload("res://counter/door.gd")
const ChapterRoom = preload("res://counter/chapter_room.gd")
var route := "accept"
var home_scene: Apartment
var day_scene: Block
var persist := false
var replay := false

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://chapter_test_%d.cfg" % Time.get_ticks_usec()
	GameState.set_language("en")
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--route="):
			route = arg.trim_prefix("--route=")
		elif arg.begins_with("--capture="):
			_capture_dir = arg.trim_prefix("--capture=")
		elif arg=="--zh":
			GameState.set_language("zh")
		elif arg.begins_with("--slot=") and arg.trim_prefix("--slot=").is_valid_identifier():
			_checkpoint_path = "user://chapter_test_"+arg.trim_prefix("--slot=")+".cfg"
			persist = true
		elif arg=="--resume":
			replay = true
	GameState.checkpoint_path = _checkpoint_path
	get_tree().change_scene_to_file("res://main_menu.tscn")
	await get_tree().scene_changed
	await _frames(5)
	var menu := get_tree().current_scene as Menu
	await _capture("title")
	if replay:
		await _press(menu.continue_button)
		if not _check(get_tree().current_scene is Block and GameState.day_number==2 and GameState.story.quest=="carrying" and GameState.story.items.size()==1,"fresh process restores module on day two"):
			return
		day_scene = get_tree().current_scene
	else:
		GameState.start_chapter()
		GameState.saving_enabled = true
		GameState.enter_stage()
		await get_tree().scene_changed
		await _frames(4)
		if not _check(get_tree().current_scene is Door and GameState.minute==1050,"new game starts outside"):
			return
		await _capture("door")
		await _press(get_tree().current_scene.enter)
		room = get_tree().current_scene
		if not await _first_night():
			return
		if not await _at_home():
			return
		if not await _explore():
			return
		if persist:
			print("CHAPTER_SAVE_PASS ",_assertions)
			_checkpoint_path = ""
			_exit(0)
			return
	if route=="accept" and not await _deliver():
		return
	if not await _second_night():
		return
	if not await _read_record():
		return
	if route=="defer":
		if not await _sleep_and_exit():
			return
		if not _check(GameState.day_number==3 and GameState.story.quest=="carrying","unexpired quest item on day three"):
			return
		if not await _deliver():
			return
		await _go(day_scene.player,Vector2(576,536))
		if not await _until(func():return get_tree().current_scene is ChapterRoom,"day three night"):
			return
		room = get_tree().current_scene
		if not await _until(func():return room.captions.visible,"late thank you"):
			return
		await _lines()
		if not _check(GameState.story.rewarded and room.seated==3 and not room.cast.has("colleague"),"late reward, no repeated visit"):
			return
	print("CHAPTER_PASS ",route," ",_assertions," checks, day ",GameState.day_number)
	_exit(0)

func _lines() -> void:
	for i in 28:
		if not room.captions.visible:
			return
		await _press(room.captions.next_button)

func _first_night() -> bool:
	var bar := room as ChapterRoom
	await _frames(49)
	await _capture("keys")
	if not _check(bar.preparing and room.captions.visible and room.cast.size()==2,"handover before opening"):
		return false
	await _lines()
	await _capture("inspect")
	for id: String in bar.inspect_buttons:
		await _press(bar.inspect_buttons[id])
		if not _check(bar.prompt.visible or room.pantry.visible,"inspect "+id):
			return false
		_key(KEY_ESCAPE)
		await _frames(4)
	if not _check(bar.open_button.visible and not get_tree().paused and GameState.story.checked.size()==4,"four checks enable opening"):
		return false
	await _press(bar.open_button)
	if not await _until(func():return room.captions.visible,"first order"):
		return false
	if not _check(room.cast.size()==5 and room.seated==3 and room._scene=="first_order","three diners plus staff"):
		return false
	await _lines()
	await _capture("three")
	await _select("mint")
	await _press(room.hud.action)
	if not _check(room.shift.pending("mint") and room.shift.orders.mint.recipe_id=="egg_rice","scavenger orders egg rice"):
		return false
	await _press(room.hud.kitchen.grill)
	if not await _until(func():return room.recipes.visible,"wrong station"):
		return false
	if not _check(room.recipes.start_button.disabled and GameState.inventory.fish==4,"wrong station blocked without debit"):
		return false
	_key(KEY_ESCAPE)
	await _frames(4)
	await _press(room.hud.kitchen.wok)
	if not await _until(func():return room.recipes.visible,"walk to wok"):
		return false
	await _frames(5)
	for key: String in ["rice","egg"]:
		var check := room.recipes.ingredients.find_child(key,true,false)
		if not _check(check!=null and room.recipes.start_button.disabled,"require "+key):
			return false
		await _press(check)
	await _capture("rice")
	await _press(room.recipes.start_button)
	if not _check(GameState.inventory.rice==3 and GameState.inventory.egg==3 and not room.recipes.visible,"single debit"):
		return false
	if not await _until(func():return not room.bar.jobs.wok.ready_meal.is_empty(),"finish cooking"):
		return false
	if not _check(room.shift.tray.is_empty() and GameState.money==25,"requires pickup"):
		return false
	await _press(room.hud.kitchen.wok)
	if not await _until(func():return room.shift.carrying=="mint","pick up"):
		return false
	await _select("mint")
	await _press(room.hud.action)
	if not await _until(func():return room.captions.visible,"shared event"):
		return false
	await _frames(58)
	await _capture("shared")
	if not _check(room._scene=="shared" and GameState.money==25+GameState.daily_income and GameState.daily_income>0 and GameState.completed_order_count==1,"one payment starts shared scene"):
		return false
	await _lines()
	await _capture("choice")
	if not _check(bar.prompt.visible and GameState.has_seen_story_event("bar_shared") and GameState.has_seen_story_event("bar_problem"),"table talk and doctor offer"):
		return false
	if route=="refuse":
		await _press(bar.prompt.buttons["pass"])
	else:
		await _press(bar.prompt.buttons.ask)
		await _lines()
		if not _check(bar.prompt.visible and GameState.story.quest=="unaccepted" and bar.prompt.buttons.has("accept"),"consent before commitment"):
			return false
		await _press(bar.prompt.buttons["pass" if route=="decline" else "accept"])
	var expected := "refused" if route in ["refuse","decline"] else "in_progress"
	if not _check(GameState.story.quest==expected and GameState.story.trust==0,"decision "+route):
		return false
	var wallet := GameState.money
	room = await _reload_at_title() as ChapterRoom
	if not _check(room!=null and room.opened and not room.captions.visible and GameState.money==wallet and room.shift.payments.size()==1 and GameState.story.quest==expected,"resume paid check without repeated story"):
		return false
	return await _close_bar()

func _close_bar() -> bool:
	await _press(room.hud.finish)
	await _capture("summary"+str(GameState.day_number))
	await _press(room.pause.title_button)
	if GameState.day_number==2:
		if not _check(room._scene=="access" and not GameState.has_seen_story_event("archive_unlocked"),"farewell precedes unlock"):
			return false
		await _frames(60)
		await _capture("access")
		await _lines()
	if not await _until(func():return get_tree().current_scene is Apartment,"closing returns home"):
		return false
	home_scene = get_tree().current_scene
	await _frames(5)
	return _check(GameState.stage=="home" and GameState.minute==1380,"home at 23:00")

func _at_home() -> bool:
	await _press(home_scene.links.photo)
	if not await _until(func():return home_scene.choice.visible,"photo"):
		return false
	await _capture("photo")
	_key(KEY_ESCAPE)
	await _frames(4)
	await _press(home_scene.links.radio)
	if not await _until(func():return home_scene.choice.visible and GameState.sound.theme=="home","radio"):
		return false
	_key(KEY_ESCAPE)
	await _frames(4)
	await _press(home_scene.links.pc)
	if not await _until(func():return home_scene.terminal.visible,"open terminal"):
		return false
	await _press(home_scene.tabs.record)
	if not _check(home_scene.page.text==tr("目录已锁定。") and "record" not in GameState.story.mail_read,"no early archive"):
		return false
	await _press(home_scene.tabs.quest)
	await _capture("request")
	_key(KEY_ESCAPE)
	await _frames(4)
	home_scene = await _reload_at_title() as Apartment
	if not _check(home_scene!=null and GameState.has_seen_story_event("old_photo") and GameState.story.radio and GameState.inventory.rice==3,"reload home, radio and inventory"):
		return false
	return await _sleep_and_exit()

func _sleep_and_exit() -> bool:
	await _press(home_scene.links.bed)
	if not await _until(func():return home_scene.choice.visible and home_scene.choice.buttons.has("sleep"),"bed"):
		return false
	await _press(home_scene.choice.buttons.sleep)
	home_scene = get_tree().current_scene as Apartment
	if not _check(home_scene!=null and home_scene.morning and GameState.minute==480,"next morning at home"):
		return false
	await _capture("morning")
	await _press(home_scene.outside)
	day_scene = get_tree().current_scene as Block
	return _check(day_scene!=null and GameState.stage=="daytime","apartment to street")

func _explore() -> bool:
	await _capture("block")
	await _go(day_scene.player,Vector2(274,111))
	if not _check(day_scene.choice.visible and day_scene.choice.buttons.has("home"),"street return path"):
		return false
	await _press(day_scene.choice.buttons.home)
	home_scene = get_tree().current_scene as Apartment
	if not _check(home_scene!=null and home_scene.morning and GameState.minute==480,"daytime visit does not advance date"):
		return false
	await _press(home_scene.outside)
	day_scene = get_tree().current_scene as Block
	await _go(day_scene.player,Vector2(878,104))
	if not _check(day_scene.choice.visible and day_scene.choice.buttons.is_empty(),"locked transit node"):
		return false
	_key(KEY_ESCAPE)
	await _frames(4)
	await _go(day_scene.player,Vector2(318,228))
	if not _check(GameState.inventory.chili==4 and GameState.stamina<8,"gathering"):
		return false
	await _go(day_scene.player,Vector2(576,200))
	await _go(day_scene.player,Vector2(576,200))
	if not _check(day_scene.prep_panel.visible and day_scene.market.visible,"visit market"):
		return false
	await _press(day_scene.prep_panel._action_buttons.rice)
	_key(KEY_ESCAPE)
	await _frames(4)
	await _go(day_scene.player,Vector2(576,480))
	if not _check(GameState.inventory.rice==4 and GameState.daily_cost==3,"purchase carries back to street"):
		return false
	await _go(day_scene.player,Vector2(314,431))
	await _capture("workshop")
	if not _check(day_scene.choice.visible,"inspect workshop"):
		return false
	if route=="later":
		_key(KEY_ESCAPE)
		await _frames(4)
		return _check(GameState.story.quest=="in_progress" and GameState.story.items.is_empty(),"leave search for later")
	if route in ["refuse","decline"]:
		if not _check(not day_scene.choice.buttons.has("search") and GameState.story.items.is_empty(),"declining does not start quest"):
			return false
		_key(KEY_ESCAPE)
		await _frames(4)
		return true
	await _press(day_scene.choice.buttons.search)
	var cash := GameState.money
	day_scene = await _reload_at_title() as Block
	return _check(day_scene!=null and GameState.story.items.get("item_old_power_module")==1 and not GameState.story.search() and GameState.money==cash and GameState.inventory.rice==4,"reload unique part and funds")

func _deliver() -> bool:
	await _go(day_scene.player,Vector2(828,430))
	if not _check(day_scene.choice.visible and day_scene.choice.buttons.has("deliver"),"clinic accepts module"):
		return false
	await _press(day_scene.choice.buttons.deliver)
	return _check(GameState.story.quest=="delivered" and GameState.story.items.is_empty() and not GameState.story.deliver(),"one delivery")

func _second_night() -> bool:
	var cash := GameState.money
	await _go(day_scene.player,Vector2(576,536))
	if not await _until(func():return get_tree().current_scene is ChapterRoom,"back at bar"):
		return false
	room = get_tree().current_scene
	if not await _until(func():return room.captions.visible,"doctor feedback"):
		return false
	await _frames(60)
	await _capture("feedback")
	if not _check(room.seated==4 and room._scene=={"accept":"thanks","refuse":"independent","decline":"independent","defer":"waiting","later":"waiting"}[route],"four seats and correct response"):
		return false
	await _lines()
	var reward := 12 if route=="accept" else 0
	if not _check(GameState.money==cash+reward and GameState.story.trust==int(reward>0) and not GameState.story.thank(),"correct reward and trust, no double credit"):
		return false
	if not _check(GameState.has_seen_story_event("bar_visit") and room.shift.pending("colleague"),"colleague order independent of help"):
		return false
	await _capture("visit")
	room = await _reload_at_title() as ChapterRoom
	if not _check(room!=null and not room.captions.visible and room.seated==4 and room.shift.pending("colleague") and GameState.money==cash+reward,"night reload keeps visit and cash"):
		return false
	await _select("colleague")
	if not _check(room.selected=="colleague" and room.hud.action.visible,"click the fourth diner"):
		return false
	await _press(room.hud.action)
	if not await _until(func():return room.recipes.visible,"colleague cooking panel"):
		return false
	await _frames(5)
	await _press(room.recipes.start_button)
	if not await _until(func():return not room.bar.jobs.wok.ready_meal.is_empty(),"second night wok ready"):
		return false
	await _press(room.hud.kitchen.wok)
	if not await _until(func():return room.shift.carrying=="colleague","fourth ticket pickup"):
		return false
	await _select("colleague")
	await _press(room.hud.action)
	if not await _until(func():return room.shift.payments.has("colleague"),"fourth diner pays"):
		return false
	await _capture("four")
	if not _check(GameState.money==cash+reward+GameState.daily_income and GameState.completed_order_count==1,"meal and reward recorded separately"):
		return false
	return await _close_bar()

func _read_record() -> bool:
	await _press(home_scene.links.pc)
	if not await _until(func():return home_scene.terminal.visible,"home message"):
		return false
	if not _check("access" in GameState.story.mail_read and not GameState.has_seen_story_event("chapter_complete"),"new link before reading record"):
		return false
	await _press(home_scene.tabs.record)
	await _capture("record")
	if not _check(home_scene.heading.text==tr("《异常身份事件——调查记录》") and GameState.has_seen_story_event("chapter_complete"),"title-only ending"):
		return false
	_key(KEY_ESCAPE)
	await _frames(4)
	home_scene = await _reload_at_title() as Apartment
	if route=="later" and not _check(GameState.story.quest=="in_progress","unsearched request preserved at ending"):
		return false
	return _check(home_scene!=null and not home_scene._new_message() and GameState.has_seen_story_event("chapter_complete") and not GameState.story.thank(),"ending saved once")
