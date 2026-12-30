extends "res://assets/maps/pixels.gd"

# Back wall, rain-lit doorway and timber floor, drawn once behind the actors.
var rng := RandomNumberGenerator.new()

func _draw() -> void:
	rng.seed = 105
	box(0,0,384,216,"1c1927")
	for y in range(147,216,9):
		for x in range(-((y*5)%56),384,56):
			var ink: String = ["392837","4b3038","412b37","563338"][rng.randi()%4]
			box(x,y,55,8,ink)
			box(x+1,y,48,1,"805044")
			box(x+2,y+2,1,1,DARK)
			box(x+52,y+2,1,1,DARK)
			box(x+7,y+4,20,1,"211e2e55")
			box(x+24,y+6,22,1,"cb715521")
	box(0,179,384,37,"0f122265")
	_city()
	_wall()
	_scullery()
	pipe(37,16,345,5)
	pipe(75,23,207,4)
	pipe(65,19,5,130)
	pipe(284,18,6,132)
	for i in 5:
		box(69+i,25,1,89,"281e2a")
	for i in 118:
		box(105+i,20+sin(float(i)/117*PI)*11,1,1,"15161e")
		box(213+i,19+sin(float(i)/117*PI)*7,1,2,"101421")
	var lamps := [165,225] if not GameState.story.run.is_empty() and GameState.day_number==1 else [103,165,225,277]
	for x: int in lamps:
		_lamp(x, 43 if x==165 or x==225 else 51)
	_plant(53,149)
	_plant(275,101)
	glow(162,97,93,106,"f787421d")
	glow(253,91,79,89,"f7894820")
	glow(324,62,86,80,"6eeae51a")

func _city() -> void:
	box(0,21,67,129,"283e5b")
	box(1,26,62,81,"3c6380")
	glow(40,66,59,56,"49c7e873")
	for i in 8:
		var x := i*8+1
		var y := rng.randi_range(36,82)
		box(x,y,9,112-y,"294763")
		box(x+2,y-8,1,10,"294763")
		box(x+2,y-9,1,1,"ed8993")
		for j in 6:
			box(x+1,y+2+j*5,4,2,"79bec7" if rng.randf()>0.5 else "544e72")
	for x: int in [0,12,49]:
		box(x,72+x%20,11,62,"202942")
		for j in 9:
			box(x+2,77+x%20+j*5,5,1,"548399" if j%3 else "f88999")
	for y in [105,109,118]:
		box(0,y,66,1,"131b31")
	for x in 64:
		box(x,62+sin(x*0.05)*10,1,1,"1c2033")
		box(x,65+sin(x*0.05)*11,1,1,"1c2033")
	box(0,126,65,24,"1d3448")
	box(0,125,66,2,"609fae")
	for i in 80:
		var y := rng.randi_range(128,178)
		var x := rng.randi_range(4,52)
		box(x,y,rng.randi_range(1,13),1,"77f0ff51" if x>22 else "d3699855")
	box(0,30,66,4,DARK)
	box(0,30,13,115,"181c2d")
	box(50,30,14,118,"101a2a")
	for x in [13,48]:
		box(x,31,2,117,"5994a1")
		box(x+1,31,1,117,"2c405a")
	box(51,68,9,42,"334456")
	box(54,70,3,9,"86d2cb")
	box(54,82,3,2,"ff9b89")
	box(13,146,36,3,"3e7385")
	box(13,148,36,1,"76b8bc")
	box(0,31,55,7,"37263b")
	for x in range(0,54,11):
		box(x,36,10,14+x%3,"623451")
		box(x+1,37,2,12,"954558")
		box(x,50+x%3,10,1,"c67367")
	cut(2,53,16,40,"24203b")
	box(3,54,14,38,"af4979")
	box(4,55,12,36,"51254b")
	for y in [59,69,79]:
		box(6,y,8,2,"ffa3b4")
		box(9,y-2,2,10,"ffa3b4")
		box(7,y+4,6,1,"ffa3b4")
	glow(10,71,23,46,"fc4e9344")
	glow(33,134,51,59,"48cbee3f")
	# Mechanical bell and pull, outside the actors' strip in the glass.
	box(39,47,1,7,"382336")
	cut(36,52,7,6,"633438",2)
	box(38,53,3,4,"d88551")
	box(35,57,9,1,"ffcd72")
	box(39,58,1,3,"ffae5e")
	box(44,83,4,29,"2e2232")
	box(45,84,2,27,"ad6848")
	box(45,88,1,19,"ffcc80")
	for j in range(49,131,3):
		box(49,j,2,1,"ac694a")
		box(50,j+1,1,1,"7a4740")
	for i in 3:
		box(53,151+i*3,10,1,"13192b")

func _wall() -> void:
	box(71,27,217,122,"4a2830")
	for x in range(72,286,7):
		box(x,26,1,99,"331d2b")
		box(x+1,26,1,98,"643332")
	# A faded split curtain behind the former owner.
	box(74,31,39,75,"1b1926")
	for x in range(75,111,9):
		box(x,32,8,50+x%4,"63313c")
		box(x+1,33,2,47,"813c3e")
		box(x,75,8,2,"c58355")
	for x in [115,227]:
		box(x,31,53,60,DARK)
		box(x+2,33,49,55,"45232a")
		for y in [53,73,91]:
			box(x-1,y,55,5,"2d1e28")
			box(x-1,y,55,1,"c27a4a")
			box(x,y+1,53,2,"764032")
			for i in 7:
				if i == 4 and y == 73:
					continue
				_bottle(x+3+i*7, y-1, rng.randi_range(8,15))
		for j in 4:
			box(x+28,70-j*3,10,2,"fff1ca")
			box(x+29,72-j*3,8,1,"9e745d")
	box(170,29,55,61,"211a28")
	for x in range(172,223,5):
		box(x,31,4,58,"472832")
	# Neon bowl emblem.
	cut(177,31,40,27,"723340",4)
	cut(178,32,38,25,"2c2131",4)
	glow(196,44,35,25,"ff693652")
	for i in 7:
		box(185+i,43+i,24-i*2,1,"ffa059")
		if i in [1,2,3,4]:
			box(187+i,43+i,20-i*2,1,"5d2535")
	box(184,42,26,2,"ffed94")
	box(191,51,12,1,"fe8c52")
	for x in [192,197,202]:
		box(x,35,1,3,"ffb976")
		box(x-1,38,1,3,"ffe9a1")
	for i in 7:
		var x := 173+i*7
		box(x,62,6,18+i%3,"b97e55")
		box(x,62,6,2,"8f4235")
		for j in 4:
			box(x+2,66+j*3,2+j%2,2,"4a2830")
	for y in range(91,122,6):
		for x in range(112,286,9):
			box(x,y,8,5,"64504b" if (x+y)%4 else "815b4f")
	box(73,103,210,6,"301d29")
	box(73,103,210,1,"dd9155")
	for x in [120,186,250]:
		for i in 5:
			box(x,101-i*2,13,1,"edcf97")
			box(x+1,102-i*2,11,1,"aa7461")

func _bottle(x: int,y: int,h: int) -> void:
	var col: String = ["758a70","983e2a","495861","ad683a","586446"][rng.randi()%5]
	box(x+1,y-h,3,h,col)
	box(x,y-h+4,5,h-3,col)
	box(x+1,y-h,3,1,"dab975")
	box(x+1,y-h+4,1,h-6,"ffc67666")
	box(x,y-5,5,4,"d9ad74" if x%2 else "b3774a")
	box(x+2,y-4,1,2,"75383b")

func _plant(x: int,y: int) -> void:
	cut(x-6,y-10,13,10,"3b2331",2)
	box(x-5,y-9,10,5,"a25134")
	box(x-6,y-10,13,2,"e59655")
	for d in [-1,1]:
		for i in 4:
			var tip := y-14-i*4
			box(x+d*i,tip,1,y-10-tip,"7f8e59")
			box(x+d*(i+3)-2,tip,5,3,"4e7058")
			box(x+d*(i+3)-2,tip,4,1,"a5b568")

func _lamp(x: int,y: int) -> void:
	box(x-1,17,2,y-17,"1a1620")
	box(x-3,y-9,6,4,"211b24")
	cut(x-6,y-6,12,5,"754533",2)
	cut(x-9,y-3,18,5,"b06539",2)
	box(x-10,y,20,3,"45252a")
	box(x-8,y+1,16,2,"ffbf62")
	cut(x-4,y+2,8,4,"fff8b1")
	for i in 17:
		box(x-8-i,y+4+i*4,16+i*2,4,"ffb35212")
	glow(x,y+5,33,36,"ff983856")
	glow(x,y+4,15,12,"ffe29677")

func _scullery() -> void:
	box(289,25,95,123,"262333")
	for x in range(290,384,9):
		for y in range(55,111,6):
			box(x,y,8,5,"43404c" if (x+y)%4 else "534650")
			box(x,y,7,1,"716061")
	for x in [304,349]:
		pipe(x,16,13,23)
	box(292,37,87,18,"141625")
	box(294,38,83,11,"474450")
	for y in range(41,49,2):
		box(296,y,58,1,"221e2a")
	for x in [358,364,370]:
		box(x,42,4,4,"e07253" if x==358 else "80c8ba")
	box(295,51,81,2,"ffedab")
	box(295,53,81,1,"f18c5d")
	glow(337,54,60,25,"ffa45e63")
	pipe(297,61,74,4)
	for x in [302,317,332]:
		box(x,65,2,8,DARK)
		cut(x-4,71,11,11,"231f2b",2)
		cut(x-3,72,9,8,"53505c",2)
		cut(x-2,73,7,6,"2b2936")
		box(x-1,72,5,1,"e38b52")
	for x in range(344,373,6):
		_bottle(x,81,14)
	box(343,82,34,3,"a66d54")
	pipe(378,15,6,130)
	for i in 5:
		box(292+i*18,88,16,2,"8c6354")
