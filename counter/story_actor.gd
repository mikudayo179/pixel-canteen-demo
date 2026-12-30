extends Node2D

signal reached_seat

# Chapter close-ups use the same exported timebase and pixels as real service.
const Track = preload("res://restaurant/pixel_track.gd")
const Expressions = preload("res://restaurant/expressions.gd")
const Diner = preload("res://counter/diner.gd")
const YOUNG := {
	"ahe":preload("res://assets/characters/ahe/side.png"),
	"minato_child":preload("res://assets/characters/minato_child/side.png"),
	"luwen_child":preload("res://assets/characters/luwen_child/side.png"),
}
const REST := {"seat":"wait","desk":"fold","bench":"bench","hook":"hook","haul":"haul","stand":"idle"}
static var atlases := {}
var track: Track
var identity: String
var pose: String
var event: String
var _sheet: Texture2D
var _offset: Vector2
var _target := 0.0
var _walking := false
var _depart := false
var _travel := 0.0
var _floor_y := 0.0
var _aisle_end := 0.0
var _left := false
var _hold := false
var _sit_first := false
var crop_bottom := 0
var plate_tilt := -1.0
var _sequence: Array = []
var _exit_to
var _front: Sprite2D

func _init(id: String) -> void:
	identity = id
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sheet = YOUNG.get(id,Diner.SHEETS.get(id))
	if not atlases.has(id):
		atlases[id] = JSON.parse_string(FileAccess.get_file_as_string("res://assets/characters/%s/atlas.json" % id))
	track = Track.new("side",atlases[id])
	_offset = -Vector2(track.view.origin[0],track.view.origin[1])

func _fits(label: String) -> bool:
	if not track.view.events.has(label):return false
	# The atlas owns the support, including low benches and shoulder gear.
	var clip: Dictionary = track.view.clips[track.view.events[label]]
	return clip.get("pose","seat")==pose

func _event(row: Dictionary) -> String:
	var gesture := Expressions.cue(row,"gestures",identity)
	var label: String = Expressions.catalog[identity].gestures.get(gesture,"")
	if not label.is_empty() and _fits(label):return label
	var speaking: bool = row.get("voice","")==identity
	var face := Expressions.resolve(row,identity,speaking,track.view)
	if not face.is_empty():
		var variant := pose+"_"+face
		if _fits(variant):return variant
		if _fits(face):return face
	if speaking and (pose=="seat" or (identity in YOUNG and pose=="stand")):return "speak"
	return REST[pose]

func play(row: Dictionary, at: Vector2, body: String, left: bool, advancing := false) -> void:
	plate_tilt = -1.0
	set_process(true)
	show()
	_depart = identity in row.get("depart",[])
	position = at
	_left = left
	scale.x = -1 if left else 1
	pose = body
	event = _event(row)
	_sequence = row.get("sequence",{}).get(identity,[]).duplicate() if advancing else []
	_exit_to = row.get("exit_to",{}).get(identity) if advancing else null
	_hold = event in ["horn","announce","offer","square","slide","split","gather","note","ready","pass"]
	_hold = _hold or identity in row.get("hold",[])
	_sit_first = advancing and pose=="seat" and identity in row.get("sit_first",[]) and track.view.events.has("sit")
	_target = at.x
	_floor_y = at.y
	_aisle_end = 0.0
	var steps: int = row.get("steps",{}).get(identity,0)
	if advancing and identity in row.get("enter_from",{}):
		steps = int(_target)-row.enter_from[identity]
	_walking = steps!=0 and (advancing or identity not in row.get("settled",[]))
	if _walking:
		scale.x = signi(steps)
		position.x -= steps
		_travel = position.x
		if row.get("stage","") in ["old_workmates","rush_out"]:
			_aisle_end = maxf(_target,position.x)
	var stride := pose+"_walk"
	if not track.view.events.has(stride):stride = "walk_right"
	if _walking:track.select(stride,true)
	else:_begin_pose()
	# On rewind or load, restore a completed transfer or change of seat.
	if not advancing and identity in row.get("settled",[]):
		track.index = track.clip.cells.size()-1
		set_process(false)
		if _depart:hide()
	queue_redraw()

func _begin_pose() -> void:
	if not _sequence.is_empty():track.select(_sequence.pop_front(),true)
	else:track.select("sit" if _sit_first else event,true)

func _process(delta: float) -> void:
	var before := track.cell
	if _walking:
		var last := position.x
		_travel = move_toward(_travel,_target,delta*track.clip.stride*1000.0/track.period)
		position.x = roundf(_travel)
		if _aisle_end:
			# Move the hand anchor too, so the two lunch stacks follow the runner.
			position.y = _floor_y + preload("res://assets/maps/diner/countertop.gd").aisle_depth(position.x,_aisle_end,_depart)
		track.advance(delta,absf(position.x-last))
		if is_equal_approx(position.x,_target):
			_walking = false
			if _depart:
				hide()
				set_process(false)
				return
			scale.x = -1 if _left else 1
			_begin_pose()
			if _sit_first:reached_seat.emit()
	elif track.advance(delta):
		if not _sequence.is_empty():_begin_pose()
		elif _exit_to!=null:
			_target = float(_exit_to)
			_travel = position.x
			scale.x = signf(_target-position.x)
			_walking = true
			_depart = true
			track.select("walk_right",true)
		elif _sit_first:
			_sit_first = false
			track.select(event,true)
		elif _hold:
			set_process(false)
		else:
			track.select("haul" if event=="fasten" else REST[pose])
	if before!=track.cell:queue_redraw()

# The table occludes the torso. Aseprite exports the grip and sticks
# separately so only those cels can reach across the tabletop.
func across_table(back: Texture2D, front: Texture2D) -> void:
	_sheet = back
	_front = Sprite2D.new()
	_front.texture = front
	_front.region_enabled = true
	_front.centered = false
	_front.position = _offset
	_front.z_index = 1
	add_child(_front)

func _draw() -> void:
	if crop_bottom==0 and ((_walking and _aisle_end>0) or pose in ["stand","haul","desk","bench","hook"]):
		draw_rect(Rect2(-12,78,24,2),Color("160f2780"))
	var region := track.region()
	if crop_bottom>0:region.size.y = minf(region.size.y,crop_bottom-_offset.y)
	if _front:_front.region_rect = region
	if plate_tilt<0.0:
		draw_texture_rect_region(_sheet,Rect2(_offset,region.size),region)
		return
	# Minato's extended carry cel. His face and boots stay fixed. Step the
	# sleeve, gripping fingers and rim together in whole pixel columns.
	for part in [Rect2(0,0,80,31),Rect2(0,31,42,15),Rect2(0,46,80,46)]:
		draw_texture_rect_region(_sheet,Rect2(_offset+part.position,part.size),Rect2(region.position+part.position,part.size))
	for x in range(42,71):
		var dy := roundf(plate_tilt*clampf((57-x)*0.24,-3.0,3.0)*smoothstep(42.0,47.0,x))
		var top := 31.0-maxf(dy,0.0)
		var piece := Rect2(region.position+Vector2(x,top),Vector2(1,15+absf(dy)))
		draw_texture_rect_region(_sheet,Rect2(_offset+Vector2(x,top+dy),piece.size),piece)
