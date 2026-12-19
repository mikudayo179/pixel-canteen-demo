extends "res://tests/saeki.gd"

# Use the actual route, including the original plate transaction, day changes
# and terminal. Only this fixture dwells on one-shots instead of skipping text.
const Lin = preload("res://counter/lin.gd")
var _seen := {}
var _sequence := ""
var _folder := ""
var _counts := {}

func _run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--steps="):
			_folder = arg.trim_prefix("--steps=")
	if not _folder.is_empty():
		RenderingServer.frame_post_draw.connect(_record)
	if not _identity_and_stride():return
	await super()

func _identity_and_stride() -> bool:
	var actor := preload("res://counter/person.tscn").instantiate()
	actor.setup("violet",{"id":"npc_doctor","name":"林澄","appearance":"violet"},Vector2.ZERO,true)
	var separate: bool = actor.lin_art==null
	actor.setup("mint",{"id":"lin","name":"test","appearance":"amber"},Vector2.ZERO,true)
	separate = separate and actor.lin_art!=null
	actor.free()
	if not _check(separate,"stable ID beats old doctor, seat, name and outfit"):return false
	for event: String in ["loaded","leave","walk"]:
		for fps: int in [30,60,120]:
			var art := Lin.new("visit" if event=="walk" else "side")
			var dx := (-85.0 if event=="leave" else 85.0)/fps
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
			if not _check(aligned and cells.size()==16,"%s at %d fps, no restart on repeated target" % [event,fps]):return false
	return true

func _process(_delta: float) -> void:
	if not is_instance_valid(first):return
	var actor = first.get_node_or_null("Stage/Diners/violet")
	if actor and actor.lin_art:
		var tag: String = actor.lin_art.track.name
		_seen[tag] = true
		if tag=="loaded_right" and not actor.standing:_sequence = "seat"
		if tag=="speak_right" and _sequence=="seat":_sequence = ""
		if tag=="leave_left":_sequence = "exit"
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
			if tag not in ["visit_right","walk_right"] and not _check(_seen.has(tag),"played "+tag):return false
		print("LIN_PASS ",_seen.size()," Tuesday tags, captured ",_counts)
		return true
	if not first.cast.has("violet"):return true
	var lin := first.cast.violet
	var art := lin.lin_art
	if number==334:
		if not _check(lin.profile.id=="lin" and art!=null and first.props.lin_art==art and lin.standing
				and art.track.name=="idle_right","one cooler, door posture"):return false
		await _capture("arrival")
	elif number==345:
		if not _check(art.track.name=="sit_right" and first.states.violet=="waiting"
				and lin.position==Vector2(192,88),"seat reached before lowering case"):return false
		await _frames(9)
		await _capture("lower")
		await _frames(20)
		if not _check(art.track.name=="wait_right" and not art.on_floor(),"resting on stool"):return false
		await _capture("seated")
	elif number==351:
		if not _check(art.track.name=="speak_right" and lin.speaking,"addresses Tao"):return false
		await _capture("talk")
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
	elif number in [361,366,373,375,391,400,406]:
		var event: String = Lin.GESTURES[number]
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
		await _capture("watch")
	elif number==407:
		if not _check(art.track.name=="farewell_left","recovered case before leaving"):return false
		await _capture("farewell")
	elif number==408:
		if not _check(art.track.name=="idle_left" and lin.position.x==55,"door faces left after stopping"):return false
		await _capture("doorway")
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
