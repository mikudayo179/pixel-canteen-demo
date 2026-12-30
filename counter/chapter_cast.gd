extends "res://assets/maps/pixels.gd"

signal screen_moved(x: int)

# Stage only on pages where the cast is physically present. In particular a
# receipt, a mention in someone else's story or a takeaway is not a visit.
const Person = preload("res://counter/person.tscn")
const TALL := "apprentice_tall"
const SHORT := "apprentice_short"
const NAMES := {"魏师傅":"wei","小徒弟":SHORT,"高个子":TALL,"韩启明":"han"}
const DIRECTIONS := "res://assets/story/cast_directions.json"
const NEXT_DESK := 136
const SHARED_DESK := 158
static var directions: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIRECTIONS))
var _layout := ""
var actors := {}
var chair := 0
var _screen := 202:
	set(value):
		_screen = value
		screen_moved.emit(value)
var _portrait: Control
var _motion: Tween
var _detail := false

func show_line(flow, prop: Node2D, detail: bool, advancing := false) -> void:
	_detail = detail
	var row := direction(flow)
	present(row,prop)
	if _layout=="desk":
		var art = actors.han.diner_art
		art._sheet = preload("res://counter/flashbacks.gd").dress(flow.state.id,"han",art.track,art.SHEETS.han)
	if advancing and not detail and row.has("settle"):
		actors[row.settle].diner_art.track.select("sit",true)

func _ready() -> void:
	_portrait = Control.new()
	_portrait.position = Vector2(47,49)
	_portrait.size = Vector2(52,52)
	_portrait.clip_contents = true
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_portrait)
	_portrait.hide()

func _draw() -> void:
	if _portrait.visible:
		cut(43,41,60,65,"121b2c",3)
		box(45,43,56,61,"3a5566")
		box(46,47,54,55,"1c2a42")
		box(47,44,14,1,"71dcc5")
		for i in 4:box(92+2*i,46-i,1,i+1,"81d7cb")
	if chair:
		cut(chair-21,68,13,34,"141925",3)
		cut(chair-20,69,11,31,"674758",3)
		box(chair-18,73,2,19,"af7063")
		cut(chair-18,100,33,7,"171625",2)
		cut(chair-16,101,29,4,"97534c")
		box(chair-2,107,5,18,"191a28")
		box(chair-1,107,2,15,"77859a")
		box(chair-14,123,29,3,"1a1a28")
		for x in [chair-13,chair+13]:cut(x-3,125,6,5,"141421")

func _reset_cast() -> void:
	if _motion:_motion.kill()
	_screen = 202
	chair = 0
	for actor in actors.values():
		actor.hide()
		actor.queue_free()
	actors.clear()
	_portrait.hide()
	queue_redraw()

func _person(id: String, x: int, pose := "seat", left := false):
	var actor = Person.instantiate()
	var outfit := pose if pose in ["desk","portrait"] else "side"
	actor.setup(id,{"id":id},Vector2(x,88),outfit=="side",outfit)
	actor.standing = pose=="stand"
	actor.look = -1 if left else 1
	if left:actor.scale.x = -1
	if pose=="portrait":
		actor.position = Vector2(26,0)
		actor.scale = Vector2(2,2)
		_portrait.show()
		_portrait.add_child(actor)
	else:
		if pose=="desk":actor.position.y = 50
		add_child(actor)
	actors[id] = actor
	return actor

func _slide(x: float) -> void:
	chair = roundi(x)
	actors.han.position.x = chair
	queue_redraw()

func _push_screen(x: float) -> void:
	_screen = roundi(x)
	queue_redraw()

# Legacy mainline scenes only have string rows. Validate the full cue
# sheet before filtering optional lines. If the script changes, don't slide
# directions along to an unrelated speaker. A page may supply its own sheet.
static func aligned(lines: Array, sheet: Array) -> bool:
	if lines.size()!=sheet.size():return false
	for i in lines.size():
		if sheet[i]==null:continue
		if not sheet[i] is Dictionary:return false
		var text: String = lines[i]
		var gate := ""
		if text.begins_with("?"):
			gate = text.get_slice("|",0).substr(1)
			text = text.substr(gate.length()+2)
		var speaker: String = NAMES.get(text.get_slice("|",0),"") if text.contains("|") else ""
		if gate!=sheet[i].get("gate","") or speaker!=sheet[i].get("voice",""):return false
	return true

static func direction(flow) -> Dictionary:
	var sheet: Array = flow.page.get("cast_directions",directions.get(flow.state.id,[]))
	if sheet.is_empty() or not aligned(flow.page.lines,sheet):return {}
	var cursor: int = flow.state.line
	for i in sheet.size():
		var raw: String = flow.page.lines[i]
		if raw.begins_with("?") and not flow.matches(raw.get_slice("|",0).substr(1)):continue
		if cursor==0:return sheet[i] if sheet[i]!=null else {}
		cursor -= 1
	return {}

func _arrange(layout: String) -> void:
	_reset_cast()
	_layout = layout
	match layout:
		"terminal":
			_person("han",0,"portrait")
		"desk":
			_person("han",SHARED_DESK,"desk")
			_slide(SHARED_DESK)
			_screen = 202
		"door":
			# Near wrist in front, both faces visible over the same display.
			_person(SHORT,65,"stand",true)
			_person(TALL,31,"stand")
		"pair","takeaway":
			_person(TALL,22,"stand" if layout=="takeaway" else "seat")
			_person(SHORT,65,"seat",true)
		"end_seat":
			_person("wei",258)
		"crew","sides":
			# They make room on either side of Wei. Nobody has to pass
			# through a seated apprentice to reach the middle stool.
			_person(TALL,134 if layout=="crew" else 146)
			_person(SHORT,246 if layout=="crew" else 238,"seat",true)
			_person("wei",192,"seat" if layout=="crew" else "stand")
		"master","next_to_owner":
			_person("wei",192 if layout=="next_to_owner" else 134)

func present(row: Dictionary, prop: Node2D) -> void:
	var layout: String = row.get("stage","")
	if _layout!=layout:_arrange(layout)
	if layout in ["","terminal"]:return
	var voice: String = row.get("voice","")
	var adjacent: bool = row.get("chair","")=="next"
	if _detail:
		# Reading a document must not replay the line's gesture.
		voice = ""
		row = {}
	if layout in ["crew","sides"]:
		prop.position.x = 301
	if layout=="desk":
		if _motion:_motion.kill()
		_screen = 206 if _detail and not adjacent else 202
		if adjacent:
			_slide(NEXT_DESK)
		elif row.get("gestures",{}).get("han")=="滑椅" and chair==NEXT_DESK:
			_motion = create_tween().set_trans(Tween.TRANS_SINE)
			_motion.tween_method(_slide,float(NEXT_DESK),float(SHARED_DESK),0.8)
		else:
			_slide(SHARED_DESK)
		if row.get("screen")=="near":_screen = 182
		if row.get("screen")=="slide":
			_screen = 182
			_motion = create_tween().set_trans(Tween.TRANS_SINE)
			_motion.tween_interval(0.72)
			_motion.tween_method(_push_screen,182.0,206.0,0.5)
	for id in actors:
		var actor = actors[id]
		if layout=="master":actor.position.x = 134
		actor.speaking = voice==id
		actor.diner_art.line_started(row,actor.speaking)
