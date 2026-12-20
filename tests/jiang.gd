extends "res://tests/saeki.gd"

const Jiang = preload("res://counter/jiang.gd")
const PersonScene = preload("res://counter/person.tscn")
# These numbers identify review frames in the current script only.
const SHOTS := {
	134:["outside",18],140:["arrival",7],142:["signal",16],143:["ceiling",24],
	145:["ask",11],155:["stow",27],166:["wrist",17],169:["readout",12],
	182:["sorry",15],186:["press",9],198:["surprise",9],202:["egg",12],
	209:["curious",12],215:["hesitate",14],218:["poke",13],222:["yolk",11],
	227:["laugh",14],229:["hot",11],236:["sip",16],245:["offline",16],
	257:["question",10],266:["pay",19],271:["pocket",12],286:["smile",14],
	289:["shake",13],293:["putaway",11],306:["fetch",33],309:["farewell",12],
	313:["smooth",11],314:["friday-ask",14],317:["online",17],320:["notifications",12]}
var _folder := ""
var _sequence := ""
var _counts := {}
var _seen := {}
var _cues := 0

func _run() -> void:
	if not _library():return
	if not _handoffs():return
	for hz: int in [30,60,120]:
		if not _approach(hz):return
	if "--expressions-only" in OS.get_cmdline_user_args():
		_exit(0)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--steps="):_folder = arg.trim_prefix("--steps=")
	if not _folder.is_empty():
		RenderingServer.frame_post_draw.connect(_record)
	await super()

func _library() -> bool:
	var person := PersonScene.instantiate()
	person.setup("amber",{"id":"someone","name":"江岚","appearance":"amber"},Vector2.ZERO,true)
	var separate: bool = person.jiang_art==null
	person.setup("mint",{"id":"jiang"},Vector2.ZERO,true)
	separate = separate and person.jiang_art!=null and person.lin_art==null
	person.free()
	if not _check(separate,"Jiang by ID only"):return false
	var total := 0
	var book: Dictionary = Jiang.Expressions.catalog.jiang
	for prefix: String in ["","stand_","rain_"]:
		var art := Jiang.new("side")
		var actor := {"standing":prefix!="","leaving":false,"speaking":false,"look":1}
		if prefix=="rain_":art.arrive()
		for group in book:
			actor.speaking = group=="speaker"
			for label in book[group]:
				var row := {"n":990,"expressions":{"jiang":label}}
				var tag: String = prefix+book[group][label]+"_right"
				var track := art.track
				art.caption(row,actor.speaking)
				art.update(actor,0.001,0.0,false,false)
				if not _check(track.name==tag and art.on_floor()==actor.standing,"pose "+tag):return false
				var visited := {}
				for step in ceili(track.period/10.0)+2:
					visited[track.cell] = true
					art.update(actor,0.01,0.0,false,false)
				if not _check(visited.size()==track.clip.cells.size() and track.index==(0 if track.clip.loop else visited.size()-1),"finish "+tag):return false
				art.caption(row,actor.speaking)
				art.update(actor,0.01,0.0,false,false)
				if not _check(track.index==0,"repeat "+tag):return false
				art.end_caption()
				total+=1
		actor.speaking = true
		for field in [null,{},{"lin":"关心"},{"jiang":"不存在"},{"jiang":"核对"},{"jiang":1},"询问"]:
			art.caption({"expressions":field},true)
			art.update(actor,0.02,0.0,false,false)
			if not _check(art.track.name=={"":"speak_right","stand_":"chat_right","rain_":"greet_right"}[prefix],"ordinary speech "+str(field)):return false
		art.caption({"expressions":{"jiang":"期待"}},true)
		art.update(actor,0.015,1.0,true,false)
		if not _check(art.track.name==("loaded_right" if prefix=="rain_" else "walk_right"),"movement takes priority"):return false
	print("JIANG_LIBRARY_PASS ",total," performances")
	return true

func _handoffs() -> bool:
	# Turn the page at every possible moment, before and after the prop
	# changes hands. Rendering must use the current cel until it advances.
	for cue: String in ["stow","fetch"]:
		var actor := {"standing":true,"leaving":false,"speaking":false,"look":0}
		var row := {"gestures":{"jiang":cue}}
		for tick in range(0,240,2):
			var art := Jiang.new("side")
			if cue=="stow":art.arrive()
			art.caption(row,false)
			art.update(actor,0.001+tick*0.01,0,false,false)
			var held: bool = art.track.clip.held[art.track.index]
			if art.parked()==held:return _check(false,"handoff during "+cue)
			art.end_caption()
			if art.parked()==held:return _check(false,"handoff at page turn "+cue)
			art.update(actor,0.01,0,false,false)
			if art.parked()!=(cue=="stow"):return _check(false,"handoff after "+cue)
	return _check(true,"240 page turns with one umbrella")

func _approach(hz: int) -> bool:
	for held in [false,true]:
		for sign_x: float in [-1.0,1.0]:
			var art := Jiang.new("side")
			if held:art.arrive()
			var track := art.track
			var visited := {}
			var distance := 0.0
			var aligned := true
			for tick in hz*2:
				var step := 85.0/hz if tick%17!=16 else 0.0
				art.update(null,1.0/hz,sign_x*step,true,false)
				distance+=step
				visited[track.cell] = true
				var drift := fposmod(distance*16.0/52.0-track.index+4.0,16.0)
				aligned = aligned and (drift<1.0001 or drift>15.9999)
			if not _check(aligned and visited.size()==16,"complete stride %d %s %s" % [hz,held,sign_x]):return false
	var person := PersonScene.instantiate()
	person.setup("amber",{"id":"jiang"},Vector2(56,90),true)
	var path := []
	var sit := {}
	var rise := {}
	var track: Jiang.Track = person.jiang_art.track
	person.move_to(134)
	for tick in hz*3:
		person._process(1.0/hz)
		if path.is_empty() or path.back()!=track.name:path.append(track.name)
		if track.name=="sit_right":sit[track.cell]=true
	person.standing = true
	person.jiang_art.rise()
	for tick in hz:
		if track.name=="rise_right":rise[track.cell]=true
		person._process(1.0/hz)
	person.free()
	return _check(path==["walk_right","sit_right","wait_right"] and sit.size()==22 and rise.size()==17 and track.name=="idle_right","smooth approach and rise %d Hz" % hz)

func _process(_delta: float) -> void:
	if not is_instance_valid(first):return
	var actor = first.get_node_or_null("Stage/Diners/amber")
	if actor and actor.jiang_art:
		var tag: String = actor.jiang_art.track.name
		_seen[tag] = true
		match tag:
			"loaded_right":_sequence = "entry"
			"walk_right":_sequence = "seat"
			"walk_left":_sequence = "return"
			"leave_left":_sequence = "leave"
	elif _sequence=="leave":
		_sequence = ""

func _record() -> void:
	if _sequence.is_empty():return
	var number: int = _counts.get(_sequence,0)
	var target := _folder.path_join("%s-%03d.png" % [_sequence,number])
	if get_viewport().get_texture().get_image().save_png(target)!=OK:push_error("Cannot capture "+target)
	_counts[_sequence] = number+1

func _continue_at(n: int, tag: String) -> bool:
	var cursor := int(GameState.story.run.cursor)
	var money := GameState.money
	var before := GameState.inventory.duplicate()
	var ledger: Dictionary = GameState.story.run.ledger.duplicate()
	await _press(first.save_button)
	await _press(get_tree().current_scene.continue_button)
	await _frames(18)
	first = get_tree().current_scene
	room = first
	if not _check(cursor==GameState.story.run.cursor and money==GameState.money and before==GameState.inventory and ledger==GameState.story.run.ledger,"no repeated transaction %d" % n):return false
	var actor := first.cast.amber
	if not _check(actor.jiang_art.track.name==tag and actor.jiang_art.parked()==(n>=155 and n<306),"resumed %d %s" % [n,tag]):return false
	await _capture("continue-%d" % n)
	return true

func _jiang_line(row: Dictionary) -> bool:
	var n := int(row.n)
	if n==134 and first.autoplay:await _press(first.auto_button)
	if n in [134,317,320]:
		if not _check(first.props._window!=null and not first.cast.has("amber") and first.props._window.track.name==("window_right" if n==134 else "online_left"),"glass only %d" % n):return false
		_sequence = SHOTS[n][0]
		await _frames(SHOTS[n][1])
		await _capture(_sequence)
		await _frames(34)
		_sequence = ""
		return true
	if n==323:
		if not _check(first.props._window==null and not first.has_node("Stage/Diners/amber") and not first.props.jiang_art.parked(),"no residual figure or umbrella"):return false
		for tag in ["loaded_right","walk_right","sit_right","eat_right","rise_right","walk_left","pivot_right","fetch_right","leave_left"]:
			if not _check(_seen.has(tag),"real playback "+tag):return false
		await _capture("exit")
		return true
	if not first.cast.has("amber"):return true
	var actor := first.cast.amber
	var art := actor.jiang_art
	var track := art.track
	if not _check(actor.profile.id=="jiang" and art==first.props.jiang_art,"guest identity %d" % n):return false
	if n==159:
		if not _check(track.name=="sit_right" and actor.position==Vector2(134,90),"arrival in sitting transition"):return false
		await _frames(10)
		await _capture("lower")
		await _frames(23)
		_sequence = ""
		if not _check(track.name=="wait_right" and not art.on_floor() and art.parked(),"stool and umbrella"):return false
		await _capture("seated")
		return true
	if n==266:
		_sequence = "rise"
		if not _check(track.name=="rise_right","stands before payment"):return false
	var label := Jiang.Expressions.cue(row,"expressions","jiang")
	var gesture := Jiang.Expressions.cue(row,"gestures","jiang")
	var event := gesture
	if not label.is_empty():
		var group := "speaker" if row.get("who","")=="amber" else "listener"
		var prefix := "rain_" if n<155 or n>306 else ("stand_" if n>=266 else "")
		event = prefix+Jiang.Expressions.catalog.jiang[group][label]
	if event!="":
		if not await _until(func():return track.name==event+"_right","line %d %s" % [n,event]):return false
		_cues+=1
	if n in [155,306]:
		if not _check(art.parked()==(n==306),"single umbrella before handoff"):return false
	if SHOTS.has(n):
		if n not in [140,266,306]:_sequence = SHOTS[n][0]
		await _frames(SHOTS[n][1])
		await _capture(SHOTS[n][0])
		if n==218:
			if not _check(not actor.dish.is_empty() and not actor.delivery.transferring(actor.get_instance_id()),"egg delivered before utensils"):return false
			await _frames(25)
			await _capture("spoon")
		if n==227:
			if not await _until(func():return track.name=="eat_right","laugh then take a bite"):return false
			await _frames(19)
			await _capture("bite")
		if n==229:
			var frozen := track.cell
			var clock := actor.moment
			get_tree().paused = true
			await _frames(6)
			get_tree().paused = false
			if not _check(frozen==track.cell and clock==actor.moment,"pause preserves mouth and meal"):return false
		if n in [155,306]:
			await _frames(19)
			if not _check(art.parked()==(n==155),"single umbrella after handoff"):return false
			await _capture("parked" if n==155 else "retrieved")
		await _frames(28)
		_sequence = ""
	if n in [145,155,169,266,306,314]:
		var expect := {145:"rain_ask_right",155:"idle_right",169:"numbers_right",266:"pay_right",306:"carry_right",314:"rain_hope_right"}
		if not await _continue_at(n,expect[n]):return false
	return true

func _later() -> void:
	var expected := 0
	for row in GameState.story.tuesday.events:
		if not (row.get("expressions",{}).has("jiang") or row.get("gestures",{}).has("jiang")):continue
		if row.get("gestures",{}).get("jiang","") in ["online","notifications"]:continue
		if row.has("when"):
			var pair: PackedStringArray = row.when.split(":")
			if GameState.story.run.choices.get(pair[0])!=pair[1]:continue
		expected+=1
	if not _check(_cues==expected and expected>0,"all selected Jiang cues"):return
	print("JIANG_SCENE_PASS ",_cues," cues ",_counts)
	await super()
