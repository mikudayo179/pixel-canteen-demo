extends "res://counter/pixels.gd"

# Fixed reverse angles for places outside the walkable street. The same
# elevated freight line crosses the market, old harbour and loading roof.
var view := ""
var seconds := 0.0
var rng := RandomNumberGenerator.new()

func show_view(shot: String) -> void:
	view = shot
	queue_redraw()

func _process(delta: float) -> void:
	if visible:
		seconds += delta
		queue_redraw()

func _draw() -> void:
	rng.seed = 681
	var sun := view in ["east","port","awning"]
	box(0,0,384,216,"252538")
	for i in 16:
		var top := Color("496478" if sun else "24203e")
		var base := Color("f9b570" if sun else "af5465")
		box(0,18+6*i,384,6,top.lerp(base,i/16.0).to_html(false))
	glow(236,70,120,54,"fda06366")
	if sun:
		draw_circle(Vector2(235,53),15,Color("ffe0a0"))
	for k in 2:
		for x in range(-9,384,18+k*11):
			var y := rng.randi_range(32,74)+18*k
			var ink := "414158" if k==0 else "29263e"
			box(x,y,19+k*10,110,ink)
			box(x+4,y-4,7,5,ink)
			box(x+6,y-14,1,12,ink)
			box(x+6,y-14,1,1,"ff9065")
			for j in range(y+4,109,7):
				if rng.randi()%3:
					box(x+2,j,6,2,"e6b777" if rng.randi()%3 else "6396a1")
					box(x+10,j,3,2,"736879")
	box(0,83,384,5,"17192b")
	box(0,83,384,1,"e89769")
	for x in range(14,388,73):
		box(x,88,5,39,"242238")
	var train := int(seconds*28)%530-130
	for i in 3:
		var x := train+i*37
		cut(x,74,36,9,"392739",2)
		box(x+2,75,32,1,"e57d50")
		for w in 5:
			box(x+3+w*6,77,4,3,"ffc67f" if w!=2 else "8ec3bf")
	for i in 3:
		for x in 384:
			box(x,24+i*4+sin(x*0.014)*13,1,1,"171926")
	match view:
		"roof","awning": _loading(view=="awning")
		"east": _market()
		"office": _office()
		"port": _port()
		"cinema": _cinema()
		"depot": _depot()
	# A foreground ledge for the player's slips, boxes and ticket stubs.
	box(0,121,384,25,"271f32")
	box(0,121,384,2,"ba7654")
	for x in range(0,384,52):
		box(x,124,51,13,"62363a")
		box(x+3,125,27,1,"a45240")
		box(x+8,129,1,2,"c98054")
	box(0,137,384,79,"151526")

func _crate(x: int,y: int,ink: String) -> void:
	cut(x,y,37,22,"181728",2)
	box(x+2,y+2,33,18,ink)
	box(x+3,y+2,31,2,"c39064")
	for k in 4:
		box(x+3+k*8,y+6,6,12,"291e33")
		box(x+4+k*8,y+6,5,10,ink)
	box(x+21,y+6,12,7,"e5bd86")
	box(x+23,y+8,8,1,"5e4445")

func _loading(awning: bool) -> void:
	box(0,109,384,12,"463144")
	for x in range(0,384,14):
		box(x,111,8,2,"dc9951")
	for y in [88,101]:
		pipe(0,y,384,4)
	for x in range(0,384,46):
		pipe(x,87,5,27)
	box(14,19,88,101,DARK)
	box(18,22,79,85,"484251")
	box(24,35,63,76,"27243a")
	for x in [27,57]:
		box(x,37,28,72,"67525a")
		box(x+2,40,1,68,"98716c")
		for i in 4:
			box(x+5,50+i*3,18,1,"3a3041")
	cut(41,24,30,8,"191a2d")
	box(46,27,18,2,"8fe7c8")
	glow(57,28,38,13,"69e4cf5f")
	pipe(103,0,9,114)
	pipe(338,0,7,114)
	if awning:
		box(0,14,384,27,"241e31")
		for x in range(0,384,18):
			cut(x,22,17,16,"c26547" if x%36 else "8e403a",2)
		glow(165,41,84,41,"f28e534c")
	else:
		_crate(78,90,"88453e")
		_crate(115,90,"6a5354")
		_crate(91,68,"825c43")
		_crate(311,91,"714b45")
		for j in 2:
			cut(169+46*j,94,44,22,"252538",2)
			box(172+46*j,96,38,5,"766879")
			box(175+46*j,97,6,2,"92efc6")

func _market() -> void:
	for x in [0,120,350]:
		pipe(x,16,8,114)
	box(0,21,158,16,"ba6636")
	for x in range(0,158,14):
		cut(x,24,14,17,"ffbd59" if x%28 else "dd8640",2)
	for y in [90,108]:
		box(0,y,170,17,"853e36")
		for x in range(4,157,23):
			box(x,y+2,21,13,"332235")
			box(x+1,y+4,19,4,"61baba")
			box(x+3,y+3,7,1,"d1eed3")
	for x in [188,254]:
		box(x,18,1,34,"372238")
	# The fish above the stall and the blue brush held in its mouth.
	cut(169,48,98,30,"1a2438",8)
	cut(172,50,93,26,"439a9d",7)
	cut(178,62,84,13,"f7d696",5)
	for i in 7:
		box(191+i*6,50,3,10-i%3,"275569")
	for j in range(-16,17):
		box(151+absi(j)/2,62+j,23-absi(j),1,"296175")
	cut(247,53,8,8,"ffefb0",2)
	box(251,55,3,4,"161d32")
	box(252,66,18,2,"282138")
	var offset := int(sin(seconds*3.0)*2)
	box(247+offset,66,54,3,"66cbe3")
	for i in 7:
		box(248+offset+i*2,62,1,4,"c0f6fa")
	glow(211,72,90,28,"6deac62e")
	_crate(94,92,"945341")
	_crate(132,92,"745055")

func _office() -> void:
	box(0,0,384,216,"1b243667")
	for x in [0,108,225,350]:
		pipe(x,14,6,96)
	for y in [28,34,40]:
		box(0,y,384,2,"252c42")
	box(0,91,384,25,"262135")
	for i in 3:
		var x := 25+i*104
		cut(x,48,93,58,DARK,3)
		box(x+3,51,87,52,"214254")
		box(x+4,53,85,6,"4c9c9e")
		for j in 6:
			var y := 64+j*6
			box(x+9,y,9,2,"60caca")
			box(x+21,y,rng.randi_range(18,46),2,"ed9563" if j==i+1 else "54819a")
			box(x+76,y,7,2,"83dcb0")
		box(x+36,106,18,11,"342a39")
		glow(x+46,79,84,49,"64d3d42b")
	pipe(0,116,384,6)

func _port() -> void:
	box(0,85,384,36,"3c5a72")
	for j in 75:
		var x := rng.randi_range(-5,389)+sin(seconds*2+j)*4
		box(x,rng.randi_range(86,124),rng.randi_range(3,21),1,"d39c6e" if j%3 else "629595")
	var ferry := int(seconds*6)%520-119
	cut(ferry,98,112,10,"1d263c",4)
	box(ferry+27,91,69,9,"bc674a")
	for x in 8:
		box(ferry+31+7*x,93,4,3,"ffe09f")
	for x in [0,111,335,370]:
		pipe(x,0,10,123)
	for side in [0,341]:
		box(side,20,43,101,"261c31")
		for x in 4:
			box(side+x*10,21,8,96,"5f3b44")
			box(side+2+x*10,21,2,93,"9a5350")
	box(0,116,384,6,"553240")

func _cinema() -> void:
	box(0,0,384,216,"21172e")
	for i in 13:
		for x in [i*7,382-i*7]:
			box(x,20,6,86,"752e47" if i%2 else "49213a")
	cut(91,23,203,82,"ad715c",4)
	box(95,27,195,74,"372943")
	box(98,30,189,67,"ffdca3")
	for x in range(98,287,8):
		var h := rng.randi_range(6,35)
		box(x,97-h,8,h,"a35655")
	for x in range(98,287,14):
		var h := rng.randi_range(3,19)
		box(x,97-h,14,h,"543450")
	draw_circle(Vector2(215,54),12,Color("fff8d6"))
	glow(191,60,143,69,"ffd68a40")
	for j in 3:
		for x in range(-7+j*9,388,27):
			cut(x,95+j*10,25,17,"24182b",4)
			cut(x+2,96+j*10,21,15,"89404a" if j==0 else "5c2d43",3)
			box(x+6,97+j*10,12,1,"b35c53")

func _depot() -> void:
	box(0,0,384,215,"282235")
	for x in [0,126,251]:
		for y in [28,59,90]:
			for j in 3:
				_crate(x+3+j*39,y,"84443e" if (x+j+y)%2 else "4f5a60")
			pipe(x,y+22,123,5)
		pipe(x,16,7,106)
	for x in [61,189,313]:
		cut(x-27,24,54,5,"e6c289",1)
		glow(x,30,78,55,"ffd18045")
