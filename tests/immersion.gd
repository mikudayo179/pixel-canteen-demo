extends "res://tests/saeki.gd"

func _run() -> void:
	current_edition = true
	await super()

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

func _new_later() -> void:
	var home = get_tree().current_scene
	await _frames(20)
	await _press(home.links.pc)
	if not await _until(func():return home.terminal.visible,"new device"):return
	if not _check(home.device.contacts.has("jiang")== (route!="A"),"only met contacts"):return
	for key in home.device.contacts:
		await _press(home.device.contacts[key])
	_key(KEY_ESCAPE)
	await _frames(8)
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
		if not _check(room.captions.visible and room.captions.body_label.text==tr("昨天我第一个来的。今天还是头一个？"),"remembers first evening"):return
		await _capture("returning")
		await _read()
		await _close_daily()
		var home = get_tree().current_scene
		await _press(home.links.bed)
		if not await _until(func():return home.choice.visible,"sleep to Thursday"):return
		await _press(home.choice.buttons.sleep)
		await _frames(20)
		await _press(get_tree().current_scene.outside)
		await _frames(20)
		_key(KEY_J)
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
		if GameState.day_number==4:
			await _frames(560)
			if not _check(room.cast.violet.jiang_art!=null and not room.captions.visible,"Friday at the end stool, no forced dialogue"):return false
			var paid := 0 if route=="A" else 16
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
			if not _check(room.states.violet=="waiting" and room.captions.visible and room.captions.body_label.text==tr("上回站在外头，菜单没看清，倒看中了这张凳子。" if route=="A" else "这回我带了两份钱。今天那份，等吃完再给你。"),"Friday remembers the invitation"):return false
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
