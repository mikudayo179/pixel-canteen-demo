extends "res://tests/saeki.gd"

const Art = preload("res://counter/shuichi.gd")
const PersonScene = preload("res://counter/person.tscn")
# Script numbers select review frames only, never an animation in the game.
const SHOTS := {
	26:["settle",10,17],30:["correct",9,26],34:["page",13,29],43:["laconic",10,28],
	51:["chin",11,25],63:["dry",10,30],85:["rise",10,18],88:["rise",10,18],91:["rise",10,18],
	94:["water",14,4],95:["return",10,20],103:["refuse",9,26],121:["glance",15,34],
	152:["stand",10,18],153:["pail",24,32],159:["fold",8,13],162:["still",10,11],
	163:["place",30,28],166:["seat",13,34],222:["cloth-clear",4,0],264:["reassure",12,28],
	276:["rule",10,22],323:["wipe",35,108],330:["tuck",28,41],348:["nod",12,33],
	357:["reply",10,16],410:["dishes",14,43],425:["chip",14,26],428:["warn",14,36],433:["close",18,40]}
var _folder := ""
var _sequence := ""
var _counts := {}
var _seen := {}
var _cues := 0

func _run() -> void:
	if not _library():return
	for hz in [30,60,120]:
		if not _movement(hz):return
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
	person.setup("owner",{"id":"npc_owner","name":"佐伯修一"},Vector2.ZERO)
	var ok: bool = person.owner_art==null
	person.setup("contact",{"id":"saeki"},Vector2.ZERO,false,"portrait")
	ok = ok and person.owner_art and person.owner_art.track.name=="idle_left"
	person.free()
	if not _check(ok,"owner by stable ID only"):return false
	var total := 0
	var book: Dictionary = Art.Expressions.catalog.saeki
	for direction: String in ["left","right"]:
		for sitting: bool in [false,true]:
			var prefix := "book_" if sitting else ""
			var art := Art.new("side")
			art.seated = sitting
			var actor := {"speaking":false,"look":-1 if direction=="left" else 1,"position":Vector2(94,58)}
			for group in book:
				actor.speaking = group=="speaker"
				for label in book[group]:
					var row := {"n":9999,"expressions":{"saeki":label}}
					var tag: String = prefix+book[group][label]+"_"+direction
					var track := art.track
					art.caption(row,actor.speaking,actor.look)
					var visited := {}
					for tick in 210:
						art.update(actor,0.01,0,false)
						visited[track.cell] = true
					if not _check(track.name==tag and track.index==5 and visited.size()==6,"full performance "+tag):return false
					art.caption(row,actor.speaking,actor.look)
					art.update(actor,0.01,0,false)
					if not _check(track.index==0,"restart "+tag):return false
					art.end_caption()
					total+=1
			actor.speaking = true
			for field in [null,{},{"tao":"关心"},{"saeki":"不存在"},{"saeki":"看账"},{"saeki":1},"提醒"]:
				art.caption({"expressions":field},true,actor.look)
				art.update(actor,0.02,0,false)
				if not _check(art.track.name==prefix+"speak_"+direction,"fallback "+str(field)):return false
	print("SHUICHI_LIBRARY_PASS ",total," performances")
	return true

func _movement(hz: int) -> bool:
	var actor := PersonScene.instantiate() as Room.Person
	actor.setup("owner",{"id":"saeki"},Vector2(94,58))
	var art := actor.owner_art
	var valid := true
	for destination: int in [205,94]:
		var start := actor.position.x
		actor.move_to(destination)
		var cells := {}
		while actor.pose==actor.Pose.WALK:
			actor._process(1.0/hz)
			if actor.position.x==destination:break
			var phase := fposmod(absf(actor.position.x-start)/3.0+4.0-art.track.index,16)
			valid = valid and (phase<1.001 or phase>15.999)
			cells[art.track.cell] = true
		valid = valid and cells.size()==16 and art.track.name=="idle_right"
	actor.free()
	return _check(valid,"walk both ways and stop %d Hz" % hz)

func _process(_delta: float) -> void:
	if not is_instance_valid(first) or not first.cast.has("owner"):return
	var art := first.cast.owner.owner_art
	if art:
		_seen[art.track.name] = true

func _record() -> void:
	if _sequence.is_empty():return
	var number: int = _counts.get(_sequence,0)
	var target := _folder.path_join("%s-%03d.png" % [_sequence,number])
	if get_viewport().get_texture().get_image().save_png(target)!=OK:push_error("Cannot capture "+target)
	_counts[_sequence] = number+1

func _continue_owner(n: int) -> bool:
	var run := GameState.story.run
	var before := [run.cursor,GameState.money,GameState.inventory.duplicate(),run.ledger.duplicate(),run.choices.duplicate()]
	await _press(first.save_button)
	await _press(get_tree().current_scene.continue_button)
	await _frames(18)
	first = get_tree().current_scene
	room = first
	run = GameState.story.run
	if not _check(before==[run.cursor,GameState.money,GameState.inventory,run.ledger,run.choices],"saved story and money %d" % n):return false
	var art := first.cast.owner.owner_art
	var valid := art.seated==(n<152) and art.ledger_open==(n<433) and art.cloth_on_bar()==(n>=163 and n<323)
	if n==153:valid = valid and art.pail_top()==Vector2(77,153)
	if n in [159,162,323,327]:
		valid = valid and art.track.name=={159:"open_right",162:"still_right",323:"wipe_right",327:"wipe_right"}[n] and art.track.index==art.track.clip.cells.size()-1
	await _capture("continue-%d" % n)
	return _check(valid,"restore owner props without replay %d" % n)

func _owner_line(row: Dictionary) -> bool:
	var n := int(row.n)
	if n in [26,84,87,90] and first.autoplay:await _press(first.auto_button)
	if n==66 and not first.autoplay:await _press(first.auto_button)
	var actor := first.cast.owner
	var art := actor.owner_art
	if not _check(art!=null and first.props.owner_art==art,"owner at %d" % n):return false
	var track := art.track
	var gesture := Art.Expressions.cue(row,"gestures",Art.ID)
	var label := Art.Expressions.cue(row,"expressions",Art.ID)
	if not label.is_empty() or not gesture.is_empty():
		var event := gesture
		if not label.is_empty():
			var group := "speaker" if row.get("who")=="owner" else "listener"
			event = ("book_" if art.seated else "")+Art.Expressions.catalog.saeki[group][label]+"_"+art._direction
		var tag: String = track.view.events[event]
		if not await _until(func():return track.name==tag,"line %d %s" % [n,tag]):return false
		_cues+=1
	if SHOTS.has(n):
		var shot: Array = SHOTS[n]
		_sequence = shot[0]
		await _frames(shot[1])
		await _capture(shot[0])
		if n==323:
			if not _check(track.name=="wipe_right" and not art.cloth_on_bar(),"one cloth at the seat"):return false
			if not _check(first.cast.cook.position.x-actor.position.x>=40 and first.cast.cook.look<0,"clear sight line to the stool"):return false
			var frozen := track.cell
			get_tree().paused = true
			await _frames(6)
			get_tree().paused = false
			if not _check(frozen==track.cell,"wipe freezes with the game"):return false
		await _frames(shot[2])
		_sequence = ""
	if n==153 and not _check(art.pail_top()==Vector2(77,153),"bucket under the handle"):return false
	if n in [163,222,264,276] and not _check(art.cloth_on_bar() and art.book_on_bar(),"cloth and ledger on counter"):return false
	if n==330 and not _check(not art.cloth_on_bar() and art._cloth=="belt","folded back at waist"):return false
	if n==433 and not _check(not art.book_on_bar(),"ledger stowed"):return false
	if n in [34,153,159,162,163,323,327,330,433] and not await _continue_owner(n):return false
	if n in [85,88,91]:_sequence = "serve"
	if n==94:_sequence = "homeward"
	if n==155:_sequence = "creak"
	if n==159:_sequence = "suspend"
	if n==321:_sequence = "approach"
	if n==329:_sequence = "refold"
	return true

func _owner_daily(day: int) -> bool:
	await _select("owner")
	await _press(room.hud.chat)
	if not _check(room.captions.visible and room.cast.owner.owner_art.track.name=="speak_right","daily remark %d" % day):return false
	await _capture("daily-%d" % day)
	await _read()
	return _check(room.cast.owner.owner_art.track.name=="idle_right","back to ordinary service")

func _later() -> void:
	var expected := 0
	for row in GameState.story.tuesday.events:
		if row.get("expressions",{}).has("saeki") or row.get("gestures",{}).has("saeki"):
			if row.has("when"):
				var pair: PackedStringArray = row.when.split(":")
				if GameState.story.run.choices.get(pair[0])!=pair[1]:continue
			expected+=1
	if not _check(_cues==expected and expected>0,"all selected owner cues"):return
	for tag in ["welcome_right","settle_right","rise_right","page_right","serve_right","walk_left","pail_left","open_right","still_right","place_right","bring_right","wipe_right","return_left","tuck_right","dishes_right","close_right","away_left"]:
		if not _check(_seen.has(tag),"real playback "+tag):return
	print("SHUICHI_SCENE_PASS ",_cues," cues ",_counts)
	await super()
