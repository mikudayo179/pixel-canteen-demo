extends "res://assets/maps/pixels.gd"

# Full viewport coordinates. The shelf displays are independent of stock.
var at_exit := false:
	set(value):
		if at_exit==value:return
		at_exit = value
		queue_redraw()

func _init(id: String) -> void:
	name = id

func _draw() -> void:
	match name:
		"Hall":_hall()
		"Mat":_mat()
		"Rice":_rice()
		"Tofu":_tofu()
		"Greens":_greens()
		"Fish":_fish()
		"Pork":_pork()
		"Eggs":_eggs()
		"Stairs":_stairs()
		"Stall":_stall()
		"Awning":_awning()
		"Front":_front()
		"Captions":
			_caption(tr("地下市场"),120,18)
			_caption(tr("采购食材"),241,17)
			if not at_exit:
				cut(514,466,124,26,"192e3ee0",4)
				_caption(tr("返回街区"),486,16)

func _caption(label: String,y: int,size: int) -> void:
	draw_string(ThemeDB.fallback_font,Vector2(450,y),label,HORIZONTAL_ALIGNMENT_CENTER,252,size,Color("fff0c4"))

func _hall() -> void:
	box(0,64,1152,520,"161726")
	for side in [0,1]:
		_shaft(side)
	box(192,80,768,480,"252433")
	box(208,112,736,424,"3d3947")
	for row in 12:
		var y := 112+row*36
		for col in 16:
			var x := 208+col*46
			var k := (col*3+row*7+col*row)%5
			var h := mini(34,535-y)
			box(x,y,44,h,["64535c","68575c","61535d","60505a","69595f"][k])
			box(x+2,y,40,2,"807075")
			box(x,y+2,2,h-2,"74626a")
			if k%2==1:
				box(x+8+row,y+18,8,2,"514952")
				box(x+6+row,y+20,5,2,"897379")
			if k==2:box(x+36,y+6,4,4,"574952")
	for x in [192,944]:
		box(x,86,16,468,"282636")
		box(x+2,96,10,444,"535163")
		box(x+4,96,3,444,"81707a")
		for i in 6:box(x,118+i*72,16,12,"292737")
	for x in [208,916]:
		box(x,112,28,424,"21233361")
		for y in range(131,504,62):
			box(x+6,y,15,52,"292d3d")
			for i in 8:box(x+6,y+6*i,15,3,"585264")
	for y in [82,536]:
		box(192,y,768,24,"21202f")
		box(192,y+2,768,6,"514553")
		box(192,y+2,768,2,"927265")
		for n in 24:box(194+n*32,y+11,28,9,"373244")
	for x in [213,714]:
		_back_wall(x)
	box(436,92,280,36,"231f30")
	box(458,94,236,3,"92594a")
	box(476,124,200,2,"ab6c4b")
	for x in [244,808]:
		box(x+5,435,106,10,"171b2e60")
		box(x+100,192,10,244,"19182a45")
		_rack(x)
	for x in [267,779]:
		for i in 4:
			box(x+i*12,474+i%2*8,18,2,"8499a349")
			box(x+i*12,476+i%2*8,10,2,"36354360")
	for x in [349,757]:
		for y in [203,392]:
			cut(x,y,44,21,"332e3c",3)
			box(x+2,y+2,40,3,"897075")
			for j in 7:box(x+3+j*6,y+6,3,13,"585260")
	# A few damp tiles below the cold case.
	for j in 8:
		box(817+(j*31)%72,442+j*3,22-j,3,"45627370")
		box(820+(j*31)%72,442+j*3,8,1,"a7c2be7c")
	box(448,252,256,9,"20182a66")
	glow(576,213,226,140,"eb86313c")

func _shaft(side: int) -> void:
	var x := 20 if side==0 else 978
	for n in 6:
		box(x-18,82+n*85,182,12,"252537")
		box(x-18,82+n*85,182,3,"3a3549")
	for i in 4:
		var u := x+6+i*39
		box(u,64,27,520,"111422")
		box(u+3,64,20,520,"503b43" if i==side else "303447")
		box(u+6,64,5,520,"865649" if i==side else "4a4c60")
		for j in 5:
			var y := 82+i*7+j*96
			box(u-3,y,32,16,"171724")
			box(u-3,y,32,4,"705361" if i==side else "45465a")
			box(u+3,y+8,6,3,"724d46")
	cut(x+2,223,144,166,"141525",6)
	cut(x+6,227,136,156,"39384b",5)
	box(x+13,235,122,136,"181d2b")
	for i in 11:
		box(x+16,239+i*12,116,7,"272d3c")
		box(x+16,239+i*12,116,2,"47485a")
	for u in [x+26,x+108]:box(u,232,6,144,"242537")
	for y in [158,424]:
		box(x+13,y,124,15,"171825")
		box(x+16,y+2,117,7,"52414c")
		box(x+16,y+2,117,2,"866254")
		var a := x+side*63+22
		cut(a,y-10,42,39,"191926",4)
		box(a+4,y-6,34,30,"434554")
		for j in 3:box(a+9,y+j*5,23,3,"262534")
		box(a+9,y+16,6,4,"ba7354")
	box(x+51,227,46,4,"638084")
	var valve := x+35 if side==0 else x+113
	for y in [91,489]:
		box(valve-5,y-14,10,57,"332e3b")
		cut(valve-19,y,38,34,DARK,8)
		cut(valve-15,y+3,30,28,"854a43",8)
		cut(valve-11,y+7,22,20,"282738",6)
		box(valve-2,y+5,4,23,"804644")
		box(valve-13,y+15,26,4,"804644")
		box(valve-4,y+14,8,7,"ae6f53")
	for j in 3:
		for i in 17:
			var u := x+12+i*8
			box(u,388+j*6+floori(10*sin(i*0.2)),9,3,"514453" if j==1 else "0e1422")

func _back_wall(x: int) -> void:
	box(x,86,224,71,"2c293a")
	for j in 7:
		box(x+j*32,88,29,52,"524554")
		for k in 3:box(x+j*32+4,93+k*6,21,3,"322f3e")
	for y in [115,131]:
		box(x,y,224,12,"231e30")
		box(x,y+2,224,7,"895a4d")
		box(x,y+2,224,2,"c18864")
		for j in 4:box(x+14+j*56,y-1,6,14,"4c3944")
	box(x,145,224,8,"534555")
	box(x,157,212,8,"211f303c")
	for i in 4:box(x+9+i*54,145,4,4,"98807a")
	cut(x+60,141,106,14,DARK,3)
	box(x+68,146,90,4,"a4b8aa")
	glow(x+113,148,95,42,"9acdb82c")

func _mat() -> void:
	# Frayed edges, brighter rubbed nap through the centre of the walking lane.
	box(409,283,338,138,"34253676")
	box(408,279,336,136,"66373a")
	box(412,283,328,128,"ac6b49")
	box(416,287,320,120,"79403e")
	box(420,291,312,112,"8b4a3d")
	for x in [422,713]:
		for i in 6:
			cut(x,295+i*18,17,10,"b6794d",3)
			box(x+4,298+i*18,9,4,"733d3e")
	for j in 32:
		var y := 282+j*4
		var v := (j*17+j*j*7)%31
		box(511+v,y,93+(j*11)%29,4,"c88c593d")
		box(541+(j*19)%37,y,41-v,3,"e4a36c29")
		box(473+(j*47)%170,y,16+v,2,"d2997538")
		box(456+(j*33)%207,y,7+j%7,2,"622e344f")
		box(446+j%3*5,y,228,1,"622e343b")
		for x in [415,736]:box(x,y,3,2,"c58a5d")
	for i in 21:
		for y in [275,415]:
			box(409+16*i,y,5+i%3,4,"8b5a4d")
	for x in [545,587]:
		for y in [265,314,367,426]:
			box(x,y,11,4,"e6b47820")
			box(x+3,y+6,8,3,"2e233735")

func _rack(x: int) -> void:
	var cold := x>500
	box(x,185,100,250,DARK)
	box(x+4,188,92,244,"304454" if cold else "503538")
	for i in 3:
		var y := 185+i*82
		box(x+6,y+5,88,68,"263946" if cold else "432e36")
		for j in 5:box(x+10,y+12+j*12,80,3,"354955" if cold else "583c3e")
		box(x+4,y+70,92,10,"516574" if cold else "895242")
		box(x+4,y+70,92,3,"839994" if cold else "ba8357")
		box(x+37,y+74,26,4,"312734")
	for u in [x+2,x+92]:
		box(u,186,6,246,"526576" if cold else "72483e")
		for i in 4:box(u,189+i*79,4,4,"99847b")
	box(x+3,185,94,4,"899b98" if cold else "af774e")

func _rice() -> void:
	# Rolled sack rims and loose grains. No inventory or package sprites.
	for u in [256,291]:
		cut(u,201,39,48,"926b48",6)
		box(u+6,216,27,29,"be965d")
		box(u+8,224,22,4,"865448")
		box(u+8,231,22,3,"865448")
		cut(u,199,39,22,"765448",6)
		cut(u+3,201,33,16,"e6b979",5)
		cut(u+6,203,27,11,"ffe0a7",4)
		for j in 6:
			box(u+9+j*3,204+j%3*3,3,2,"ba975e")
			box(u+8+j*3,205+j%2*4,3,2,"fff0c6")
	for j in 4:box(308+j*5,249-j%2*3,3,2,"d8b27b")

func _tofu() -> void:
	cut(257,283,74,46,"756258",4)
	box(260,285,68,40,"9c8770")
	for row in 2:
		for col in 3:
			var x := 262+col*22
			var y := 287+row*19
			box(x,y,19,16,"b28d65")
			box(x,y,19,11,"ead5a3")
			box(x,y,3,14,"d2b781")
			box(x+3,y,16,3,"fff0c4")
			box(x+12,y+7,3,2,"d2b681")

func _greens() -> void:
	for row in 2:
		for col in 4:
			var x := 261+col*18
			var y := 360+row*26+col%2*4
			cut(x+2,y+5,11,22,"8da662",3)
			box(x+5,y+14,6,14,"c4bd7d")
			for n in 3:
				cut(x-3+n*6,y+n%2*6,10,14,"52815c" if n%2 else "678c50",3)
				box(x+n*6,y+2+n%2*6,5,4,"9fb05c")
			box(x+1,y+19,14,3,"ad6c43")

func _ice(y: int) -> void:
	for j in 19:
		box(818+4*j,y+(j*7)%13,6,7,"65808b" if j%2 else "879f9d")
		box(820+4*j,y+(j*7)%13,4,2,"b1c2b9")

func _fish() -> void:
	_ice(231)
	for j in 2:
		var x := 825+6*j
		var y := 199+22*j
		cut(x+9,y,51,18,"537c8b",7)
		cut(x+10,y+4,49,13,"8db2b0",4)
		box(x+19,y+14,30,4,"b2c8b3")
		box(x+48,y+5,4,4,DARK)
		box(x+40,y+4,3,10,"537887")
		for n in 3:box(x+18+n*7,y+2,4,6,"6c95a2")
		for n in 4:box(x+n*3,y+n*2,3,18-n*4,"55818c")

func _pork() -> void:
	_ice(314)
	for i in 3:
		var x := 824+21*i
		var y := 282+i%2*6
		cut(x,y,25,38,"9e5354",5)
		cut(x+3,y+2,20,29,"db7866",4)
		for j in 6:
			box(x+4+j%3*2,y+4+j*4,5,4,"edb08c")
			box(x+14+j%2*2,y+4+j*4,3,4,"f2c5a1")
		box(x+4,y+31,18,4,"dbaf8b")

func _eggs() -> void:
	for j in 3:
		var y := 359+j*18
		box(820,y+3,76,16,"84644b")
		for i in 4:
			var x := 823+i*18
			cut(x,y,14,17,"b8895e",5)
			cut(x+1,y,11,14,"e7bc80",4)
			box(x+4,y+2,5,4,"ffe3ad")
		box(821,y+15,74,3,"ad8963")

func _stairs() -> void:
	# Match the cyan handrail of the street, widening towards the upper exit.
	cut(486,458,180,44,"142334",4)
	for i in 5:
		var x := 510-i*4
		var y := 458+i*8
		box(x,y,132+i*8,7,"345163")
		box(x,y,132+i*8,3,"658b90")
		box(x,y,132+i*8,2,"87b8af")
		for side in [-1,1]:
			var u: int = 572+side*(69+i*4)
			box(u-3,y,14,10,"1b303e")
			box(u,y,8,10,"439493")
			box(u+1,y,3,9,"84e2cf")
	for i in 5:
		box(529-i*4,460+i*8,20,2,"88a59f")
		box(605+i*4,460+i*8,12,2,"88a59f")
	for x in [487,653]:
		cut(x,493,13,10,"1d2431",2)
		box(x+1,493,11,4,"8fe6d4")
		glow(x+7,497,38,25,"6fcfc42e")

func _stall() -> void:
	# Work lights illuminate the stopping point, not the two display shelves.
	box(448,148,256,104,"352234")
	box(453,160,246,63,"593139")
	for x in [460,606]:
		box(x,178,88,31,"312332")
		for j in 7:
			var u: int = x+4+j*12
			var y := 185+j%3*4
			box(u+2,y-4,5,5,"c99257")
			box(u,y,9,207-y,"96604a" if j%2 else "5f746f")
			box(u+1,y+3,7,4,"d38b5a")
		box(x,204,88,4,"b57246")
	for x in [448,694]:
		box(x,146,10,88,"613541")
		box(x+2,151,3,71,"b9744c")
	for x in [475,677]:
		box(x-3,167,6,15,"312232")
		cut(x-15,181,30,10,"d77a3b",4)
		box(x-10,190,20,4,"ffe499")
		glow(x,194,64,54,"ffad4e85")
	box(453,209,246,14,"c47843")
	box(453,209,246,3,"ffd38a")
	box(476,215,27,2,"955038")
	box(635,218,36,2,"eaaa5c")
	# The pan and dial stay at the far end of the counter.
	cut(472,199,32,17,"452f35",4)
	box(475,202,26,12,"627171")
	cut(482,201,13,13,"e5bf87",3)
	box(487,203,3,5,"9a493a")
	box(469,196,38,4,"4d4144")
	box(466,194,44,3,"f1cc92")
	cut(640,197,27,18,"433238",2)
	box(643,200,20,8,"426068")
	box(646,202,13,3,"95c7aa")
	box(635,213,36,4,"65433a")
	glow(576,210,94,55,"ffb45270")
	glow(576,257,129,43,"ffc55932")

func _awning() -> void:
	box(436,130,280,38,DARK)
	for j in 14:
		var x := 436+j*20
		box(x,133,20,32,"c94236" if j%2 else "f3bc69")
		box(x,137,17,24,"e75939" if j%2 else "ffdc88")
		box(x,141,17,4,"f4794b" if j%2 else "ffebae")
		cut(x,160,20,16,"702f37",4)
		cut(x,158,20,15,"bd3d30" if j%2 else "dc8e48",4)
		box(x,158,20,6,"ed6540" if j%2 else "ffce78")
		box(x+4,169,12,2,"e16840" if j%2 else "f1b85d")
	box(437,130,278,3,"a7654c")

func _front() -> void:
	box(448,222,256,30,"392332")
	box(452,225,248,23,"844733")
	for x in [459,643]:
		for j in 5:box(x+j*10,226,7,21,"64343a")
	cut(502,223,148,25,"492734",4)
	box(450,222,252,3,"f5ab58")
	box(454,247,244,2,"a95939")
