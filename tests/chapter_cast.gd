extends "res://tests/diners.gd"

# All casting is local to this rehearsal. Nothing is added to a live chapter,
# contact list, order rotation, localisation catalogue or player save.
const Office = preload("res://tests/cast_office.gd")
const StageCast = preload("res://counter/chapter_cast.gd")
const Device = preload("res://home/device.gd")
const SHORT := "apprentice_short"
const TALL := "apprentice_tall"
const CAST := [SHORT,"wei",TALL]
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
	if not _check_models() or not _acting():return
	if not await _pair():return
	if not await _office():return
	var edition: Dictionary = GameState.story.edition
	var original: Array = edition.guests
	edition.guests = original.duplicate(true)
	for i in 3:
		var spec: Dictionary = edition.guests[int(edition.rosters[0][i])]
		spec.id = CAST[i]
		spec.name = ["小个徒弟","魏师傅","高个徒弟"][i]
		spec.dish = ["grilled_fish","noodle_soup","pan_tofu"][i]
		spec.first = ["够了。","手验过啦。","我那份推了。你呢？"][i]
	await _open(0)
	if not await _until(func():return daily.seated==3,"two apprentices and master seated"):return
	await _frames(70)
	if not await _table():return
	if not await _service():return
	edition.guests = original
	if not _check(_visited.size()==3 and _visited.has_all(CAST),"three independent visits"):return
	if not await _preview():return
	print("CHAPTER_CAST_PASS ",_assertions," checks ",_visited)
	_exit(0)

# Drive the preview through its own pages, choices and caption code.
func _preview() -> bool:
	GameState.saving_enabled = false
	get_tree().change_scene_to_file("res://counter/mainline.tscn")
	await get_tree().scene_changed
	await _frames(3)
	var director = get_tree().current_scene
	var flow = director.flow
	var cast = director.get_node("Stage/ChapterCast")
	for id in StageCast.directions:
		if not _check(flow.book.has(id) and StageCast.aligned(flow.book[id].lines,StageCast.directions[id]),"chapter cues "+id):return false
	for stop in [
		["boxes",0,SHORT,"fish"],["boxes",1,TALL,"box"],["boxes",3,TALL,"wrist"],
		["eleven",2,TALL,"menu"],["eleven",4,"wei","seal"],["eleven",5,"wei","seal","read"],
		["leaflet",1,"wei","tease"],["partner",3,"wei","two"],["partner",6,"wei","two","checked"],
		["oldbill",0,"wei","bargain"],["home",0,"han","call"],["call",1,"han","call"],
		["terms",2,"han","call"],["blanket",2,"han","roll"],["report",4,"han","weigh"],
		["agent",2,"han","review"],["sign",1,"han","weigh"],["after_a",2,"wei","tease"],
		["qiu",0,"",""],["hole",2,"",""],["seven",0,"han","desk"],["blanket",1,"han","desk"]]:
		flow.state.flags.clear()
		if stop.size()>4:flow.state.flags[stop[4]] = true
		flow._enter(stop[0])
		flow.state.line = stop[1]
		director._show_scene()
		var film: String = {"page-eleven-4":"seal","page-boxes-3":"screen","page-agent-2":"push"}.get("page-%s-%d"%[stop[0],stop[1]],"")
		if not film.is_empty():_start_take(film)
		var beat := int({"roll":13,"review":21,"seal":29,"two":23,"menu":25,"wrist":29,"fish":21}.get(stop[3],11))
		await _frames(beat)
		var label := "page-%s-%d" % [stop[0],stop[1]]
		if stop[2]=="":
			if not _check(cast.actors.is_empty(),label+" no cameo"):return false
			continue
		if not _check(cast.actors.has(stop[2]) and cast.actors[stop[2]].diner_art.track.name==stop[3]+"_right",label+" "+stop[3]):return false
		if stop[3]=="seal" and not _check(cast.actors[SHORT].diner_art.track.name=="reach_right",label+" paired reaction"):return false
		await _capture(label)
		if not film.is_empty():
			await _frames(69-beat)
			_take = ""
			if film=="push" and not _check(cast._screen==206,"screen slides clear of the hand"):return false
	return _check(not GameState.saving_enabled,"preview did not enable saving")

# Check the two shots independently of the chapter cursor.
# Use the imported frames and the actor transforms (one apprentice faces left).
func _sample(actor: Node2D, target: Rect2i, ink: String) -> Array[Vector2i]:
	var art: Art = actor.diner_art
	var frame := art._sheet.get_image().get_region(art.track.region())
	var points: Array[Vector2i] = []
	for x in range(target.position.x,target.end.x):
		for y in range(target.position.y,target.end.y):
			var local := actor.transform.affine_inverse()*Vector2(x+0.5,y+0.5)-art._offset
			var at := Vector2i(local.floor())
			if not Rect2i(Vector2i.ZERO,frame.get_size()).has_point(at):continue
			var color := frame.get_pixelv(at)
			if color.a>0 and (ink.is_empty() or color.to_html(false)==ink):points.append(Vector2i(x,y))
	return points

func _pair() -> bool:
	var cast := StageCast.new()
	cast.hide()
	add_child(cast)
	var prop := Node2D.new()
	cast.add_child(prop)
	var cues: Array = StageCast.directions.eleven
	if not _check(not StageCast.aligned([""],cues),"reject edited page without updated directions"):return false
	cast.present(cues[5],prop)
	await _frames(29)
	var area := Rect2i(204,111,15,9)
	var seal := _sample(cast.actors.wei,area,"ffcd2d")
	var fingers := _sample(cast.actors[SHORT],area,"")
	var distance := 100.0
	for a in seal:
		for b in fingers:distance = minf(distance,Vector2(a).distance_to(b))
	if not _check(distance<=2.0,"fingertip at yellow seal %.1f px"%distance):return false
	cast.present(StageCast.directions.boxes[3],prop)
	await _frames(29)
	var screen := _sample(cast.actors[TALL],Rect2i(46,109,20,18),"74eee0")
	if not _check(screen.size()>=4 and cast.actors[TALL].get_index()>cast.actors[SHORT].get_index(),"wrist display visible between heads"):return false
	cast.present({},prop)
	if not _check(cast.actors.is_empty(),"clear cast when camera changes"):return false
	cast.queue_free()
	return true

func _acting() -> bool:
	for id in ["han"]+CAST:
		var art := Art.new(id,"desk" if id=="han" else "side")
		if not _check(not art.perform("walk_left") and not art.perform("eat"),id+" denies service clips"):return false
		for group in ["speaker","listener","gestures"]:
			var entries: Dictionary = Art.Expressions.catalog[id][group]
			for label in entries:
				var event: String = entries[label]
				var who := {id:label}
				var row := {"expressions":who}
				if group=="gestures":
					if not _check(art.perform(label),id+" "+label):return false
				else:
					art.line_started(row,group!="speaker")
					if not _check(art._pending.is_empty(),id+" wrong speaker "+label):return false
					art.line_started(row,group=="speaker")
				if not _check(art._pending==event,id+" selects "+event):return false
				var name: String = art.track.view.events[event]
				var pose: String = art.track.view.clips[name].pose
				if not _check(art._perform(pose,0.0) and art.track.name==name,id+" plays "+event):return false
				art._perform(pose,art.track.period/1000.0+0.01)
				if not _check(art._pending.is_empty(),event+" releases once"):return false
	return true

func _office() -> bool:
	var layer := CanvasLayer.new()
	layer.layer = 40
	add_child(layer)
	var office := Office.new()
	office.scale = Vector2(4,4)
	layer.add_child(office)
	var han := Room.ActorScene.instantiate() as Room.Person
	han.setup("han",{"id":"han"},Vector2(129,50),false,"desk")
	office.add_child(han)
	var screen := Device.new()
	layer.add_child(screen)
	screen.build()
	var directory: Dictionary = GameState.story.edition.directory
	if not _check(not directory.has("han"),"no historical contact overwritten"):return false
	directory.han = {"role":"han"}
	var badge := ColorRect.new()
	badge.color = Color("152438")
	badge.position = Vector2(63,87)
	badge.size = Vector2(60,60)
	badge.scale = Vector2(3,3)
	layer.add_child(badge)
	screen._face(badge,"han",4,4,"han")
	directory.erase("han")
	var face := badge.get_child(0).get_child(0) as Room.Person
	await _frames(10)
	if not _check(face.diner_art.track.name=="call_right" and han.diner_art.track.name=="desk_right","terminal and chair"):return false
	await _capture("terminal")
	badge.hide()
	_start_take("office")
	han.diner_art.perform("滑椅")
	var motion := create_tween().set_trans(Tween.TRANS_SINE)
	motion.tween_method(func(x: float):
		han.position.x = roundf(x)
		office.chair_x = roundi(x)
		office.queue_redraw(),129.0,113.0,0.80)
	await _frames(14)
	if not _check(han.diner_art.track.name=="roll_right" and han.position.x==office.chair_x,"chair and actor travel together"):return false
	await _frames(16)
	han.diner_art.perform("递橘子")
	await _frames(28)
	if not _check(han.diner_art.track.name=="offer_right" and han.diner_art.track.index==6,"offer pauses without handoff"):return false
	await _capture("orange")
	await _frames(49)
	if not _check(han.diner_art.track.name=="desk_right","orange cleared"):return false
	han.diner_art.perform("指屏")
	await _frames(19)
	await _capture("review")
	await _frames(28)
	_take = ""
	layer.queue_free()
	await _frames(2)
	return true

func _table() -> bool:
	var keys: Array = daily.shift.people
	var actors: Array = []
	for i in 3:
		actors.append(daily.cast[keys[i]])
		if not _check(actors[i].profile.id==CAST[i],CAST[i]+" seated"):return false
	await _capture("table")
	# Use actual caption signals, with optional per-character directions.
	daily._scene = keys[1]
	daily.captions.play([{"id":keys[1],"speaker":actors[1].profile.name,"pitch":actors[1].profile.pitch,
		"tone":0,"event":"","text":"我姓魏。",
		"expressions":{"wei":"揶揄","apprentice_tall":"躲闪","apprentice_short":"纳闷"}}])
	await _frames(12)
	for i in 3:
		if not _check(actors[i].diner_art.track.name==["puzzled_right","tease_right","duck_right"][i],"speaker/listener "+CAST[i]):return false
	await _capture("exchange")
	await _read()
	daily.heard.erase(keys[1])
	await _frames(5)
	_start_take("table")
	for beat in [["咬鱼尾","亮封条","挡脸"],["咬鱼尾","比二","挡脸"]]:
		for i in 3:
			if not _check(actors[i].diner_art.perform(beat[i]),CAST[i]+beat[i]):return false
		await _frames(24)
		await _capture("seal" if beat[1]=="亮封条" else "fish")
		await _frames(45)
	_take = ""
	for i in 3:
		if not _check(actors[i].diner_art.track.name=="wait_right",CAST[i]+" props cleared"):return false
	return true

func _start_take(take: String) -> void:
	_take = take
	_step = 0

func _film() -> void:
	if _take.is_empty():return
	var rect := Rect2i(316,132,548,420) if _take=="office" else Rect2i(279,216,600,324)
	if _take in ["seal","screen","push"]:
		rect = Rect2i({"seal":306,"screen":0,"push":260}[_take],66,540,336)
	var shot := get_viewport().get_texture().get_image().get_region(rect)
	if shot.save_png(_folder.path_join("%s-%03d.png"%[_take,_step]))!=OK:push_error(_take)
	_step += 1
