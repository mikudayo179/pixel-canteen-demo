extends "res://tests/actor_checks.gd"

const Past = preload("res://counter/flashbacks.gd")
const Track = preload("res://restaurant/pixel_track.gd")

func _run() -> void:
	_begin_cast("flashbacks")
	if not _sheets() or not await _start_chapter():return
	var money := GameState.money
	var chapter = director.get_node("Stage/ChapterCast")
	for page in ["seven","blanket","report","six","reply","sign","agent","report"]:
		_open_page(page,0)
		var staff: bool = page not in ["sign","agent"]
		var player = director.map_actors.Resident.visual
		if not _check((player._outfit==Past.SHEETS.luwen)==staff and (not player.track.frame_offsets.is_empty())==staff,"office year "+page):return
		if chapter.actors.has("han"):
			if not _check((chapter.actors.han.diner_art._sheet==Past.SHEETS.han)==staff,"desk badge "+page):return
		await _frames(2)
	_open_page("blanket",1)
	director._forward()
	await _film_beat("slide",21,40)
	director._forward()
	await _film_beat("duty",5,40)
	if not await _reload():return
	if not _check(director.map_actors.Resident.visual._outfit==Past.SHEETS.luwen,"resume in uniform"):return
	_open_page("sign",0)
	await _capture("return")
	_open_page("flat",0)
	director._forward()
	if not _check(cast.actors.minato._sheet==Past.SHEETS.minato and cast.actors.port_guide.track.frame_offsets.is_empty(),"flat, one returning actor"):return
	await _film_beat("flat",15,40)
	_open_page("shoes",0)
	director._forward()
	if not _check(cast.actors.mei._walking and cast.actors.mei._sheet==Past.SHEETS.mei,"walk from station entrance"):return
	await _film_beat("station",77,112)
	director._forward()
	await _film_beat("shoes",6,42)
	director._previous()
	if not _check(cast.actors.mei._sheet==Past.SHEETS.mei and not cast.actors.mei._walking,"previous without another entry"):return
	_open_page("ladder",0)
	director._forward()
	if not _check(cast.actors.saeki.owner_art.portrait_sheet==Past.SHEETS.saeki and cast.actors.minato._sheet==Past.SHEETS.minato,"father and son before departure"):return
	await _film_beat("ladder",8,48)
	if not await _reload():return
	if not _check(cast.actors.saeki.owner_art.portrait_sheet==Past.SHEETS.saeki,"port resume"):return
	_open_page("cinema",0)
	if not _check(cast.actors.saeki.owner_art.portrait_sheet!=Past.SHEETS.saeki and cast.actors.minato.track.frame_offsets.is_empty(),"present day at cinema"):return
	await _frames(4)
	await _capture("cinema")
	_open_page("mei",0)
	if not _check(cast.actors.mei.track.frame_offsets.is_empty(),"Mei today"):return
	_open_page("fish",0)
	if not _check(cast.actors.has_all(["luwen_child","minato_child"]) and cast.actors.luwen_child.track.frame_offsets.is_empty(),"childhood versions unchanged"):return
	if not _check(GameState.money==money,"no extra charge"):return
	print("FLASHBACKS_PASS ",_assertions," checks")
	_exit(0)

func _sheets() -> bool:
	for id in Past.SHEETS:
		var key: String = "shuichi" if id=="saeki" else id
		var atlas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/characters/%s/atlas.json"%key))
		var track := Track.new("side",atlas)
		var sheet: Image = Past.dress(Past.PAGES[id][0],id,track,null).get_image()
		var count := 0
		for tag in track.frame_offsets:
			track.name = tag
			track.clip = track.view.clips[tag]
			for i in track.clip.cells.size():
				track.index = i
				var rect := Rect2i(track.region())
				if not _check(Rect2i(Vector2i.ZERO,sheet.get_size()).encloses(rect) and not sheet.get_region(rect).is_invisible(),key+" "+tag+" "+str(i)):return false
				count += 1
		if not _check(count>0,key+" variant frames"):return false
	return true

func _film_beat(tag: String, at: int, count: int) -> void:
	_step = 0
	_take = tag
	_crop = Rect2i(0,63,1152,342)
	for i in count:
		await get_tree().process_frame
		if i+1==at:await _capture(tag)
	_take = ""
