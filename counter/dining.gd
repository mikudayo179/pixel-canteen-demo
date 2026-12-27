extends Node2D

# Two inserts in the existing room. No persistent state: reconstruct the
# furniture, hands and dishes even on a backwards jump or a restored choice.
const Room = preload("res://counter/dining_room.gd")
const Items = preload("res://counter/dining_items.gd")
const FIXTURES := ["Bay","Aisle","Shutter","Rack","Sink","Board","Seats","Stools","WindowTable"]
const ITEMS := ["Uniform","Spatulas","Water","Shoes","Meals","Seeds","Packing","Menu","Dish","Spill"]
const PAN := 100
const TABLE_SHIFT := -98
const BASIN_SHIFT := 244
const MINATO_X := 304
var annex := preload("res://counter/annex.gd").new()
var camera := ""
var page := ""
var plate := ""
var meals := ""
var shutter := 0
var seeds := 0
var packed := 0
var turned := false
var close_view := false

func _ready() -> void:
	annex.name = "Annex"
	add_child(annex)
	for key in FIXTURES+ITEMS:
		var part: Node2D = Room.new() if key in FIXTURES else Items.new()
		part.name = key
		add_child(part)
		if key in ["WindowTable","Seats","Meals","Stools","Uniform","Menu","Seeds"]:
			part.position.x = TABLE_SHIFT
		if key=="Sink":part.position.x = BASIN_SHIFT
		if key=="Spill":
			part.position.x = MINATO_X+139
			part.scale.x = -1
	hide()

func _reset() -> void:
	annex.present("")
	camera = ""
	plate = ""
	meals = ""
	shutter = 0
	seeds = 0
	packed = 0
	turned = false
	close_view = false
	for key in FIXTURES+ITEMS:
		get_node(key).hide()
		get_node(key).queue_redraw()
	hide()

func present(stage,flow,cast,chapter,prop) -> void:
	_reset()
	stage.bar.position.x = 0
	var cook = stage.bar.get_node("Cook")
	cook.position = Vector2(200,56)
	cook.show()
	page = flow.state.id
	if not stage.bar.visible:return
	var row: Dictionary = cast.direction(flow)
	var layout: String = row.get("stage","")
	var actor = cast.actors.get("minato")
	var last: bool = flow.at_last_line()
	var seen: Array = flow.state.seen
	match page:
		"kitchen","rent","sublet":
			annex.present(page,last)
			prop.present("",0)
			show()
			return
		"boxes","football","together":
			# The existing night table sits in front of the original counter.
			if page=="boxes" and not chapter.direction(flow).is_empty():prop.present("",0)
			return
		"uniform":
			camera = "window"
			prop.present("",0)
			$Uniform.visible = flow.matches("lent") and chapter.actors.has("wei")
			$Stools.visible = flow.matches("lent") and not $Uniform.visible
			if $Uniform.visible:chapter.actors.wei.position.x = 36
		"ribs":
			packed = seen.size()
			prop.present("",0)
			if packed>0:$Packing.show()
		"dumpling":
			if layout in ["arrival","collars"]:prop.present("",0)
			elif row.get("gestures",{}).get("open_collar")=="托住盘沿":prop.rotation = -0.13
		"wait","name":
			if not last:return
			camera = "threshold"
			shutter = 70 if page=="wait" else 107
			$Shoes.visible = page=="wait"
			prop.present("",0)
		"wash","water","plate","price","return_plate","sunday":
			prop.present("",0)
			if page=="sunday" and layout=="window":
				camera = "window"
			elif page=="wash" and not last:return
			elif page=="return_plate" and layout=="bar":return
			else:
				camera = "sink"
				shutter = 61
				plate = row.get("dish","basin")
				if actor:
					actor.position = Vector2(MINATO_X,49)
					actor.scale.x = 1 if actor.event=="rinse" else -1
					if actor.event=="rinse":
						plate = "held"
						actor._hold = true
					elif actor.event=="carry" or plate in ["shared","take"]:
						# Use the actual carry frame through the whole exchange,
						# including the two questions between the reaches.
						actor.track.select("carry",true)
						actor.track.advance(0.63 if plate=="shared" else 0.08)
						actor.set_process(false)
						if plate=="basin":plate = "held"
				else:
					plate = "rack" if page=="price" else ""
				if plate=="rack":shutter = 107
				$Spill.visible = plate=="tilt"
		"clock" when layout=="waterbags":
			camera = "window"
			close_view = true
			prop.present("",0)
		"hour","refuse","sit","clock":
			if layout!="window":return
			camera = "window"
		"after_a":
			if chapter.actors.has("wei"):return
			camera = "window"
			meals = "waiting"
			prop.present("",0)
		"after_b":
			if layout not in ["advance","refund_table","window"]:return
			camera = "window"
			close_view = layout!="window"
			$Water.visible = close_view
			prop.present("",0)
		"talk":
			camera = "window"
			$Spatulas.visible = layout=="takeout"
			$Menu.show()
			turned = last or flow.state.line==flow.lines.size()-2
			prop.present("",0)
		"shoe":
			var mei = cast.actors.get("mei")
			if not mei:return
			camera = "window"
			close_view = true
			mei.position = Vector2(134+TABLE_SHIFT,56)
			meals = "single"
			prop.present("",0)
		"close":
			if not last:return
			camera = "window"
			meals = "last"
			prop.present("",0)
		_:return
	if camera.is_empty():
		visible = $Packing.visible
		return
	if layout=="window":
		for guest in cast.actors.values():guest.position.x += TABLE_SHIFT
		meals = "soup"
		var qiu = cast.actors.qiu
		if qiu.event not in ["split","gather"]:
			seeds = row.get("piles",1)
	if camera=="window" and page in ["sunday","hour","sit","refuse","clock"] and flow.matches("private,!truth"):
		plate = "rack"
	show()
	var window := camera=="window"
	var sink := camera=="sink"
	$Bay.visible = window
	$Rack.visible = sink or (window and plate=="rack")
	$Shutter.visible = sink or camera=="threshold"
	$Sink.visible = sink
	$Board.visible = window and page!="close"
	$WindowTable.visible = window and layout!="last_stool"
	$Seats.visible = $WindowTable.visible
	$Dish.visible = plate in ["basin","rack","tilt"]
	$Meals.visible = not meals.is_empty()
	$Seeds.visible = seeds>0
	if window:
		stage.bar.position.x = PAN
		cook.position.x = 121
		return
	if not sink:return
	$Aisle.show()
	cook.hide()
	stage._place(cook,$WindowTable,Vector2(MINATO_X-46,48),1)
	if plate=="shared":
		var lu = stage.map_actors.Cook
		lu.position.y = 43
		lu.visual.track.select("explain_right",true)
		lu.visual.track.advance(0.40)
		lu.set_process(false)
		lu.queue_redraw()
