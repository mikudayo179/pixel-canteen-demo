extends "res://assets/maps/pixels.gd"

# Each detachable object has its own canvas, including the two paper stubs.
var day := false
var number := -1
var fastened := false
var loaded := false
var active := false
var message := ""

func _draw() -> void:
	match name:
		"Window": _window()
		"Tag": _tag()
		"Windbreak": _radiator()
		"ReturnPipe": _return_pipe()
		"Cart": _cart()
		"Sample": _sample()
		"Ledge": _ledge()
		"Terminal": _terminal()
		"First": _ticket(1)
		"Second": _ticket(2)

func _digit(x: int, y: int, digit: int) -> void:
	var segments: int = [63,6,91,79,102,109,125,7,127,111][digit]
	for i in 7:
		if segments & (1<<i):
			var r: Rect2i = [Rect2i(1,0,3,1),Rect2i(4,1,1,3),Rect2i(4,5,1,3),
				Rect2i(1,8,3,1),Rect2i(0,5,1,3),Rect2i(0,1,1,3),Rect2i(1,4,3,1)][i]
			box(x+r.position.x,y+r.position.y,r.size.x,r.size.y,"ffefad")

func _window() -> void:
	cut(17,22,37,16,"17192a",2)
	box(18,22,35,1,"b98366")
	box(18,24,35,12,"554452")
	cut(20,24,31,12,"101a2a")
	box(22,26,5,8,"352a37")
	box(23,27,3,6,"ffad54" if day else "70424b")
	box(29,25,1,10,"42313b")
	if number>=0:
		_digit(33,26,floori(number/10.0))
		_digit(41,26,number%10)
	if day:glow(36,30,35,15,"ffa44254")

func _tag() -> void:
	var y := 71 if fastened else 77
	box(84,69,2,y-68,"272236")
	if not fastened:box(85,71,1,6,"c39575")
	cut(78,y,15,13,"242231",2)
	cut(79,y+1,13,10,"c46743",2)
	box(80,y+3,11,6,"f0c187")
	box(83,y,5,2,"352938")
	box(84,y,3,1,"d4bf92")
	box(82,y+5,4,2,"7e4743")
	box(88,y+5,1,2,"945249")
	if fastened:box(81,69,9,2,"d3996d")

func _radiator() -> void:
	# Pipework and seat behind the person. The valve riser has a separate front pass.
	var iron := "73606a" if day else "523947"
	var lit := "bd9071" if day else "bb6450"
	pipe(315,-8,8,87)
	pipe(341,-6,12,113)
	box(324,12,16,48,"392a40")
	for y in [32,46,60]:box(325,y,15,2,"8e5451")
	cut(293,62,63,48,"191726",3)
	for y in [66,99]:
		cut(290,y,69,8,"201c2c",3)
		box(293,y+1,62,2,lit)
		box(293,y+3,62,3,iron)
	for i in 10:
		var x := 295+i*6
		cut(x,59,5,48,"1d1c2e",2)
		box(x,63,4,39,iron)
		box(x+1,60,3,43,iron)
		box(x+1,61,1,39,lit if i<6 else "844a4c")
		box(x+1,62,2,1,"de8f5d")
		box(x+3,67,1,32,"35283b")
		box(x+1,79+i%5,1,2,"594255")
	# Bracket lamp, enamel shade and bulb.
	box(289,39,33,4,"171828")
	box(291,39,28,1,"a27a70")
	box(289,41,3,11,"181828")
	for i in 9:box(298+i,42+i,3,2,"282237")
	cut(285,49,11,4,"261f2c")
	cut(281,52,19,4,"251f2b")
	box(283,52,15,1,"9a6153")
	box(282,55,17,1,"d49367")
	box(285,56,11,2,"ffdf90" if not day else "977566")
	if not day:
		glow(290,58,43,38,"ffa74296")
		for y in range(59,106):
			var w := 6+floori((y-59)*0.49)
			box(290-w,y,2*w,1,"ffb36016")
		glow(291,92,47,48,"ff9c4950")
	cut(274,115,60,4,"1b182b9e",2)
	for x in [282,320]:
		box(x,102,6,15,"191927")
		box(x,106,2,10,"965347")
	box(278,100,51,7,"1d1927")
	box(278,100,51,2,"d08d5b")
	box(279,102,49,3,"784044")
	box(283,103,23,1,"a45845")
	box(314,104,6,1,"cd7750")

func _return_pipe() -> void:
	cut(335,123,43,6,"1b182b99",2)
	pipe(348,82,10,46)
	pipe(351,117,39,10)
	cut(346,112,15,16,"1c1a2b",3)
	box(347,114,12,10,"634550")
	box(347,114,2,8,"a76557")
	box(350,114,8,1,"c0825a")
	cut(344,80,17,8,"221d30",2)
	box(345,81,15,2,"ba684b")
	box(346,86,13,1,"73414a")
	cut(346,89,14,13,"211927",4)
	cut(347,90,12,11,"a24238",3)
	cut(349,92,8,7,"3e2737",2)
	box(352,91,2,9,"af523d")
	box(348,95,10,2,"c56541")
	box(352,95,2,2,"fab16a")

func _grooves(x: int, y: int, count: int) -> void:
	for i in count:
		var at := x+5*i-2*(count-1)
		box(at-1,y,4,7,"995744")
		box(at-1,y,3,6,"322437")
		box(at-1,y+6,3,1,"fff1bd")

func _cart() -> void:
	cut(137,115,119,5,"181827ad",2)
	for x in [153,231]:
		cut(x,107,14,12,"131526",4)
		cut(x+3,109,8,8,"514254",2)
		box(x+5,111,4,4,"252535")
		box(x+6,111,2,2,"bd936f")
	# Folded draw bar, bumper, axle and common bed.
	cut(133,81,15,5,"171728",2)
	box(134,82,12,1,"b37e62")
	box(142,84,5,24,"1f1d31")
	box(143,85,1,18,"897076")
	cut(139,103,116,9,"171827",2)
	box(140,104,114,1,"c57b4d")
	box(140,106,113,3,"60434a")
	box(170,109,56,3,"262338")
	for x in [142,245]:
		box(x,106,6,2,"f18444")
		box(x,106,4,1,"ffe192")
	for i in 2:
		var x := 149+49*i
		cut(x,70,48,35,"181927",3)
		cut(x+1,71,46,32,"396166",2)
		box(x+2,71,44,2,"82a192")
		box(x+2,71,33,1,"f1c588")
		box(x+1,76,2,23,"668c82")
		box(x+43,74,3,28,"263744")
		box(x+4,75,38,23,"141a29")
		box(x+5,76,36,21,"202938")
		box(x+6,77,34,1,"754450")
		box(x+5,94,36,2,"564451")
		if loaded:
			for k in 3:
				var y := 80+k*5
				cut(x+8,y,30,5,"211d29")
				box(x+9,y,28,2,"ffe2a2")
				box(x+10,y+2,26,2,"b06443")
				box(x+13,y,2,4,"8d4940")
				box(x+32,y,2,4,"85433c")
			box(x+5,76,36,20,"56828135")
			for k in 10:box(x+29+k,86-k,2,1,"ebf6c250")
		else:
			for y in [83,89]:box(x+7,y,32,1,"344553")
		box(x+5,98,36,2,"86a496")
		cut(x+13,91,20,12,"181926",2)
		cut(x+14,92,18,10,"f4c584" if i==0 else "f3ae73")
		box(x+15,92,16,1,"ffdf95")
		_grooves(x+23,93,i+1)
		box(x+4,101,5,1,"d7935a")
		box(x+38,101,3,1,"bc855c")
	for x in [145,245]:
		box(x,82,5,21,"1c2131")
		box(x+1,83,2,17,"5b5960")
		box(x+1,86,1,5,"bf916c")

func _sample() -> void:
	# A single latched test box with a visible water line.
	cut(114,115,27,5,"221b2f9c")
	cut(115,105,25,12,"1b1e30",2)
	box(117,107,21,8,"accac0")
	box(118,111,19,4,"478099")
	box(118,111,19,1,"8fdddd")
	box(116,106,23,2,"f0bd79")
	for x in [119,133]:box(x,106,3,5,"914638")

func _ledge() -> void:
	# The near rail gives the close-up props a lip above the dialogue box.
	for x in [255,310]:
		box(x,125,6,34,"17182a")
		box(x+1,125,2,31,"66434d")
	cut(249,119,74,10,"1a182b",2)
	box(251,119,70,5,"a05b46")
	box(251,119,69,1,"e5a56b")
	box(250,124,71,2,"543344")
	box(260,125,18,1,"875451")
	for x in [253,316]:box(x,123,2,2,"291d30")
	glow(286,112,54,32,"ffac5556")

func _ticket(n: int) -> void:
	if active:glow(12,9,26,22,"ffb45380")
	cut(0,2,24,16,"2418299f",2)
	cut(0,0,23,16,"512e36")
	cut(1,1,21,13,"ffdea0" if n==1 else "ffc78a")
	box(2,1,19,1,"fff1bc")
	box(2,12,19,2,"cb8056")
	box(1,5,2,3,"613644")
	box(20,5,2,3,"613644")
	for x in range(4,20,3):box(x,10,1,1,"965245")
	_grooves(11,2,n)

func _terminal() -> void:
	# Messages stay on a small physical handset, never on the loading bays.
	cut(261,72,32,26,"181929",3)
	cut(263,73,28,23,"876064",2)
	box(264,75,26,19,"253346")
	box(271,95,12,1,"463444")
	if message=="pot":
		box(264,75,26,19,"915944")
		cut(268,79,18,14,"39293a",3)
		box(269,81,16,10,"799391")
		box(270,81,3,10,"bdd0ad")
		box(282,81,3,10,"4c6271")
		for x in [265,284]:box(x,82,5,2,"2b2535")
		cut(268,77,18,5,"f6d091",2)
		box(270,78,14,3,"734437")
		box(271,79,12,2,"df924f")
	elif message in ["table","boxes"]:
		box(264,75,26,19,"a26a54")
		for x in [266,285]:box(x,80,3,14,"392737")
		if message=="table":
			box(265,81,24,3,"4e3541")
			for i in 3:box(269+4*i,76+i,7,4,"ffe0a1")
		else:
			for x in [270,278]:
				for i in 3:
					box(x,84+i*3,7,3,"733d36")
					box(x,84+i*3,7,1,"ffdfad")
			box(265,77,24,3,"372637")
	else:
		for i in 2:
			var x := 267+11*i
			var sent := message in ["separate","remote"] or (message=="one" and i==0)
			cut(x,78,9,9,"7fbab4" if sent else "596075")
			for j in i+1:box(x+3+j*3-i,79,2,5,"172536")
			if message=="remote":
				box(x,88,9,3,"df8a55")
			elif sent:
				box(x,88,9,1,"8dddd0")
		if message=="separate":
			box(276,76,1,17,"182439")
	glow(277,84,24,21,"9cf4eb28")
