extends "res://assets/maps/pixels.gd"

var state := {}
var elapsed := 0.0
# Leave four pixels between the glass and the bowl at x=223, including Continue.
const WATER_END := 213.0
var water_x := WATER_END
const Lin = preload("res://counter/lin.gd")
var lin_art: Lin
const Jiang = preload("res://counter/jiang.gd")
const UMBRELLA = preload("res://assets/characters/jiang/umbrella.png")
var jiang_art: Jiang
const Tao = preload("res://counter/tao.gd")
var tao_art: Tao
const Shuichi = preload("res://counter/shuichi.gd")
var owner_art: Shuichi
var _window: Jiang

func window_caption(row: Dictionary) -> void:
	var cue := Jiang.Expressions.cue(row,"gestures",Jiang.ID)
	if state.has("outside") or cue in ["online","notifications"]:
		if not _window:
			_window = Jiang.new("window")
		_window.track.select("window" if state.has("outside") else "online")
	else:
		_window = null

func slide(fast: bool) -> void:
	state.water = true
	water_x = 143
	# Wait for the palm at x=141. The two salt branches still end on time.
	var delay := 0.24 if owner_art else 0.0
	create_tween().tween_property(self,"water_x",WATER_END,(0.42 if fast else 0.91)-delay).set_delay(delay)

func _process(delta: float) -> void:
	elapsed += delta
	if _window:
		_window.track.advance(delta)
	queue_redraw()

func _draw() -> void:
	if _window and (state.has("outside") or _window.track.name=="online_left"):
		_window.draw_window(self)
	if owner_art:
		owner_art.draw_work(self)
	elif state.has("ledger") and not state.has("chair"):
		box(90,106,20,5,"e7ae71")
		box(99,106,2,5,"864a39")
	if state.has("chop") and not state.has("box"):
		for n in 4:
			box(196+n*3,106,2,3,"9fc761")
	if state.has("water"):
		var x := roundi(water_x)
		box(x,101,6,10,"c8eee9")
		box(x+1,104,4,6,"689cb1")
	if state.has("box") and (not tao_art or tao_art.parcel_x()==Tao.COUNTER.x):
		draw_texture(Tao.PARCEL,Tao.COUNTER)
	if state.has("bucket"):
		if jiang_art and jiang_art.parked():
			draw_texture(UMBRELLA,Vector2(73,125))
		var rim := owner_art.pail_top() if owner_art else Vector2(77,153)
		if rim.y>=0:
			draw_set_transform(rim-Vector2(77,153))
			if rim.y<153:
				for sign_x in [-1,1]:
					draw_line(Vector2(77,135),Vector2(77+6*sign_x,153),Color("afa6a0"),1)
			cut(70,154,15,15,"272538",2)
			cut(71,155,13,13,"52536e",2)
			box(72,156,2,10,"747589")
			box(69,153,17,3,"877f83")
			box(71,153,13,1,"b4b4b8")
			draw_set_transform(Vector2.ZERO)
	if state.has("wipe") and not owner_art:
		box(124+roundi(sin(elapsed*4)*6),110,13,4,"ffe9c4")
	if state.has("kit") and not tao_art:
		cut(25,140,23,18,"2e2735",2)
		box(27,142,19,13,"607582")
		box(27,146,19,2,"342c39")
		box(31,151,6,3,"fae5c6")
		box(40,145,3,5,"feb35e")
	if state.has("crack"):
		cut(359,99,12,5,"fff6d8" if state.has("white") else "ffe4c177",2)
		box(363,99,4,3,"ffab4d")
	if state.has("chip"):
		var x := 222 if state.has("return_chip") else 210
		if lin_art:
			x = lin_art.chip_x(x)
		if x>=0:
			box(x,109,8,5,"241d38")
			box(x+1,110,6,3,"629e96")
			box(x+3,110,1,2,"fffacb")
	if state.has("chair"):
		glow(134,139,48,42,"ffd78591")
