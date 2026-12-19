extends "res://counter/pixels.gd"

var state := {}
var elapsed := 0.0
var water_x := 222.0

func slide(fast: bool) -> void:
	state.water = true
	water_x = 143
	create_tween().tween_property(self,"water_x",222.0,0.42 if fast else 0.91)

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func _draw() -> void:
	if state.has("outside"):
		cut(26,74,13,17,"282848",4)
		cut(22,89,19,47,"313052",4)
		box(22,94,2,39,"6984af")
	if state.has("ledger") and not state.has("chair"):
		box(90,106,20,5,"e7ae71")
		box(99,106,2,5,"864a39")
	if state.has("chop") and not state.has("box"):
		for n in 4:
			box(196+n*3,106,2,3,"9fc761")
		box(208,102+roundi(2*sin(elapsed*9)),2,6,"fff4dc")
	if state.has("water"):
		var x := roundi(water_x)
		box(x,101,6,10,"c8eee9")
		box(x+1,104,4,6,"689cb1")
	if state.has("box"):
		cut(150,104,15,9,"e9e4ce",1)
		box(151,106,13,1,"b2a8b4")
		box(155,108,5,3,"ba5243")
	if state.has("bucket"):
		cut(56,137,14,14,"52536e",2)
		box(54,135,18,3,"877f83")
		if state.has("umbrella"):
			box(63,110,2,27,"77a6bd")
			box(63,109,6,2,"e6c994")
	if state.has("wipe"):
		box(124+roundi(sin(elapsed*4)*6),110,13,4,"ffe9c4")
	if state.has("kit"):
		cut(25,140,23,18,"2e2735",2)
		box(27,142,19,13,"607582")
		box(27,146,19,2,"342c39")
		box(31,151,6,3,"fae5c6")
		box(40,145,3,5,"feb35e")
	if state.has("cooler"):
		cut(208,151,20,17,"202335",2)
		box(210,153,16,12,"a5b1b4")
		box(210,157,16,2,"55727e")
		box(222,154,2,2,"8affba")
	if state.has("crack"):
		cut(359,99,12,5,"fff6d8" if state.has("white") else "ffe4c177",2)
		box(363,99,4,3,"ffab4d")
	if state.has("chip"):
		var x := 222 if state.has("return_chip") else 210
		box(x,109,8,5,"241d38")
		box(x+1,110,6,3,"629e96")
		box(x+3,110,1,2,"fffacb")
	if state.has("tap"):
		box(218,102+int(sin(elapsed*29)>0)*3,2,5,"efba8c")
	if state.has("chair"):
		glow(134,139,48,42,"ffd78591")
