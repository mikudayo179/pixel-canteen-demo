extends "res://assets/maps/pixels.gd"

# A layout contains [x, y, optional body, optional facing]. A missing row
# clears this cast only. Remote portraits and map actors keep their own stage.
const Past = preload("res://counter/flashbacks.gd")
const Actor = preload("res://counter/story_actor.gd")
const Person = preload("res://counter/person.tscn")
const DIRECTIONS := "res://assets/story/story_directions.json"
static var book: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIRECTIONS))
var actors := {}
var _layout := ""
var _night := preload("res://assets/maps/diner/night_table.gd").new()
var _supper := preload("res://assets/maps/diner/supper_props.gd").new()

func _ready() -> void:
	add_child(_night)
	add_child(_supper)

# The low table physically supports the food in these shots. Its position
# follows the cast if the camera places them further along the platform.
func _draw() -> void:
	# Keep the paperwork itself and both dates readable. The reaction
	# inserts disappear completely for the turn and the joined stamp.
	if _layout in ["turn_over","claim_line","claim_return"]:
		for actor in actors.values():_depot_insert(int(actor.position.x))
	if _layout in ["account_pair","rush_out","cash_table"]:
		# Use the right-hand stool, keeping the cup at the guest's hand.
		_table(208,125,27)
		box(217,135,6,37,DARK)
		box(218,136,3,35,"9d654c")
	if _layout=="route":
		_tray(134,131)
	if _layout in ["account","account_pair","rush_out","cash_table"]:
		_tray(192,135)
	if _layout in ["supper","share"]:
		var x := int(actors.ahe.position.x)-25
		_table(x-12,109,24)
		box(x-2,115,5,13,DARK)
		box(x-1,116,2,11,"9d654c")
		cut(x-9,126,19,3,DARK)
		_bowl(x,111)

func _depot_insert(x: int) -> void:
	cut(x-33,36,67,98,"251e29",4)
	cut(x-32,37,65,95,"bf8257",3)
	cut(x-31,38,63,93,"352c39",2)
	box(x-30,40,61,40,"283647")
	for dx in [-28,-8,12]:
		box(x+dx,42,17,29,"455361")
		box(x+dx,42,17,4,"65717a")
		box(x+dx,67,17,4,"344255")
	box(x-30,74,61,4,"80513d")
	box(x-30,75,61,1,"c38655")
	box(x-30,105,61,24,"52414a")
	box(x-30,106,61,2,"806155")
	cut(x-19,124,39,4,"2b2331",2)

# A tray on the spare stool keeps the objects at the hand's height.
func _tray(x: int, y: int) -> void:
	cut(x-20,y-1,40,141-y,DARK,2)
	box(x-19,y,38,139-y,"884134")
	box(x-18,y,36,2,"e7a15d")

func _table(x: int, y: int, width: int) -> void:
	cut(x-1,y-1,width+2,13,DARK,2)
	box(x,y,width,7,"bc774a")
	box(x+1,y,width-2,1,"ffd283")
	box(x,y+7,width,3,"733737")
	box(x,y+7,width,1,"ef9b57")

func _bowl(x: int, y: int) -> void:
	cut(x-9,y-1,19,3,"704335")
	cut(x-8,y-6,17,7,DARK,2)
	box(x-7,y-5,15,3,"d8e6ce")
	box(x-5,y-2,11,2,"82a1a4")
	box(x-5,y-5,11,1,"b86831")
	box(x-2,y-6,5,2,"fdd17e")

# Check unfiltered lines first. A new optional line must not silently send
# the following gesture to the previous speaker or to a different branch.
static func aligned(lines: Array, sheet: Array) -> bool:
	if lines.size()!=sheet.size():return false
	for i in lines.size():
		var row = sheet[i]
		if row==null:continue
		if not row is Dictionary or not book.layouts.has(row.get("stage","")):return false
		var text: String = lines[i]
		var gate := ""
		if text.begins_with("?"):
			gate = text.get_slice("|",0).substr(1)
			text = text.substr(gate.length()+2)
		var speaker := text.get_slice("|",0) if text.contains("|") else ""
		if gate!=row.get("gate","") or speaker!=row.get("speaker",""):return false
		if not text.begins_with(row.get("cue","")):return false
	return true

static func direction(flow) -> Dictionary:
	var sheet: Array = flow.page.get("story_directions",book.pages.get(flow.state.id,[]))
	if sheet.is_empty() or not aligned(flow.page.lines,sheet):return {}
	var cursor: int = flow.state.line
	for i in sheet.size():
		var raw: String = flow.page.lines[i]
		if raw.begins_with("?") and not flow.matches(raw.get_slice("|",0).substr(1)):continue
		if cursor==0:return sheet[i] if sheet[i]!=null else {}
		cursor -= 1
	return {}

func show_line(flow, prop: Node2D, detail: bool, advancing := false) -> void:
	for actor in actors.values():
		actor.hide()
		actor.set_process(false)
		actor.queue_free()
	actors.clear()
	var row := direction(flow)
	_layout = row.get("stage","")
	queue_redraw()
	_night.present(row,flow,prop,actors)
	_supper.present(row,prop,actors)
	if row.is_empty():return
	var layout: Dictionary = book.layouts[row.stage]
	var beat := {} if detail else row
	if detail and row.has("inspect") and not flow.state.seen.is_empty():
		var item: Dictionary = flow.page.items[flow.state.seen.back()]
		beat = row.inspect.get(item.name,{})
	var table := get_node_or_null("../View/Depot/Table") if row.stage in ["paperwork","signatures"] else null
	if row.stage=="board_bus":table = get_node("../Entrance/Frame")
	if row.stage in ["walkin","doorseat"]:table = get_node("../Entrance/Furniture")
	for id in layout:
		var mark: Array = layout[id]
		var at := Vector2(mark[0],mark[1])
		if id.begins_with("fan_"):at.x += _night.table_offset
		var pose: String = mark[2] if mark.size()>2 else "stand"
		var left: bool = mark.size()>3 and mark[3]<0
		if id=="saeki":
			# The father's existing portrait sheet is full height, with no
			# countertop crop. Select his own talking clip for a close-up.
			var father = Person.instantiate()
			father.setup("owner",{"id":id},at,true,"portrait")
			var owner = father.owner_art
			owner.portrait_sheet = Past.dress(flow.state.id,id,owner.track,owner.SHEET)
			father.look = mark[3] if mark.size()>3 else -1
			father.speaking = beat.get("voice","")==id
			var face := "left" if father.look<0 else "right"
			father.owner_art.track.select(("speak_" if father.speaking else "idle_")+face)
			if advancing and id in beat.get("enter_from",{}):
				father.position.x = beat.enter_from[id]
				father.move_to(at.x)
			add_child(father)
			actors[id] = father
			continue
		var actor := Actor.new(id)
		actor._sheet = Past.dress(flow.state.id,id,actor.track,actor._sheet)
		if table:
			table.get_parent().add_child(actor)
			table.get_parent().move_child(actor,table.get_index())
		else:
			add_child(actor)
		actor.play(beat,at,pose,left,advancing)
		actors[id] = actor
		if id=="last_rider" and table:
			table.get_parent().rider = actor
			if actor.event=="mouthful":
				actor.across_table(preload("res://assets/characters/last_rider/side-back.png"),
					preload("res://assets/characters/last_rider/side-front.png"))
		# The offer used to start alongside the sit. Keep that timing even
		# when the partner first has to walk from the door to the stool.
		if actor._walking and actor.event=="stophand":
			var chapter = get_node("../ChapterCast")
			if chapter.actors.has("wei"):
				var wei = chapter.actors.wei
				wei.diner_art.line_started({},false)
				actor.reached_seat.connect(wei.diner_art.line_started.bind(chapter.direction(flow),false),CONNECT_ONE_SHOT)
	# Props and hands must never both supply a second copy of the object.
	match row.stage:
		"window":
			prop.present("",0)
		"quote":
			prop.position.x = 191
		"fold":
			prop.position = Vector2(241,97)
		"doorstep":
			prop.position.x = 290
		"arrival":prop.position.x = 148
		"route":prop.position = Vector2(134,130)
		"loaded","seated","bar","collars","twoplates","shoulders":
			prop.position.x = 176
	for id in actors:
		if id=="saeki":continue
		if actors[id].event in ["note","square","slide","rinse","carry","split","gather","ready"]:
			prop.present("",0)
