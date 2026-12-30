extends "res://assets/maps/pixels.gd"

func _draw() -> void:
	match name:
		"Windows": _windows()
		"Partition": _partition()
		"Frost": _frost()
		"Tracks": _tracks()
		"Desk": _desk()
		"Phone": _phone()
		"Monitor": _monitor()
		"Tray": _tray()

func _windows() -> void:
	box(0,0,384,216,"262436")
	box(0,0,384,61,"7492a0")
	box(0,20,384,30,"94a9a9")
	box(0,31,384,18,"c2b7aa")
	for i in 23:
		var x := i*18-4
		var y := 19+(i*13)%21
		box(x,y,16,35,"6a7889")
		box(x+2,y-3,6,3,"6a7889")
		box(x,y,3,32,"87959c")
		for j in 3:box(x+6,y+3+j*4,8,1,"515e72")
		if i%3==0:box(x+6,y+7,3,1,"e2b585")
	# The viaduct and train are seen only in narrow gaps between blinds.
	for i in 4:
		var x := 90+i*49
		cut(x,28,47,9,"495468",2)
		box(x+3,28,41,1,"97929a")
		for j in 6:box(x+5+j*6,31,4,2,"b6ad9f")
	box(0,37,384,4,"414659")
	box(0,36,384,1,"aba09d")
	for x in [9,103,197,291,381]:
		box(x-2,0,6,59,"303446")
		box(x-1,1,1,49,"726472")
	for y in [9,14,19,24]:
		box(0,y,384,3,"3d4356")
		box(0,y,384,1,"68687a")
	box(0,42,384,4,"292838")
	for x in [26,125,229,333]:
		cut(x,40,42,18,"38394c",2)
		box(x+2,41,37,1,"776572")
		box(x+3,43,36,12,"242d40")
		for j in 5:box(x+6+j*6,45,3,1,"e3ae79" if j==2 else "5e9e9c")
	pipe(0,3,384,6)

func _partition() -> void:
	box(0,52,384,55,"34344a")
	box(0,101,384,5,"191b2a")
	for x in [-23,76,175,274,373]:
		box(x,49,98,47,"2d4352")
		box(x,50,97,2,"636478")
		box(x,53,97,2,"243242")
		for j in range(4,96,5):box(x+j,55,1,35,"3d556052")
		box(x,49,4,52,"212535")
		box(x+1,50,1,46,"736675")
		box(x+4,91,93,3,"222436")
	# Warm task lights clipped to the partition rail.
	for x in [8,286]:
		box(x,34,4,40,DARK)
		box(x+1,35,1,38,"85717a")
		cut(x-3,32,68,6,"202030",2)
		box(x,33,61,1,"917575")
		box(x+2,37,57,2,"f6bb7a")
		box(x+5,38,50,1,"ffedb4")
		glow(x+30,40,67,29,"fba7554a")
	# Line keys, with several unreturned calls.
	for i in 2:
		var x := 50+i*59
		cut(x,41,56,8,DARK)
		box(x+1,42,54,1,"746474")
		for j in 8:
			var ink := "f2a365" if (i+j*3)%5<3 else "49606a"
			box(x+4+j*6,44,4,2,ink)
			if ink=="f2a365":glow(x+6+j*6,45,6,5,"ee83463a")

func _frost() -> void:
	for x in [110,199]:
		box(x,21,89,62,"222739")
		box(x+2,23,85,58,"617989")
		box(x+2,24,85,14,"91a4a8")
		box(x+2,39,85,9,"7c939e")
		for j in range(3,85,4):
			box(x+j,24,1,56,"c1daca39")
			box(x+j+2,24,1,54,"3b476434")
		box(x+1,22,1,59,"85828b")
		box(x+3,23,83,1,"cadac9")
	cut(194,28,16,8,"222434",2)
	box(196,30,12,4,"473143")
	box(199,30,6,4,"ec7457")
	box(200,30,4,1,"ffcb8c")
	glow(202,32,16,11,"fd5f4145")

func _tracks() -> void:
	box(0,106,384,110,"484052")
	for y in [108,122,145,179]:
		box(0,y,384,1,"302f43")
		box(0,y+1,384,1,"5a4e5c")
	for j in 24:box(50+12*j,110+j%9,6,1,"66566666")
	for y in [126,130]:
		box(122,y,82,1,"2d2b3e")
		box(125,y+1,73,1,"77616a")
		for x in [131,150,173,187]:box(x,y+1,4,1,"574958")
		box(118,y+1,7,1,"363047")
		box(197,y-1,9,1,"343048")
	# A second row continues below the dialogue margin.
	for i in 7:
		var x := 6+i*60
		box(x,146,2,32,"363244")
		box(x+2,146,1,32,"5a4e5c")
	for x in [0,210]:
		box(x,137,164,8,"27243465")
		box(x+3,145,144,3,"27243445")
	for x in [33,273]:
		cut(x,157,69,48,"1f1d2e",7)
		cut(x+2,159,65,43,"533948",6)
		box(x+7,159,55,2,"805455")
		cut(x+8,165,53,27,"483142",4)
		box(x+9,168,50,1,"362838")
	box(0,183,384,33,"211e2f")
	box(0,185,384,2,"715254")
	box(0,187,384,9,"513844")
	for x in [1,196,359]:
		box(x,181,6,35,DARK)
		box(x+1,181,1,35,"75606c")

func _desk() -> void:
	# The return has a cantilevered lip. Both casters clear the support at 207.
	for x in [8,109,207,360]:
		box(x,94,10,41,DARK)
		box(x+1,94,3,37,"674e55")
		cut(x-4,132,18,4,DARK)
	box(0,88,122,24,"2d2535")
	box(0,95,120,14,"58404a")
	box(5,99,109,1,"956456")
	box(9,102,103,6,"362c40")
	for i in 9:box(12+i*11,104,8,1,"92706a")
	cut(-4,90,131,10,DARK,2)
	box(0,88,124,7,"996456")
	box(0,93,125,2,"d29469")
	box(0,95,124,2,"65404b")
	box(223,86,161,62,"302434")
	box(221,87,163,24,"72454a")
	cut(178,82,210,7,DARK)
	box(179,83,205,2,"db9765")
	box(179,85,205,2,"8b5451")
	box(234,80,150,3,"a76f59")
	box(232,83,44,1,"ffce88")
	cut(199,98,191,47,DARK,3)
	box(201,99,183,33,"965b4c")
	box(202,100,182,3,"bf8058")
	box(202,103,182,25,"af714e")
	for i in 21:box(203+(i*47)%162,104+(i*9)%23,5+i%11,1,"81424b78")
	box(202,129,182,2,"e2a068")
	box(201,132,183,4,"723e42")
	box(201,138,183,2,"502938")
	# Worn blotter and a pen on the near edge.
	cut(205,101,117,27,"663f42",2)
	cut(206,102,115,25,"3b474e",2)
	box(208,103,109,1,"5b6663")
	cut(281,126,36,3,"472e39")
	box(284,125,32,2,"252538")
	box(306,125,2,2,"f0b574")
	box(282,126,3,1,"ffe3a4")
	glow(332,87,74,57,"ffc36722")

func _phone() -> void:
	# A spare headset and a coiled lead, clear of the handset below.
	box(20,50,4,39,"221e30")
	box(21,51,1,32,"ba8c74")
	cut(12,86,20,4,"2d2433")
	cut(6,44,32,24,DARK,5)
	cut(9,47,26,21,"564855",4)
	cut(11,50,22,21,"374655",4)
	box(11,45,21,1,"d09a72")
	box(13,48,17,1,"856571")
	box(19,50,6,3,"342b3c")
	box(20,51,4,1,"d69263")
	box(21,53,2,20,"1d2431")
	box(21,53,1,19,"835e58")
	for x in [5,30]:
		cut(x,58,10,14,DARK,2)
		box(x+2,60,5,9,"685464")
		box(x+2,61,1,6,"b58472")
		box(x+4,63,2,4,"493345")
		box(x+3,58,4,1,"bc8a7d")
	for j in 8:
		box(38+j*2,68+j,3,1,DARK)
	cut(50,73,5,4,"251d2c")
	for j in 7:
		box(8,72+j*3,5,2,"231c2b")
		box(9,72+j*3,3,1,"86636a")
	cut(17,74,40,19,DARK,2)
	cut(19,75,36,16,"79606a")
	box(20,76,34,2,"ba896e")
	cut(20,72,34,6,"262332",2)
	box(23,73,28,1,"735760")
	for x in [19,46]:cut(x,74,9,7,"312638",2)
	for j in 3:
		for i in 4:box(29+i*4,81+j*3,3,2,"d3a885")
		box(47,81+j*3,5,2,"fc9653" if j!=1 else "383345")
	for j in 3:
		var x := 31+j*19
		box(x,111,2,10-j*2,"211f31")
		box(x+2,121-j*2,9,2,"211f31")
		box(x+11,111,2,10-j*2,"211f31")
		box(x+2,121-j*2,5,1,"694d53")

func _monitor() -> void:
	box(87,79,14,12,"201d2b")
	box(89,81,3,8,"856261")
	cut(73,89,43,4,"281f2b")
	box(74,89,40,1,"97736b")
	cut(57,51,74,37,"131924",2)
	cut(58,52,72,34,"51495a")
	box(59,52,68,1,"a78678")
	box(60,54,68,30,"192735")
	box(61,55,66,28,"1b3643")
	box(61,55,66,1,"295063")
	box(119,85,4,1,"ace3bd")
	for j in 4:box(62+j*3,85,2,1,"292838")
	cut(62,91,60,6,"33293a")
	for i in 13:box(64+i*4,92,3,2,"ae8980")

func _tray() -> void:
	# Open slats and dividers. No identity labels on drawers or reflected text.
	for j in 4:
		var x := 340+j*10
		var y := 51+j%3*3
		box(x,y,10,32,DARK)
		box(x+1,y+1,8,29,["895462","556574","894a4b","605675"][j])
		box(x+2,y+3,6,2,"c69b79")
		cut(x+3,y+17,4,5,DARK)
	for i in 3:
		var y := 79-i*9
		cut(292,y-9,42,12,"322638")
		box(294,y-8,38,7,"231f31")
		box(296,y-4,32-i*5,4,"b79479")
		box(296,y-5,30-i*5,1,"f2d799")
		box(291,y,44,2,"966661")
		box(291,y,44,1,"e3a075")
	cut(343,101,24,24,"573641",3)
	cut(359,105,14,12,"422736",3)
	cut(361,107,9,8,"a6664f",2)
	cut(341,101,22,21,"ede1b3",3)
	box(342,105,3,14,"b88468")
	box(360,106,3,12,"c7926d")
	box(342,113,21,2,"42747b")
	cut(342,100,20,6,"ffc780",2)
	cut(344,101,16,4,"623938")
	box(346,102,8,1,"ae6751")
