extends "res://assets/maps/pixels.gd"

const TOOLS := ["wok", "grill", "pot", "prep"]
const CENTERS := [302, 334, 366, 276]
# Arrival order runs from the far end to the door. The aisle stays open.
const SEATS := [250, 192, 134]
# Stand up at the stool, pass in front of its base (y=173), and meet
# the threshold at x=55. Incoming and outgoing guests use different depths.
static func aisle_depth(x: float, seat: float, outgoing: bool) -> int:
	var clearance := minf(x-55.0,seat-x)
	return roundi(clampf(clearance/44.0,0.0,1.0)*(31 if outgoing else 21))

var seats := SEATS.duplicate()
var jobs := {}
var highlighted := ""
@export var daytime_visit := false
var spare_cup := false
var clock := 0.0

func _process(delta: float) -> void:
	clock += delta
	queue_redraw()

func _draw() -> void:
	var sky := "clear" if daytime_visit else GameState.story.weather()
	if sky=="clear":
		box(15,52,33,86,"b6e4f579" if daytime_visit else "94c1ed22")
	elif sky=="overcast":
		box(15,52,33,86,"40335766")
	if sky=="rain":
		# Cool scrolling light on the rain beyond the pull. Keep the dry
		# morning appointment and the counter clear of all projection.
		for i in 3:
			var y := 63+4*i
			box(17,y,26,2,"7fdfff35")
			for j in 4:
				var x := 17+(j*6+i*3+int(clock*9))%23
				box(x,y,3,1,"b8f1ff8a")
	for i in (37 if sky=="rain" else 0):
		var x := 16+(i*19)%31
		var y := 53+(i*23+int(clock*(58+i%4*11)))%88
		box(x,y,1,2+i%4,"9fe2ff67")
		if y>135:
			box(x-1,y+2,3,1,"d4f4ff8a")
	# Front panels and brass foot rail.
	box(70,111,320,48,"1d1724")
	for x in range(74,282,26):
		box(x,125,25,28,"73392b")
		box(x+2,127,21,25,"46242a")
		box(x+3,128,19,22,"5e2c2a")
		for j in 3:
			box(x+4+j*6,127+j,1,21-j*2,"86432f")
			box(x+5+j*6,128+j,1,18,"49252a")
		box(x,127,24,1,"eb945052")
	for x in [87,132,190,245,270]:
		box(x,148,4,9,"201924")
		box(x+1,148,1,8,"b66c48")
	box(73,151,206,3,"392333")
	box(74,151,204,1,"c5804b")
	box(73,157,210,4,"100e193b")
	for x in range(287,384,32):
		box(x,122,30,33,"312b38")
		box(x+1,123,28,10,"49404b")
		box(x+2,134,26,19,"231e2c")
		box(x+7,126,16,2,"211c29")
		for i in 5:
			box(x+5,137+i*3,20,1,"614953")
		box(x+25,125,2,2,"83d6c3")
	box(66,109,319,16,"281825")
	box(67,110,317,9,"cc7440")
	box(67,109,317,2,"ffcb7b")
	box(67,114,317,1,"944e32")
	box(67,118,317,2,"ff9851")
	box(69,121,316,2,"70302b")
	for i in 40:
		box(69+i*8,111+i%6,5+i%9,1,"ffd38652")
	for x: int in [94,163,223,276]:
		glow(x,114,28,11,"ffd96e56")
	for x: int in seats:
		cut(x-18,171,36,5,"160f2088",2)
		cut(x-13,168,26,5,"18141f",2)
		box(x-10,168,20,1,"855653")
		box(x-4,145,8,25,"1a1725")
		box(x-2,146,3,23,"655362")
		box(x-2,148,1,19,"dfa265")
		box(x-10,158,20,3,"251d2e")
		box(x-10,158,20,1,"be825a")
		cut(x-16,138,32,11,"1b1521",2)
		cut(x-15,139,30,7,"983731",2)
		box(x-13,139,26,2,"f18649")
		box(x-14,144,28,1,"642030")
		_cup(x+19,116)
		if x>85:
			box(x-24,114,9,1,"fff1b4")
			box(x-23,116,8,1,"743c2b")
	for x in [76,81,86,163,222]:
		box(x-2,103,5,8,"4b2a2a")
		box(x-1,105,3,5,"e9b068")
		box(x-1,102,3,2,"cf4e32")
	_cup(103,115)
	if GameState.story.active and not GameState.has_seen_story_event("first_open") and (GameState.story.run.is_empty() or not GameState.has_seen_story_event("bar_handover")):
		box(174,115,18,2,"954838")
		cut(174,109,8,7,"ffdf89")
		box(176,111,4,3,"835038")
		box(181,111,11,2,"fff1ae")
		box(187,113,2,2,"ffda6d")
		box(190,113,2,2,"ffda6d")
		glow(181,112,17,11,"ffce626f")
	if spare_cup:
		_cup(111,115)
	for i in 3:
		_tool(i, CENTERS[i])
	if jobs.has("prep"):
		_board()

func _board() -> void:
	var prep = jobs.prep
	cut(267,104,20,7,DARK)
	box(268,105,18,4,"d9ae73")
	cut(270,100,14,6,"77bcae")
	box(268,100,17,2,"fff1bf")
	if not prep.ready_meal.is_empty():
		draw_texture_rect(GameState.catalog.icon(prep.ready_meal.id),Rect2(267,82,18,18),false)
	elif not prep.job.is_empty():
		box(268,92,18,4,DARK)
		box(269,93,roundi(16*prep.progress_ratio()),2,"82ffd6" if prep.can_time_heat() else "ffc35d")
	if highlighted=="prep" or not prep.is_idle():
		box(268,113,17,1,"a1ffda")

func _cup(x: int, y: int) -> void:
	box(x-3,y-1,7,1,"6f392a")
	box(x-2,y-6,5,5,"b47b5a")
	box(x-2,y-6,4,4,"ffdb9a")
	box(x-3,y-6,7,1,"fff7c8")

func _tool(i: int, x: int) -> void:
	var key: String = TOOLS[i]
	var station = jobs.get(key)
	var busy: bool = station != null and not station.job.is_empty()
	var ready: bool = station != null and not station.ready_meal.is_empty()
	var emphasis := highlighted == key or ready
	if emphasis or busy:
		glow(x,105,24,26,"fdaf4177" if busy else "9cffe472")
	box(x-14,104,28,9,"1f1d2c")
	box(x-13,108,26,4,"51424a")
	box(x-11,109,3,2,"ffdb62" if busy else "8bd5c7")
	box(x+5,109,5,2,DARK)
	if busy:
		for j in 6:
			var h := 3+(j+int(clock*16))%4
			box(x-10+j*4,107-h,2,h,"ff9550")
			box(x-10+j*4,105,2,2,"87e4ed")
	match i:
		0:
			for step in 7:
				box(x-12+step,97+step,24-step*2,1,"292432")
			box(x-12,97,24,1,"fec17e")
			box(x+8,96,6,2,"332537")
			box(x+12,94,4,3,"a4563f")
		1:
			box(x-12,96,24,8,"2a2130")
			box(x-11,97,22,2,"ffa756")
			for j in 5:
				box(x-10+4*j,96,2,4,"906046")
			box(x-8,101,16,1,"ce4836")
		2:
			cut(x-10,92,20,12,"332834",2)
			box(x-9,94,18,8,"936758")
			box(x-8,94,4,8,"ce9670")
			box(x-13,94,3,2,DARK)
			box(x+10,94,3,2,DARK)
			box(x-11,92,22,1,"ffde93")
			box(x-6,90,12,2,"a5785f")
			box(x-2,88,4,2,DARK)
	if ready:
		draw_texture_rect(GameState.catalog.icon(station.ready_meal.id),Rect2(x-9,78,18,18),false)
	if busy or ready or (i==2 and not daytime_visit):
		for j in 3:
			var rise := (int(clock*15)+j*7)%21
			var steam := Color(1,0.9,0.73,(1.0-rise/21.0)*0.56)
			draw_rect(Rect2(x-6+j*6+roundf(sin(rise*0.5)),89-rise,2,3),steam)
	if busy:
		box(x-13,80,26,4,DARK)
		box(x-12,81,roundi(24*station.progress_ratio()),2,"82ffd6" if station.can_time_heat() else "ffc35d")
		for marker in [-2,7]:
			box(x+marker,79,1,5,"ffefb5")
	if emphasis:
		box(x-12,114,24,1,"a1ffda")
