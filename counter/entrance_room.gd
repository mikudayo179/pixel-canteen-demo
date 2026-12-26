extends "res://counter/entrance_joinery.gd"

# Sight lines start at the corner of the table nearest the door.
func _draw() -> void:
	var v = get_parent()
	match name:
		"Inside":
			if v.camera=="front":_dining_room(v)
			elif v.camera=="side":_recess()
		"Frame":
			match v.camera:
				"seat":_from_table(v)
				"front":_shopfront(v)
				"side":_shelter()
		"Sill": _ground(v)
		"Furniture":
			match v.camera:
				"seat":_table(v)
				"front":_porch(v)
				"side":_bench(v)

func _wall(x: int,w: int,h: int) -> void:
	box(x,0,w,h,CUT)
	for a in range(x,x+w-7,8):
		box(a,0,7,h,"4a2730")
		box(a,0,1,h,"773734")
		box(a+2,0,1,h,"371e2e")
		for i in 4:box(a+4,21+i*26+a%7,1,5,"6e3531")
	for j in [32,85,118]:
		box(x,j,w,5,CUT)
		box(x,j,w,1,"98533c")
		box(x,j+1,w,2,"6a3333")

func _from_table(v) -> void:
	_wall(0,135,141)
	_wall(327,57,141)
	box(0,0,384,26,CUT)
	box(90,21,266,5,"6f382f")
	box(96,22,264,1,"eaa262")
	box(132,26,201,5,CUT)
	box(139,27,185,1,"945042")
	post(119,16,22,108)
	post(248,12,23,105)
	post(326,15,22,113)
	seam(130,35,80)
	box(257,38,72,5,"341e2c")
	box(260,39,67,1,BRASS)
	box(258,111,70,16,"482430")
	box(258,112,70,1,BRASS)
	drape(261,22,5,13)
	bell(232,30)
	# A second, nearer jamb crosses the bus line when viewed one chair in.
	if v.inward:
		_wall(92,143,137)
		post(230,15,23,112)
		seam(242,39,83)
		box(129,36,91,72,"2d1a29")
		for y in [52,78,102]:
			for x in range(132,210,15):_bottle(x,y,(x+y)%5)
			box(127,y,95,5,"462431")
			box(128,y,93,1,"c87348")
	for x in [12,69]:
		post(x,9,0,130)
	# Small cubbies and a stack of clean bowls behind the lamp.
	box(18,45,50,40,"2d1a27")
	for i in 5:
		_bottle(22+i*9,79,i)
	box(17,79,52,5,"5d3133")
	box(17,79,52,1,"f4a658")
	for i in 4:
		box(34,57+i*4,25,2,"d49660")
		box(36,59+i*4,21,2,"8d5342")
		box(38,60+i*4,16,1,"482c32")
	lamp(94,31,v.lit)
	if v.lit:
		glow(70,74,71,64,"ff993731")
		glow(330,104,30,63,"ffa15a24")
	pipe(366,0,10,130)
	for y in [56,62,68,74]:
		box(344,y,17,3,"241c29")
		box(344,y,16,1,"85483f")

func _table(v) -> void:
	# The broad bevel is at knee height. The nearest chair tucks under it.
	for i in 13:
		box(0,186+i,159-4*i,1,"130f2191")
	for i in 7:
		box(0,149+i,115+i*2,1,"160f2053")
	for x in [13,107]:
		box(x,119,13,79,"211924")
		box(x+2,119,7,76,"663033")
		box(x+2,119,2,72,"aa5239")
		box(x+2,177,7,2,"5e3033")
		box(x,189,13,7,"271d2b")
		box(x+1,190,11,1,"a06048")
		box(x+2,192,2,2,"6e4641")
	if not v.washed:
		_chair(11,82)
		if v.second:_chair(101,75)
	for i in 31:
		var w := 102+i
		box(0,94+i,w,1,"241926")
		box(0,94+i,w-3,1,"b86039" if i%9!=0 else "e29250")
		box(0,95+i,w-6,1,"713537")
	for i in 28:
		box((i*39)%86,95+(i*5)%28,9+(i*3)%23,1,"7c35386e")
	for x in [3,32,81]:
		for i in 6:box(x+i*3,116+i%2,2,1,"f0995c95")
	box(0,94,101,1,"ffd27e")
	box(0,124,133,10,CUT)
	box(0,124,131,1,"f7b260")
	box(0,125,129,5,"7c3833")
	box(4,126,76,1,"b45538")
	box(128,125,4,9,"4c2830")
	for x in [10,113]:
		box(x,127,2,2,"e4904e")
		box(x,128,1,1,CUT)
	_bottle(8,102,3)
	if not v.washed:
		bowl(72,104)
		if v.second:bowl(31,97)
		for j in 2:
			for i in 9:
				box(67+j*6+sin(i*0.7+j)*2,99-i,1,1,"ffe5a951")
		for i in 2:
			for j in 12:box(69+j*3,119-j/3+i*2,4,1,"5a2d32")
		cut(27,107,15,13,CUT,2)
		box(29,109,11,9,"638783")
		box(30,109,2,8,"9ab79e")
		box(28,108,13,1,"ffcf7c")
	else:
		for i in 2:
			box(42+i*22,108,15,1,"964537")
			box(43+i*22,109,11,1,"df9753")
	if v.lit:glow(62,98,79,50,"ffac431b")

func _chair(x: int,y: int) -> void:
	for a in [x,x+26]:
		box(a,y,5,60,CUT)
		box(a+1,y,2,56,"994233")
	cut(x-2,y,34,9,CUT,2)
	box(x,y+1,30,5,"884137")
	box(x,y+1,29,1,"d57e42")

func _bottle(x: int,bottom: int,i: int) -> void:
	var col: String = ["8b4334","5f7761","b4753a","6b3c35","567068"][i%5]
	var y := bottom-16-(i*3)%7
	box(x+2,y,4,9,CUT)
	box(x+3,y+1,2,8,col)
	cut(x,y+6,9,bottom-y-6,CUT,2)
	box(x+1,y+8,6,bottom-y-9,col)
	box(x+2,y+8,1,bottom-y-10,"f6ad5e")
	box(x+1,y,6,2,"e29050")
	box(x+2,bottom-7,5,4,"deb171")

func _dining_room(v) -> void:
	_wall(0,384,136)
	var offset := 45 if v.angle else 0
	# Look past the near table to the bar. The right bay ends in the
	# tiled scullery, while the aisle stays open behind the sliding door.
	var shift := offset/2
	box(25,39,335,85,"261826")
	for y in range(88,124,6):
		box(36,y,308,5,"482a32")
		box(36,y,308,1,"7f4139")
		for x in range(41+(y%7)*4,341,33):box(x,y,1,5,"261926")
	for x in [86,157,224]:
		var a: int = x+shift
		box(a,42,47,29,"3a2028")
		for j in 4:
			_bottle(a+2+j*10,68,(j+x)%5)
		box(a,67,46,3,"bf673b")
		box(a,68,46,1,"743334")
		for j in 3:box(a+3,70+j*2,16,1,"e9b678")
	for y in range(43,81,6):
		for x in range(277+shift,351,9):
			box(x,y,8,5,"534451" if x%2 else "473e4b")
	pipe(282+shift,44,5,41)
	box(289+shift,44,59,11,"322e3d")
	for i in 3:box(291+shift,46+i*2,49,1,"8f7671")
	box(290+shift,55,58,2,"f3aa54")
	for x in [296,311,328]:
		var u: int = x+shift
		box(u,58,1,9,"ac8b6b")
		cut(u-4,65,10,9,"261f31",3)
		cut(u-3,65,8,7,"615769",2)
		box(u-2,65,4,1,"daa46b")
	for x in [66,153,222,313]:
		var at: int = x+shift
		box(at,25,1,26,CUT)
		cut(at-4,46,9,4,"913e26",1)
		cut(at-8,49,17,4,"be5d31",2)
		box(at-6,52,13,2,"ffbd5b")
		box(at-3,54,7,2,"fff1ad")
		glow(at,55,24,28,"ff9e47aa")
	for x in range(107+shift,341,11):
		box(x,78,10,13,"693133")
		box(x+1,78,2,13,"853938")
	box(102+shift,74,236,6,CUT)
	box(103+shift,74,235,1,"ffd383")
	box(103+shift,75,235,3,"ba6237")
	box(105+shift,89,227,1,"c17a45")
	for x in [132,169,206]:
		var u: int = x+shift
		box(u-6,84,3,12,CUT)
		box(u+4,84,3,12,CUT)
		cut(u-8,81,17,5,CUT)
		box(u-7,82,15,2,"b85434")
		box(u-6,82,12,1,"ed9051")
	# From the street the near stile covers the far table. A sidestep
	# moves the shelves and table more than the bowl by the window.
	# The brightest edge of the far table is hidden by the post at x231.
	var far_x := 211+offset
	box(far_x-2,64,52,33,"221725")
	_chair(far_x+7,67)
	box(far_x,84,48,8,CUT)
	box(far_x,84,48,2,"fbc578")
	box(far_x+1,86,46,3,WOOD)
	for a in [far_x+3,far_x+38]:
		box(a,90,5,22,CUT)
		box(a+1,92,2,16,WOOD)
	_bottle(far_x+26,84,1)
	cut(far_x+5,78,16,6,"ffcb86",2)
	box(far_x+7,81,12,1,"93605a")
	if v.angle:
		box(far_x,85,48,1,"fff0ab")
		for i in 2:
			box(far_x+11+i*22,89,5,15,"703837")
			box(far_x+11+i*22,89,1,12,"c87746")
		box(far_x+14,68,16,1,"f29b5f")
		box(far_x+13,70,18,3,"aa5040")
		glow(far_x+23,76,30,22,"ffb43b54")
	else:
		box(202,61,60,35,"211927a9")
	var near_x := 78 if not v.angle else 95
	box(32,94,110,6,WOOD)
	box(32,94,110,1,"e39653")
	_chair(30,74)
	box(32,91,105,3,"c16b3c")
	box(32,91,105,1,"ffcf87")
	if v.page=="uniform":
		preload("res://counter/dining_items.gd").coat(self,94,64)
	if v.food:bowl(near_x,82)
	_bottle(41,94,2)
	if v.food:
		cut(near_x+32,86,13,8,"513238")
		box(near_x+33,87,10,2,"f4c88b")
		box(near_x+35,89,4,2,"bd753c")
	if v.page=="terms" and v.line>=4:
		cut(71,88,28,6,"331e31")
		cut(73,85,23,7,"fff0bb",2)
		cut(79,82,11,6,"f5a243",2)
		box(80,83,4,1,"ffe081")
		box(75,91,20,1,"42727d")

func _shopfront(v) -> void:
	for x in [0,351]:_wall(x,33,135)
	for x in [30,242]:
		box(x,0,111,45,"351d2c")
		box(x,97,111,27,WOOD)
		for a in range(x,x+110,11):
			box(a,99,9,23,"482430")
			box(a,100,1,22,EDGE)
		for j in [42,97]:
			box(x,j,111,4,CUT)
			box(x,j,109,1,"bb663f")
		for a in [x+22,x+82]:
			box(a,43,5,55,"281d2a")
			box(a+1,43,2,54,"793a36")
		box(x-2,97,116,6,CUT)
		box(x-1,97,114,2,"db7745")
		box(x,98,108,1,"974636")
	for a in [19,136,231,349]:post(a,15,21,108)
	# Scuffed kick plates under the windows and a repaired drainage joint.
	for x in [36,246]:
		box(x,119,100,3,"321c2d")
		box(x+1,119,99,1,"a05641")
		for i in 32:
			box(x+(i*23)%93,105+(i*7)%14+i%6,2+i%4,1,"9c5d4759")
		box(x+2,98,20,1,"f1954c")
		box(x+63,98,8,1,"e79655")
	for a in [9,365]:
		cut(a-3,103,14,7,"211928")
		box(a-2,104,12,1,"b77c5d")
	_herbs(47,122)
	_herbs(329,123)
	seam(146,43,65)
	# Slate eaves and the bowl light follow the 288px handover facade.
	box(0,0,384,28,"181627")
	for y in [20,24,28,32]:
		box(0,y,384,3,"322a40")
		box(0,y,384,1,"655068")
		for x in range(0,384,13):
			box(x,y,2,3,"201a30")
			box(x+2,y,1,2,"987269")
	box(0,35,384,5,"1c192b")
	box(0,35,384,1,"ad7157")
	for x in [28,113,247,334]:
		box(x,36,18,5,"582833")
		box(x+4,39,10,4,"a74f37")
	drape(139,38,6,18)
	bell(219,48)
	cut(169,20,47,25,CUT,2)
	box(171,21,43,22,"d48b54")
	box(172,22,41,20,"302032")
	box(175,24,35,16,"492735")
	var ink := "ffe398" if v.sign or not v.night else "c47b4b"
	box(181,32,23,2,ink)
	for i in 5:box(182+i*2,34+i,21-i*4,1,"ee9851")
	for x in [186,192,198]:
		box(x,28,1,3,ink)
		box(x+1,26,1,2,ink)
	glow(192,32,29,17,"ffac4937")
	for x in [29,355]:lamp(x,43,v.sign or not v.night)
	pipe(5,1,7,128)
	pipe(372,0,7,128)
	for j in range(33,112,6):
		box(362,j,6,2,"683b40")
	if v.sign:
		glow(174,29,94,35,"ffa45352")
	if not v.night:
		box(0,35,384,2,"f5af6234")
		glow(320,44,107,72,"ffcd6b2b")
	else:
		box(0,26,384,101,"271c3832")

func _herbs(x: int,y: int) -> void:
	cut(x-3,y-1,31,4,"2718299c")
	cut(x,y-13,24,14,"221b29",2)
	box(x+2,y-10,20,9,"9c4438")
	box(x+3,y-9,10,7,"b85b40")
	box(x+5,y-7,2,3,"d87948")
	for i in 7:
		var h := 3+i*3%8
		var a := x+2+i*3
		box(a,y-13-h,1,h+2,"63734d")
		cut(a-3,y-14-h,5,4,"42604b")
		box(a-2,y-14-h,2,1,"9fa85a")
		box(a+1,y-11-h,3,2,"717e45")
	box(x-1,y-13,26,3,"572a32")
	box(x,y-13,24,1,"eb9753")

func _recess() -> void:
	_wall(0,184,141)
	box(17,28,90,105,"211f2e")
	for x in range(21,98,11):
		box(x,46,9,72,"3e3941")
		box(x,47,1,62,"876555")
	box(111,38,70,70,"40252e")
	for y in range(42,94,6):
		for x in range(112,180,9):
			box(x,y,8,5,"574046" if (x+y)%5 else "6c4645")
			box(x,y,8,1,"8e5b51")
	# Return wall projects past the table and hides its top from the street.
	for i in 41:
		var rise := i/4
		box(181+i,26+rise,1,111-rise,"3b2633" if i%6 else "633438")
	post(174,10,24,97)
	pipe(196,0,8,103)
	pipe(191,65,24,6)
	for j in [74,82,90]:
		box(186,j,27,4,"251d2c")
		box(186,j,24,1,"784133")

func _shelter() -> void:
	box(0,0,253,30,"1b1828")
	for y in [4,13,22]:
		box(0,y,257,7,"56303b")
		box(0,y,257,1,"b16445")
		for i in range(0,254,17):box(i,y,3,7,CUT)
	box(0,26,258,6,"342034")
	box(0,28,258,1,"dd7d4c")
	drape(9,28,6,17)
	post(3,15,24,113)
	post(104,12,26,111)
	post(211,14,28,109)
	seam(105,43,73)
	bell(87,38)
	pipe(225,30,7,109)
	for i in 20:box(227+i,52-i,3,4,"482b36")
	box(242,31,11,4,"80453d")
	box(245,35,5,3,"241e2d")
	for j in range(114,175,6):
		box(j,39,4,2,"9d6444")
	lamp(151,36,true)
	glow(151,80,42,58,"ffb65838")

func _bench(v) -> void:
	for x in [117,201]:
		box(x,115,9,44,CUT)
		box(x+2,117,4,38,WOOD)
		box(x+1,121,1,27,"d37b4d")
	box(113,116,103,21,CUT)
	box(116,120,97,12,"682f30")
	for x in [119,167]:
		box(x,121,45,9,"934a38")
		box(x+1,121,43,1,"dd9253")
		cut(x+15,124,14,4,"3c2530")
		box(x+16,124,11,1,"d48950")
	box(111,110,106,9,CUT)
	box(112,110,104,5,"b7633c")
	box(112,110,104,1,"ffdb88")
	box(113,114,100,1,"884237")
	for i in 9:box(116+i*10,112+i%2,7,1,"e69051")
	if v.page=="reader":
		cut(131,106,28,5,"704139")
		box(132,106,25,2,"f1d5a5")
		box(127,108,14,1,"ffb765")
	if v.rain:
		for x in range(243,253,4):box(x,38,1,5,"dbdfc2")
	else:
		box(244,126,6,1,"e1caa0")

func _ground(v) -> void:
	var desk: bool = v.camera=="seat"
	var side: bool = v.camera=="side"
	var ink := "462c38" if desk else "393249" if v.night else "65606c"
	box(0,125,384,91,ink)
	for y in range(130,216,10 if desk else 14):
		box(0,y,384,2,"231e3190")
		box(0,y+2,384,1,"ffbd842e")
		for x in range(-y%43,384,53):
			box(x,y+1,1,10 if desk else 13,"211d32aa")
			box(x+4,y+3,16,1,"ffcd9422")
			box(x+7,y+6,9,1,"141a302e")
	if not desk:
		box(0,125,232 if side else 384,8,"382839")
		box(0,125,232 if side else 384,1,"d29063")
		box(0,129,232 if side else 384,1,"6e4241")
		for x in range(249 if side else 0,380,16):
			box(x,128,8,2,"9e9586")
		if side:
			for x in [249,291]:
				cut(x,115,34,9,"433749",2)
				box(x+1,115,33,7,"88818a")
				box(x+2,115,31,1,"ebc591")
				for i in 4:box(x+5+i*5,117+i%3,3,1,"666478")
			box(237,113,4,34,"2c2b40")
			for y in range(114,147,4):box(237,y,4,1,"ad9281")
		else:
			for i in 4:
				var x := 144-5*i
				box(x,125+i*5,95+i*10,5,"442934")
				box(x,125+i*5,95+i*10,2,"ba6c4a")
				box(x+2,125+i*5,93+i*10,1,"e7a764")
	else:
		box(128,121,202,6,CUT)
		box(132,121,194,1,"9b6556")
		box(135,124,112,1,"dd9264")
		box(249,91,11,38,"2b1e2c")
		box(251,92,2,36,"8d4a3c")
		box(252,114,1,10,BRASS)
		for i in 12:box(137+i*16,128,9,1,"a7694c")
		for i in 41:
			box(133-i,131+i,121+2*i,1,"72a6c51e" if v.opened else "7895a010")
			for j in [136,250]:box(j-i,131+i,4+i/8,1,"20172a57")
		for i in 52:box((23*i)%352,133+(13*i)%81,4+i%11,1,"e3764024")
	if v.rain:
		for i in 42:
			var x := i*71%385
			if not side or x>241:box(x,134+i*31%72,4+i%13,1,"9de0ed55")

func _porch(v) -> void:
	if v.stool:
		cut(249,128,48,4,"261d2caa")
		for i in 25:
			for a in [253+i,284-i]:
				box(a,104+i,4,1,DARK)
				box(a+1,104+i,2,1,"d28855")
		cut(247,99,45,8,"221928",2)
		box(249,100,41,4,"a04a38")
		box(249,100,41,1,"ffbc69")
		box(267,116,4,3,"ebbc83")
	if v.page=="own":
		for x in [167,187,202]:
			var y: int = 116+x%6
			cut(x,y,7,7,"416075",2)
			cut(x+1,y+8,5,3,"395366")
			box(x+2,y+1,3,1,"96c0bf")
			box(x+6,y+8,3,1,"7da1ad")
	if v.page=="delivery":
		var x := 163 if v.line>=4 else 226
		cut(x,124,62,6,"261a2cc9")
		for i in 7:
			cut(x+3+i*7,93-i%3*3,9,18,"344636",3)
			box(x+6+i*7,94-i%3*3,3,9,"909d4e")
			box(x+6+i*7,99,3,6,"ebc879")
		box(x,102,58,24,"2b1d2c")
		for y in [103,111,119]:
			box(x+1,y,56,6,"995134")
			box(x+1,y,55,1,"edaa65")
		for a in [x+3,x+48]:
			box(a,103,6,21,"54313a")
			box(a,104,2,2,"edb677")
		box(x+26,108,19,11,"e7bc85")
		box(x+27,108,8,2,"a06548")
	if v.page=="leave_msg" and v.line>0:
		box(263,59,31,28,"35242f")
		box(264,60,29,25,"f4cc8b")
		box(274,58,10,4,"a87955")
		box(268,72,18,2,"bf8255")
		box(288,81,5,4,"d59c68")
	if v.page in ["handoff","relay","father_msg","invite"]:
		# A hinged ledge below the right window, clear of the door's travel.
		for x in [252,299]:
			for j in 15:
				box(x+j/2,104+j,4,1,"281928")
				box(x+1+j/2,104+j,1,1,"96605a")
		cut(244,99,70,8,"221b2a",2)
		box(245,99,67,3,"e19558")
		box(247,99,64,1,"ffcd76")
		box(246,102,65,3,"793932")
		box(252,103,19,1,"ab5439")
