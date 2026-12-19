extends "res://tests/saeki.gd"

# Use the actual route, including the original plate transaction, day changes
# and terminal. Only this fixture dwells on one-shots instead of skipping text.
const Lin = preload("res://counter/lin.gd")
# Regression expectations for the approved cut. The player reads cues from
# each line, never from these test checkpoints.
const REACTIONS := {347:"greet",351:"care",353:"dry",361:"taste",363:"ease",365:"dry",
		371:"probe",381:"probe",392:"warn",396:"dry"}
const PROPS := {366:"bowl",373:"pocket",375:"place",391:"push",400:"pay",406:"rise"}
var _seen := {}
var _sequence := ""
var _folder := ""
var _counts := {}

func _run() -> void:
	if not _expression_checks():return
	if "--expressions-only" in OS.get_cmdline_user_args():
		_exit(0)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--steps="):
			_folder = arg.trim_prefix("--steps=")
	if not _folder.is_empty():
		RenderingServer.frame_post_draw.connect(_record)
	if not _identity_and_stride():return
	await super()

func _expression_checks() -> bool:
	var art := Lin.new("side")
	var actor := {"standing":false,"speaking":true,"leaving":false,"look":1}
	var groups: Dictionary = Lin.Expressions.catalog.lin
	for key in groups:
		actor.speaking = key=="speaker"
		for label in groups[key]:
			# An unrelated scene can use different text, speaker slot and number.
			var row := {"n":901,"who":"mint" if actor.speaking else "cook","expressions":{"lin":label}}
			art.caption(row,actor.speaking)
			art.update(actor,0.01,0.0,false,false)
			if not _check(art.track.name==groups[key][label]+"_right","select "+label):return false
			art.end_caption()
	actor.speaking = true
	for number in [400,406,900]:
		art.caption({"n":number,"who":"violet","expressions":{"lin":"关心"}},true)
		art.update(actor,0.01,0.0,false,false)
		if not _check(art.track.name=="care_right" and art.track.index==0,"repeat reaction at %d" % number):return false
		art.update(actor,3.0,0.0,false,false)
		art.end_caption()
	for field in [null,{},{"lin":"拼错了"},{"lin":"pay"},{"tao":"关心"},{"lin":"观察"},"关心",{"lin":4}]:
		art.caption({"who":"violet","expressions":field},true)
		art.update(actor,0.01,0.0,false,false)
		if not _check(art.track.name=="speak_right","plain speech for "+str(field)):return false
		art.end_caption()
	actor.speaking = false
	art.caption({"who":"cook","expressions":{"lin":"试探"}},false)
	art.update(actor,0.01,0.0,false,false)
	if not _check(art.track.name=="listen_right","no speaking mouth on a listener"):return false
	art.end_caption()
	actor.speaking = true
	actor.standing = true
	art.caption({"who":"violet","expressions":{"lin":"关心"}},true)
	art.update(actor,0.01,0.0,false,false)
	if not _check(art.track.name=="talk_right","standing pose overrides seated acting"):return false
	art.end_caption()
	actor.standing = false
	art.caption({"who":"violet","gestures":{"lin":"bowl"},"expressions":{"lin":"放松"}},true)
	art.update(actor,0.01,0.0,false,false)
	if not _check(art.track.name=="bowl_right","gesture plays before expression"):return false
	for tick in 21:art.update(actor,1.0/30,0.0,false,false)
	if not _check(art.track.name=="ease_right","resume expression after gesture"):return false
	art.end_caption()
	actor.speaking = false
	art.update(actor,0.01,0.0,false,false)
	if not _check(art.track.name=="wait_right","no expression left on next line"):return false
	print("EXPRESSIONS_PASS ",_assertions)
	return true

func _identity_and_stride() -> bool:
	var actor := preload("res://counter/person.tscn").instantiate()
	actor.setup("violet",{"id":"npc_doctor","name":"林澄","appearance":"violet"},Vector2.ZERO,true)
	var separate: bool = actor.lin_art==null
	actor.setup("mint",{"id":"lin","name":"test","appearance":"amber"},Vector2.ZERO,true)
	separate = separate and actor.lin_art!=null
	actor.free()
	if not _check(separate,"stable ID beats old doctor, seat, name and outfit"):return false
	for event: String in ["loaded","leave","walk_right","walk_left"]:
		for fps: int in [30,60,120]:
			var art := Lin.new("side")
			if event=="loaded":art.enter_with_case()
			if event=="leave":art.caption({"gestures":{"lin":"fetch"}},false)
			var dx := (-85.0 if event in ["leave","walk_left"] else 85.0)/fps
			var distance := 0.0
			var cells := {}
			var aligned := true
			for tick in fps*2:
				var step := dx if tick%19 else 0.0
				art.update(null,1.0/fps,step,true,false)
				if step==0 and is_zero_approx(distance):continue
				distance += absf(step)
				var track := art.track
				var size: int = track.clip.cells.size()
				var offset := (track.index-int(track.clip.entry)+size)%size
				var drift := fposmod(distance*size/float(track.clip.stride)-offset,size)
				aligned = aligned and (drift<=1.00001 or drift>size-0.00001)
				cells[track.cell] = true
			if not _check(aligned and cells.size()==16 and art.track.name==Lin.atlas.side.events[event],
					"%s at %d fps, no restart on repeated target" % [event,fps]):return false
	for fps: int in [30,60,120]:
		if not _sit_at(fps):return false
	for number in [334,341,345,406,408,409]:
		var props := Lin.new("side")
		props.enter_with_case()
		props.restoring = true
		for row in GameState.story.tuesday.events:
			if not row.has("text"):continue
			if int(row.n)==number:
				props.caption(row,false)
				break
			props.remember_pose(row)
		var guest = {"standing":number in [334,341,408,409],"speaking":false,"leaving":false}
		props.update(guest,1.0/30,0.0,false,false)
		var expected := {334:"carry_right",341:"idle_right",345:"wait_right",406:"idle_left",408:"carry_left",409:"carry_left"}
		if not _check(props.track.name==expected[number],"restore case at %d" % number):return false
	return true

func _sit_at(fps: int) -> bool:
	var actor := preload("res://counter/person.tscn").instantiate()
	actor.setup("violet",{"id":"lin"},Vector2(56,88),true)
	actor.lin_art.caption({"who":"violet"},true)
	actor.move_to(192)
	var track: Lin.Track = actor.lin_art.track
	var path := []
	var frames := {}
	for tick in fps*3:
		actor._process(1.0/fps)
		if path.is_empty() or path.back()!=track.name:path.append(track.name)
		if track.name=="sit_right":frames[track.cell]=true
	actor.free()
	return _check(path==["walk_right","sit_right","wait_right"] and
			frames.size()==Lin.atlas.side.clips.sit_right.cells.size(),"all sitting frames at %d fps" % fps)

func _process(_delta: float) -> void:
	if not is_instance_valid(first):return
	var actor = first.get_node_or_null("Stage/Diners/violet")
	if actor and actor.lin_art:
		var tag: String = actor.lin_art.track.name
		_seen[tag] = true
		if tag=="loaded_right":_sequence = "enter"
		if tag=="walk_right" and not actor.standing:_sequence = "seat"
		if tag=="greet_right" and _sequence=="seat":_sequence = ""
		if tag=="walk_left" or tag=="leave_left":_sequence = "exit"
	elif _sequence=="exit":
		_sequence = ""

func _record() -> void:
	if _sequence.is_empty():return
	var number: int = _counts.get(_sequence,0)
	var image := get_viewport().get_texture().get_image()
	var path := _folder.path_join("%s-%03d.png" % [_sequence,number])
	if image.save_png(path)!=OK:push_error("Frame capture "+path)
	_counts[_sequence] = number+1

func _lin_line(number: int) -> bool:
	if number==410:
		if not _check(not first.cast.has("violet") and not first.runtime.has("cooler")
				and not first.has_node("Stage/Diners/violet") and first.runtime.has("chip"),"only the chip stays"):return false
		await _capture("exit")
		for tag: String in Lin.atlas.side.clips:
			if tag!="visit_right" and not _check(_seen.has(tag),"played "+tag):return false
		print("LIN_PASS ",_seen.size()," Tuesday tags, captured ",_counts)
		return true
	if not first.cast.has("violet"):return true
	var lin := first.cast.violet
	var art := lin.lin_art
	if number==334:
		if not _check(lin.profile.id=="lin" and art!=null and first.props.lin_art==art and lin.standing
				and art.track.name=="carry_right","one cooler, door posture"):return false
		await _capture("arrival")
	elif number==341:
		if not _check(art.track.name=="stow_right","stow at the door"):return false
		await _frames(11)
		await _capture("stow")
		await _frames(20)
		if not _check(art.track.name=="idle_right","empty hands before ordering"):return false
		_sequence = ""
	elif number==342:
		if not _check(art.track.name=="talk_right","order without the case"):return false
		await _capture("ask")
	elif number==345:
		if not _check(art.track.name=="sit_right" and first.states.violet=="waiting"
				and lin.position==Vector2(192,88),"seat reached before lowering weight"):return false
		await _frames(9)
		await _capture("lower")
		await _frames(20)
		if not _check(art.track.name=="wait_right" and not art.on_floor(),"resting on stool"):return false
		await _capture("seated")
	elif number==368:
		if not _check(art.track.name=="speak_right" and lin.speaking,"asks about the terminal"):return false
	elif REACTIONS.has(number):
		var event: String = REACTIONS[number]
		if not _check(art.track.name==event+"_right" and lin.speaking,"reaction at %d" % number):return false
		var beats := {351:12,353:4,361:7,363:28,381:9,392:15}
		if beats.has(number):
			_sequence = event
			await _frames(beats[number])
			await _capture("talk" if number==351 else event)
			await _frames(56)
			_sequence = ""
			if not _check(art.track.name==event+"_right" and art.track.index==art.track.clip.cells.size()-1,
					"hold final expression at %d" % number):return false
	elif number==359:
		if not await _until(func():return art.track.name=="eat_right","handoff ends before chopsticks"):return false
		if not _check(not lin.dish.is_empty() and not lin.delivery.transferring(lin.get_instance_id()),"one meal, no tray"):return false
		_sequence = "eat"
		await _frames(5)
		await _capture("bite")
		await _frames(105)
		_sequence = ""
		var frozen := art.track.cell
		var clock := lin.moment
		get_tree().paused = true
		await _frames(8)
		get_tree().paused = false
		if not _check(frozen==art.track.cell and clock==lin.moment,"pause freezes bowl and hands"):return false
		await _frames(2)
		if not _check(clock<lin.moment,"resumed meal clock"):return false
	elif number in [366,373,375,391,400,406]:
		var event: String = PROPS[number]
		if not _check(art.track.name==event+"_right","caption "+event):return false
		if number==375 and not _check(art.chip_x(210)<0,"no duplicate chip before release"):return false
		if number==406:_sequence = "rise"
		await _frames(7 if number!=391 else 9)
		await _capture(event)
		await _frames(20)
		_sequence = ""
		if number==375 or number==400:
			if not await _resume_lin(number):return false
	elif number==385:
		if not _check(art.track.name=="watch_right","follows the tapping hand"):return false
		await _frames(10)
		await _capture("watch")
	elif number==407:
		if not _check(art.track.name=="farewell_left","turns empty-handed before leaving"):return false
		await _capture("farewell")
	elif number==408:
		if not _check(art.track.name=="fetch_left" and lin.position.x==55,"retrieve only at the door"):return false
		await _frames(9)
		await _capture("fetch")
		await _frames(19)
		if not _check(art.track.name=="carry_left","door faces left after stopping"):return false
		await _capture("doorway")
	elif number==409:
		if not _check(art.track.name=="carry_left","keep the handle through the bell"):return false
	return true

func _resume_lin(number: int) -> bool:
	var money := GameState.money
	var minute := GameState.minute
	var before := GameState.inventory.duplicate()
	var payments := first.shift.payments.duplicate()
	await _press(first.save_button)
	await _press(get_tree().current_scene.continue_button)
	await _frames(18)
	first = get_tree().current_scene
	room = first
	var actor := first.cast.violet
	if not _check(int(first.script_rows[GameState.story.run.cursor].n)==number and before==GameState.inventory
			and money==GameState.money and minute==GameState.minute and payments==first.shift.payments,
			"continue without charging twice at %d" % number):return false
	await _capture("continue-"+str(number))
	return _check(actor.lin_art.chip_x(210)==210 and first.runtime.has("chip") and
			(actor.lin_art.track.name=="glance_right" and not actor.dish.is_empty() if number==375 else
			actor.lin_art.track.name=="wait_right" and actor.dish.is_empty()),"restored seated pose at %d" % number)
