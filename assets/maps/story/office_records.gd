extends "res://assets/maps/pixels.gd"

var revealed := false
var strokes := 6

func _draw() -> void:
	var desk := get_parent()
	match name:
		"Display": _display(desk.display)
		"Shared": _shared(desk.unread,desk.display)
		"Ink": _ink(desk.paper)
		_: _paper(desk.paper)

func _display(mode: String) -> void:
	match mode:
		"compare":
			for i in 2:
				var x := 68+29*i
				var active: bool = get_parent().get_node("Right" if i else "Left").revealed
				var ink := "edb27a" if i else "83d2bc"
				cut(x,59,23,19,"3a5865")
				box(x+1,60,21,17,"203444")
				box(x+1,60,21,3,ink if active else "506a73")
				if active:
					for j in 3:box(x+4,66+j*3,14-j*2,1,ink)
		"first","second":
			for i in 4:
				var y := 57+i*6
				var mine := i==(1 if mode=="second" else 0)
				var ink := "ffc779" if mine else "79aeae"
				if mine:box(62,y,63,6,"67494b")
				box(65,y+1,3,3,ink)
				box(72,y+2,38-i*7,2,ink)
				if mine:box(118,y+1,4,3,ink)
		"anonymous":
			for i in 6:
				var y := 58+i*4
				box(65,y,3,2,"f2b775")
				box(72,y,21,2,"7cabac")
				box(97,y,11,2,"518285")
				box(115,y,7,2,"a2cdc2")
		"transfer":
			for i in 17:
				var x := 66+i%6*10
				var y := 59+floori(i/6.0)*7
				box(x,y,7,5,"d99a66")
				box(x+1,y+1,5,3,"624854")
		"mail":
			for i in 3:
				var y := 59+i*7
				box(65,y,6,4,"b7d8c1")
				box(66,y+1,4,1,"4c727e")
				box(76,y,29-i*4,1,"90c9bc")
				box(76,y+2,21+i*4,1,"59838c")
				box(117,y,5,3,"f1b379")
	glow(94,69,54,30,"6ed9cc18")

# The unread counter is a separate surface. The locked state never draws
# a message list, even underneath the lock.
func _shared(count: int, mode: String) -> void:
	box(13,73,5,9,DARK)
	box(14,74,2,7,"9d7c78")
	cut(6,80,21,2,"292333")
	box(7,80,19,1,"827080")
	cut(0,59,32,19,"141826",2)
	cut(-2,71,4,6,"2c2535")
	box(-1,72,2,3,"bb8869")
	box(1,60,30,17,"776876")
	box(2,61,28,15,"183241")
	if count:
		box(3,62,26,13,"192032" if count==10 else "275266")
		if count==10:
			cut(6,65,6,6,"e3ad73")
			box(7,66,4,4,"192032")
			box(5,68,8,5,"e3ad73")
			box(8,69,2,3,DARK)
		else:
			box(5,66,9,6,"b1ded0")
			for i in 4:
				box(5+i,66+i,1,1,"376172")
				box(13-i,66+i,1,1,"376172")
		_digits(str(count),17,66,"ffce86")
	elif mode in ["first","second","transfer"]:
		for i in 3:
			box(5,64+i*4,3,2,"e6b385")
			box(10,64+i*4,14-i*2,2,"86c6b9")
	else:
		box(4,63,9,1,"355765")
		box(26,73,2,1,"708b88")

func _paper(mode: String) -> void:
	var right := name=="Right"
	var x := 266 if right else 211
	match mode:
		"pair":
			_sheet(x,104,49,20,"518985" if not right else "bb7251")
			if revealed:
				_digits("07:19" if right else "07:12",x+12,111,"3e3340")
				box(x+5,119,36,1,"a18468")
			else:box(x+6,114,35,1,"ba9677")
		"piles","filed":
			# Pay packet, retained refusal, callback slips. Only the report
			# numbers enter the outgoing tray, never the caller's cash claim.
			match name:
				"Left":
					_sheet(209,105,30,18,"548c80",2)
					box(219,105,6,18,"82a99a")
					box(220,105,1,18,"d5d596")
				"Middle":
					_sheet(248,106,30,17,"be674d",1)
					box(253,107,3,8,"63485a")
					box(254,108,1,5,"ffc47d")
					if mode=="filed":
						_sheet(297,46,30,8,"b85848")
					else:
						box(262,112,12,6,"edba89")
						box(263,114,9,1,"734857")
				"Right":
					_sheet(287,104,28,19,"677390",3)
					for i in 3:box(291,109+i*4,15-i,1,"795a5d")
		"forms","filled","match":
			_sheet(x,104,49,20,"796578")
			box(x+5,111,21,1,"ac866c")
			for i in 2:box(x+4+i*21,120,18,1,"a77661")
			if mode!="match":_mark(x+6,116,1 if right else 0)
		"letter":
			if right:_sheet(282,107,28,13,"b7694b")
			else:
				_sheet(222,104,56,20,"558e87")
				for i in 2:box(228,110+i*3,40-i*5,1,"90725f")
		"reply","group","addendum","added","scope","hold":
			var px := 243 if mode!="scope" else 281
			_sheet(px,104,60,20,"936653" if mode=="hold" else "537875",1 if mode in ["added","addendum"] else 0)
			box(px+6,111,44,1,"725861")
			box(px+31,121,23,1,"a5725e")

func _sheet(x: int,y: int,w: int,h: int,tab: String,extra := 0) -> void:
	cut(x+1,y+2,w+1,h+extra,"241e2da6")
	for i in extra:box(x-1-i,y+2+i,w,h,"ae8565" if i%2==0 else "e6bb83")
	box(x,y,w,h,"edd5a2")
	box(x,y,w,3,tab)
	box(x,y+3,2,h-3,"fff0bf")
	box(x+w-3,y+h-3,3,3,"bc926c")
	box(x+4,y+1,6,1,"fff0bf")

func _ink(mode: String) -> void:
	match mode:
		"match":
			for x in [216,292]:_mark(x,116,0)
		"scope": _mark(317,117,1,strokes)
		"letter": _mark(257,117,0)
		"group":
			box(279,115,18,6,"b05d48")
			box(280,116,16,4,"edd5a2")
			box(283,117,10,2,"b05d48")
		"added": _mark(279,117,2)
		"filled":
			for x in [237,292]:_mark(x,116,2)

func _mark(x: int,y: int,style: int,count := 6) -> void:
	for i in count:
		var dy := (i*(style+1)+style)%4
		box(x+i*2,y+dy,3,1,"473344")
		if i==style:box(x+i*2+1,y-1,1,5,"473344")

# Small seven-segment readouts belong to the record, never the scenery.
func _digits(value: String,x: int,y: int,ink: String) -> void:
	for ch in value:
		if ch==":":
			box(x,y+2,1,1,ink)
			box(x,y+4,1,1,ink)
			x += 3
			continue
		var bars: int = [63,6,91,79,102,109,125,7,127,111][int(ch)]
		for i in 7:
			if bars & (1<<i):
				box(x+[0,3,3,0,0,0,0][i],y+[0,0,3,6,3,0,3][i],4 if i%3==0 else 1,1 if i%3==0 else 4,ink)
		x += 6
