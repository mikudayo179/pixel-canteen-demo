extends "res://tests/diners.gd"

# Tests the actual chapter director and saves. Only the service test swaps
# guest definitions, in memory and for one shift at a time.
const Cast = preload("res://counter/story_cast.gd")
const Main = preload("res://counter/mainline.gd")
const FANS := ["fan_four","fan_box","fan_roll","fan_cap"]
const MATE := "wei_partner"
var director: Main
var cast: Cast
var _take := ""
var _step := 0
var _crop := Rect2i(0,156,846,342)

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://night_cast_%d.cfg" % Time.get_ticks_usec()
	GameState.checkpoint_path = _checkpoint_path
	GameState.start_edition()
	GameState.set_language("zh")
	var swap := false
	for arg in OS.get_cmdline_user_args():
		if arg=="--en":GameState.set_language("en")
		if arg=="--swap":swap = true
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
		if arg.begins_with("--steps="):_folder = arg.trim_prefix("--steps=")
	if not _folder.is_empty():
		DirAccess.make_dir_recursive_absolute(_folder)
		RenderingServer.frame_post_draw.connect(_film)
		RenderingServer.frame_post_draw.connect(_record_frame)
	if not _check_models() or not _faces() or not _contact():return
	if not await _chapter():return
	if not await _meals(swap):return
	print("NIGHT_CAST_PASS ",_assertions," checks ",_visited)
	_exit(0)

func _faces() -> bool:
	for id in FANS+[MATE]:
		var actor := Cast.Actor.new(id)
		var book: Dictionary = Art.Expressions.catalog[id]
		for group in ["speaker","listener","gestures"]:
			for label in book[group]:
				var event: String = book[group][label]
				var row := {"voice":id if group=="speaker" else ""}
				row["gestures" if group=="gestures" else "expressions"] = {id:label}
				for pose in ["seat","stand"]:
					actor.play(row,Vector2.ZERO,pose,false)
					var target := event
					if group=="gestures":
						if actor.track.view.clips[actor.track.view.events[event]].pose!=pose:
							target = Cast.Actor.REST[pose]
					elif pose=="stand":target = "stand_"+event
					if not _check(actor.event==target and actor.track.name==actor.track.view.events[target],id+" "+pose+" "+label):return false
		actor.free()
	return true

# Check the imported cells in world coordinates. A mirrored actor maps a
# one-pixel contact to the opposite edge of the same logical pixel.
func _contact() -> bool:
	for id in ["fan_four","fan_box",MATE]:
		var actor := Cast.Actor.new(id)
		var tex := actor._sheet.get_image()
		var track := actor.track
		var offset := Vector2i(actor._offset)
		if id!=MATE:
			var mark: Array = Cast.book.layouts.matchday[id]
			var event := "borrow" if id=="fan_four" else "steal"
			track.select(event)
			var reached := false
			for n in track.clip.cells.size():
				track.index = n
				var frame := tex.get_region(track.region())
				var x: int = (141-mark[0]) if id=="fan_four" else (mark[0]-127-1)
				for dx in range(-1,2):
					for dy in range(-1,2):
						var pt := Vector2i(x+dx,115+dy-mark[1])-offset
						if frame.get_pixelv(pt).to_html(false)=="f5d19a":reached = true
			if not _check(reached,id+" reaches the neighbouring bowl"):return false
		else:
			for event in ["spoon","question","hang","explainbill","murmur","returnspoon"]:
				track.select(event)
				var ok := true
				for n in track.clip.cells.size():
					track.index = n
					var frame := tex.get_region(track.region())
					var metal := 0
					for x in range(19,39):
						for y in range(14,42):
							if frame.get_pixelv(Vector2i(x,y)-offset).to_html(false)=="b5d1bf":metal += 1
					ok = ok and (metal>=5)==(n<int(track.clip.get("release",track.clip.cells.size())))
				if not _check(ok,"spoon visible until release "+event):return false
		actor.free()
	return true

func _meals(swap: bool) -> bool:
	var edition: Dictionary = GameState.story.edition
	var original: Array = edition.guests
	for definition in original:
		if not _check(definition.id not in FANS+[MATE],"no automatic visit"):return false
	var titles := {"fan_four":"老四","fan_box":"熟客","fan_roll":"卷袖","fan_cap":"针织帽",MATE:"老搭档"}
	for visitors in [["fan_four","fan_box","fan_roll"],["fan_cap",MATE]]:
		edition.guests = original.duplicate(true)
		for i in visitors.size():
			var spec: Dictionary = edition.guests[int(edition.rosters[0][i])]
			spec.id = visitors[i]
			spec.name = titles[spec.id]
			spec.dish = "noodle_soup" if (i%2==1)!=swap else "grilled_fish"
		await _open(0)
		var ok := await _service()
		edition.guests = original
		if not ok:return false
	return _check(_visited.has_all(FANS+[MATE]),"five identities tested through Person")

func _back_in_scene() -> void:
	await get_tree().scene_changed
	await _frames(3)
	director = get_tree().current_scene as Main
	if director:cast = director.get_node("Stage/StoryCast")

func _reload() -> bool:
	if not _check(director._save(),"write separate checkpoint"):return false
	if not _check(GameState.load_checkpoint()=="daytime","read chapter checkpoint"):return false
	GameState.enter_stage()
	await _back_in_scene()
	return _check(director!=null and not director.preview,"restored actor stage")

func _open_page(page: String, line: int) -> void:
	director.flow._enter(page)
	director.flow.state.line = line
	director._show_scene()

func _has_group() -> bool:
	return cast.actors.has_all(FANS)

func _chapter() -> bool:
	GameState.advance_day()
	GameState.minute = 650
	GameState.story.morning_home = false
	GameState.story.run.tasks.serial = GameState.story.tuesday.quest.duplicate()
	for event in ["prologue","bar_handover","SC-1-02","tuesday_end","serial_unlocked","serial_entered","serial_met"]:
		GameState.mark_story_event_seen(event)
	GameState.saving_enabled = true
	GameState.story.run.mainline_open = true
	GameState.enter_stage()
	await _back_in_scene()
	if not _check(director!=null and not director.preview,"main save in chapter"):return false
	var money := GameState.money
	var stock := GameState.inventory.duplicate()
	var clock := GameState.minute
	for page in ["boxes","partner","oldbill","uniform","football","ribs","together"]:
		var sheet: Array = Cast.book.pages[page]
		var raw: Array = director.flow.book[page].lines
		if not _check(Cast.aligned(raw,sheet),page+" matches unfiltered lines"):return false
		var changed := raw.duplicate()
		changed.push_front("新句")
		if not _check(not Cast.aligned(changed,sheet),page+" rejects drift"):return false
	if not await _table():return false
	if not await _partners():return false
	for lent in [true,false]:
		if not await _branch(lent):return false
	return _check(money==GameState.money and stock==GameState.inventory and clock==GameState.minute,"no charge, time or stock changes")

func _table() -> bool:
	_open_page("boxes",3)
	if not _check(_has_group() and cast.get_node("../ChapterCast").actors.size()==2,"neighbours already eating beside apprentices"):return false
	director._forward()
	if not _check(_has_group() and cast.actors.size()==4 and cast.get_node("../ChapterCast").actors.size()==2,"apprentices hear the four fans"):return false
	await _take_shot("watch",25,62)
	_open_page("boxes",8)
	if not _check(_has_group() and cast.actors.has("saeki"),"owner at next table"):return false
	await _take_shot("steal",21,54)
	for first in [1,0]:
		_open_page("boxes",8)
		director._inspect(first)
		if not _check(cast._night.projecting==(first==1) and cast._night._third_box==(first==0),"independent objects"):return false
		if first==1:
			if not _check(cast.actors.fan_four.event=="liftpair","only projector causes signal"):return false
			for id in ["fan_box","fan_roll","fan_cap"]:
				if not _check(cast.actors[id].event=="follow",id+" turns to Lao Si"):return false
			await _take_shot("signal",19,54)
			if not await _reload():return false
			if not _check(director.flow.state.seen==[1] and cast._night.projecting and _has_group(),"projector restored"):return false
		director._inspect(1-first)
		if not _check(cast._night.projecting and cast._night._third_box,"both objects, either order"):return false
		director._previous()
		if not _check(cast._night.projecting==(first==1),"rewind prop"):return false
		director._previous()
		if not _check(not cast._night.projecting and not cast._night._third_box and cast.actors.fan_box.event=="steal","restore gesture"):return false
	return true

func _partners() -> bool:
	for checked in [true,false]:
		director.flow.state.flags = {"checked":true} if checked else {}
		_open_page("partner",0)
		director.flow.state.line = director.flow.lines.size()-2
		director._show_scene()
		if not _check(cast.actors[MATE].event=="peer","old friend enters once"):return false
		if checked:await _take_shot("peer",17,55)
		director._forward()
		if not _check(cast.actors[MATE]._walking and cast.actors[MATE].position.x==54,"partner leaves door on foot"):return false
		if not await _until(func():return not cast.actors[MATE]._walking,"partner reaches seat"):return false
		if not _check(cast.actors[MATE].track.name=="sit_right" and cast.get_node("../ChapterCast").actors.has("wei"),"sit next to Wei"):return false
		if checked:await _take_shot("pair",40,86)
		director._forward()
		if not _check(director.flow.state.id=="oldbill","same old friend"):return false
		for i in 7:
			var partner = cast.actors[MATE]
			if not _check(partner._hold and partner.track.name in ["spoon_right","question_right","hang_right","explainbill_right","murmur_right"],"one held spoon "+str(i)):return false
			if checked:
				if i==0:await _take_shot("scoop",30,48)
				else:await _frames(44)
				if not _check(not partner.is_processing(),"no reset while reading"):return false
			director._forward()
		if checked:await _take_shot("return",32,78)
		else:await _frames(70)
		if not _check(cast._night.spoon_down,"returned spoon stays on table"):return false
		director._forward()
		if not _check(cast._night.spoon_down and cast.actors[MATE].event=="sharepay","empty hands"):return false
		director._previous()
		if not _check(not cast._night.spoon_down and cast.actors[MATE].event=="returnspoon","rewind handoff"):return false
		_open_page("curtain",6)
		if not _check(cast.actors.is_empty(),"mention of Lao Si is not a visit"):return false
	return true

func _branch(lent: bool) -> bool:
	director.flow.state.flags.clear()
	_open_page("lend",1)
	director._select(0 if lent else 1)
	if lent:
		if not _check(director.flow.state.id=="uniform" and cast.actors.is_empty(),"no fans during inspection"):return false
		director._forward()
		if not _check(cast.actors.keys()==["fan_box"] and cast.actors.fan_box.event=="knock","only tin carrier"):return false
		await _take_shot("knock",20,52)
		director._forward()
		if not _check(cast.actors.fan_box.track.name=="sit_right","settles before speaking"):return false
		await _take_shot("last",41,73)
		while not director.flow.at_last_line():director._forward()
	else:
		if not _check(director.flow.state.id=="football" and _has_group() and cast.actors.fan_four.event=="borrow","Lao Si reaches across"):return false
		await _take_shot("borrow",22,57)
		director._forward()
		if not _check(_has_group() and cast.get_node("../ChapterCast").actors.has("wei"),"neighbours stay while Wei listens"):return false
	if not _check(director._interlude(),"choose next day before ribs"):return false
	director._select(0)
	if not _check(director.flow.state.id=="ribs" and cast.actors.keys()==[MATE],"one person collects the meals"):return false
	for i in 5:
		director._forward()
		if i==2 and lent:await _take_shot("dish",18,57)
	director._inspect(0)
	if not _check(cast._night.packed==0 and director.flow.state.seen.is_empty(),"wrong choice cannot add a box"):return false
	director._inspect(2)
	director._inspect(0)
	if not _check(cast._night.packed==2 and cast.actors[MATE].event=="idle","two on counter"):return false
	if lent:
		if not await _reload():return false
		if not _check(cast._night.packed==2 and director.flow.state.seen==[0,1] and director.flow.matches("lent"),"two boxes and choice restored"):return false
	director._inspect(1)
	if not _check(cast._night.packed==3 and cast.actors[MATE].event=="packthree","three correct boxes, transferred once"):return false
	if lent:
		await _take_shot("pack",46,72)
		if not _check(cast.actors[MATE].track.name=="packthree_right" and not cast.actors[MATE].is_processing(),"hold all boxes on pause"):return false
	director._previous()
	if not _check(cast._night.packed==2 and cast.actors[MATE].event=="idle","rewind stack"):return false
	director._inspect(1)
	director._forward()
	if lent:
		if not _check(director.flow.state.id=="projector" and cast.actors.is_empty() and director.bar.get_node("Owner").visible,"owner borrows projector alone"):return false
		await _frames(4)
		await _capture("alone")
	else:
		if not _check(director.flow.state.id=="together" and _has_group() and cast._night.projecting,"four return to replay"):return false
		await _take_shot("replay",21,57)
		director._forward()
		if not _check(cast.actors.fan_four.event=="borrow","correct chopsticks in replay"):return false
	while not director.flow.at_last_line():director._forward()
	if not _check(director._interlude(),"choose when to go home"):return false
	director._select(0)
	return _check(director.flow.state.id=="record" and cast.actors.is_empty() and cast._night.layout.is_empty(),"clear on next scene")

func _take_shot(tag: String, at: int, count: int) -> void:
	_step = 0
	_take = tag
	if tag in ["watch","steal","borrow","signal","replay"]:_crop = Rect2i(0,100,846,306)
	elif tag in ["pair","scoop","return","dish","pack","last"]:_crop = Rect2i(255,144,480,261)
	else:_crop = Rect2i(0,141,504,264)
	var stopped := false
	for i in count:
		await get_tree().process_frame
		if tag=="pair" and cast._night._tips==Vector2i(165,112):stopped = true
		if tag=="return":
			var track = cast.actors[MATE].track
			var in_hand: bool = track.name=="returnspoon_right" and track.index<track.clip.release
			if in_hand==cast._night.spoon_down:
				_check(false,"spoon must have exactly one owner at tick "+str(i))
				return
		if i+1==at:await _capture(tag)
	if tag=="pair":_check(stopped and cast._night._tips==Vector2i.ZERO,"offer stops at palm, then withdraws")
	_take = ""

func _film() -> void:
	if _take.is_empty():return
	var shot := get_viewport().get_texture().get_image().get_region(_crop)
	if shot.save_png(_folder.path_join("%s-%03d.png"%[_take,_step]))!=OK:push_error(_take)
	_step += 1
