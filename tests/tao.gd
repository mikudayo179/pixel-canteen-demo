extends "res://tests/saeki.gd"

const Tao = preload("res://counter/tao.gd")
const PersonScene = preload("res://counter/person.tscn")
# These numbers identify review frames in the current script only.
const SHOTS := {
	38:["doorway",9],40:["inspect",13],41:["signal",8],42:["greeting",11],
	51:["unload",21],52:["knock",21],54:["stuck",12],57:["flex",17],65:["laugh",14],
	84:["taste",20],85:["mild",13],87:["bite",18],88:["pleased",14],90:["taste",20],91:["salty",13],
	95:["parcel",25],105:["indicate",14],108:["cheek",18],130:["spoon",18],
	151:["joke",14],233:["care",14],247:["noodles",16],327:["unsaid",15],329:["finish",28],
	349:["rise",12],352:["deny",11],355:["hoist",28],356:["farewell",14]}
var _folder := ""
var _sequence := ""
var _counts := {}
var _seen := {}
var _cues := 0
var _saw_bowl_before_sip := false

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
	person.setup("mint",{"id":"someone","name":"陶叔","appearance":"mint"},Vector2.ZERO,true)
	var separate: bool = person.tao_art==null
	person.setup("violet",{"id":"tao"},Vector2.ZERO,true)
	separate = separate and person.tao_art!=null and person.lin_art==null
	person.free()
	if not _check(separate,"Tao by ID only"):return false
	var total := 0
	var book: Dictionary = Tao.Expressions.catalog.tao
	for prefix: String in ["","door_","stand_","pack_"]:
		var art := Tao.new("side")
		var actor := {"standing":prefix!="","leaving":false,"speaking":false,"look":1,"position":Vector2(250,88)}
		var suffix := "_right" if prefix=="door_" else "_left"
		if prefix=="door_":art.at_door()
		if prefix in ["pack_","stand_"]:
			art.caption({"gestures":{"tao":"hoist" if prefix=="pack_" else "rise"}},false)
		for group in book:
			actor.speaking = group=="speaker"
			for label in book[group]:
				var row := {"n":990,"expressions":{"tao":label}}
				var tag: String = prefix+book[group][label]+suffix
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
		for field in [null,{},{"lin":"关心"},{"tao":"不存在"},{"tao":"看手"},{"tao":1},"询问"]:
			art.caption({"expressions":field},true)
			art.update(actor,0.02,0.0,false,false)
			if not _check(art.track.name==Tao.PLAIN[prefix][1]+suffix,"ordinary speech "+str(field)):return false
		art.caption({"expressions":{"tao":"招呼"}},true)
		art.update(actor,0.015,1.0 if prefix in ["","door_"] else -1.0,true,false)
		if not _check(art.track.name=={"":"drag_right","door_":"enter_right","stand_":"leave_left","pack_":"leave_left"}[prefix],"movement takes priority"):return false
	print("TAO_LIBRARY_PASS ",total," performances")
	return true

func _handoffs() -> bool:
	var actor := {"position":Vector2(250,88),"leaving":false,"speaking":false,"look":0}
	for tick in 180:
		var art := Tao.new("side")
		art.caption({"gestures":{"tao":"parcel"}},false)
		art.update(actor,0.001+tick*0.02,0,false,false)
		var x := art.parcel_x()
		if (x<0)!=(art.track.index<18):return _check(false,"release frame")
		if bool(art.track.clip.held[art.track.index])!=(art.track.index>=6 and x<0):
			return _check(false,"one box from pickup until release")
		art.end_caption()
		if x!=art.parcel_x():return _check(false,"parcel changes on page turn")
		art.update(actor,0.01,0,false,false)
		if art.parcel_x()!=150:return _check(false,"final parcel position")
	return _check(true,"180 page turns before and after release")

func _approach(hz: int) -> bool:
	var person := PersonScene.instantiate()
	person.setup("mint",{"id":"tao"},Vector2(56,88),true)
	var path := []
	var drag := {}
	var sit := {}
	var rise := {}
	var track: Tao.Track = person.tao_art.track
	person.move_to(250)
	var aligned := true
	for tick in hz*4:
		person._process(1.0/hz)
		if path.is_empty() or path.back()!=track.name:path.append(track.name)
		if track.name=="drag_right":
			var drift := fposmod((person.position.x-56)*16.0/43.0-track.index+4.0,16.0)
			aligned = aligned and (drift<1.0001 or drift>15.9999)
			drag[track.cell]=true
		if track.name=="sit_left":sit[track.cell]=true
	person.tao_art.caption({"gestures":{"tao":"rise"}},false)
	for tick in hz:
		person._process(1.0/hz)
		if track.name=="rise_left":rise[track.cell]=true
	person.free()
	return _check(aligned and path==["drag_right","sit_left","wait_left"] and drag.size()==16 and sit.size()==22 and rise.size()==15,"tow, turn, sit and stand %d Hz" % hz)

func _process(_delta: float) -> void:
	if not is_instance_valid(first):return
	var actor = first.get_node_or_null("Stage/Diners/mint")
	if actor and actor.tao_art:
		var tag: String = actor.tao_art.track.name
		_seen[tag] = true
		if first.locked and first.states.get("mint")=="finished" and not actor.tao_art._last_sip.is_empty():
			_saw_bowl_before_sip = true
		match tag:
			"enter_right":_sequence = "entry"
			"drag_right":_sequence = "seat"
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
	var actor := first.cast.mint
	if not _check(actor.tao_art.track.name==tag,"resumed %d %s" % [n,tag]):return false
	if n==95 and not _check(actor.tao_art.parcel_x()==150 and first.runtime.has("box"),"only one box on Continue"):return false
	if n==329 and not _check(actor.tao_art._last_sip.is_empty() and actor.dish.is_empty(),"no second sip on Continue"):return false
	await _capture("continue-%d" % n)
	return true

func _tao_line(row: Dictionary) -> bool:
	var n := int(row.n)
	if n in [38,84,87,90] and first.autoplay:await _press(first.auto_button)
	if n==66 and not first.autoplay:await _press(first.auto_button)
	if n==358:
		if not _check(not first.has_node("Stage/Diners/mint") and not first.runtime.has("kit"),"no residual guest or toolkit"):return false
		for tag in ["enter_right","drag_right","sit_left","eat_left","rise_left","hoist_left","leave_left"]:
			if not _check(_seen.has(tag),"real playback "+tag):return false
		await _capture("exit")
		return true
	if not first.cast.has("mint"):return true
	var actor := first.cast.mint
	var art := actor.tao_art
	var track := art.track
	if not _check(actor.profile.id=="tao" and art==first.props.tao_art,"guest identity %d" % n):return false
	if n==52:
		if not _check(track.name=="sit_left" and actor.position==Vector2(250,88),"arrival in sitting transition"):return false
		await _frames(10)
		await _capture("lower")
	var label := Tao.Expressions.cue(row,"expressions","tao")
	var gesture := Tao.Expressions.cue(row,"gestures","tao")
	var event := gesture
	if not label.is_empty():
		var group := "speaker" if row.get("who","")=="mint" else "listener"
		var prefix := "door_" if n<52 else ("pack_" if n>=355 else ("stand_" if n>=349 else ""))
		event = prefix+Tao.Expressions.catalog.tao[group][label]
	if event!="":
		var tag := event+("_right" if n<52 else "_left")
		if not await _until(func():return track.name==tag,"line %d %s" % [n,tag]):return false
		_cues+=1
	if n==329 and not _check(_saw_bowl_before_sip and not art._last_sip.is_empty() and actor.dish.is_empty(),"bowl during stage delay and last sip"):return false
	if SHOTS.has(n):
		if n not in [38,52]:_sequence = SHOTS[n][0]
		await _frames(SHOTS[n][1])
		await _capture(SHOTS[n][0])
		if gesture in Tao.FOOD:
			if not _check(not actor.dish.is_empty() and not (actor.delivery and actor.delivery.transferring(actor.get_instance_id())),"food delivered before utensils"):return false
		if n==95:
			if not _check(first.props.water_x+6<actor.position.x+Tao.BOWL.x,"water clear of bowl"):return false
			if not _check(art.parcel_x()<0,"no duplicate box"):return false
			await _frames(17)
			await _capture("pocket")
			await _frames(17)
			await _capture("offer")
			await _frames(39)
			if not _check(art.parcel_x()==150,"box now on counter"):return false
			await _capture("boxed")
		if n==57:
			var frozen := track.cell
			var clock := actor.moment
			get_tree().paused = true
			await _frames(6)
			get_tree().paused = false
			if not _check(frozen==track.cell and clock==actor.moment,"pause preserves hand and pose"):return false
		await _frames(44 if n==329 else 28)
		_sequence = ""
	var expect := {42:"door_retort_right",51:"unload_right",54:"shrug_left",95:"parcel_left",329:"finish_left",349:"rise_left",352:"stand_deny_left",355:"hoist_left",356:"pack_bye_now_left"}
	if expect.has(n) and not await _continue_at(n,expect[n]):return false
	return true

func _later() -> void:
	var expected := 0
	for row in GameState.story.tuesday.events:
		if not (row.get("expressions",{}).has("tao") or row.get("gestures",{}).has("tao")):continue
		if row.has("when"):
			var pair: PackedStringArray = row.when.split(":")
			if GameState.story.run.choices.get(pair[0])!=pair[1]:continue
		expected+=1
	if not _check(_cues==expected and expected>0,"all selected Tao cues"):return
	print("TAO_SCENE_PASS ",_cues," cues ",_counts)
	await super()
