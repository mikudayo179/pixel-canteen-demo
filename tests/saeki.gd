extends "res://tests/counter_story.gd"

const Visit = preload("res://counter/appointment.gd")
const First = preload("res://counter/saeki.gd")
var route := "A"
var first: First
var reached := []
var served := []
var resumed := false

var current_edition := false
var continuous := false
var ask_box := false

func _ordinary(_key: String) -> bool:
	return false

func _early_table() -> bool:
	return false

func _new_later() -> void:
	pass

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://saeki_check_%d_%d.cfg" % [OS.get_process_id(),Time.get_ticks_usec()]
	GameState.checkpoint_path = _checkpoint_path
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg=="--en":
			GameState.set_language("en")
		if arg.begins_with("--route="):
			route = arg.trim_prefix("--route=")
		if arg.begins_with("--capture="):
			_capture_dir = arg.trim_prefix("--capture=")
	get_tree().change_scene_to_file("res://main_menu.tscn")
	await get_tree().scene_changed
	await _frames(6)
	var menu := get_tree().current_scene as Menu
	await _capture("title")
	var label: Label = menu.get_node("BuildInfo")
	var version_text := "Development Build v%s" % ProjectSettings.get_setting("application/config/version")
	if not _check(label.visible and label.text.contains(version_text)
			and label.text.ends_with(ProjectSettings.get_setting("application/config/build_date"))
			and not label.get_global_rect().intersects(menu.content.get_global_rect()),"menu build and date clear of buttons"):return
	if not _check(menu.find_children("*","LineEdit",true,false).is_empty(),"no name field"):return
	if not _check(menu.settings.get_node("Volume").get_child_count()==6 and not menu.settings.has_node("MusicCredit"),"volume only, no credit overlay"):return
	await _press(menu.new_game_button)
	if not _check(get_tree().current_scene.scene_file_path=="res://counter/prologue.tscn" and GameState.story.run.name==tr("陆闻"),"fixed protagonist straight to prologue"): return
	if not _check(not GameState.story.can_play() and not GameState.has_seen_story_event("prologue"),"not eligible during prologue"): return
	for i in GameState.story.edition.prologue.size():
		var intro := get_tree().current_scene
		await _frames(35)
		if not _check(i==GameState.story.run.page and intro.lines[0].visible and intro.lines[0].text!="","opening page %d" % i):return
		for line in intro.lines:
			if line.visible and not _check(line.get_minimum_size().x<=1080,"opening line fits"):return
		await _capture("prologue-%d" % i)
		if i==1:
			_key(KEY_ESCAPE)
			await _frames(7)
			menu = get_tree().current_scene as Menu
			if not _check(menu!=null and not menu.continue_button.disabled,"can resume the monologue"):return
			await _press(menu.continue_button)
			intro = get_tree().current_scene
			if not _check(GameState.story.run.page==i and intro.lines[0].visible,"resume same thought"):return
		if i==0:
			_click(Vector2(464,320))
			await _frames(4)
		elif i==2:
			_key(KEY_E)
			await _frames(4)
		else:
			await _press(intro.forward)
	await _frames(22)
	await _capture("door")
	# Exercise the original full V4 event sequence, including its art cues.
	# New saves and the shorter service are covered by immersion.tscn.
	if not current_edition or not continuous or "--v2" in OS.get_cmdline_user_args():
		GameState.story.run.erase("service_first")
	if not current_edition:GameState.story.run.erase("paced")
	if not continuous:GameState.story.run.erase("continuous")
	await _press(get_tree().current_scene.enter)
	first = get_tree().current_scene
	room = first
	await _frames(23)
	await _capture("handover")
	var cook := room.cast.cook
	if not _check(cook.position==First.THRESHOLD and cook.look==1 and room.cast.owner.look==-1 and not first.tour.visible,"meet at the door before the counter"):return
	await _press(room.captions.next_button)
	if not _check(cook.position==First.THRESHOLD,"answer from the door"):return
	await _press(room.captions.next_button)
	_key(KEY_E)
	await _frames(3)
	if not _check(first.locked and cook.position.x>First.THRESHOLD.x and cook.position.x<First.COUNTER_END.x and not first.tour.visible,"round the open end before service"):return
	await _capture("round-end")
	await _frames(15)
	if not _check(room.captions.current_line==2 and cook.position.y==First.KEYS.y and cook.position.x>65 and cook.position.x<First.KEYS.x,"no crossing the counter or skipping ahead"):return
	await _capture("approach")
	if not await _until(func():return not first.locked,"walk ends"):return
	if not _check(cook.position==First.KEYS and not room.captions.next_button.disabled,"stop at keys"):return
	await _capture("keys")
	for i in range(2,GameState.story.edition.handover.size()):
		if i==GameState.story.edition.handover.size()-1:
			await _frames(30)
			await _capture("breakfast")
		await _press(room.captions.next_button)
	if not _check(GameState.minute==1065 and first.tour.visible and GameState.has_seen_story_event("bar_handover"),"keys before prep"):return
	if not _check(GameState.sound.PREP.has(GameState.sound.theme),"prep soundtrack"):return
	await _capture("tour")
	if route=="C":
		get_tree().change_scene_to_file("res://main_menu.tscn")
		await get_tree().scene_changed
		await _frames(5)
		menu = get_tree().current_scene as Menu
		await _press(menu.continue_button)
		first = get_tree().current_scene
		room = first
		if not _check(first.tour.visible and not room.captions.visible and room.cast.cook.position==First.KEYS,"resume at prep without replaying door"):return
	if not _check(first.preparing and not GameState.story.can_play() and room.cast.size()==2,"handover alone cannot run chapter"): return
	for id: String in first.inspect_buttons:
		if current_edition and route=="A":break
		await _press(first.inspect_buttons[id])
		if not _check(first.prompt.visible or first.pantry.visible,"inspect "+id):return
		await _capture("inspect-"+id)
		_key(KEY_ESCAPE)
		await _frames(4)
	await _press(first.open_button)
	if continuous and not _check(get_tree().current_scene==first and not GameState.story.early(),"open without a second room"):return
	if current_edition and not continuous and not await _early_table():return
	if not _check(GameState.story.can_play() and GameState.minute==(1080 if continuous else 1180) and GameState.story.weather()=="rain","gated Tuesday rain"):return
	if not await _until(func():return first.captions.visible,"auto available only on text"):return
	await _press(first.auto_button)
	if not _check(first.autoplay,"enable auto reading"):return
	var opening_cursor: int = GameState.story.run.cursor
	if not await _until(func(): return GameState.story.run.cursor>opening_cursor,"auto advances narration"):return
	if not await _until(func():return first.captions.visible,"next spoken line"):return
	await _capture("tuesday")
	await _press(first.auto_button)
	if not _check(not first.autoplay,"manual reading"):return
	await _press(first.auto_button)
	for attempt in 2400:
		if not is_instance_valid(first):
			break
		if first.ending:
			await _frames(16)
			if is_instance_valid(first):
				await _capture("closing")
			if not await _until(func():return GameState.stage=="home","closing fade leads home"):return
			break
		if first.locked:
			await _frames(3)
			continue
		var row: Dictionary = first.script_rows[GameState.story.run.cursor]
		var n := int(row.n)
		if first.prompt.visible:
			if continuous and not _check(first.decision not in ["last_call","window"],"only a real choice or closing"):return
			if first.decision in ["last_call","close_shop"]:
				await _capture(first.decision)
				if route=="B":
					await _press(first.prompt.buttons.stay)
					if not _check(room.pantry.visible,"stay and inspect pantry"):return
					_key(KEY_ESCAPE)
					await _frames(6)
				await _press(first.prompt.buttons.last)
				continue
			if first.decision in ["window","parcel"]:
				await _capture(first.decision)
				var ask := route=="B" or (route=="C" and first.decision=="window") or (first.decision=="parcel" and ask_box)
				await _press(first.prompt.buttons["B" if ask else "A"])
				continue
			if first.decision=="order":
				var before_choice: int = GameState.story.run.cursor
				var shown: String = first.prompt.text.text
				_key(KEY_L)
				await _frames(5)
				_key(KEY_2)
				_key(KEY_E)
				await _frames(2)
				if not _check(first.prompt.reviewing() and GameState.story.run.cursor==before_choice,"choice history consumes number and E"):return
				_key(KEY_ESCAPE)
				await _frames(5)
				if not _check(not first.prompt.reviewing() and first.prompt.visible and not shown.is_empty() and first.prompt.text.text==shown,"resume same prompt"):return
				await _frames(180)
				if not _check(not first.autoplay and first.prompt.visible and not GameState.story.run.choices.has("order"),"auto waits at choice"):return
			if not _check(first.prompt.buttons.has(route),"choice "+first.decision):return
			await _capture(first.decision)
			await _press(first.prompt.buttons[route])
		elif room.captions.visible:
			var expected := {42:"night", 145:"night", 169:"jiang", 222:"jiang", 347:"night", 375:"case", 433:"closing"}
			if expected.has(n) and not _check(GameState.sound.theme==expected[n],"music at %d" % n):return
			if not await _owner_line(row):return
			if n>=38 and n<=359 and not await _tao_line(row):return
			if row.get("expressions",{}).has("player") and not await _player_line(row):return
			if n>=134 and n<=323 and not await _jiang_line(row):return
			if n>=334 and n<=410 and not await _lin_line(n):return
			if n in [42,383,385]:
				var art := room.cast.cook.visual
				if n==42:
					if not _check(art.track.name=="chop_left","chop at scallions"):return
					await _capture("chop")
				elif n==383:
					if not await _until(func():return art.track.name=="tap_right","tap at counter"):return
					await _frames(3)
					await _capture("tap")
				elif not _check(art.track.name!="tap_right","stop clears finger cue"):return
			if n==247:
				if not _check(not room.captions.speaker_label.visible and room.captions.speaker_label.text.is_empty(),"narration without heading"):return
				await _frames(46)
				await _capture("narration")
			if n==250 and not _check(room.captions.speaker_label.visible and room.captions.speaker_label.text==GameState.story.run.name,"name returns for dialogue"):return
			if n in [42,145,169,222,347,375,428]:
				await _frames(35)
				await _capture("n"+str(n))
			if n==47 and not _check(room.captions.body_label.text==GameState.story.run.name+("." if GameState.language=="en" else "。"),"fixed name in script"):return
			if not current_edition and n==145 and not _check(first.states.mint=="eating" and first.cast.mint.dish!="" and GameState.money==25,"bowl stays on bar until finished"):return
			if not current_edition and n==347 and not _check(first.states.amber=="gone" and first.states.violet=="waiting" and first.states.mint=="finished" and first.cast.mint.dish.is_empty(),"Jiang leaves before Lin and Tao finishes"):return
			if n==222 and not resumed:
				resumed = true
				if not await _resume_first(n):return
				if not _check(GameState.sound.theme=="jiang","resume Jiang music"):return
			reached.append(n)
			if room.captions.visible:await _press(room.captions.next_button)
		elif first.target!="":
			var key := first.target
			if key in ["green","red"]:
				if not await _ordinary(key):return
				served.append(key)
				continue
			if room.shift.assigned.is_empty():
				if key=="mint":
					await _frames(180)
					if not _check(not first.autoplay and first.target==key and room.shift.assigned.is_empty(),"auto waits at pot"):return
				if not _check(first.ticket.visible and not room.hud.hint.visible and not room.hud.orders_button.visible and first.cards.is_empty() and first.markers.is_empty(),"single ticket "+key):return
				if not _check(first.ticket.get_global_rect().encloses(room.hud.kitchen.pot.get_global_rect()),"pot within ticket"):return
				await _capture("ticket-"+key)
				await _press(room.hud.kitchen.pot)
				if first.serving_first and key in ["amber","violet"]:
					if not await _until(func():return room.shift.assigned.get("pot")==key,"one click for the fixed soup "+key):return
					if not _check(not room.recipes.visible and room.bar.jobs.pot.job.extra_id==first.recipes.fixed_extra and room.bar.jobs.pot.job.recipe_id=="noodle_soup","correct fixed ingredients, no redundant prompt "+key):return
					var stock := GameState.inventory.duplicate()
					_click(room.hud.kitchen.pot.get_global_rect().get_center())
					await _frames(3)
					if not _check(stock==GameState.inventory and room.shift.assigned.size()==1,"no duplicate start "+key):return
				else:
					if not await _until(func():return room.recipes.visible,"open pot "+key): return
					await _frames(5)
					if not _check(not first.ticket.visible and not room.recipes.recipe_list.is_visible_in_tree(),"no duplicate ticket in cooking panel"):return
					if key=="mint":
						if not _check(room.recipes.start_button.disabled,"salt decision required"):return
						await _press(room.recipes.salt_options.get_child("ABC".find(route)))
						if not _check(room.recipes.salt_level=="ABC".find(route)+1,"choose salt by click"):return
					await _capture("recipe"+key)
					if not _check(not room.recipes.start_button.disabled,"ingredients automatic "+key):return
					await _press(room.recipes.start_button)
				if key=="amber" and not current_edition:continue
				if current_edition and not _check(not room.captions.visible,"uninterrupted heat "+key):return
				if key=="mint":
					if not await _until(func():return room.bar.jobs.pot.can_time_heat() and not room.hud.kitchen.pot.disabled,"timing window"):return
					await _capture("heat")
					await _press(room.hud.kitchen.pot)
					if not _check(room.bar.jobs.pot.job.timed_well,"heat control from ticket"):return
			if not await _until(func():return not room.bar.jobs.pot.ready_meal.is_empty(),"boil "+key):return
			await _capture("collect-"+key)
			if not _check(room.shift.tray.is_empty(),"requires pickup"):return
			await _press(room.hud.kitchen.pot)
			if not await _until(func():return room.shift.carrying==key,"pick up "+key):return
			if key!="mint":
				await _select(key)
			if not _check(room.hud.action.is_visible_in_tree() and first.ticket.get_global_rect().encloses(room.hud.action.get_global_rect()),"serve from ticket "+key):return
			if not _check(room.hud.action.text==tr("上菜"),"tray action matches carried bowl "+key):return
			await _capture("serve-"+key)
			await _press(room.hud.action)
			if not await _until(func():return room.shift.dining.has(key),"eating "+key):return
			served.append(key)
		else:
			_check(false,"stalled "+str(n))
			return
	await _frames(8)
	var run := GameState.story.run
	if current_edition:
		if not _check(GameState.stage=="home" and GameState.has_seen_story_event("tuesday_end"),"new close"):return
		if continuous:
			if not _check(served==["mint","green","amber","red","violet"],"three guests separated by two walk-ins"):return
			if not _check(GameState.inventory.noodles==2 and GameState.inventory.tofu==2 and GameState.inventory.egg==3 and GameState.inventory.salt==4,"five plates exact ingredients"):return
			if not _check(not run.choices.has("window") and run.get("served_first",false),"walk in without invitation"):return
		elif not _check(served==(["mint","violet"] if route=="A" else ["mint","amber","violet"]),"only invited customers served"):return
		if not _check(run.ledger.has("jiang")== (continuous or route!="A") and run.choices.has("cache")== (route=="B" or ask_box),"optional threads do not leak"):return
		if not _check(GameState.completed_order_count==served.size()+(0 if continuous else int(run.get("served_first",false))) and run.tasks.has("serial"),"cash and task survive service"):return
		await _new_later()
		return
	if not _check(GameState.stage=="home" and served==["mint","amber","violet"] and GameState.has_seen_story_event("tuesday_end"),"first night complete"):return
	if not _check(run.ledger.jiang==("cash_next" if route=="B" else "tab") and not GameState.story.can_play(),"unpaid ledger and no repeat"):return
	if not _check(run.tasks.has("serial") and run.choices.size()==6 and run.flags.size()==5 and run.choices.values().count(route)==6 and reached.has([85,88,91]["ABC".find(route)]),"branches and unlock"):return
	if not _check(GameState.inventory.noodles==3 and GameState.inventory.egg==3 and GameState.inventory.tofu==3 and GameState.daily_income==32+GameState.daily_tips and GameState.completed_order_count==3,"inventory, deferred payment and tips"):return
	if not _check(GameState.daily_tips>=1 and GameState.inventory.salt==5,"Lin overpayment and three salt portions"):return
	print("TUESDAY_PASS ",route," ",_assertions," ",run.flags)
	await _later()

# The animation fixture can linger on particular cues. Ordinary runs skip quickly.
func _owner_line(_row: Dictionary) -> bool:
	return true

func _owner_daily(_day: int) -> bool:
	return true

func _player_line(_row: Dictionary) -> bool:
	return true

func _jiang_line(_row: Dictionary) -> bool:
	return true

func _lin_line(_number: int) -> bool:
	return true

func _resume_first(n: int) -> bool:
	var before := GameState.inventory.duplicate()
	var flags: Dictionary = GameState.story.run.flags.duplicate()
	var display: String = GameState.story.run.name
	await _press(first.save_button)
	var title := get_tree().current_scene as Menu
	await _capture("continue")
	if not _check(title!=null and not title.continue_button.disabled,"real title offers saved night"):return false
	await _press(title.continue_button)
	await _frames(18)
	if not _check(GameState.story.run.name==display and GameState.day_number==1,"name and date after Continue"):return false
	first = get_tree().current_scene
	room = first
	return _check(first.captions.visible and int(first.script_rows[GameState.story.run.cursor].n)==n and before==GameState.inventory and flags==GameState.story.run.flags and room.shift.dining.size()==(1 if continuous else 2),"resume exact meals and branch")

func _tao_line(_row: Dictionary) -> bool:
	return true

func _later() -> void:
	var last_names := []
	var last_phrase := ""
	for day in [2,3,4]:
		var home = get_tree().current_scene
		await _frames(10)
		if day==2:
			await _frames(14)
			await _capture("home")
			await _press(home.links.pc)
			if not await _until(func():return home.terminal.visible,"open device"):return
			await _frames(6)
			if not _check(home.cook.visual.track.name=="use_pc_right","typing behind device"):return
			await _press(home.tabs.profile)
			var portraits: Array = home.device.entries["p.lin"].find_children("*","Node2D",true,false)
			if not _check(portraits.size()==1 and portraits[0].lin_art and portraits[0].lin_art.track.name=="visit_right","Lin contact reuses her face"):return
			await _capture("device")
			for id in ["jiang","tao","saeki"]:
				var key: String = "p."+id
				var faces: Array = home.device.entries[key].find_children("*","Node2D",true,false)
				if not _check(faces.size()==1 and faces[0].profile.id==id,"one actual identity "+key):return
				var art = {"jiang":faces[0].jiang_art,"tao":faces[0].tao_art,"saeki":faces[0].owner_art}[id]
				if not _check(art and art.track.name==("idle_right" if id=="jiang" else "idle_left"),"dry portrait "+key):return
				await _press(home.device.entries[key])
				if not _check(home.device.opened==key and home.device.notes.done(key),"only this profile read "+key):return
				await _capture(id+"-device")
				await _press(home.tabs.profile)
			await _press(home.tabs.quest)
			await _capture("quest")
			await _press(home.tabs.stock)
			await _capture("ledger")
			_key(KEY_ESCAPE)
			await _frames(5)
			if not _check(home.cook.visual.track.name=="idle_right","device closed"):return
		await _press(home.links.bed)
		if not await _until(func():return home.choice.visible and home.choice.buttons.has("sleep"),"sleep"):return
		await _press(home.choice.buttons.sleep)
		home = get_tree().current_scene
		if not _check(GameState.story.run.tasks.has("serial") and GameState.story.run.choices.chip==route and GameState.has_seen_story_event("tuesday_end"),"quest and choices survive sleep"):return
		if not _check(home.morning and GameState.day_number==day and GameState.story.weather()!="rain","new morning"):return
		await _frames(20)
		await _press(home.outside)
		var street = get_tree().current_scene
		await _frames(20)
		if day==2:
			await _capture("street")
			if not await _visit(street):return
			street = get_tree().current_scene
		await _go(street.player,Vector2(576,536))
		if not await _until(func():return GameState.stage=="night" and get_tree().current_scene is Room,"day to open service"):return
		room = get_tree().current_scene
		await _frames(60)
		if not _check(room.cast.size()==3 and (GameState.story.weather()=="rain")==(day==4),"staggered and scheduled weather %d / %s / cast %d" % [day,GameState.story.weather(),room.cast.size()]):return
		var service_theme := GameState.sound.theme
		await _frames(490)
		if not _check(GameState.sound.PREP.has(service_theme) and GameState.sound.theme==service_theme,"guests keep prep music"):return
		var house = room
		var names := []
		for key in room.shift.people:
			names.append(room.data.cast[key].name)
			if not _check(house.states.get(key)=="waiting" and room.data.cast[key].kind!="story","independent seat "+key):return
		if not _check(room.cast.values().all(func(person):return person.lin_art==null),"regulars never inherit Lin day %d" % day):return
		if not _check(room.cast.values().all(func(person):return person.jiang_art==null),"regulars never inherit Jiang day %d" % day):return
		if not _check(room.cast.values().all(func(person):return person.tao_art==null),"regulars never inherit Tao day %d" % day):return
		if not _check(room.cast.owner.owner_art and room.cast.values().filter(func(person):return person.owner_art!=null).size()==1,"Saeki only at his own station %d" % day):return
		if not await _owner_daily(day):return
		if not _check(names!=last_names and GameState.daily_arrivals==3,"rotating guests"):return
		last_names = names
		if day==4:
			await _capture("friday")
			await _frames(4200)
			if not _check(house.states.values().count("gone")>=1 and GameState.daily_failed_orders>=1,"timeout release"):return
			break
		var regular := "violet" if day==2 else "amber"
		await _select(regular)
		await _press(room.hud.chat)
		if not _check(room.captions.visible and last_phrase!=room.captions.body_label.text,"regular conversation changes"):return
		last_phrase = room.captions.body_label.text
		await _read()
		for key in room.shift.people:
			await _select(key)
			await _press(room.hud.action)
		if not _check(room.shift.tickets().size()==3 and room.shift.orders.mint.order_id!=room.shift.orders.violet.order_id,"three tickets and unique ids"):return
		await _frames(10)
		await _capture("orders"+str(day))
		if day==3:
			var cost := GameState.catalog.cost(room.shift.orders.mint.recipe_id)
			var before := GameState.inventory.duplicate()
			var missing: String = cost.keys()[0]
			GameState.inventory[missing] = 0
			var result := room.shift.start(room.shift.tool_for("mint"),room.shift.orders.mint.recipe_id,"")
			GameState.inventory[missing] = before[missing]
			if not _check(result!="" and room.shift.assigned.is_empty() and GameState.inventory==before,"shortage without partial consumption"):return
			await _close_daily()
			continue
		for key in room.shift.people:
			var tool := room.shift.tool_for(key)
			await _press(room.hud.kitchen[tool])
			if not await _until(func():return room.recipes.visible,"use "+tool):return
			await _frames(4)
			if key=="mint":
				var list := room.recipes.extra_option
				for i in list.item_count:
					if list.get_item_metadata(i)=="egg":
						list.select(i)
						list.item_selected.emit(i)
			await _press(room.recipes.start_button)
			if not _check(not room.recipes.visible,"start "+tool):return
		if not _check(room.shift.start("pot","noodle_soup","")!="" and room.shift.assigned.size()==3,"busy pot cannot start twice"):return
		if not _check(room.shift.assigned.size()==3 and GameState.inventory.egg==2,"simultaneous production with extra"):return
		var inventory_before := GameState.inventory.duplicate()
		if not _check(GameState.load_checkpoint()=="night","load ongoing jobs"):return
		GameState.enter_stage()
		await get_tree().scene_changed
		await _frames(12)
		room = get_tree().current_scene
		house = room
		if not _check(room.shift.assigned.size()==3 and GameState.daily_arrivals==3,"resume three orders without duplication"):return
		if not _check(GameState.inventory==inventory_before,"resume charges no ingredients"):return
		await _frames(160)
		for key in room.shift.people:
			var tool := room.shift.tool_for(key)
			await _press(room.hud.kitchen[tool])
			if not await _until(func():return room.shift.carrying==key,"collect "+key):return
			if key=="mint":
				if not _check(not room.shift.serve("amber") and room.shift.carrying=="mint","reject wrong guest"):return
			await _select(key)
			await _press(room.hud.action)
			if not await _until(func():return room.shift.dining.has(key),"eating "+key):return
			if not _check(not room.shift.pending(key) and not room.shift.payments.has(key),"ticket cleared before cash"):return
		await _capture("meal")
		await _frames(380)
		if not _check(room.shift.payments.size()==3 and room.cast.size()==2 and room.seated==0 and GameState.completed_order_count==3,"all paid and seats released"):return
		await _close_daily()
	if not await _replay_visit():return
	print("SAEKI_PASS ",route," ",_assertions)
	_exit(0)

func _close_daily() -> void:
	await _press(room.hud.finish)
	await _press(room.pause.title_button)
	await _frames(30)
	if current_edition:return
	var scene = get_tree().current_scene
	if not _check(GameState.story.closing_story() and scene.flow.state.id==("noodles" if GameState.day_number==2 else "boxes"),"legacy shift continues the story"):return
	for i in 80:
		if scene._interlude():
			await _press(scene.buttons[0])
			await _frames(30)
			return
		if scene.forward.visible:
			_key(KEY_E)
			await _frames(2)
		else:
			await _press(scene.buttons[0])
	_check(false,"legacy shift never reached pause")

func _visit(street: Node) -> bool:
	var arrival: int = {"A":480,"B":665,"C":650}[route]
	GameState.spend_minutes(arrival-GameState.minute)
	var stock := GameState.inventory.duplicate()
	var balance := GameState.money
	var stamina := GameState.stamina
	if not _check(GameState.story.visit_pending() and not GameState.story.can_revisit(GameState.read_progress()),"visit locked to street before appointment"):return false
	await _go(street.player,Vector2(576,536))
	if route=="A":
		if not _check(street.choice.visible and street.choice.buttons.has("wait_for_lin"),"early arrival offers wait"):return false
		await _capture("lin-early")
		await _press(street.choice.buttons[""])
		if not _check(street.player.controls_enabled and GameState.minute==480,"cancel without spending time"):return false
		_key(KEY_E)
		await _frames(4)
		await _press(street.choice.buttons.wait_for_lin)
	if not await _until(func():return get_tree().current_scene is Visit,"visit before service"):return false
	var scene = get_tree().current_scene
	await _frames(25)
	if not _check(GameState.minute==maxi(650,arrival) and GameState.stage=="daytime" and not scene.lin.visible and not scene.replay,"Wednesday in empty shop, no time rewind"):return false
	await _capture("lin-opening")
	if not _check(scene.captions.is_playing and scene.captions.body_label.text==scene._memory(394,"林澄").text,"appointment opens on Tuesday invitation"):return false
	if route=="C":
		_key(KEY_ESCAPE)
		await _frames(6)
		await _press(get_tree().current_scene.continue_button)
		await _frames(20)
		scene = get_tree().current_scene
		if not _check(GameState.story.visiting() and scene.captions.visible and not scene.replay,"continue inside visit"):return false
	if not await _see_lin(scene):return false
	scene = get_tree().current_scene
	await _capture("lin-result")
	if route=="B":
		scene = await _resume_visit()
		if not _check(scene.result.visible,"resume at result"):return false
		_key(KEY_E)
	else:
		await _press(scene.leave)
	await _frames(25)
	if not _check(get_tree().current_scene is Street and not GameState.story.visit_pending() and GameState.has_seen_story_event("serial_met"),"returns to street once"):return false
	if not _check(GameState.sitting.is_empty() and GameState.daily_arrivals==0 and GameState.inventory==stock and GameState.money==balance and GameState.minute==maxi(650,arrival),"no opening, guests, or inventory change"):return false
	if not _check("serial_met" in GameState.read_progress().seen and GameState.story.run.tasks.has("serial"),"meeting saved, serial request remains open"):return false
	if not _check(GameState.stamina==stamina and not GameState.story.visit_pending() and not GameState.story.run.has("visit_step"),"stamina unchanged and meeting cursor retired"):return false
	return true

func _resume_visit() -> Node:
	_key(KEY_ESCAPE)
	await _frames(6)
	await _press(get_tree().current_scene.continue_button)
	await _frames(20)
	return get_tree().current_scene

func _replay_visit() -> bool:
	var saved := FileAccess.get_file_as_bytes(_checkpoint_path)
	get_tree().change_scene_to_file("res://main_menu.tscn")
	await get_tree().scene_changed
	await _frames(6)
	var menu := get_tree().current_scene as Menu
	await _capture("revisit")
	await _press(menu.revisit)
	await _frames(20)
	var replay_scene := get_tree().current_scene as Visit
	if not _check(replay_scene!=null and replay_scene.replay and replay_scene.consulted==(route=="C"),"replay reads original branch"):return false
	_key(KEY_E)
	if not await _until(func():return replay_scene.meet.visible,"replay arrival"):return false
	if not _check(replay_scene.lin.lin_art and replay_scene.lin.lin_art.track.name=="visit_right","correct actor on replay"):return false
	await _press(replay_scene.meet)
	await _frames(12)
	for i in replay_scene.captions.dialogue_lines.size():
		_key(KEY_E)
		await _frames(3)
	_key(KEY_E)
	await _frames(6)
	return _check(get_tree().current_scene is Menu and FileAccess.get_file_as_bytes(_checkpoint_path)==saved,"replay returns to title without changing Friday save")

func _see_lin(scene: Node) -> bool:
	await _press(scene.captions.next_button)
	if not _check(scene.lin.lin_art and scene.lin.lin_art.track.name=="walk_right","visit uses unladen gait"):return false
	await _capture("lin-walk")
	if not await _until(func():return scene.meet.visible,"Lin approaches the counter"):return false
	await _frames(4)
	if not _check(scene.lin.standing and scene.lin.lin_art.track.name=="visit_right","stays standing on arrival"):return false
	await _capture("lin-arrival")
	if route=="A":
		scene = await _resume_visit()
		if not _check(scene.meet.visible and scene.lin.visible and scene.lin.position.x==165,"resume at greeting"):return false
	if route=="B":
		_key(KEY_E)
	else:
		_click(scene.lin.global_position+Vector2(0,29))
	if not await _until(func():return scene.captions.visible,"greet Lin before opening"):return false
	if not _check(scene.captions.dialogue_lines.size()==(2 if scene.consulted else 1),"only recall the warning if heard"):return false
	if not _check(scene.consulted==(route=="C") and scene.captions.body_label.text==scene._memory(392,"林澄").text,"memory follows chip choice"):return false
	await _frames(30)
	await _capture("lin-memory")
	for i in scene.captions.dialogue_lines.size():
		if i==1:
			var warning: String = scene.captions.body_label.text
			scene = await _resume_visit()
			if not _check(scene.captions.visible and scene.captions.body_label.text==warning and warning==scene._memory(428,"佐伯修一").text,"resume on Saeki warning"):return false
			await _capture("lin-warning")
		await _press(scene.captions.next_button)
	return _check(scene.result.visible,"encounter acknowledged")
