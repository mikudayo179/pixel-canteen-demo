extends "res://assets/maps/pixels.gd"

# Shot furniture only. A shared side table leaves all three service seats
# and the regular guest queue untouched. Everything is derived on each cut.
var layout := ""
var packed := 0
var projecting := false
var spoon_down := false
var _actors: Dictionary
var _third_box := false
var table_offset := 0
var _tips := Vector2i.ZERO

# Wei's far hand stays at the table while her other hand quotes the price.
# Match the partner's raised palm and pull back before the spoon comes out.
const OFFER := [Vector2i(160,119),Vector2i(162,117),Vector2i(163,115),Vector2i(164,113),
	Vector2i(165,112),Vector2i(165,112),Vector2i(163,114),Vector2i(162,116),Vector2i(161,118),Vector2i(160,119)]

func _ready() -> void:
	# Read the current frame after the actor has advanced, before drawing.
	process_priority = 5

func present(row: Dictionary, flow, prop: Node2D, actors: Dictionary) -> void:
	layout = row.get("stage","")
	# Leave the doorway clear for the apprentices. Move the bowls and
	# their guests together, keeping the projector and takeaway at the bar.
	table_offset = 46 if flow.state.id=="boxes" else 0
	_actors = actors
	packed = 0
	projecting = false
	_third_box = false
	spoon_down = row.get("spoon_down",false)
	_tips = Vector2i.ZERO
	set_process(row.get("gestures",{}).get("wei_partner") in ["递回勺子","拦筷子"])
	queue_redraw()
	match layout:
		"table_bill","matchday":
			projecting = flow.state.id=="together"
			# A reservation slip is not a third meal. Old saves only show it
			# while the inspection is visible, even after rewinding.
			var third: bool = flow.state.id=="boxes" and flow.matches("packed,!old_boxes")
			for i in flow.state.seen:
				match flow.page.items[i].name:
					"扣好放映器":projecting = true
					"装好第三盒":third = true
			_third_box = third
			prop.present("reel" if projecting else "",0)
			prop.position = Vector2(336,120) if table_offset else Vector2(24,110)
		"old_workmates":
			prop.present("",0)
		"knocking","last_stool":
			prop.present("",0)
		"rib_pickup":
			# Only the last correct choice hands the three boxes to the actor.
			packed = flow.state.seen.size()
			prop.present("",0)

func _process(_delta: float) -> void:
	var actor = _actors.get("wei_partner")
	if not is_instance_valid(actor):
		set_process(false)
		return
	if actor.event=="stophand":
		if actor._walking or actor.track.name=="sit_right":return
		var chapter = get_node_or_null("../../ChapterCast")
		if actor.track.name=="stophand_right" and chapter and chapter.actors.has("wei"):
			_tips = OFFER[actor.track.index]
		else:
			_tips = Vector2i.ZERO
			set_process(false)
		queue_redraw()
		return
	if actor.track.name!="returnspoon_right" or actor.track.index>=actor.track.clip.release:
		spoon_down = true
		set_process(false)
		queue_redraw()

func _board(x: int, y: int, width: int) -> void:
	cut(x-2,y-1,width+4,11,"251826",2)
	box(x,y,width,5,"b16a47")
	box(x+1,y,width-2,1,"f5b673")
	box(x,y+5,width,3,"7c3934")
	box(x,y+5,width,1,"e88a4b")
	for u in [x+5,x+width-9]:
		box(u,y+9,5,31,DARK)
		box(u+1,y+9,2,30,"744144")

func _noodles(x: int, y: int) -> void:
	cut(x-6,y+1,12,3,"562a2d")
	cut(x-7,y-7,14,10,DARK,2)
	cut(x-6,y-5,12,7,"56878c",2)
	box(x-5,y-4,10,3,"91b5ab")
	box(x-4,y,8,1,"cce0c2")
	box(x-6,y-6,12,2,"ffdf99")
	for k in 3:box(x-5+k*4,y-7+k%2,3,2,"d97f45")

func _box(x: int, y: int, tin := false) -> void:
	cut(x-11,y-7,22,8,DARK)
	box(x-10,y-6,20,6,"679691" if tin else "a05e43")
	box(x-10,y-6,20,2,"badfc7" if tin else "fcd097")
	for q in [-6,5]:box(x+q,y-6,2,6,"4a6674" if tin else "603437")
	if tin:
		box(x-5,y-11,11,4,DARK)
		box(x-4,y-10,9,1,"bcdecd")

func _pitch(x: int, y: int) -> void:
	glow(x+45,y+18,74,33,"87d3a042")
	cut(x-2,y-2,94,41,"25343e",2)
	box(x,y-1,90,1,"637c78")
	box(x,y,90,37,"315952")
	for k in 9:box(x+k*10,y+1,10,35,"39795d" if k%2==0 else "3c8260")
	for edge in [3,33]:box(x+4,y+edge,82,1,"a4c793")
	for u in [4,45,85]:box(x+u,y+4,1,29,"a4c793")
	for u in [5,72]:
		for v in [10,26]:box(x+u,y+v,13,1,"a4c793")
		box(x+(17 if u==5 else 72),y+10,1,16,"a4c793")
	for p in [Vector2i(13,18),Vector2i(37,20),Vector2i(58,13),Vector2i(72,26)]:
		box(x+p.x-1,y+p.y+4,5,1,"29554c")
		box(x+p.x,y+p.y,3,4,"f7e1ac" if p.x<45 else "89cedc")
		box(x+p.x+1,y+p.y-2,2,2,"e4b17f")
	box(x+29,y+23,2,2,"fff3ce")

func _draw() -> void:
	match layout:
		"table_bill","matchday":
			_board(44+table_offset,121,182)
			for x in [77,127,141,191]:_noodles(x+table_offset,122)
			if projecting:
				if table_offset:_board(316,121,40)
				else:_board(4,111,37)
				_pitch(75,41)
			if _third_box:_box(290,110)
		"old_workmates":
			_board(149,124,29)
			_noodles(164,125)
			if _tips!=Vector2i.ZERO:
				# Step on the same pixel grid as the hands, even at 3x.
				for x in range(149,_tips.x+1):
					var y := roundi(lerpf(123,_tips.y,inverse_lerp(149,_tips.x,x)))
					box(x,y,1,4,"432830")
					box(x,y,1,1,"ffe3a3")
					box(x,y+2,1,1,"ffe3a3")
				box(_tips.x-1,_tips.y,4,3,"ad4631")
				box(_tips.x,_tips.y,3,1,"ffac52")
			if spoon_down:
				cut(153,114,8,5,DARK)
				box(154,115,6,2,"b5d1bf")
				box(155,115,4,1,"f4e8bf")
				box(159,115,11,3,DARK)
				box(159,116,11,1,"b5d1bf")
		"last_stool":
			_board(152,122,29)
			_box(166,121,true)
