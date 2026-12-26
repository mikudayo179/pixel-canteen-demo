extends "res://tests/diners.gd"

# Reusable chapter checks. Subclasses provide identities, beats and contacts.
const Cast = preload("res://counter/story_cast.gd")
const Main = preload("res://counter/mainline.gd")
var director: Main
var cast: Cast
var _take := ""
var _step := 0
var _crop := Rect2i(0,156,846,342)

func _begin_cast(batch: String) -> bool:
	get_tree().current_scene = null
	_checkpoint_path = "user://%s_%d.cfg" % [batch,Time.get_ticks_usec()]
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
	return swap

func _check_faces(ids: Array) -> bool:
	for id in ids:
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

func _serve_cast(titles: Dictionary, groups: Array, swap: bool) -> bool:
	var edition: Dictionary = GameState.story.edition
	var original: Array = edition.guests
	for definition in original:
		if not _check(definition.id not in titles,"no automatic visit"):return false
	for visitors in groups:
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
	return _check(_visited.has_all(titles.keys()),"all diners tested through Person")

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

func _start_chapter() -> bool:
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
	return true

func _film() -> void:
	if _take.is_empty():return
	var shot := get_viewport().get_texture().get_image().get_region(_crop)
	if shot.save_png(_folder.path_join("%s-%03d.png"%[_take,_step]))!=OK:push_error(_take)
	_step += 1
