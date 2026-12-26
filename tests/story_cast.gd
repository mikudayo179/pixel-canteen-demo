extends "res://tests/diners.gd"

# All casting is local to this rehearsal. Nothing is added to a live chapter,
# contact list, order rotation, localisation catalogue or player save.
const Cast = preload("res://counter/story_cast.gd")
const CAST := ["minato","mei","qiu"]
var _take := ""
var _step := 0

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://cast_%d.cfg" % Time.get_ticks_usec()
	GameState.checkpoint_path = _checkpoint_path
	GameState.start_edition()
	GameState.mark_story_event_seen("prologue")
	GameState.mark_story_event_seen("tuesday_end")
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg=="--en":GameState.set_language("en")
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
		if arg.begins_with("--steps="):_folder = arg.trim_prefix("--steps=")
	if not _folder.is_empty():
		DirAccess.make_dir_recursive_absolute(_folder)
		RenderingServer.frame_post_draw.connect(_film)
		RenderingServer.frame_post_draw.connect(_record_frame)
	if not _check_models():return
	var edition: Dictionary = GameState.story.edition
	var original: Array = edition.guests
	edition.guests = original.duplicate(true)
	for i in 3:
		var spec: Dictionary = edition.guests[int(edition.rosters[0][i])]
		spec.id = CAST[i]
		spec.name = ["许平","梅姐","邱文海"][i]
		spec.dish = ["grilled_fish","noodle_soup","pan_tofu"][i]
		spec.first = ["来一份。","干拌。","分开算。"][i]
	await _open(0)
	if not await _until(func():return daily.seated==3,"three seated guests"):return
	await _frames(70)
	if not await _service():return
	edition.guests = original
	if not _check(_visited.size()==3 and _visited.has_all(CAST),"three independent visits"):return
	if not await _preview():return
	print("STORY_CAST_PASS ",_assertions," checks ",_visited)
	_exit(0)

# Read both sides of optional lines. Also run every authored marker against
# the real director, including beats intentionally left empty after a departure.
func _preview() -> bool:
	GameState.saving_enabled = false
	get_tree().change_scene_to_file("res://counter/mainline.tscn")
	await get_tree().scene_changed
	await _frames(3)
	var director = get_tree().current_scene
	var flow = director.flow
	var cast = director.get_node("Stage/StoryCast")
	var sheets: Dictionary = Cast.book.pages
	var editor = Cast.Actor.new("mei")
	editor.play({"gestures":{"mei":"停筷"}},Vector2.ZERO,"desk",false)
	var safe: bool = editor.event=="fold"
	editor.play({"voice":"mei","expressions":{"mei":"追问"}},Vector2.ZERO,"stand",false)
	safe = safe and editor.event=="stand_press"
	editor.play({"expressions":{"mei":"追问"}},Vector2.ZERO,"stand",false)
	safe = safe and editor.event=="idle"
	editor.free()
	if not _check(safe,"speech, listener and support fallbacks"):return false
	var visited := {}
	var checks := 0
	for page in sheets:
		var sheet: Array = sheets[page]
		var lines: Array = flow.book[page].lines
		if not _check(Cast.aligned(lines,sheet),"raw sheet "+page):return false
		var drift := lines.duplicate()
		drift.push_front("新增的台词")
		if not _check(not Cast.aligned(drift,sheet),"safe edit "+page):return false
		var flags := {}
		for text in lines:
			if text.begins_with("?"):flags[text.get_slice("|",0).substr(1).trim_prefix("!")] = true
		for choice in ([{},flags] if not flags.is_empty() else [{}]):
			flow.state.flags = choice.duplicate()
			flow._enter(page)
			var cursor := 0
			for raw in lines.size():
				var line: String = lines[raw]
				if line.begins_with("?") and not flow.matches(line.get_slice("|",0).substr(1)):continue
				flow.state.line = cursor
				cursor += 1
				director._show_scene()
				var row = sheet[raw]
				var tag := "%s-%d"%[page,raw]
				if row==null:
					if not _check(cast.actors.is_empty(),tag+" clear"):return false
					continue
				visited[tag] = true
				var ids: Array = Cast.book.layouts[row.stage].keys()
				if not _check(cast.actors.size()==ids.size() and cast.actors.has_all(ids),tag+" identities"):return false
				for id in ids:
					if id=="saeki":
						if not _check(cast.actors[id].owner_art!=null,"existing father"):return false
						continue
					var actor = cast.actors[id]
					var words: Dictionary = Art.Expressions.catalog[id]
					for field in ["gestures","expressions"]:
						var label := Art.Expressions.cue(row,field,id)
						if label=="":continue
						var group := "gestures" if field=="gestures" else ("speaker" if row.get("voice")==id else "listener")
						var event: String = words[group].get(label,"")
						if field=="expressions" and actor.track.view.events.has(actor.pose+"_"+event):event = actor.pose+"_"+event
						if not _check(event!="" and event==actor.event,tag+" "+id+" "+label):return false
						var clip: Dictionary = actor.track.view.clips[actor.track.view.events[event]]
						if not _check(clip.get("pose","stand")==actor.pose,tag+" support "+event):return false
						checks += 1
			await _frames(1)
	for page in ["confide","reply","father","tickets","safe_msg","meal","sell"]:
		flow._enter(page)
		director._show_scene()
		if not _check(cast.actors.is_empty(),page+" no cameo"):return false
	# The freight tag remains at the elevator during his short absence.
	flow._enter("roof")
	flow.state.line = 1
	director._show_scene()
	if not _check(cast.actors.is_empty(),"roof clear during absence"):return false
	print("STORY_DIRECTIONS_PASS ",sheets.size()," scenes ",visited.size()," rows ",checks," cues")
	for stop in [
		["fish",1,"ahe","call",19],["heads",5,"luwen_child","wave",39,"wave"],
		["first",0,"minato_child","hook",7],["first",1,"ahe","horn",28,"horn"],
		["first",5,"ahe","snatch",18,"taro"],["dumpling",0,"minato","release",15,"strap"],
		["name",2,"minato","haul",55],["name",3,"minato","haul_firm",13],
		["distant",2,"minato","haul_walk",16,"away"],
		["dumpling",7,"minato","decline",13],["delivery",1,"minato","stand_probe",11],
		["ten",3,"minato","laugh",19,"laugh"],["child",2,"minato","ease",14],
		["shoes",2,"mei","stand_press",12],["ladder",1,"minato","stand_waitword",10],
		["page",4,"mei","note",21,"note"],["call",1,"mei","desk_press",11],
		["qiu",1,"qiu","square",16,"boxes"],["qiu",3,"qiu","slide",15],
		["water",2,"minato","rinse",16,"dish"],["plate",1,"minato","carry",17],
		["return_plate",4,"minato","pass",15],["noodle",7,"mei","halt",15],
		["limit",4,"mei","ready",15],["shoe",1,"mei","clasp",18],
		["sunday",1,"qiu","split",18,"seeds"],["sunday",4,"qiu","gather",18],
		["depot",2,"mei","stand_press",11],["cinema",6,"minato","stand_decline",12],
		["bridge",10,"minato","stand_recognise",12],["tang",7,"minato","peel",15],["handoff",2,"qiu","stand_reserve",12]]:
		flow.state.flags.clear()
		flow._enter(stop[0])
		flow.state.line = stop[1]
		director._show_scene()
		if stop[0]=="first" and stop[1]==5 and not _one_taro(cast.actors):return false
		if stop.size()==6:
			_take = stop[5]
			_step = 0
		await _frames(stop[4])
		var tag := "%s-%d"%[stop[0],stop[1]]
		if not _check(cast.actors.has(stop[2]) and cast.actors[stop[2]].track.name==stop[3]+"_right",tag+" "+stop[3]):return false
		await _capture(tag)
		if stop.size()==6:
			await _frames(65-stop[4])
			_take = ""
		if stop[0]=="distant":
			if not _check(cast.actors.minato.position.x==406,"carrier cleared the door"):return false
			director._previous()
			if not _check(cast.actors.minato.event=="haul_withhold","previous keeps straps"):return false
		if stop[0]=="page":
			director._previous()
			if not _check(cast.actors.mei.event=="desk_dictate","previous restores seated speech"):return false
			director._forward()
			if not _check(cast.actors.mei.event=="note","repeat note"):return false
			cast.show_line(flow,director.get_node("Stage/Prop"),true)
			if not _check(cast.actors.mei.event=="fold","detail does not repeat gesture"):return false
	return _check(not GameState.saving_enabled,"no writes from preview")

# Inspect the dark-edged, three-pixel taro in the imported textures. The
# children animate independently. Every change of grip must have one owner.
func _one_taro(actors: Dictionary) -> bool:
	var times := {0:0}
	var previous := Vector2(-1,-1)
	for id in ["luwen_child","ahe"]:
		var actor = actors[id]
		var view: Dictionary = actor.track.view
		var clip: Dictionary = actor.track.clip
		var image: Image = actor._sheet.get_image()
		var light := Color("a7beb6" if id=="luwen_child" else "f2dfae")
		var shade := Color("516974" if id=="luwen_child" else "7b9ea0")
		var ms := 0
		for i in clip.cells.size():
			var cell := int(clip.cells[i])
			var offset := Vector2i(cell%int(view.columns)*80,floori(float(cell)/view.columns)*92)
			var piece := Vector2(-1,-1)
			for x in range(54,76):
				for y in range(50,70):
					var at := offset+Vector2i(x,y)
					if image.get_pixelv(at)!=light or image.get_pixelv(at+Vector2i.DOWN)!=shade:continue
					if image.get_pixelv(at+Vector2i.LEFT)!=light or image.get_pixelv(at+Vector2i.RIGHT)!=light:continue
					piece = actor.transform*Vector2(x-40,y-6)
			if piece.x>=0:
				if previous.x>=0 and not _check(piece.distance_to(previous)<=6,"continuous handoff"):return false
				previous = piece
				times[ms] = times.get(ms,0)+1
				var end := ms+int(clip.ms[i])
				times[end] = times.get(end,0)-1
			ms += int(clip.ms[i])
	var boundaries := times.keys()
	boundaries.sort()
	var count := 0
	for t in boundaries:
		count += times[t]
		if not _check(count==(0 if t==boundaries.back() else 1),"one taro at %d ms"%t):return false
	return _check(boundaries.back()>1000,"whole exchange")

func _film() -> void:
	if _take.is_empty():return
	var x := int({"note":164,"taro":46,"wave":28,"away":196,"horn":36,"seeds":92}.get(_take,46))
	var shot := get_viewport().get_texture().get_image().get_region(Rect2i(x*3,66,564,336))
	if shot.save_png(_folder.path_join("%s-%03d.png"%[_take,_step]))!=OK:push_error(_take)
	_step += 1
