extends "res://counter/pixels.gd"

# Stage only on pages where the cast is physically present. In particular a
# receipt, a mention in someone else's story or a takeaway is not a visit.
const Person = preload("res://counter/person.tscn")
const TALL := "apprentice_tall"
const SHORT := "apprentice_short"
const NAMES := {"魏师傅":"wei","小徒弟":SHORT,"高个子":TALL,"韩启明":"han"}
const DIRECTIONS := "res://restaurant/cast_directions.json"
static var directions: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIRECTIONS))
var _layout := ""
var actors := {}
var chair := 0
var _screen := 0
var _portrait: Control
var _motion: Tween
var _detail := false

func show_line(flow, prop: Node2D, detail: bool) -> void:
	_detail = detail
	present(direction(flow),prop)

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

		# The shared screen is on the desk, never baked into Han's hand.
		cut(184,127,59,4,"10132380")
		box(186,87,4,41,"131928")
		box(187,88,1,38,"747380")
		box(231,87,8,41,"242335")
		cut(180,82,63,6,"1a1b28")
		box(181,83,61,2,"c69268")
		box(181,85,61,1,"76494a")
		box(_screen+13,73,4,9,"161825")
		box(_screen+8,81,15,1,"535773")
		cut(_screen,59,32,19,"161825",2)
		box(_screen+1,60,30,17,"6e7485")
		box(_screen+2,61,28,15,"15354c")
		for j in 4:
			box(_screen+4,63+3*j,3,1,"e9b77f")
			box(_screen+8,63+3*j,11+2*j,1,"86dcca")
		if _screen<192:box(_screen+3,74,26,1,"f3ae66")

func _reset_cast() -> void:
	if _motion:_motion.kill()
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
			_person("han",158,"desk")
			_slide(158)
			_screen = 202
		"door":
			# Near wrist in front, both faces visible over the same display.
			_person(SHORT,81,"stand",true)
			_person(TALL,47,"stand")
		"pair","takeaway":
			_person(TALL,134,"stand" if layout=="takeaway" else "seat")
			_person(SHORT,192,"seat",true)
		"crew","sides":
			_person(TALL,134)
			_person(SHORT,246,"seat",true)
			if layout=="crew":_person("wei",192)
		"master","next_to_owner":
			_person("wei",192 if layout=="next_to_owner" else 134)

func present(row: Dictionary, prop: Node2D) -> void:
	var layout: String = row.get("stage","")
	if _layout!=layout:_arrange(layout)
	if layout in ["","terminal"]:return
	var voice: String = row.get("voice","")
	if _detail:
		# Reading a document must not replay the line's gesture.
		voice = ""
		row = {}
	if layout in ["crew","sides"]:
		prop.position.x = 301
	if layout=="desk":
		if _motion:_motion.kill()
		_slide(158)
		_screen = 202
		if row.get("gestures",{}).get("han")=="滑椅":
			_slide(176)
			_motion = create_tween().set_trans(Tween.TRANS_SINE)
			_motion.tween_method(_slide,176.0,158.0,0.8)
		elif row.get("screen")=="slide":
			_screen = 182
			_motion = create_tween().set_trans(Tween.TRANS_SINE)
			_motion.tween_interval(0.72)
			_motion.tween_method(_push_screen,182.0,206.0,0.5)
	for id in actors:
		var actor = actors[id]
		actor.speaking = voice==id
		actor.diner_art.line_started(row,actor.speaking)
