extends "res://tests/actor_checks.gd"

const MATE := "open_collar"
const RUNNER := "meal_runner"
const CHIEF := "guarantee_chief"
const VENDOR := "frozen_vendor"
const RIDER := "last_rider"
const IDS := [MATE,RUNNER,CHIEF,VENDOR,RIDER]
const PAGES := ["dumpling","wait","name","roof","handoff","relay","after_a","payment","sell","close","six","rent","last"]

func _run() -> void:
	var swap := _begin_cast("supper_cast")
	if not _check_models() or not _check_faces(IDS):return
	if not _pixels() or not await _start_chapter():return
	var wallet := GameState.money
	var supplies := GameState.inventory.duplicate()
	var time := GameState.minute
	for id in PAGES:
		var raw: Array = director.flow.book[id].lines
		var sheet: Array = Cast.book.pages[id]
		if not _check(Cast.aligned(raw,sheet),id+" raw alignment"):return
		var inserted := raw.duplicate()
		inserted.push_front("新增一句")
		if not _check(not Cast.aligned(inserted,sheet),id+" does not guess after edit"):return
	if not await _companions() or not await _meals_to_go():return
	if not await _review_and_rent() or not await _corner():return
	if not _check(wallet==GameState.money and supplies==GameState.inventory and time==GameState.minute,"all scenes leave business intact"):return
	var titles := {MATE:"同伴",RUNNER:"提饭人",RIDER:"末客"}
	if not await _serve_cast(titles,[[MATE,RUNNER,RIDER]],swap):return
	print("SUPPER_CAST_PASS ",_assertions," checks ",_visited)
	_exit(0)

# Imported transparent texels can contain neighboring RGB values.
# Compare the visible composite on a clean transparent background.
func _visible_bytes(source: Image) -> PackedByteArray:
	var image := Image.create_empty(source.get_width(),source.get_height(),false,Image.FORMAT_RGBA8)
	image.blend_rect(source,Rect2i(Vector2i.ZERO,source.get_size()),Vector2i.ZERO)
	return image.get_data()

func _pixels() -> bool:
	# The exported frame, not the presence of an animation label, decides
	# whether the sticks actually reach the food and the mouth.
	for id in IDS:
		var actor := Cast.Actor.new(id)
		var track := actor.track
		var visitor: bool = id in [CHIEF,VENDOR]
		if not _check(track.view.events.has("eat")!=visitor and track.view.events.has("warm")!=visitor,id+" meal policy"):return false
		if id==RIDER:
			var top := preload("res://assets/characters/last_rider/side-front.png").get_image()
			var back := preload("res://assets/characters/last_rider/side-back.png").get_image()
			var full := actor._sheet.get_image()
			track.select("mouthful")
			var mark: Array = Cast.book.layouts.doorseat[id]
			var ok := true
			for i in track.clip.cells.size():
				track.index = i
				var grip := top.get_region(track.region())
				var frame := back.get_region(track.region())
				frame.blend_rect(grip,Rect2i(Vector2i.ZERO,grip.get_size()),Vector2i.ZERO)
				ok = ok and _visible_bytes(frame)==_visible_bytes(full.get_region(track.region()))
				ok = ok and (not grip.is_invisible())==(i<track.clip.release)
				if i in [3,8]:
					var at := Vector2i(73,100) if i==3 else Vector2i(94,82)
					var point := Vector2i(mark[0]-1-at.x,at.y-mark[1])-Vector2i(actor._offset)
					ok = ok and grip.get_pixelv(point).to_html(false)=="f5d19a"
			if not _check(ok,"foreground grip, bowl, lip and release"):return false
		elif id==VENDOR:
			track.select("measure")
			var tex := actor._sheet.get_image()
			var soles: PackedByteArray
			var planted := true
			for i in track.clip.cells.size():
				track.index = i
				var frame := tex.get_region(track.region())
				var pixels := _visible_bytes(frame.get_region(Rect2i(0,84,80,2)))
				if i==0:soles = pixels
				else:planted = planted and soles==pixels
			if not _check(planted,"feet planted through squat"):return false
		actor.free()
	return true

func _companions() -> bool:
	_open_page("dumpling",0)
	if not _check(cast.actors.has_all(["minato",MATE]) and cast.actors.minato.event=="release","different men at entrance"):return false
	await _record_cast("arrive",21,62,Rect2i(246,119,570,285))
	_open_page("dumpling",3)
	if not _check(cast.actors[MATE].event=="catchrim" and director.get_node("Stage/Prop").rotation<0,"catch tilted plate"):return false
	await _record_cast("rim",16,50,Rect2i(306,132,489,270))
	_open_page("dumpling",7)
	director._select(0)
	if not _check(director.flow.state.id=="wait" and cast.actors[MATE].event=="askhalf","share route"):return false
	for i in 2:director._forward()
	await _record_cast("share",19,56,Rect2i(306,132,489,270))
	_open_page("dumpling",7)
	director._select(1)
	director._forward()
	if not _check(director.flow.state.id=="name" and cast.actors[MATE].event=="me" and cast.actors.minato.event!="me","only companion answers"):return false
	await _record_cast("who",16,46,Rect2i(306,132,489,270))
	_open_page("delivery",6)
	director._select(0)
	if not _check(director.flow.state.id=="roof","roof branch"):return false
	await _record_cast("pass",19,46,Rect2i(0,66,468,336))
	director._forward()
	if not _check(cast.actors.is_empty() and director.get_node("Stage/View/Roof/Tag").self_modulate.a==1,"he leaves the tag"):return false
	if not await _reload():return false
	if not _check(cast.actors.is_empty() and director.flow.state.id=="roof","absent on resume"):return false
	for i in 6:director._forward()
	if not _check(cast.actors[MATE].event=="clipback","tag gets clipped again"):return false
	await _record_cast("clip",21,45,Rect2i(0,66,468,336))
	return true

func _meals_to_go() -> bool:
	for ask in [false,true]:
		_open_page("handoff",0)
		if not _check(cast._supper._on_shelf and cast.actors.has_all([RUNNER,"qiu"]),"two stacks on ledge"):return false
		director._forward()
		director._forward()
		if ask:
			await _record_cast("pick",36,67,Rect2i(465,75,615,327))
			if not _check(not cast._supper._on_shelf and not cast.actors[RUNNER].is_processing(),"carry both into the decision"):return false
			# The choice locks Back. Re-open the earlier beat explicitly.
			_open_page("handoff",1)
			if not _check(cast.actors[RUNNER].position.x==232 and cast._supper._on_shelf,"restore ledge"):return false
			_open_page("handoff",2)
			if not _check(not cast.actors[RUNNER]._walking and not cast.actors[RUNNER].is_processing(),"carrying on resume"):return false
		director._select(0 if ask else 1)
		if not ask:
			if not _check(director.flow.state.id=="leave_msg" and not cast.actors.has(RUNNER),"no errand, no runner"):return false
			continue
		if not _check(director.flow.state.id=="relay" and cast.actors[RUNNER].event=="carrytalk","runner carries through the question"):return false
		director._forward()
		director._forward()
		if not await _reload():return false
		if not _check(cast.actors[RUNNER].event=="promise" and not cast._supper._on_shelf,"restored hands full"):return false
		await _frames(15)
		director._previous()
		director._forward()
		await _record_cast("message",15,43,Rect2i(456,78,498,324))
	_open_page("after_a",3)
	if not _check(not cast.actors.has(RUNNER),"Wei first"):return false
	director._forward()
	if not _check(cast.actors[RUNNER].pose=="seat" and not cast._supper._on_shelf,"empty handed in window seat"):return false
	_open_page("after_a",9)
	await _record_cast("unhurried",17,53,Rect2i(0,120,492,282))
	for sell in [false,true]:
		_open_page("payment",7)
		if sell:await _record_cast("clock",16,46,Rect2i(291,110,435,294))
		director._select(0 if sell else 1)
		if not _check(cast.actors.has("time_buyer") and not cast._supper.receipt and director.flow.state.id==("sell" if sell else "stop"),"receipt only after sale"):return false
	director._forward()
	await _record_cast("slap",22,51,Rect2i(291,110,435,294))
	director._forward()
	if not _check(cast._supper.receipt and cast.actors[RUNNER].event=="stand_paid","slip stays on lid"):return false
	director._previous()
	if not _check(not cast._supper.receipt and cast.actors[RUNNER].event=="slip","rewind returns receipt to hand"):return false
	return true

func _review_and_rent() -> bool:
	_open_page("six",3)
	if not _check(cast.actors.keys()==[CHIEF] and director.get_node("Stage/View/Office").display=="anonymous","six lines, no identities"):return false
	await _record_cast("six",19,52,Rect2i(84,72,765,330))
	_open_page("six",6)
	await _record_cast("glasses",20,49,Rect2i(138,72,744,330))
	_open_page("six",8)
	await _record_cast("sign",26,60,Rect2i(624,72,528,330))
	if not _check(cast._supper._ink.strokes==6,"complete signature"):return false
	director._previous()
	if not _check(cast._supper._ink==null and director.get_node("Stage/View/Office").paper=="","reverse clears signature"):return false
	for keep in [true,false]:
		_open_page("rent",0)
		if keep:await _record_cast("span",16,50,Rect2i(0,80,408,324))
		director._forward()
		if keep:await _record_cast("height",14,49,Rect2i(0,80,408,324))
		director._forward()
		if keep:
			await _record_cast("tape",53,79,Rect2i(0,80,408,324))
			if not _check(not cast.actors[VENDOR].is_processing() and cast.actors[VENDOR].track.index==19,"knees stay bent while choosing"):return false
		director._select(1 if keep else 0)
		if not _check(not cast.actors.has(VENDOR) and director.flow.state.id==("cargo" if keep else "sublet"),"no tape on the roof"):return false
	return true

func _corner() -> bool:
	_open_page("close",3)
	if not _check(cast.actors.keys()==[RUNNER],"prior visitor checks the refund"):return false
	for i in 3:director._forward()
	if not _check(cast.actors.keys()==[RIDER],"different last diner"):return false
	director._forward()
	if not _check(cast.actors[RIDER].track.name=="sit_right","sit before moving"):return false
	await _record_cast("seat",39,112,Rect2i(0,78,735,327))
	director._forward()
	director._forward()
	if not await _reload():return false
	if not _check(director.entrance.wedged and director.entrance.arrival and not director.entrance.second,"first bus restored"):return false
	await _frames(15)
	director._previous()
	director._previous()
	if not _check(cast.actors[RIDER].position.x==103 and not cast.actors[RIDER].is_processing(),"rewind stays seated"):return false
	director._forward()
	director._forward()
	await _record_cast("bite",28,95,Rect2i(0,78,750,327))
	director._forward()
	director._forward()
	if not _check(director.map_actors.Cook.visible and director.entrance.second and cast.actors.keys()==[RIDER],"two people at the same table"):return false
	director._forward()
	director._forward()
	await _record_cast("stay",17,76,Rect2i(0,78,735,327))
	director._forward()
	await _record_cast("depart",24,69,Rect2i(0,72,861,330))
	if not _check(not cast.actors[RIDER].visible and director.entrance.washed,"boarded, no diner left"):return false
	director._forward()
	director._previous()
	if not _check(not cast.actors[RIDER].visible,"rewind does not put him back in the door"):return false
	director._forward()
	director._forward()
	return _check(cast.actors.is_empty() and not director.entrance.lit,"empty restaurant at lights out")

func _record_cast(tag: String, at: int, count: int, rect: Rect2i) -> void:
	_step = 0
	_take = tag
	_crop = rect
	var good := true
	var inward := false
	var carried := false
	for i in count:
		await get_tree().process_frame
		match tag:
			"pass":
				var t = cast.actors[MATE].track
				var hand: bool = t.name=="leavepass_right" and t.index<t.clip.release
				good = good and hand==(cast._supper._tag.self_modulate.a==0)
			"pick":
				var walking: bool = cast.actors[RUNNER]._walking
				good = good and walking==cast._supper._on_shelf
				carried = carried or not walking
			"bite":
				var t = cast.actors[RIDER].track
				if i>0:good = good and director.entrance.sticks_down==(t.index>=t.clip.release)
			"seat":
				var x: float = cast.actors[RIDER].position.x
				if director.entrance.inward:
					inward = true
					good = good and x<94
		if i+1==at:await _capture(tag)
	_take = ""
	if tag=="seat":good = good and inward and not director.entrance.inward and cast.actors[RIDER].position.x==103
	if tag=="pick":good = good and carried
	_check(good,"contacts and stage "+tag)
