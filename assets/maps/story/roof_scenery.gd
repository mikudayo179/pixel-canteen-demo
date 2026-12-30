extends "res://assets/maps/pixels.gd"

# One static canvas per light change. All coordinates are in the 384 x 216 stage.
enum Light { DAY, DUSK, NIGHT }
var light := Light.DAY
var rng := RandomNumberGenerator.new()

func tone(day: String, dusk: String, night: String) -> String:
	return [day,dusk,night][light]

func _draw() -> void:
	rng.seed = 186
	_sky()
	_bridge()
	_towers()
	_rail()
	_deck()
	_lift()
	_passage()

func _sky() -> void:
	var high := Color(tone("6495a3","574663","141933"))
	var low := Color(tone("ffedca","ffb06b","99546b"))
	for y in range(0,108,3):
		box(0,y,384,3,high.lerp(low,smoothstep(0,85,y)).to_html(false))
	var cloud := tone("fff5d684","ffcca376","e393a12a")
	for bank in [[79,31,66],[123,36,29],[202,42,37],[257,26,47],[149,56,24],[222,54,80]]:
		var x: int = bank[0]
		var y: int = bank[1]
		var w: int = bank[2]
		box(x,y,w,2,cloud)
		box(x+11,y-2,w-19,2,cloud)
		box(x+15,y-3,w-22,1,cloud)
		box(x+w-6,y+1,18,1,cloud)
		box(x+w+17,y+1,6,1,cloud)
		box(x-16,y+3,w/2,1,cloud)
	if light==Light.DUSK:
		glow(190,51,98,57,"ff944db0")
		for y in range(-10,11):
			var w := roundi(sqrt(107-y*y))
			box(190-w,51+y,2*w,1,"ffe7a0")
		box(172,54,30,1,"ffb373")
		box(187,57,24,2,"ffa765")
	elif light==Light.NIGHT:
		for i in 22:
			box(rng.randi_range(101,295),rng.randi_range(14,46),1,1,"ffddbc80")
	else:
		glow(171,47,99,61,"fff7ca74")
		for p in [Vector2i(173,39),Vector2i(184,35),Vector2i(188,40)]:
			box(p.x-2,p.y,2,1,"546177")
			box(p.x,p.y+1,1,1,"546177")
			box(p.x+1,p.y,2,1,"546177")
	var fog := tone("a8b6b1","d77f6c","764461")
	for x in range(88,333,9):
		var y := rng.randi_range(48,66)+int(abs(x-190)<25)*10
		box(x,y,11,47,fog)
		box(x+3,y-4,6,5,fog)
		box(x+5,y-8,1,5,fog)
	for x in range(91,330,17):
		_block(x,rng.randi_range(62,81),16,tone("869da2","a55f66","543654"),false)

func _block(x: int, y: int, w: int, ink: String, near: bool) -> void:
	var sunward := x+w-5 if x<190 else x
	box(x,y,w,109-y,ink)
	box(sunward,y,5,109-y,"ffcb9738")
	box(x+4,y-3,w-9,3,ink)
	box(x+5,y-11,1,10,ink)
	if near:
		box(x+5,y-11,1,1,"ff9569")
		box(x-1,y+1,w+2,1,"16193265")
		box(x+10,y-6,4,3,ink)
	for j in range(y+4,102,6):
		if near:box(x,j+3,w,1,"251e382b")
		for i in range(x+2,x+w-3,5):
			if rng.randi()%4==0:continue
			var lit := rng.randi()%3==0
			var glass := tone("d6d9bd","ffc48b","f6af79") if lit else "20284655"
			box(i,j,3,2,glass if near else "ffcf9a4c")
			if near and lit:box(i,j+1,3,1,"5526366b")

func _bridge() -> void:
	var girder := tone("4e6371","634059","352741")
	var edge := tone("a2aaa3","d37c65","82506a")
	var shade := tone("344857","412d46","241e39")
	# The abutments and the rear half of the freight consist disappear into the blocks.
	for x in [146,226,306]:
		var y := 54+floori((x-116)/12.0)
		box(x,y,10,43,girder)
		box(x+7,y,3,43,shade)
		box(x+1,y,1,43,edge)
		for j in 7:box(x-8+j,y+4+j,26-2*j,1,shade)
	for x in range(110,315):
		var y := 54+floori((x-116)/12.0)
		box(x,y,1,7,girder)
		box(x,y,1,1,edge)
		box(x,y+2,1,1,shade)
		box(x,y+6,1,2,shade)
		if x%7==0:box(x,y+2,1,4,edge)
		if x%12==0:box(x,y-3,1,3,girder)
		box(x,y-3,1,1,girder)
	for x in [121,144,247,270]:
		var y := 45+floori((x-110)/12.0)
		cut(x,y,22,9,girder,2)
		box(x+1,y+1,18,1,edge)
		box(x+2,y+6,18,1,shade)
		for i in 4:box(x+2+4*i,y+3,3,2,"ffc584" if i==3 else shade)
		box(x+20,y+5,2,1,"ffe1a4")
	for x in range(143,252,18):
		box(x,52+floori((x-116)/12.0),2,1,edge)

func _towers() -> void:
	_block(92,37,22,tone("4f6976","59435a","2b243e"),true)
	_block(112,47,29,tone("627c85","765369","37314d"),true)
	_block(256,42,29,tone("59727b","66405a","332743"),true)
	_block(281,17,41,tone("455865","433248","23223a"),true)
	# Old header tank and service ladder.
	box(264,25,2,17,"333249")
	box(277,25,2,17,"333249")
	cut(261,24,21,13,"3e3d53",3)
	box(263,24,16,1,"c17c65")
	box(263,26,4,10,"935e5b")
	for y in [27,34]:box(261,y,21,1,"26243b")
	for y in range(37,82,4):box(274,y,5,1,"2b293f")
	for x in [273,279]:box(x,36,1,48,"26273c")
	for x in range(93,306,23):
		_block(x,rng.randi_range(79,91),22,tone("475867","483349","25243e"),true)
	for x in range(90,325):
		var t := (x-90)/235.0
		box(x,8+t*9+sin(t*PI)*14,1,1,"28283d")
		box(x,12+t*6+sin(t*PI)*16,1,1,"28283d")
		if x%31==0:box(x,8+t*9+sin(t*PI)*14,2,5,"28283d")

func _rail() -> void:
	box(94,103,250,8,"262336")
	for x in range(105,320,37):
		box(x-1,83,5,23,"161829")
		box(x,83,2,22,"715762")
		box(x,83,1,22,"b18a76")
		box(x-3,102,9,5,"262236")
		box(x-2,103,6,1,"986b60")
	for y in [85,97]:
		box(94,y,253,4,"221f31")
		box(94,y,253,1,tone("baac8d","d48660","716070"))
		box(94,y+1,253,1,"664854")
		for x in range(119,311,37):
			box(x,y-1,4,5,"292439")
			box(x,y-1,1,4,"9a6964")
	# The scuff is continuous across the replaced section of rail.
	box(142,98,57,1,"af8f7a")
	box(148,99,15,1,"e6b383")
	box(195,98,28,1,"ba8566")
	box(227,98,9,1,"ba8566")

func _deck() -> void:
	var floor_ink := tone("756673","77505c","46374f")
	var lip := tone("ceb098","cb836d","886073")
	box(0,108,384,53,floor_ink)
	box(0,108,384,2,"282136")
	box(0,110,384,1,lip)
	for i in 8:
		var x := 8+56*i
		for y in range(111,155):
			var at := x+floori((x-190)*(y-111)/280.0)
			box(at,y,1,1,"29243b92")
			box(at+1,y,1,1,"ffca982f")
	for y in [118,133,150]:
		box(0,y,384,1,"2a243889")
		box(0,y+1,384,1,"ffc79e31")
	for i in 125:
		box(rng.randi_range(0,383),rng.randi_range(111,154),rng.randi_range(1,8),1,"25213856" if i%3 else "ffd89f3d")
	# A shallow return rut and the darker loaded wheel track.
	for y in [114,123]:
		box(106,y,278,1,"35283c8a")
		for x in range(110,384,7):
			box(x,y,rng.randi_range(3,7),2 if y==123 else 1,"302436a1")
			if y==123 and x%3:box(x,y+2,6,1,"e0ab824a")
	for x in [156,204]:
		for j in [0,1]:
			var side: int = x+j*31
			box(side,111,9,2,lip)
			box(side,119,9,2,lip)
			box(side+7*j,112,2,7,lip)
			box(side+3,120,2,1,floor_ink)
	for x in range(97,382,22):
		if x<150 or x>246:box(x,113,11,1,"bf855e")
	for i in 11:
		box(0,110+i,101+2*i,1,"19192e85")
		box(313+2*i,110+i,78,1,"19192e8e")
	for x in [22,259]:
		box(x,140,78,7,"292237")
		box(x,147,78,1,lip)
		for a in range(2,77,4):box(x+a,141,2,5,"514054")
	box(0,154,384,62,"19182a")
	for x in range(0,384,48):
		box(x,156,47,16,"3d3141")
		box(x+1,157,46,2,"835054")
		box(x+1,160,46,2,"593845")
		for a in [3,42]:cut(x+a,164,3,3,"1f1b2c")
		box(x+4,164,1,1,"aa6d5a")
	for y in [179,189]:
		pipe(0,y,384,8)
	for x in [34,119,255,341]:
		box(x,172,16,44,"242136")
		box(x+1,173,3,43,"4c3948")
		box(x-2,175,20,3,"171627")
	for x in range(116,361):
		var t := (x-116)/245.0
		box(x,176+sin(t*PI)*31,1,3,"100f21")
	box(0,173,384,43,"17162965")

func _lift() -> void:
	var paint := tone("517581","505367","32324b")
	var rim := tone("9ba697","a17771","60546d")
	var enamel := tone("739496","7c707a","453f57")
	box(0,0,103,111,"181a2a")
	box(0,0,98,105,paint)
	for x in [4,31,58,85]:
		box(x,0,1,104,"191e328a")
		box(x+1,0,1,104,"ece2c22d")
	for x in range(1,97,9):box(x,5,6,11,"191c306b")
	box(0,18,104,8,"232234")
	box(0,19,103,2,rim)
	box(0,22,103,1,"151827")
	box(0,26,96,3,"21213488")
	box(0,78,96,24,"2f3246")
	box(0,77,96,2,"bf7052")
	box(0,80,96,1,"72434b")
	box(0,97,96,2,"191b2d")
	box(6,35,61,75,"272437")
	box(7,36,58,71,rim)
	box(9,38,54,70,"171929")
	for x in [11,37]:
		box(x,40,25,66,paint)
		box(x+1,41,23,60,enamel)
		box(x+2,41,1,57,rim)
		box(x+1,67,23,2,"ba6551")
		box(x+1,69,23,1,"e29a66")
		cut(x+4,46,17,17,"333043",2)
		cut(x+5,47,15,14,"182334",2)
		box(x+6,49,13,6,"394259")
		box(x+6,49,13,1,"ffd394" if light==Light.DAY else "a67969")
		for j in 6:box(x+6+j,55-j,5,1,"88979661")
		for y in [85,88,91,94]:
			box(x+5,y,15,1,"292a3e")
			box(x+5,y+1,15,1,rim)
		box(x+1,101,23,3,"353347")
		box(x+1,101,23,1,rim)
		for i in 11:box(x+rng.randi_range(2,20),rng.randi_range(74,99),rng.randi_range(1,3),1,"3e303f7a")
	box(5,107,63,4,"252333")
	box(6,107,60,1,rim)
	box(4,110,65,1,"ad8979")
	for x in range(6,68,4):box(x,109,2,1,"68545b")
	cut(68,56,7,14,"242332")
	box(69,57,5,11,"5f5361")
	box(70,60,3,3,"f3b56b" if light==Light.DAY else "87515a")
	box(70,65,3,1,"292334")
	# Recessed waiting wall and the empty clip by the call button.
	box(77,41,16,39,"1c23355e")
	for y in [45,48,51,54,57]:box(79,y,12,1,"222436")
	box(80,68,11,3,"262634")
	box(81,68,9,1,"c59271")
	pipe(95,0,7,107)
	box(98,18,7,3,"452f40")
	box(99,18,5,1,"ab735b")
	for y in [62,94]:
		box(94,y,10,4,"1e1f2e")
		box(94,y,9,1,rim)
	for x in range(74,96,6):
		box(x,99,5,2,rim)
	# Worn tile low on the wall, clear of the sightline to the indicator.
	box(69,91,25,2,"151a2b68")
	box(71,92,14,1,"b796824e")
	for i in 7:
		box(71+3*i,98-(i*5)%4,2,1,"ba927859")
	box(68,104,35,7,"242034")
	box(68,104,34,1,rim)
	box(69,105,33,2,"504552")
	box(69,109,21,1,"6b4e4e")
	if light==Light.DAY:glow(36,52,48,37,"ffb45931")
	if light==Light.NIGHT:box(0,0,102,111,"18193033")

func _passage() -> void:
	box(326,0,58,110,"16182a")
	box(330,0,54,33,"3b3044")
	for x in range(332,384,7):box(x,0,2,29,"242234")
	box(320,26,64,5,"141526")
	box(320,26,64,1,"936057")
	box(319,31,65,2,"604152")
	box(353,39,31,65,"2b283b")
	box(362,44,22,56,"181a2b")
	for x in [355,367,378]:
		box(x,36,3,68,"493c4b")
		box(x,36,1,68,"845b58")
	for y in [46,51,78,98]:
		box(363,y,21,2,"614250")
		box(363,y,21,1,"a96b57")
	box(368,42,16,2,"ffd395")
	glow(377,45,23,31,"ffac5950")
	for y in [104,107]:box(350,y,34,1,"ad7460")
