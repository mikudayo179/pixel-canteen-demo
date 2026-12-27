extends "res://tests/actor_checks.gd"

const IDS := ["east_fish","time_buyer","fish_carrier","port_guide","ticket_clerk"]
const STALL := Rect2i(0,63,717,342)
const TABLE := Rect2i(282,66,726,339)
const BOOTH := Rect2i(0,63,997,342)

func _run() -> void:
	_begin_cast("window_cast")
	if not _check_models() or not _check_faces(IDS) or not _prop_pixels():return
	if not await _start_chapter():return
	var wallet := GameState.money
	var stock := GameState.inventory.duplicate()
	var time := GameState.minute
	for id in IDS:
		for guest in GameState.story.edition.guests:
			if not _check(guest.id!=id,"no automatic visits "+id):return
	if not await _east() or not await _payment() or not await _clock():return
	if not await _flat() or not await _tickets():return
	if not _check(GameState.money==wallet and GameState.inventory==stock and GameState.minute==time,"unchanged business"):return
	print("WINDOW_CAST_PASS ",_assertions," checks")
	_exit(0)

func _prop_pixels() -> bool:
	var actor := Cast.Actor.new("fish_carrier")
	var sheet := actor._sheet.get_image()
	var track := actor.track
	for key in ["sit","hourwait","rise","wait"]:
		track.select(key)
		for i in track.clip.cells.size():
			track.index = i
			var region := sheet.get_region(track.region())
			for x in [24,56]:
				if not _check(region.get_pixel(x,67).to_html(false)=="a6e1c9","stationary handles "+key+" "+str(i)+" "+str(x)):
					actor.free()
					return false
	actor.free()
	actor = Cast.Actor.new("time_buyer")
	track = actor.track
	track.select("withdraw")
	track.index = track.clip.cells.size()-1
	var table := actor._sheet.get_image().get_region(track.region())
	actor.free()
	return _check(table.get_pixel(67,46).to_html(false)=="e4f2d0","water ring after withdrawal")

func _east() -> bool:
	_open_page("fish",3)
	director._forward()
	if not _check(cast.actors.has("east_fish") and cast.actors.east_fish.event=="scrub","seller demonstrates brushing teeth"):return false
	await _record_cast("scrub",20,44,STALL)
	_open_page("first",3)
	director._forward()
	if not _check(cast.actors.has("east_fish") and cast.actors.east_fish.event=="pitch" and cast.actors.ahe.event=="offer","one horn shared"):return false
	await _record_cast("pitch",28,64,STALL)
	director._forward()
	return _check(not cast.actors.has("east_fish"),"seller remains at the stall")

func _payment() -> bool:
	_open_page("payment",6)
	director._forward()
	if not _check(cast.actors.has_all(["meal_runner","time_buyer"]) and cast.actors.time_buyer.event=="tapcash","two customers"):return false
	await _record_cast("tapcash",18,50,TABLE)
	director._select(0)
	if not _check(cast.actors.time_buyer.event=="keepslip" and cast.actors.time_buyer.track.index==0 and cast.actors.time_buyer.is_processing(),"second payment"):return false
	await _record_cast("sell",9,45,TABLE)
	director._forward()
	if not _check(not cast.actors.has("time_buyer"),"the next day"):return false
	_open_page("payment",7)
	director._select(1)
	if not _check(cast.actors.meal_runner._depart and cast.actors.meal_runner.visible and cast.actors.meal_runner._walking,"runner leaves"):return false
	await _record_cast("rush",12,112,Rect2i(0,66,960,339))
	if not _check(not cast.actors.meal_runner.visible,"runner has left"):return false
	director._forward()
	if not _check(cast.actors.time_buyer.event=="withdraw","cash returned"):return false
	await _record_cast("withdraw",30,50,TABLE)
	return _check(not cast.actors.time_buyer.is_processing(),"water ring held")

func _clock() -> bool:
	director.flow.state.flags.erase("promised")
	_open_page("clock",2)
	director._forward()
	if not _check(cast.actors.has("fish_carrier"),"window seat on second night"):return false
	var visitor = cast.actors.fish_carrier
	var seen := []
	_step = 0
	_take = "carrier"
	_crop = Rect2i(0,63,555,342)
	for i in 400:
		await get_tree().process_frame
		if not visitor.visible:break
		var clip: String = visitor.track.name
		if seen.is_empty() or seen.back()!=clip:seen.append(clip)
		if clip=="hourwait_right" and visitor.track.index==6 and visitor.track.elapsed<35:await _capture("carrier")
	_take = ""
	if not _check(seen==["walk_right","setbags_right","sit_right","hourwait_right","rise_right","liftbags_right","walk_right"] and not visitor.visible,"full trip "+str(seen)):return false
	director.flow.state.flags.promised = true
	_open_page("clock",3)
	if not _check(not cast.actors.has("fish_carrier"),"optional phone call"):return false
	director._forward()
	if not _check(cast.actors.has("fish_carrier"),"delayed arrival"):return false
	if not await _reload():return false
	return _check(cast.actors.fish_carrier.track.name=="hourwait_right" and not cast.actors.fish_carrier.is_processing(),"restore wait without repeating entrance")

func _flat() -> bool:
	_open_page("flat",0)
	director._forward()
	if not _check(cast.actors.has("port_guide") and cast.actors.port_guide.event=="doubletap","map zoom"):return false
	await _record_cast("zoom",15,49,Rect2i(261,63,678,342))
	director._forward()
	if not _check(cast.actors.port_guide.event=="yieldmap","guide steps aside"):return false
	await _record_cast("yieldmap",20,47,Rect2i(261,63,678,342))
	director._previous()
	return _check(not cast.actors.port_guide.is_processing(),"zoom held on rewind")

func _tickets() -> bool:
	_open_page("cinema",0)
	director._show_scene(true)
	if not _check(cast.actors.has("ticket_clerk") and cast.actors.ticket_clerk.event=="flipboard" and cast.actors.ticket_clerk.crop_bottom>0,"booth behind glass"):return false
	await _record_cast("pass",10,55,BOOTH)
	director._forward()
	if not _check(cast.actors.ticket_clerk.event=="tear","ticket stubs"):return false
	await _record_cast("tear",18,45,BOOTH)
	director._forward()
	if not _check(cast.actors.ticket_clerk.event=="stand_faceup","looks upstairs"):return false
	director._forward()
	return _check(not cast.actors.has("ticket_clerk"),"dark auditorium")

func _record_cast(tag: String, at: int, count: int, rect: Rect2i) -> void:
	_step = 0
	_take = tag
	_crop = rect
	for i in count:
		await get_tree().process_frame
		if i+1==at:await _capture(tag)
	_take = ""
