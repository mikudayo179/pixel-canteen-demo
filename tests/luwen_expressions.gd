extends "res://tests/saeki.gd"

const LuWen = preload("res://counter/luwen.gd")
var _folder := ""
var _sequence := ""
var _counts := {}
var _performed := 0
var _continued := false

func _run() -> void:
	if not _library():return
	if "--expressions-only" in OS.get_cmdline_user_args():
		_exit(0)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--steps="):
			_folder = arg.trim_prefix("--steps=")
	if not _folder.is_empty():
		RenderingServer.frame_post_draw.connect(_record)
	await super()

func _later() -> void:
	var expected := 0
	for cue in GameState.story.tuesday.events:
		if not cue.get("expressions",{}).has("player"):continue
		if cue.has("when"):
			var pair: PackedStringArray = cue.when.split(":")
			if GameState.story.run.choices.get(pair[0])!=pair[1]:continue
		expected+=1
	if not _check(expected>0 and _performed==expected,"every selected player reaction"):return
	print("LUWEN_SCENE_PASS ",_performed," cues ",_counts)
	await super()

func _library() -> bool:
	var total := 0
	var groups: Dictionary = LuWen.Expressions.catalog.player
	for outfit in ["side","home"]:
		var art := LuWen.new(outfit)
		for look: int in [-1,1]:
			var dir := "right" if look>0 else "left"
			for key in groups:
				var speaking: bool = key=="speaker"
				for label in groups[key]:
					var event: String = groups[key][label]+"_"+dir
					var row := {"n":987,"expressions":{"player":label}}
					art.caption(row,speaking)
					art.update(0.01,Vector2.ZERO,0,false,look,speaking)
					var track := art.track
					if not _check(track.name==event and track.index==0,"%s %s %s" % [outfit,dir,label]):return false
					var cells := {}
					for frame in ceili(track.period/10.0)+3:
						cells[track.cell] = true
						art.update(0.01,Vector2.ZERO,0,false,look,speaking)
					var last: int = track.clip.cells.size()-1
					if not _check(cells.size()==last+1 and (track.index==0 if track.clip.loop else track.index==last),"timing "+event):return false
					art.end_caption()
					art.caption(row,speaking)
					art.update(0.001,Vector2.ZERO,0,false,look,speaking)
					if not _check(track.index==0,"next line "+event):return false
					art.end_caption()
					art.update(0.01,Vector2.ZERO,0,false,look,false)
					if not _check(track.name=="idle_"+dir,"clear "+event):return false
					total+=1
		for field in [null, {}, {"lin":"关心"}, {"player":"掩笑"}, {"player":"tap"}, {"player":3}, "关心"]:
			art.caption({"expressions":field},true)
			art.update(0.01,Vector2.ZERO,0,false,-1,true)
			if not _check(art.track.name=="talk_left","unmarked or invalid "+str(field)):return false
		art.caption({"expressions":{"player":"反问"}},false)
		art.update(0.01,Vector2.ZERO,0,false,-1,false)
		if not _check(art.track.name=="idle_left","no borrowed speaking clip"):return false
		art.caption({"expressions":{"player":"掩笑"}},false)
		art.update(0.01,Vector2.ZERO,2,true,1,false)
		if not _check(art.track.name=="walk_right","walking takes priority"):return false
		if outfit=="home":
			art.activity="pc"
			art.update(0.01,Vector2.ZERO,0,false,1,false)
			if not _check(art.track.name=="use_pc_right","typing takes priority"):return false
		else:
			art.stage={"tap":true}
			art.update(0.01,Vector2(210,56),0,false,-1,false)
			if not _check(art.track.name=="tap_right","finger tapping takes priority"):return false
			art.stage={"chop":true}
			art.update(0.01,Vector2(217,56),0,false,-1,false)
			if not _check(art.track.name=="chop_left","knife takes priority"):return false
	print("LUWEN_EXPRESSIONS_PASS ",total," performances")
	return true

func _player_line(row: Dictionary) -> bool:
	var cook := first.cast.cook
	var art := cook.visual
	var label: String = row.expressions.player
	var mode := "speaker" if row.get("who","")=="cook" else "listener"
	var action: String = LuWen.Expressions.catalog.player[mode][label]
	if not _check(cook.profile.id=="player" and cook.speaking==(mode=="speaker"),"speaker "+label):return false
	# A fast reader may already be on the next caption during the handoff.
	if not await _until(func():return art.track.name==action+"_"+art.facing,"staged "+label):return false
	if row.get("look_at","")=="tao" and not _check(art.facing=="right","looks toward Tao"):return false
	_performed+=1
	var n := int(row.n)
	if n in [55,61,118,216,226,256,362,364,381,382,385,392,410]:
		# The base route tests automatic reading through the first choice.
		# Switch to manual while the camera waits for the last acting frame.
		var automatic := first.autoplay
		if automatic:await _press(first.auto_button)
		_sequence = "%d-%s" % [n,action]
		var beats := {55:11,61:10,118:13,216:22,226:11,256:10,362:9,364:19,381:6,382:9,385:6,392:18,410:23}
		await _frames(beats[n]-(4 if automatic else 0))
		await _capture(_sequence)
		if n==256:
			await _frames(14)
			await _capture("cover")
			var index := art.track.cell
			get_tree().paused=true
			_sequence=""
			await _frames(7)
			get_tree().paused=false
			if not _check(index==art.track.cell,"freeze on a cough"):return false
			_sequence="256-cough"
		if not art.track.clip.loop:
			await _frames(ceili(art.track.period*0.03)+2-beats[n]-(14 if n==256 else 0))
			if not _check(art.track.index==art.track.clip.cells.size()-1,"close "+action):return false
		_sequence=""
		if automatic:await _press(first.auto_button)
	if n==382 and not _continued:
		_continued=true
		var money:=GameState.money
		var cursor:=int(GameState.story.run.cursor)
		await _press(first.save_button)
		await _press(get_tree().current_scene.continue_button)
		await _frames(18)
		first=get_tree().current_scene
		room=first
		if not _check(GameState.story.run.cursor==cursor and GameState.money==money and first.cast.cook.visual.track.name=="avert_left" and first.runtime.has("chip"),"restore silent reaction and chip"):return false
		await _capture("continue-avert")
	return true

func _record() -> void:
	if _sequence.is_empty():return
	var number: int = _counts.get(_sequence,0)
	var path := _folder.path_join("%s-%03d.png" % [_sequence,number])
	if get_viewport().get_texture().get_image().save_png(path)!=OK:push_error("Frame capture "+path)
	_counts[_sequence] = number+1
