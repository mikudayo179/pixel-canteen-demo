extends "res://tests/saeki.gd"

var checkpoint_line := -1
var checked_line := false

func _run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--line="):
			checkpoint_line = int(arg.trim_prefix("--line="))
	ask_box = "--ask" in OS.get_cmdline_user_args()
	current_edition = true
	continuous = "--v1" not in OS.get_cmdline_user_args()
	await super()

# Replay a specific line from disk. Check the actor, what the player has
# learned, the physical table and the ledger independently of display text.
func _owner_line(row: Dictionary) -> bool:
	var n := int(row.n)
	if not continuous:return true
	if not _check(not first.prompt.visible and room.shift.assigned.is_empty() and room.shift.tray.is_empty(),"clear stove at "+str(n)):return false
	if not row.get("who","") in ["","owner","cook"]:
		if not _check(room.cast.has(row.who),"speaker in room at "+str(n)):return false
	match n:
		42:
			if not _check(room.captions.speaker_label.text==tr("背箱子的客人"),"before Saeki greets Tao"):return false
		44:
			if not _check(room.captions.speaker_label.text==tr("陶叔"),"after Saeki greets Tao"):return false
		60:
			if not _check(room.cast.mint.tao_art!=null and GameState.completed_order_count==0,"Tao first at opening"):return false
		143:
			if not _check(room.shift.payments.has_all(["mint","green"]) and not room.cast.has("green") and not first.runtime.has("outside"),"umbrella enters after first walk-in"):return false
		155:
			if not _check(first.runtime.has("bucket") and first.runtime.has("umbrella"),"bucket before umbrella"):return false
		263:
			if not _check(room.shift.dining.has("amber") and room.cast.amber.dish=="noodle_soup","soup still present for question"):return false
		266:
			if not _check(room.shift.dining.has("amber") and first.states.amber=="finished" and room.cast.amber.dish=="" and not GameState.story.run.ledger.has("jiang"),"clear bowl before credit"):return false
		314:
			if not _check(GameState.story.run.ledger.due==16 and room.shift.payments.amber==0,"return promised after tab"):return false
		336:
			if not _check(room.shift.payments.size()==4 and room.cast.size()==3 and not room.cast.has("red"),"Lin after four settlements"):return false
		375:
			if not _check(first.runtime.has("chip") and not first.runtime.has("return_chip"),"first handoff"):return false
		391:
			if not _check(first.runtime.has("return_chip") and not GameState.has_seen_story_event("serial_unlocked"),"not a completed task"):return false
		410:
			if not _check(not room.cast.has("violet") and not first.runtime.has("cooler") and first.runtime.has("chip"),"case leaves and chip stays"):return false
	if checkpoint_line<0 and n in [51,57,84,153,164,263,341,391,408] and route=="B":
		await _frames(30)
		await _capture("beat-"+str(n))
	if n!=checkpoint_line or checked_line:return true
	checked_line = true
	var auto := first.autoplay
	var before := _table_state()
	var label: String = first.captions.speaker_label.text
	if not await _resume_order("line "+str(n)):return false
	if not _check(first.captions.visible and first.captions.speaker_label.text==label and first.script_rows[GameState.story.run.cursor]==row,"same dialogue "+str(n)):return false
	if not _check(before==_table_state(),"same knowledge, dish and receipt "+str(n)):return false
	if auto:await _press(first.auto_button)
	return true

func _table_state() -> Array:
	var guests := {}
	for key in first.states:
		if room.cast.has(key):guests[key] = [room.cast[key].profile.id,room.cast[key].dish]
	var run := GameState.story.run
	return [guests,first.states,run.log,run.flags,run.choices,run.ledger,run.tasks,run.memory,
		GameState.minute,GameState.completed_order_count,room.shift.payments,first.runtime,GameState.sound.theme].duplicate(true)

func _resume_order(key: String) -> bool:
	var stock := GameState.inventory.duplicate()
	var cash := GameState.money
	var at := int(GameState.story.run.cursor)
	if not _check(GameState.load_checkpoint()=="night","load "+key):return false
	GameState.enter_stage()
	await get_tree().scene_changed
	await _frames(7)
	first = get_tree().current_scene as First
	room = first
	return _check(first!=null and GameState.story.run.cursor==at and GameState.money==cash and GameState.inventory==stock,"exact checkpoint "+key)

func _ordinary(key: String) -> bool:
	var tool := "wok" if key=="green" else "grill"
	var identity := "guest_"+key
	var dish := "scallion" if key=="green" else "pan_tofu"
	var index := 1 if key=="green" else 3
	if not _check(first.states[key]=="waiting" and room.cast[key].profile.id==identity and room.cast[key].diner_art!=null,"seated "+identity):return false
	if not _check(room.cast.size()==3 and room.shift.orders[key].recipe_id==dish and GameState.completed_order_count==index,"only one guest "+dish):return false
	if not _check(not room.captions.visible and not first.prompt.visible and first.ticket.visible and room.hud.kitchen[tool].is_visible_in_tree(),"uninterrupted ticket "+key):return false
	if not _check(room.cast[key].diner_art.track.name!="sit_right" and room.cast[key].diner_art.track.name!="walk_right","settled before ticket "+key):return false
	if not _check(room.hud.kitchen[tool].is_visible_in_tree() and not room.hud.kitchen.pot.is_visible_in_tree() and not room.hud.action.is_visible_in_tree(),"exactly the requested station "+key):return false
	await _capture("ticket-"+key)
	if route=="C":
		await _press(room.hud.finish)
		if not _check(room.pause.visible and room.pause.title_button.disabled,"no early close "+key):return false
		await _press(room.pause.resume_button)
	await _press(room.hud.kitchen[tool])
	if not await _until(func():return room.shift.assigned.get(tool)==key,"single click starts "+tool):return false
	if not _check(not room.recipes.visible and not room.captions.visible and not first.prompt.visible,"no extra menu "+key):return false
	if route=="B" and not await _resume_order(key+" cooking"):return false
	if not await _until(func():return room.shift.carrying==key,"ready to serve "+key):return false
	if route=="C" and not await _resume_order(key+" tray"):return false
	if not _check(room.hud.action.is_visible_in_tree() and room.shift.carrying==key,"serve button "+key):return false
	await _press(room.hud.action)
	if not await _until(func():return room.shift.dining.has(key),"eating "+key):return false
	if route=="A" and not await _resume_order(key+" eating"):return false
	await _frames(55)
	if not _check(room.cast[key].dish==dish and not room.captions.visible and not first.prompt.visible,"meal uninterrupted "+key):return false
	await _capture("eat-"+key)
	if not await _until(func():return room.shift.payments.has(key),"automatic settlement "+key):return false
	if not _check(room.shift.payments[key]>0 and GameState.completed_order_count==index+1,"payment once "+key):return false
	if not _check(room.shift.dining.is_empty() and room.cast[key].dish.is_empty(),"clear bowl after "+key):return false
	await _capture("paid-"+key)
	return true

func _early_table() -> bool:
	await _frames(125)
	room = get_tree().current_scene
	var early = room
	if not _check(GameState.story.early() and early.states.get("mint")=="waiting" and room.shift.people.size()==1,"one ordinary diner before story"):return false
	await _capture("first")
	if route!="C":
		await _select("mint")
		await _press(room.hud.chat)
		await _read()
		await _press(room.hud.action)
		if not _check(room.shift.pending("mint"),"first ticket"):return false
		await _press(room.hud.finish)
		if not _check(room.pause.title_button.disabled,"no interruption with active ticket"):return false
		await _press(room.pause.resume_button)
		await _press(room.hud.kitchen.wok)
		if not await _until(func():return room.recipes.visible,"first wok"):return false
		await _press(room.recipes.start_button)
		if not _check(room.shift.assigned.has("wok"),"real job"):return false
		var stock := GameState.inventory.duplicate()
		if not _check(GameState.load_checkpoint()=="night","early checkpoint"):return false
		GameState.enter_stage()
		await get_tree().scene_changed
		await _frames(165)
		room = get_tree().current_scene
		if not _check(room.shift.assigned.has("wok") and GameState.inventory==stock,"restored single charge"):return false
		await _press(room.hud.kitchen.wok)
		if not await _until(func():return room.shift.carrying=="mint","early pickup"):return false
		await _select("mint")
		await _press(room.hud.action)
		if not await _until(func():return room.shift.dining.has("mint"),"early diner eating"):return false
		await _capture("eat")
		await _frames(340)
		if not _check(GameState.completed_order_count==1 and room.cast.size()==2 and not room.captions.visible,"quiet after service"):return false
		await _capture("quiet")
	await _press(room.hud.finish)
	await _press(room.pause.title_button)
	await _frames(24)
	first = get_tree().current_scene as First
	room = first
	return _check(first!=null and not GameState.story.early(),"manual late shift")

func _check_inbox_faces(device, key: String) -> bool:
	var portraits: Array = device.entries["p."+key].find_children("*","Node2D",true,false)
	if not _check(portraits.size()==1,"one profile "+key):return false
	var face = portraits[0]
	if key=="guest_green":return _check(face.identity=="guest_green","green identity")
	match key:
		"saeki":return _check(face.profile.id=="saeki" and face.owner_art and face.owner_art.track.name=="idle_left","owner portrait")
		"lin":return _check(face.lin_art!=null,"Lin portrait")
		"jiang":return _check(face.jiang_art!=null,"Jiang portrait")
		"tao":return _check(face.tao_art!=null,"Tao portrait")
	return _check(face.profile.id==key,"seat independent portrait")

func _new_later() -> void:
	if checkpoint_line>=0:
		if not _check(checked_line,"requested line visited"):return
		if not _check(GameState.story.run.log.has_all(["tao","jiang","lin"]) and GameState.story.run.ledger.jiang!="paid","all contacts and one unpaid meal"):return
		print("SUPPER_PASS ",checkpoint_line," ",route," ",_assertions)
		_exit(0)
		return
	var home = get_tree().current_scene
	await _frames(20)
	await _press(home.links.pc)
	if not await _until(func():return home.terminal.visible,"new device"):return
	await _capture("terminal-home")
	var pending: Array = home.device.notes.unread.duplicate()
	await _press(home.tabs.profile)
	if not _check(home.device.entries.has("p.jiang")== (continuous or route!="A"),"only met contacts"):return
	for key in home.device.notes.people:
		if not _check_inbox_faces(home.device,key):return
	if not _check(pending==home.device.notes.unread,"no directory reads on load"):return
	for tab in ["quest","stock","profile","inbox"]:
		await _press(home.tabs[tab])
		await _capture("terminal-"+tab)
	if not _check(not home.get_node("Header").visible and not home.links.bed.visible and home.device.shade.visible,"device covers apartment"):return
	_click(Vector2(140,565))
	await _frames(4)
	if not _check(home.terminal.visible and not home.choice.visible and home.target=="","no click through terminal"):return
	_key(KEY_ESCAPE)
	await _frames(8)
	if not _check(home.links.pc.has_focus() and home.links.bed.visible and not home.device.shade.visible,"device restores apartment controls"):return
	await _press(home.links.bed)
	if not await _until(func():return home.choice.visible,"sleep"):return
	await _press(home.choice.buttons.sleep)
	await _frames(22)
	await _press(get_tree().current_scene.outside)
	await _frames(22)
	await _wednesday()

const Main = preload("res://counter/mainline.gd")

func _wednesday() -> void:
	var block = get_tree().current_scene
	if route=="C":GameState.spend_minutes(185)
	await _go(block.player,Vector2(576,536))
	if not _check(block.choice.visible,"choose meeting or business"):return
	await _capture("appointment")
	if route=="A":
		_key(KEY_ESCAPE)
		await _frames(4)
		if not _check(block.player.controls_enabled and GameState.minute==480,"back out to explore"):return
		block._switch_market(true)
		await _frames(10)
		await _capture("market")
		block._switch_market(false)
		await _frames(10)
		await _go(block.player,Vector2(576,536))
	if route=="B":
		await _press(block.choice.buttons.evening)
		if not await _until(func():return GameState.stage=="night" and get_tree().current_scene is Room,"defer meeting"):return
		room = get_tree().current_scene
		await _frames(126)
		if not _check(room.data.cast.mint.id=="guest_green" and not GameState.has_seen_story_event("serial_met"),"green returns before meeting"):return
		await _select("mint")
		await _press(room.hud.chat)
		if not _check(room.captions.visible and room.captions.body_label.text==tr("昨儿那碗，葱都沉底了。今天我先拌两下。" if continuous else "昨天我第一个来的。今天还是头一个？"),"remembers first evening"):return
		await _capture("returning")
		await _read()
		if continuous:
			await _press(room.hud.action)
			if not _check(room.shift.pending("mint"),"regular order before mainline"):return
			await _press(room.hud.kitchen.wok)
			if not await _until(func():return room.recipes.visible,"wok before deferred story"):return
			await _press(room.recipes.start_button)
			await _frames(165)
			await _press(room.hud.kitchen.wok)
			if not await _until(func():return room.shift.carrying=="mint","pick up before closing"):return
			await _select("mint")
			await _press(room.hud.action)
			if not await _until(func():return GameState.completed_order_count==1,"service before deferred story"):return
			await _press(room.hud.finish)
			await _capture("night-close")
			await _press(room.pause.resume_button)
			if not _check(not GameState.story.run.has("mainline") and not GameState.story.closing_story(),"cancel closing keeps bookmark"):return
		await _close_daily()
		await _nights_only()
		return
	else:
		await _press(block.choice.buttons.wait_for_lin)
	await _frames(30)
	var scene = get_tree().current_scene as Main
	if not _check(scene and scene.flow.state.id=="noodles" and GameState.has_seen_story_event("serial_met"),"direct to actual meeting"):return
	await _capture("conversation")
	if not _check(GameState.minute=={"A":650,"B":480,"C":665}[route],"meeting keeps clock"):return
	var balances := [GameState.money,GameState.inventory.duplicate(),GameState.minute]
	var plan: Dictionary = {"A":{},"B":{"wrist":1,"dumpling":1,"refuse":1},"C":{"hour":1,"sit":1,"kitchen":1,"rent":1,"cargo":1,"short":1}}[route]
	var trade := "--trade" in OS.get_cmdline_user_args()
	if trade:plan = {"hour":1}
	var breaks := 0
	var chapters := {}
	var seen := {}
	for i in 1400:
		var id: String = scene.flow.state.id
		var page: Dictionary = scene.flow.page
		if not seen.has(id):
			print("SCENE ",id," ",page.shot)
			seen[id]=true
			chapters[page.chapter]=true
			await _frames(3)
		if scene._interlude():
			breaks += 1
			if breaks==1:
				await _capture("interlude")
				_key(KEY_E)
				await _frames(4)
				if not _check(scene.flow.state.id==id and scene._interlude(),"no accidental new chapter"):return
				await _press(scene.buttons[1])
				await _frames(25)
				if not _check(get_tree().current_scene is Street and GameState.story.run.mainline.serial==("returned" if route=="B" else "reported"),"street and correct note"):return
				if trade:
					# Play an ordinary evening between the call and the takeaway.
					var town = get_tree().current_scene
					await _go(town.player,Vector2(576,536))
					if not await _until(func():return get_tree().current_scene is Room,"voluntary ordinary service"):return
					room = get_tree().current_scene
					await _frames(55)
					await _select("owner")
					await _press(room.hud.chat)
					if not _check(room.captions.visible and room.captions.body_label.text==tr(GameState.story.edition.counter_notes.boxes),"Saeki knows the order only"):return
					await _read()
					await _frames(76)
					await _select("mint")
					await _press(room.hud.action)
					if not _check(room.shift.pending("mint"),"order between chapters"):return
					await _press(room.hud.kitchen.wok)
					if not await _until(func():return room.recipes.visible,"wok between chapters"):return
					await _press(room.recipes.start_button)
					await _frames(165)
					await _press(room.hud.kitchen.wok)
					if not await _until(func():return room.shift.carrying=="mint","collect between chapters"):return
					await _select("mint")
					await _press(room.hud.action)
					if not await _until(func():return GameState.completed_order_count==1,"ordinary payment between chapters"):return
					await _close_daily()
					var pickup = get_tree().current_scene as Main
					if not _check(pickup and pickup.closing and pickup.flow.state.id=="boxes","takeaway follows phone call after service"):return
					for step in 30:
						if pickup._interlude():break
						_key(KEY_E)
						await _frames(3)
					if not _check(pickup._interlude() and pickup.flow.state.seen.size()==2,"both objects before closing"):return
					await _press(pickup.buttons[0])
					await _frames(25)
					id = "boxes"
					if route=="C":
						if not await _next_shift():return
						await _close_daily()
						var supper = get_tree().current_scene as Main
						if not _check(supper and supper.closing and supper.flow.state.id=="eleven","third shift after daytime meeting brings the crew back"):return
						await _capture("third-shift")
						for step in 32:
							if supper._interlude():break
							_key(KEY_E)
							await _frames(3)
						if not _check(supper._interlude() and supper.flow.state.id=="leaflet","return with a lead on hours"):return
						await _press(supper.buttons[0])
						await _frames(25)
						id = "leaflet"
					var apartment = get_tree().current_scene
					await _press(apartment.links.bed)
					if not await _until(func():return apartment.choice.visible,"stay overnight"):return
					await _press(apartment.choice.buttons.sleep)
					await _frames(26)
					await _press(get_tree().current_scene.outside)
					await _frames(25)
					balances = [GameState.money,GameState.inventory.duplicate(),GameState.minute]
				_key(KEY_J)
				await _frames(25)
				scene = get_tree().current_scene as Main
				if not _check(scene and scene._interlude() and scene.flow.state.id==id,"bookmark resumes on pause"):return
			await _press(scene.buttons[0])
		elif scene.work.visible and id=="ribs":
			await _press(scene.objects[[2,0,1][scene.flow.state.seen.size()]])
		elif scene.forward.visible:
			_key(KEY_E)
			await _frames(2)
		elif not page.has("end"):
			await _press(scene.buttons[plan.get(id,0)])
		else:
			var expected := "没有招牌的交易所" if trade else str({"A":"灯火依旧","B":"自己的名字","C":"最后一晚"}[route])
			if not _check(page.end==expected,"expected ending "+expected):return
			print("ENDING ",page.end," / ",seen.size()," scenes / ",breaks," intervals")
			await _capture("ending")
			if not _check(chapters.size()==5 and breaks>6,"five chapters, voluntary intervals"):return
			await _press(scene.buttons[1])
			await _frames(24)
			if not _check(get_tree().current_scene is Street and balances==[GameState.money,GameState.inventory,GameState.minute],"return to same town and balance"):return
			if not await _friday():return
			print("IMMERSION_PASS ",route," ",_assertions)
			_exit(0)
			return
	_check(false,"unreachable ending")

func _friday() -> bool:
	while GameState.day_number<=4:
		var town = get_tree().current_scene
		await _go(town.player,Vector2(576,536))
		if not await _until(func():return get_tree().current_scene is Room,"regular shift after story"):return false
		room = get_tree().current_scene
		var before := GameState.money
		if GameState.day_number==3 and continuous:
			await _frames(320)
			if not _check(room.data.cast.mint.id=="tao" and room.data.cast.amber.id=="lin" and not room.captions.visible,"Thursday is regular service"):return false
			if route=="C":
				if not _check("wrist_chat" not in GameState.story.note("tao").seen and room._wrist_chat("mint"),"can skip the exchange"):return false
				# A pre-update shift has a saved seating plan but no visit marker.
				GameState.story.run.erase("thursday_visit")
				var old: Dictionary = room._profiles()
				GameState.story.run.thursday_visit = 3
				if not _check(old.cast.mint.id==GameState.story.edition.guests[3].id and old.cast.amber.id==GameState.story.edition.guests[2].id,"old Thursday tickets stay with their owners"):return false
			else:
				var guest := "amber" if "--trade" in OS.get_cmdline_user_args() else "mint"
				await _select(guest)
				await _press(room.hud.chat)
				if not _check(room.captions.visible and room.captions.dialogue_lines.size()==5,"both diners seated"):return false
				await _press(room.captions.next_button)
				await _frames(30)
				await _capture("thursday")
				if not _check(room.captions.speaker_label.text==tr("林澄") and room.captions.body_label.text==tr("你那只手腕，别再扛重东西。"),"Lin addresses Tao"):return false
				await _read()
				if not _check(GameState.load_checkpoint()=="night","Thursday checkpoint"):return false
				GameState.enter_stage()
				await get_tree().scene_changed
				await _frames(25)
				room = get_tree().current_scene
				if not _check(room.cast.mint.tao_art!=null and room.cast.amber.lin_art!=null and not room._wrist_chat("mint"),"same seats without replay"):return false
				await _select("mint" if guest=="amber" else "amber")
				await _press(room.hud.chat)
				if not _check(room.captions.dialogue_lines.size()==1 and room.captions.visible,"individual conversation remains"):return false
				await _read()
			if not _check(GameState.money==before and GameState.completed_order_count==0,"talk has no payment"):return false
			if route in ["A","C"] and not "--trade" in OS.get_cmdline_user_args():
				for key in ["mint","amber"]:
					await _select(key)
					await _press(room.hud.action)
					if not _check(room.shift.pending(key),"Thursday order "+key):return false
					var tool := room.shift.tool_for(key)
					var dish: String = room.shift.orders[key].recipe_id
					room.shift.preferred = key
					if not _check(room.shift.start(tool,dish,"").is_empty() and not room._wrist_chat(key),"quiet stove "+key):return false
					if not await _until(func():return not room.bar.jobs[tool].ready_meal.is_empty(),"meal ready"):return false
					if not _check(room.shift.collect(tool),"collect meal"):return false
					await _select(key)
					await _press(room.hud.action)
					if not await _until(func():return room.states[key]=="eating","serve "+key):return false
					await _frames(60)
					await _capture("return-"+key)
					if not await _until(func():return room.states[key]=="gone","settle "+key):return false
				if not _check(GameState.completed_order_count==2 and GameState.money>before,"two Thursday bills"):return false
				if route=="C" and not _check("wrist_chat" not in GameState.story.note("tao").seen,"still available next visit"):return false
		if GameState.day_number==4:
			await _frames(560)
			if not _check(room.cast.violet.jiang_art!=null and not room.captions.visible,"Friday at the end stool, no forced dialogue"):return false
			var paid := 0 if route=="A" and not continuous else 16
			if not _check(GameState.money==before+paid and GameState.completed_order_count==0,"only outstanding credit collected"):return false
			if not _check(GameState.load_checkpoint()=="night","Friday checkpoint"):return false
			GameState.enter_stage()
			await get_tree().scene_changed
			await _frames(45)
			room = get_tree().current_scene
			if not _check(GameState.money==before+paid and room.cast.violet.jiang_art!=null,"no double collection"):return false
			await _select("violet")
			await _press(room.hud.chat)
			await _frames(45)
			await _capture("friday")
			var expected := "这回我带了两份钱。今天那份，等吃完再给你。"
			if paid==0:
				expected = "上回站在外头，菜单没看清，倒看中了这张凳子。"
			elif continuous and route in ["A","C"]:
				# These routes served both Thursday orders without restocking.
				if not _check(GameState.inventory.get("noodles",0)==0 and GameState.inventory.get("broth",0)==0 and not room.shift.orders.has("violet"),"Friday repayment without a new bowl"):return false
				expected = "这回我带了两份钱。碟子底下那份，是上回的面钱。"
			if not _check(room.states.violet=="waiting" and room.captions.visible and room.captions.body_label.text==tr(expected),"Friday remembers the invitation"):return false
			return true
		await _frames(40)
		await _close_daily()
		var home = get_tree().current_scene
		await _press(home.links.bed)
		if not await _until(func():return home.choice.visible,"end regular shift"):return false
		await _press(home.choice.buttons.sleep)
		await _frames(20)
		await _press(get_tree().current_scene.outside)
		await _frames(25)
	return false

# Start with Wednesday's deferred appointment. No street shortcut, no
# mandatory orders, and no automatic answer to any mainline choice.
func _next_shift() -> bool:
	var home = get_tree().current_scene
	if not _check(GameState.stage=="home" and not GameState.story.closing_story(),"home after a complete beat"):return false
	await _press(home.links.bed)
	if not await _until(func():return home.choice.visible,"sleep after story"):return false
	await _press(home.choice.buttons.sleep)
	await _frames(26)
	await _press(get_tree().current_scene.outside)
	await _frames(25)
	var street = get_tree().current_scene
	await _go(street.player,Vector2(576,536))
	if not await _until(func():return get_tree().current_scene is Room,"next evening"):return false
	room = get_tree().current_scene
	await _frames(60)
	return true

func _nights_only() -> void:
	var plan := {"wrist":1,"dumpling":1,"refuse":1}
	var expected := "自己的名字"
	if ask_box:
		plan = {"hour":1,"sit":1,"kitchen":1,"payment":1}
		expected = "灯火依旧"
	if "--trade" in OS.get_cmdline_user_args():
		if ask_box:
			plan = {"hour":1,"sit":1,"kitchen":1,"rent":1,"cargo":1,"short":1}
			expected = "最后一晚"
		else:
			plan = {"hour":1,"tell":1,"lend":1,"tape":1,"dumpling":1,"delivery":1,"page":1,"handoff":1,"terms":1}
			expected = "没有招牌的交易所"
	# Exercise real closing, sleep and renegotiation for all three pauses.
	var pause_routes := {
		"stop":{"payment":1},
		"sublet":{"rent":0},
		"ask":{"rent":1,"cargo":0},
		"short":{"rent":1,"cargo":1,"short":0},
	}
	var pause_route := ""
	var saw_pause_route := false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--pause="):
			pause_route = arg.trim_prefix("--pause=")
			if not _check(pause_routes.has(pause_route),"known pause route"):return
			plan = {"hour":1,"sit":1,"kitchen":1}
			plan.merge(pause_routes[pause_route])
			expected = "灯火依旧"
	var visited := {}
	var last := ""
	var resumed := false
	var retried := false
	for night in range(2,26):
		var scene = get_tree().current_scene as Main
		if not _check(scene and scene.closing and not scene.street.visible and GameState.day_number==night,"night story "+str(night)):return
		var start: String = scene.flow.state.id
		print("NIGHT ",night," ",start)
		if retried and not _check(start!="thursday","no duplicate cinema night after retry"):return
		if not _check(start!=last and (night>3 or start==("noodles" if night==2 else "boxes")),"fresh beat "+start):return
		var balance := [GameState.money,GameState.inventory.duplicate(),GameState.completed_order_count]
		if night<4:await _capture("night-"+str(night))
		if night==2:
			if not _check(not scene.buttons[0].visible and scene.forward.visible,"deferred meeting starts in dialogue"):return
			await _press(scene.title)
			await _frames(25)
			if not _check(get_tree().current_scene is Menu,"exit during story"):return
			await _press(get_tree().current_scene.continue_button)
			await _frames(32)
			scene = get_tree().current_scene as Main
			if not _check(scene and scene.closing and scene.flow.state.id=="noodles" and not scene.street.visible,"continue enters story without reopening"):return
		for step in 420:
			var id: String = scene.flow.state.id
			if not pause_route.is_empty() and id==pause_route:saw_pause_route = true
			visited[scene.flow.page.chapter] = true
			if scene._interlude():break
			if scene.flow.at_last_line() and scene.flow.page.has("end"):
				if scene.flow.page.end!="暂歇":break
				if not _check(not retried and scene.buttons[1].visible and not GameState.story.run.has("cleared_ending"),"pause is not an ending"):return
				if not pause_route.is_empty():
					var target := "refund" if pause_route in ["ask","short"] else pause_route
					if not _check(id==target and scene.flow.matches("!sent"),"pause without forwarding codes "+target):return
					await _capture("pause-"+pause_route)
				retried = true
				plan = {}
				break
			if id=="boxes" and scene.flow.state.seen.size()==1 and not resumed:
				resumed = true
				if not _check(GameState.load_checkpoint()=="night","reload mid inspection"):return
				GameState.enter_stage()
				await get_tree().scene_changed
				await _frames(24)
				scene = get_tree().current_scene as Main
				if not _check(scene and scene.closing and scene.flow.state.id==id and scene.flow.state.seen.size()==1,"same inspection, no second shift"):return
			if scene.work.visible and id=="ribs":
				await _press(scene.objects[[2,0,1][scene.flow.state.seen.size()]])
			elif scene.forward.visible:
				_key(KEY_E)
				await _frames(2)
			else:
				await _press(scene.buttons[plan.get(id,0)])
		last = scene.flow.state.id
		var retry: bool = scene.flow.page.get("end","")=="暂歇"
		var complete: bool = scene.flow.page.has("end") and not retry
		var home_button = scene.buttons[1 if retry else 0]
		if not _check((scene._interlude() or complete or retry) and home_button.text.contains(tr("关灯回家")),"one way home "+last):return
		if not _check(balance==[GameState.money,GameState.inventory,GameState.completed_order_count],"no double service"):return
		if complete:
			if not pause_route.is_empty() and not _check(saw_pause_route and retried,"retried via "+pause_route):return
			# Simulate a pre-update save already at the last line of an ending.
			GameState.story.run.erase("cleared_ending")
			if not _check(GameState.save_checkpoint("night")==OK and GameState.load_checkpoint()=="night","legacy ending checkpoint"):return
			if not _check(GameState.story.run.get("cleared_ending")==expected,"infer only a reached ending"):return
			GameState.enter_stage()
			await get_tree().scene_changed
			await _frames(25)
			scene = get_tree().current_scene as Main
			home_button = scene.buttons[0]
		await _press(home_button)
		await _frames(26)
		if not await _next_shift():return
		await _close_daily()
		if retry:
			if not _check(get_tree().current_scene is Main and get_tree().current_scene.flow.state.id=="sunday","temporary ending resumes at negotiation"):return
		if complete:
			if not _check(GameState.stage=="home" and visited.size()==5 and resumed and GameState.story.run.cleared_ending==expected,"free evenings only after ending"):return
			print("IMMERSION_PASS B nights ",night-1," ",GameState.story.run.cleared_ending," ",_assertions)
			_exit(0)
			return
	_check(false,"no ending reached by closing")
