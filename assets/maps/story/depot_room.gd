extends "res://assets/maps/pixels.gd"

# Shared origin for the establishing shot, the overhead desk and the bunk study.
func _draw() -> void:
	match name:
		"Hall": _hall()
		"Loft": _loft()
		"Call": _call_window()
		"Tables": _line_of_sight()
		"Lamp": _lamp()
		"Table": _table()
		"Desk": _desk()
		"Bunk": _bunk()
		"Curtain": _curtain()

func _hall() -> void:
	box(0,0,384,216,"211e30")
	# A harbour gantry and the far bank, through salt-streaked panes.
	for i in 16:
		box(64,i*5,301,5,Color("1f203c").lerp(Color("6a939d"),i/16.0).to_html(false))
	for i in 18:
		box(112+i*61%213,31+i*7%23,1+i%2,1,"b9ddd789")
	glow(169,48,72,34,"7696cc49")
	for i in 32:
		var x := 74+i*9
		var h := 6+(i*29+i*i)%21
		box(x,80-h,9,h,"394159")
		for j in 3:box(x+2,82-h+j*4,4,1,"ab8072" if (j+i)%7==0 else "54637b")
	for x in [149,287]:
		box(x,40,6,37,"393448")
		for j in 37:
			box(x-9+j,47-j/2,4,2,"393448")
			box(x-10+j,52-j/2,4,2,"393448")
			if j%6==0:box(x-8+j,47-j/2,1,6,"393448")
		box(x+27,32,1,18,"393448")
		box(x+26,50,3,3,"bc8270")
		box(x+25,30,3,2,"ff775a")
		glow(x+26,31,8,6,"ff804f65")
		box(x-5,45,14,7,"463a4d")
		box(x-3,46,5,2,"b49575")
	for i in 37:
		var x := 81+i*7
		box(x,25+i*13%36,1,8+i%9,"b9dee111")
	for x in range(82,362,23):
		box(x,17,3,63,"232338")
		box(x+2,24,1,54,"667286")
	for y in [20,54,76]:
		box(72,y,296,4,"1d1d32")
		box(72,y+3,296,1,"494359")
		box(73,y+4,294,1,"b29b85" if y==76 else "817982")
	for x in [72,183,315]:
		box(x,4,9,101,DARK)
		box(x+2,13,4,87,"42425a")
		box(x+6,23,1,72,"82747a")
	for y in [8,16]:pipe(0,y,384,6)
	for j in 200:
		box(106+j,23+sin(j*0.031)*8,1,2,"1c1b2d")
	box(0,81,384,24,"323043")
	for x in range(0,384,16):
		box(x,83,2,22,"252237")
		box(x+2,84,1,19,"544758")
	box(0,104,384,112,"3b3748")
	for y in [108,115,126,143,168,202]:
		box(0,y,384,2,"272437")
		box(0,y+2,384,1,"645460")
	for i in 98:
		box((i*67)%382,105+(i*19)%97,3+i%14,1,"b7a3982b")
	for j in 90:
		for x in [120,188]:
			box(x+(j if x==188 else -j),111+j,4,1,"b08658" if j%13>2 else "796250")
	for j in 12:
		box(90+j*8,146,6,4,"292637")
		box(90+j*8,150,6,1,"605260")
	for x in [0,338]:
		for y in [32,58,84]:
			if y==58 and x>0:
				_parcel(x+4,y-2,38,20,false)
			else:
				_parcel(x,y,22,18,y==32)
				_parcel(x+23,y-2,21,20,y!=32)
			box(x,y+18,46,6,DARK)
			box(x,y+18,46,2,"536076")
		for j in [1,42]:pipe(x+j,16,6,97)
	# Foreground bulk leaves the narrow, worn lane clear.
	_parcel(-8,128,53,41,true)
	_parcel(45,137,36,33,false)
	_parcel(4,105,40,23,false)
	box(0,176,384,40,"191825")

func _parcel(x: int,y: int,w: int,h: int,cool: bool) -> void:
	cut(x,y,w,h,DARK,2)
	box(x+1,y+2,w-2,h-3,"556373" if cool else "925446")
	box(x+2,y+1,w-4,2,"92a7a2" if cool else "db9960")
	box(x+2,y+h-4,w-4,3,"394354" if cool else "633844")
	for a in [x+4,x+w-7]:
		box(a,y+1,3,h-2,"293548" if cool else "532f39")
		box(a,y+2,1,h-4,"65aaa8" if cool else "eda44e")
		box(a,y+h/2,3,2,"291f30")
	box(x+w/2-3,y+5,6,5,"dbbf90")
	box(x+w/2-2,y+6,4,1,"795449")

func _loft() -> void:
	# Shoulder-height padded rest, then an open landing before the switchback.
	box(0,20,109,41,"252337")
	for x in range(0,109,9):
		box(x,22,2,36,"363449")
	for x in [0,29]:
		_parcel(x,37,28,22,x==0)
		_parcel(x+2,19,24,18,x!=0)
	for x in [1,53]:pipe(x,0,6,62)
	box(0,58,116,10,DARK)
	box(0,58,116,2,"d6a16b")
	box(0,60,116,4,"555266")
	for x in range(3,113,13):box(x,61,2,2,"9694a1")
	for x in [48,98]:
		pipe(x,66,7,44)
		for i in 13:box(x+4+i,66+i,4,1,"252236")
	for x in [60,82]:
		box(x,48,4,10,"603f43")
		box(x+1,49,1,8,"d29056")
	cut(57,43,32,6,DARK,2)
	box(59,44,28,3,"a26447")
	box(61,44,22,1,"edb471")
	# Hang two worn shoulder straps over the rest.
	for x in [66,75]:
		box(x,42,4,12,"452e37")
		box(x+1,42,2,10,"ba774d")
		box(x,47,4,2,"ffd278")
	for x in [58,89,107]:box(x,39,2,20,"282537")
	box(55,38,54,2,"292537")
	box(55,38,54,1,"b47b53")
	box(60,24,38,4,DARK)
	box(62,26,34,2,"ffdf98")
	glow(78,30,37,32,"ffae4459")
	for y in [72,88]:
		for j in 2:_parcel(56+20*j,y,20,16,j==1)
	box(56,104,42,5,"211e2e")
	# Each flight ends on the same landing. The lower rail crosses in front.
	box(106,67,53,28,"242438")
	for i in 4:box(110+i*12,68,2,24,"393146")
	for k in 2:
		var dir := 1 if k==0 else -1
		var start := 108 if k==0 else 149
		for i in 9:
			var x := start+dir*i*5
			var y := 58+k*27+i*3
			box(x,y,10,7,"211f34")
			box(x+1,y,9,3,"695a60")
			box(x+1,y,8,1,"dfa156" if k else "a69781")
			box(x+1,y+3,8,1,"373144")
			if i%2==0:
				box(x+3,y-16,2,16,"262235")
				box(x+3,y-15,1,14,"987768")
			for j in 5:
				box(x+3+j*dir,y-17+j*3/5,1,3,"2a2437")
				box(x+3+j*dir,y-17+j*3/5,1,1,"ebb35e")
		if k==0:
			box(154,70,10,14,"554453")
			box(151,83,18,7,"211d30")
			box(152,83,16,2,"a97954")
			box(165,67,3,42,"232033")
			box(151,67,17,2,"c89660")
			box(109,112,14,4,"241c30")
	for j in 4:box(109+j*4,113,2,2,"d08e53")

func _call_window() -> void:
	box(174,55,4,50,"252137")
	cut(166,56,28,18,DARK,2)
	box(168,58,24,13,"6a4242")
	box(169,59,22,10,"30232c")
	for i in 3:
		box(171+i*6,61,4,6,"f9a442" if i==0 else "8b5132")
		box(171+i*6,61,4,2,"ffeea3" if i==0 else "d37e39")
	glow(176,64,24,21,"ff953b73")
	cut(168,77,21,10,"282134",2)
	for j in 3:box(171,79+j*2,15,1,"897469")
	box(164,92,38,18,"232133")
	box(165,93,36,14,"68414a")
	box(166,95,33,3,"9b5d47")
	box(163,90,40,3,"e2995c")
	cut(185,83,10,7,"4b485e")
	box(187,84,6,3,"78c4b8")
	for j in 3:box(156+j*6,117,4,2,"ebbc7c")
	glow(180,98,26,14,"e59a5130")

func _line_of_sight() -> void:
	for x in [234,289]:
		box(x+5,70,4,15,"352534")
		box(x+22,70,4,15,"352534")
		cut(x+3,69,25,6,"342338")
		box(x+4,70,23,2,"97604b")
		for j in [2,41]:
			box(x+j,87,4,17,"201c2c")
			box(x+j+1,90,1,12,"a9644b")
		box(x+3,80,41,3,"ae6d4a")
		box(x-1,83,49,7,"251e2a")
		box(x,83,47,2,"bb7250")
		box(x+3,85,41,1,"894946")
		for i in 2:box(x+5+i,79+i,16,2,"dfbc89")
		box(x+7,80,7,1,"924135")
		box(x+32,77,6,6,"547375")
		box(x+32,76,6,2,"e8a96e")
		for j in [2,23]:box(x+j,88,2,13,"403040")
		box(x+1,87,27,5,"6e4144")
		box(x+2,87,25,1,"c6815a")

func _lamp() -> void:
	box(263,0,3,38,"151829")
	for i in 3:box(261,28+i*3,7,2,"9a6648")
	cut(255,35,19,9,"332439",3)
	for i in 10:
		box(255-i,39+i,19+i*2,1,"252539")
		box(257-i,39+i,12+i*2,1,"487473")
		box(260-i,39+i,3,1,"72a598")
	cut(244,48,41,6,"292132",2)
	box(246,49,37,1,"85b6a4")
	box(247,52,35,2,"f3a750")
	cut(251,54,27,4,"fff0ae",2)
	for j in 67:
		var dx := j*3/4
		box(251-dx,57+j,27+dx*2,1,"ffbb5421")
	glow(263,57,53,43,"ffc2578c")
	for j in 14:box(246+j*19%42,59+j*23%36,1,1,"ffdc887d")

func _table() -> void:
	for x in [199,345]:
		box(x,131,12,61,DARK)
		box(x+1,132,6,53,"623441")
		box(x+1,133,1,36,"d38455")
	for x in [185,344]:
		for i in [0,27]:box(x+i,102,5,58,"241c2e")
		cut(x-1,99,34,11,"2b2230",2)
		box(x+1,100,29,6,"964e3d")
		box(x+1,100,29,2,"e49b59")
		box(x+1,110,30,4,"754046")
		box(x+1,129,29,7,"583645")
	for i in 29:
		box(214-i,102+i,123+2*i,1,"30202b")
		box(217-i,102+i,117+2*i,1,"965043" if i%9 else "713845")
		for k in 4:box(221-i+(i*37+k*41)%104,102+i,5+i%9,1,"fcab6247")
	box(185,130,181,11,"281d2d")
	box(186,130,179,2,"e79554")
	box(187,132,177,6,"71393e")
	for x in [188,352]:
		box(x,130,11,10,"373241")
		box(x+2,131,3,2,"dfbf7e")
	glow(264,111,78,24,"ffac4a82")

func _desk() -> void:
	# Cross grain, iron corners and a well worn green blotter.
	var rng := RandomNumberGenerator.new()
	rng.seed = 263
	box(0,0,384,216,"3b2331")
	for j in 9:
		var y := j*25
		box(0,y,384,23,["683744","713f43","61333e"][j%3])
		box(0,y,384,2,"965143")
		box(0,y+22,384,1,"462333")
		for i in 38:
			box(rng.randi_range(0,374),y+rng.randi_range(2,21),rng.randi_range(3,52),1,"efa86a23" if i%3 else "311d343c")
		for x in [9,372]:
			cut(x,y+9,5,5,"392534")
			box(x+1,y+9,3,2,"b67250")
	cut(21,33,275,136,"372130",6)
	cut(21,29,274,133,"272638",6)
	cut(24,31,268,128,"58706b",5)
	cut(25,33,266,125,"32484e",4)
	cut(29,37,258,116,"283941",3)
	for i in 12:box(33,40+9*i,249,1,"7188872b")
	for i in 33:
		box(30+i*8,34,4,1,"ceac70")
		box(36+i*7,139,1,6 if i%5==0 else 3,"929372")
	for i in 70:
		box(35+rng.randi_range(0,206),rng.randi_range(45,133),rng.randi_range(2,39),1,"d8d59b16")
	# Enamel mug, compressed paper band, and a circular stain where a tin stood.
	for r in [21,24]:
		for i in 139:
			var a := i*0.042
			box(336+cos(a)*r,90+sin(a)*r*0.72,2,1,"f2b56e62" if r==24 else "29192877")
	cut(296,28,51,9,"321d2b",2)
	box(298,27,49,7,"c0885e")
	box(303,27,9,7,"e9c687")
	box(313,27,2,7,"995146")
	for i in range(32):
		box(275+i,7+i,9,1,"c18b61")
		box(281+i,7+i,2,1,"ffe09c")
	for r in [16,13,11,9]:
		draw_circle(Vector2(357,50),r,Color({16:"301d2e",13:"799594",11:"ffe4aa",9:"59303a"}[r]))
	cut(368,46,9,9,"d4ad83",2)
	box(369,48,6,5,"573140")
	box(353,42,8,1,"d89557")
	# An empty spectacle case, worn hinge and rule.
	cut(42,21,75,23,"211d2b",6)
	cut(43,22,72,18,"83503e",5)
	cut(46,24,66,13,"392334",5)
	for x in [51,83]:cut(x,25,24,11,"251d2b",4)
	box(66,38,24,4,"d99957")
	box(72,39,11,1,"ffdfa1")
	for i in 63:
		box(5+i/6,64+i,7,1,"251d2b")
		box(6+i/6,64+i,4,1,"e89444")
		box(7+i/6,64+i,1,1,"ffdf94")
	box(5,65,5,6,"6b8f8d")
	glow(148,76,201,137,"ffbf5645")
	glow(316,93,64,52,"ffbc4733")

func _bunk() -> void:
	box(0,0,384,216,"1c1a2e")
	for i in range(0,378,19):
		box(i,0,17,148,"373244")
		box(i,0,1,148,"635260")
	for y in [26,122,153]:pipe(36,y,312,7)
	for x in [41,330]:pipe(x,0,9,177)
	cut(60,37,86,66,"201c2d",3)
	for i in 4:
		box(65+20*i,41,16,55,"47647a")
		for j in 5:box(65+20*i,76+4*j,16,2,"2f354e")
	box(55,98,266,25,"685168")
	for i in 6:box(56+i*38,103,22,1,"a77972")
	cut(65,86,62,22,"b39a88",6)
	cut(175,60,108,62,"522b32",4)
	cut(177,59,104,59,"a66547",4)
	for i in 5:box(180,67+10*i,97,1,"7a4040")
	# Paired originals, nameless even when the curtain is raised for review.
	for x in [187,229]:
		cut(x,69,37,44,"66363c",2)
		cut(x-1,67,37,43,"f2d29a",2)
		box(x+2,70,30,4,"81746a")
		for j in 5:box(x+3,78+j*4,24-j%2*6,1,"be865a")
		box(x+3,100,29,6,"d3af78")
		box(x+5,101,25,3,"f2d29a")
	for i in 48:
		box(118+i,92+i/3,3,1,"685168")
		box(118+i,95+i/3,3,1,"4f4055")
		box(118+i,93+i/3,3,1,"9a7281")
	box(155,49,2,53,DARK)
	box(148,100,16,4,"232033")
	cut(145,44,23,9,"3f636b",3)
	box(147,51,19,2,"ffd394")
	glow(158,56,34,32,"ffac4a70")
	glow(226,85,76,58,"ffac4a62")

func _curtain() -> void:
	for x in range(53,330,14):
		var h := 94+(x*3)%5
		box(x,29,4,8,"bb8554")
		for y in h:
			var a := x+roundi(2*sin(y*0.034))
			box(a,34+y,15,1,"342c42")
			box(a+2,34+y,9,1,"644251")
			box(a+4,34+y,4,1,"98585a")
		box(x,29+h,14,2,"ba7c64")
