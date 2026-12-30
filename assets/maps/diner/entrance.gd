extends Node2D

const Street = preload("res://assets/maps/diner/entrance_street.gd")
const Room = preload("res://assets/maps/diner/entrance_room.gd")
const Joinery = preload("res://assets/maps/diner/entrance_joinery.gd")
const FRONT := ["delivery","mei","page","call","own","terms","handoff","relay","leave_msg","distant","father_msg","invite","safe"]
const INSIDE := ["noodles","wrist","reader","giveback"]
var camera := ""
var page := ""
var line := 0
var opened := false
var lit := true
var sign := false
var angle := false
var inward := false
var rider: Node2D
var sticks_down := true
# The bevel and the sight line change together. Offsets are indexed by
# the same seated keys as the knee, after the actual sit clip has ended.
const SEAT_OFFSETS := [-36,-36,-36,-34,-31,-26,-19,-12,-5,3,12,20,20,17,12,7,4,2,0,0]
var night := false
var rain := false
var food := false
var drop := 0
var raised := false
var stool := false
var wedged := false
var washed := false
var second := false
var arrival := false
var departing := false
var clock := 0.0
var since_cut := 0.0

func _ready() -> void:
	process_priority = 4
	for id in ["City","Traffic","Inside","Board","Door","Reflections","Frame","Shutter","Sill","Furniture","Bucket","Rain","Shade"]:
		var part: Node2D
		if id in ["City","Traffic"]:part = Street.new()
		elif id in ["Inside","Frame","Sill","Furniture"]:part = Room.new()
		else:part = Joinery.new()
		part.name = id
		add_child(part)
	hide()
	set_process(false)

# Consume only the existing, filtered story cursor. A direct jump or a previous
# line reconstructs the shot without carrying any choice into another route.
func present(flow) -> void:
	var id: String = flow.state.id
	var cursor: int = flow.state.line
	# Keep the bus moving across lines. Advance to a fresh service only
	# on the arrival cue, not with each line of conversation.
	var same_bus := id=="last" and page==id and cursor==line+1 and cursor in [4,5,6,7,10]
	var changed := page!=id or cursor!=line
	page = id
	line = cursor
	if changed and not same_bus:since_cut = 0
	camera = ""
	if page in FRONT:camera = "front"
	if page=="terms" and line>=4:camera = "bar"
	if page in INSIDE:camera = "bar"
	if page=="curtain" and line in [5,6]:camera = "front"
	if page=="reader" and flow.matches("consult_owner"):camera = "side"
	if page=="outside":camera = "side" if line<2 else "front"
	if page=="last":camera = "seat"
	night = camera=="seat" or page in ["curtain","handoff","relay","leave_msg","distant","father_msg","invite","safe"]
	angle = page=="curtain" and line==6
	inward = false
	rider = null
	sticks_down = true
	lit = page!="last" or not flow.at_last_line()
	sign = night and lit
	food = page=="outside"
	raised = page in ["wrist","reader","giveback","outside"] or (page=="noodles" and line>=8)
	stool = page in ["mei","page","call","own"]
	rain = page in ["own","call"]
	drop = 23 if page in ["distant","father_msg","invite","safe"] else 0
	if page=="safe" and flow.at_last_line():drop = 11
	opened = page in ["delivery","handoff","relay","distant","invite","safe","own"]
	wedged = page=="last" and line>=3 and line<8
	washed = page=="last" and line>=8
	second = wedged and line>=5
	arrival = page=="last" and line>=3 and line<=8
	departing = page=="last" and line>=9
	if camera=="seat":opened = wedged or line==8
	refresh()

func refresh() -> void:
	visible = not camera.is_empty()
	set_process(visible and (camera in ["seat","side"] or rain))
	if not visible:return
	var exterior := camera!="bar"
	$City.visible = camera in ["seat","side"]
	$Traffic.visible = $City.visible
	$Inside.visible = camera in ["front","side"]
	$Board.visible = camera=="bar" or (camera=="front" and page in ["curtain","outside"])
	$Door.visible = exterior
	$Reflections.visible = exterior
	$Frame.visible = exterior
	$Shutter.visible = camera=="front"
	$Sill.visible = exterior
	$Furniture.visible = camera in ["seat","side"] or stool or page in ["delivery","leave_msg","handoff","relay","father_msg","invite"]
	$Bucket.visible = camera=="seat" and (wedged or washed)
	$Rain.visible = rain
	$Shade.visible = camera=="seat" and not lit
	for part in get_children():
		if part.visible:part.queue_redraw()

func _process(delta: float) -> void:
	clock += delta
	since_cut += delta
	if $Traffic.visible:$Traffic.queue_redraw()
	if $Rain.visible:$Rain.queue_redraw()
	if page=="last" and is_instance_valid(rider) and rider.event=="mouthful":
		var down: bool = rider.track.name!="mouthful_right" or rider.track.index>=rider.track.clip.release
		if down!=sticks_down:
			sticks_down = down
			$Furniture.queue_redraw()
	if page=="last" and line==1:
		var moved := since_cut>=0.45 and since_cut<1.35
		if is_instance_valid(rider):
			var offset: int = SEAT_OFFSETS[rider.track.index] if rider.track.name=="edge_right" else (-36 if rider.track.name=="sit_right" else 0)
			rider.position.x = rider._target-offset
			moved = offset>=12
		if moved!=inward:
			inward = moved
			$Frame.queue_redraw()

func props(flow, prop: Node2D) -> void:
	var remaining: int = flow.lines.size()-1-line
	var seen: int = flow.state.seen.size()
	match page:
		"terms":
			prop.position = Vector2(178,111)
			prop.present("egg" if camera=="bar" else "",0)
		"reader":
			prop.position = Vector2(175,110) if camera=="side" else Vector2(245,111)
			prop.present("chip" if remaining<=1 else "offline",seen)
		"wrist","giveback":
			prop.position = Vector2(239 if page=="giveback" else 249,111)
			prop.present("cloth" if page=="wrist" or line<4 else "",0)
		"noodles":
			prop.present("bowl",0)
		"page","call","own":
			prop.position = Vector2(271,100)
			prop.present("papers",0)
		"handoff","relay":
			prop.position = Vector2(278,100)
			prop.present("pickup",0)
		"father_msg","invite":
			prop.position = Vector2(278,100)
			prop.present("tickets",0)
		_:prop.present("",0)
