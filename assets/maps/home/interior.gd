extends "res://assets/maps/pixels.gd"

# The window, rain, appliances and the actor share the same 384 x 216 stage.
var ticks := 0.0
var focus := ""
var station := false

func _process(delta: float) -> void:
	ticks += delta
	queue_redraw()

func _morning() -> bool:
	return GameState.story.active and GameState.stage=="daytime"

func _has_photo() -> bool:
	return GameState.story.active

func _draw() -> void:
	box(0,0,384,216,"171626")
	for n in 13:
		var x := n*30
		box(x,19,29,129,"443343" if n%2 else "3d3243")
		box(x+1,20,1,127,"534052")
		box(x+3,32,2,1,"836053")
	for y in [24,144,151]:
		pipe(0,y,384,6)
	for x in [4,11,112,267,371]:
		pipe(x,16,7,142)
	for j in 7:
		box(0,154+j*8,384,7,"493142" if j%2 else "412d3d")
		for k in 8:
			box(k*53-j%2*25,154+j*8,1,7,"211b2c")
			box(k*53-j%2*25+4,154+j*8,24,1,"84554e")
	glow(191,153,135,38,"6599ca4a")
	cut(80,162,213,28,"1a1625",4)
	cut(83,163,207,25,"823e3b",4)
	box(87,166,199,19,"c77a4d")
	box(90,167,193,17,"76363c")
	for i in 16:
		var x := 95+i*12
		for y in [169,180]:
			box(x,y,6,2,"b25740")
			box(x+2,y-1,2,4,"ec9856")
	_skyline()
	_bed()
	_radio()
	_desk()
	for x in [107,272]:
		box(x,18,1,33,"141527")
		cut(x-5,48,11,4,"262234")
		box(x-3,52,7,2,"ffd281")
		glow(x,53,30,35,"ff9c4268")
	for i in 6:
		box(0,182+i*5,384,5,["1913272b","19132755","19132799","191327cc","191327ed","191327ff"][i])

func _skyline() -> void:
	cut(119,29,148,103,"171526",3)
	var dawn := _morning()
	var upper := Color("526682") if dawn else Color("192345")
	var horizon := Color("ffc790") if dawn else Color("996583")
	box(123,33,140,95,"62527e")
	for i in 15:
		box(123,33+i*5,140,5,upper.lerp(horizon,i/14.0).to_html())
	for i in 21:
		var x := 124+i*6
		var y := 45+(i*73+35)%47
		box(x,y,12,125-y,"434062")
		box(x+2,y-5,1,8,"434062")
		for j in range(y+3,119,5):
			box(x+2,j,2,1,"a97b9f" if j%3 else "85bccc")
	for i in 7:
		var x := 124+i*19
		var y := 61+(i*37+9)%38
		box(x,y,17,127-y,"232844")
		box(x+1,y-3,9,3,"232844")
		box(x+5,y-11,1,12,"242740")
		box(x+5,y-12,1,1,"fd6d89")
		for a in 3:
			for b in range(y+4,121,6):
				box(x+2+a*5,b,3,2,"f2ac88" if (a+b+i)%5==0 else "385579")
	box(233,54,9,42,"172443")
	box(235,55,5,39,"ef6988")
	for y in [58,65,72,81,88]:
		box(236,y,3,4,"ffd0aa")
	glow(238,74,19,53,"ff668944")
	if dawn:
		glow(192,81,98,72,"ffcf994b")
	if GameState.story.weather()=="overcast":
		box(123,33,140,91,"4b465861")
	for i in ((12 if dawn else 76) if GameState.story.weather()=="rain" else 0):
		var y := 33+(i*47+int(ticks*(39+i%5*13)))%88
		box(124+(i*51)%138,y,1,3+i%4,"b7e9ff44")
	for x in [124,160,224,260]:
		box(x,31,3,98,"171729")
		box(x,32,1,95,"635572")
	for y in [37,103,120]:
		box(123,y,140,3,"16172c")
		box(123,y,140,1,"517192")
	box(116,126,154,6,"272134")
	box(116,126,154,1,"9b7383")
	for x in range(121,265,9):
		box(x,134,6,15,"242135")
		box(x,135,2,13,"59455d")
	for n in 3:
		box(232+n,124-n*3,23-n*5,3,["bd7352","44757d","be9156"][n])

func _bed() -> void:
	# Framed print, hanging lamp and a folded blanket.
	box(45,44,47,44,"221927")
	box(47,46,43,40,"b99877")
	box(49,48,39,36,"5c5265")
	for j in 9:
		box(70+abs(4-j),53+j,10-abs(4-j)*2,1,"f6a76d")
	for i in 14:
		box(49+i,66+i%3,39-i,18-i%3,"3a394d")
		box(49,76-i,4+i,8+i,"2b293e")
	box(56,79,18,1,"d69368")
	if _has_photo():
		box(49,48,39,36,"dbad7d")
		box(51,50,35,32,"946052")
		for i in 7:
			box(51+5*i,54+i%4,4,17,"76494b")
		for x: int in [68,57,79]:
			var y := 54 if x==68 else 63
			cut(x-4,y,9,10,"f7c492",2)
			cut(x-5,y-1,11,5,"64474c" if x==68 else "402d39",2)
			box(x-2,y+5,1,1,"402d39")
			box(x+2,y+5,1,1,"402d39")
			cut(x-6,y+10,13,72-y,"463442" if x==68 else "a77159" if x==57 else "573d46",2)
			box(x-3,y+10,7,2,"edc392")
		if focus=="photo":
			glow(68,67,31,30,"ffc26568")
	box(28,24,2,55,"211d2e")
	for i in 10:
		box(24-i,73+i,10+i*2,1,"8a4436")
	box(16,82,26,2,"ffbe6e")
	cut(24,84,10,5,"fff6b1")
	glow(29,93,71,77,"ffac4d99")
	glow(29,86,27,23,"ffe08b9f")
	cut(14,105,9,53,DARK,2)
	box(16,107,4,47,"95534a")
	cut(17,128,102,24,"261c2c",2)
	for x in [20,107]:
		box(x,149,7,10,"221927")
		box(x+1,149,3,8,"834949")
	cut(20,120,95,17,"d29673",3)
	cut(21,115,36,12,"ffd594",3)
	box(23,123,32,2,"c88056")
	cut(51,117,65,23,"324559",3)
	box(54,118,59,3,"7a9ca0")
	for i in [56,74,77,103]:
		box(i,119,2,20,"5d828a")
	box(50,122,66,2,"517682")
	box(18,140,99,9,"784141")
	box(19,140,97,2,"df8857")
	for x in [25,69]:
		box(x,143,40,6,"58313a")
		box(x+15,144,9,2,"c4845b")
	if focus=="bed":
		glow(74,127,63,36,"ffc15661")

func _radio() -> void:
	cut(123,128,40,30,"241c31")
	box(125,131,36,24,"8c5043")
	for y in [133,144]:
		box(127,y,32,9,"55333c")
		box(139,y+2,8,2,"edb370")
	for i in 12:
		box(135-i,112-i,2,1,"c4a192")
	cut(127,109,32,19,"191828",2)
	box(129,111,28,15,"9d5236")
	box(130,112,14,13,"3f2a38")
	for i in 4:
		box(132,113+i*3,10,1,"bd7952")
	box(145,112,11,5,"251e2d")
	box(146,113,9,2,"ffd96f")
	box(148+int(station)*4,112,1,4,"e34939")
	for x in [146,152]:
		cut(x,119,4,5,"fed599")
	if station or focus=="radio":
		glow(149,114,28,26,"ffb54788")

func _desk() -> void:
	for i in 2:
		var y := 49+i*22
		box(286,y,73,4,DARK)
		box(286,y,73,1,"ce7954")
		for j in 9:
			var x := 289+j*5+i*15
			var h := 9+(i+j*7)%7
			box(x,y-h,4,h,["bf7657","49767b","d6915b","6d5165"][j%4])
			box(x+1,y-h+3,3,1,"f2c289")
	box(284,88,5,23,"8b6355")
	box(285,92,3,16,"f3af60")
	box(272,121,95,8,DARK)
	box(273,121,94,2,"da8454")
	box(274,124,92,3,"8e5946")
	for x in [275,359]:
		box(x,129,5,30,"241c31")
		box(x+1,129,2,29,"76424a")
	box(334,129,25,27,"2b2437")
	for i in 5:
		box(337,134+i*4,18,2,"59414f")
	box(338,130,4,2,"83ffca")
	_monitor()
	box(348,110,9,11,"9b5d50")
	box(349,110,8,2,"ffc78a")
	for i in 12:
		box(351+roundi(7*sin(i*7)),104+i%5,4,5,"648378" if i%2 else "427065")
	_monitor_light()
	# Swivel stool.
	box(291,136,4,23,DARK)
	box(292,137,2,20,"827080")
	cut(281,156,24,4,DARK)
	cut(279,132,28,7,"271d30")
	cut(280,132,26,4,"9a5149")

func _monitor() -> void:
	cut(296,78,51,37,DARK,3)
	cut(298,80,47,33,"746773",2)
	cut(300,82,39,28,"26263b",2)
	cut(302,84,35,24,"113343",2)
	for j in 6:
		box(305,87+j*3,5+(j*13)%24,1,"84efd5")
	if int(ticks*2)%2:
		box(315,104,3,2,"e3ffe5")
	for y in [86,96,101]:
		box(341,y,2,3,"e6b97a")
	box(307,115,25,4,"292335")
	box(291,118,37,3,"b58970")
	box(333,118,6,3,"d39968")

func _monitor_light() -> void:
	glow(316,97,66,63,"37e8ce87" if focus=="pc" else "26d2c451")
