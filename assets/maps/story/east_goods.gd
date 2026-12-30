extends "res://assets/maps/pixels.gd"

var arc := 0

func swing(step: int) -> void:
	if arc!=step:
		arc = step
		queue_redraw()

func _draw() -> void:
	match name:
		"Fish": _fish()
		"Lamp": _lamp()
		"Brush": _brush()
		"Rack": _rack()
		"Load": _load()
		"Catch":
			for i in 3:_small_fish(6+i*35,121+i%2*3)
		"Splash": _splash()
		"Horn": _horn()

func _fish() -> void:
	for x in [131,179]:
		box(x,0,2,45,"252034")
		for y in range(20,42,5):box(x-1,y,4,2,"665157")
		cut(x-2,34,6,6,DARK)
		box(x,35,2,2,"eaa262")
	# Forked enamel tail and a little scalloped dorsal comb.
	for i in 15:
		var h := 5+floori(i*0.67)
		var gap := maxi(0,i-8)
		for s in [-1,1]:
			var y := 51-h if s<0 else 51+gap
			box(185+i,y,1,h-gap+1,"1c273a")
			if i<13:box(185+i,y+1,1,h-gap-1,"3f9599" if i%4 else "296379")
	for i in 4:
		var x := 143+7*i
		cut(x,28+i,12,14,"242239",3)
		cut(x+2,30+i,8,10,"e5784c",2)
		box(x+4,31+i,2,5,"ffbd66")
	# Deliberately oversized eye and a broad, very clean set of teeth.
	for i in 36:
		var left: int = [128,124,121,119,117,116,114,113,112,112,111,111,110,110,110,111,111,113][mini(i,35-i)]
		var right: int = [159,165,169,173,176,178,180,182,184,185,186,187,189,190,191,191,192,192][mini(i,35-i)]
		var y := 33+i
		box(left,y,right-left,1,"181c31")
		if i<2 or i>33:continue
		var ink := "28717e" if i<7 else ("46aca6" if i<20 else "93c5aa")
		if i>23:ink = "ffe2a1" if i<31 else "da985f"
		box(left+2,y,right-left-4,1,ink)
	box(125,37,35,1,"80d3bc")
	box(119,40,13,1,"abe1b5")
	for i in 6:
		var x := 144+i*7
		var y := 37+absi(i-2)*2
		for j in range(0,10-i,2):box(x+floori(j*0.5),y+j,4,2,"275974")
		box(x+3,y+1,2,2,"71b9ad")
	for j in 3:
		for i in 5-j:
			var x := 150+7*i+j%2*3
			box(x,50+j*4,4,1,"267684")
			box(x+1,51+j*4,2,1,"80d4b8")
	cut(121,39,15,15,DARK,4)
	cut(123,40,12,12,"fff1b2",3)
	cut(124,43,7,8,"222039",2)
	box(125,44,3,3,"fff5d3")
	box(119,42,4,2,"ed9951")
	box(134,53,5,2,"f79b61")
	for i in 8:
		box(141+mini(i,7-i),46+i*2,2,2,"205269")
		box(143+mini(i,7-i),46+i*2,1,2,"ccdc9f")
	cut(107,52,26,12,"673641",3)
	cut(108,53,24,10,"f47e4c",3)
	cut(109,55,21,6,"44293b",2)
	for i in 4:
		box(111+i*4,55,3,3,"fff9c7")
		box(112+i*4,60,3,1,"ffd492")
	box(111,62,13,1,"ffc87b")
	cut(155,55,14,8,"236479",3)
	box(157,56,10,2,"64b6aa")
	box(161,59,7,1,"92cfaf")

func _lamp() -> void:
	cut(132,60,19,11,"442438",3)
	cut(134,61,15,9,"f58431",2)
	cut(135,62,13,7,"ffd443",2)
	box(137,63,9,4,"fffed3")
	glow(142,65,26,18,"ffaf346e")

func _brush() -> void:
	# The grip pivots at the lip. The bristles sweep across the underside.
	for i in range(-13,35):
		var y := 58+roundi(i*(14.0+arc)/36.0)
		box(113+i,y-1,1,5,"132940")
		box(113+i,y,1,3,"217bec")
		box(113+i,y,1,1,"88e5fa")
	for j in 7:
		var x := 135+j*2
		var y := 58+roundi((x-113)*(14.0+arc)/36.0)
		box(x,y-6,2,6,"2066a8")
		box(x,y-6,1,5,"a8f3ff")
		box(x,y-6,2,1,"deffed")
	cut(98,52-arc/3,7,6,"1c395c",2)
	box(99,54-arc/3,5,2,"56caff")

func _rack() -> void:
	for j in 3:
		var x := 7+22*j
		var y := 57+2*j
		cut(x,y,23,19,DARK)
		box(x+1,y+1,21,16,"815457")
		box(x+3,y+3,17,11,"272334")
		box(x+5,y+4,15,8,"3a3547")
		box(x+1,y+1,21,1,"d48a56")
		box(x+1,y+15,21,1,"ea955b")
		for a in [x+1,x+20]:box(a,y+3,1,10,"c79274")
		box(x+9,y+17,6,2,"4b4657")
		box(x+3,y+18,3,3,"151d30")

func _load() -> void:
	for j in 3:
		var x := 10+22*j
		var y := 54+2*j
		cut(x-1,y+1,19,16,"3e2535")
		box(x,y+2,17,13,"be6042")
		box(x,y+2,17,2,"ed9a56")
		for k in 2:
			_small_fish(x+2-k*2,y+k*4)
		box(x,y+7,17,2,"ffbd63")
		for k in 4:box(x+1+4*k,y+10,2,4,"763744")
		box(x,y+14,17,1,"ed954a")

func _small_fish(x: int,y: int) -> void:
	cut(x,y,11,5,"193645",2)
	box(x+1,y+1,9,3,"69a9b1")
	box(x+1,y+3,8,1,"ffe2a2")
	box(x+2,y+1,2,2,DARK)
	box(x+10,y+1,2,2,"7ec2b4")
	box(x+12,y,2,5,"70c2be")

func _horn() -> void:
	cut(-3,-4,7,13,DARK)
	box(-2,1,4,7,"456c77")
	box(1,4,2,2,"f47b48")
	for i in 13:
		var h := 2+floori(i/3.0)
		box(i-3,-h-1,1,h*2+3,DARK)
		box(i-3,-h,1,h*2+1,"457d82" if i%4==0 else "ffe6af")
	cut(9,-8,5,17,DARK)
	box(10,-7,2,15,"5dbab1")

func _splash() -> void:
	# Unequal plumes spill over the near rim. The fish remain below the lip.
	for j in 87:
		var h := 4+roundi(2*sin(j*0.32)+2*cos(j*0.86))
		box(j,108-h,1,h,"46afa9")
		box(j,108-h,1,2,"bef2df")
	for plume in [[14,-1,12],[21,1,23],[35,-1,8],[51,1,16],[66,1,22],[83,1,11]]:
		var x: int = plume[0]
		var s: int = plume[1]
		var h: int = plume[2]
		for j in h:
			var t := float(j)/h
			var a := x+floori(s*(t*t*8+t*6))
			var w := 2+floori(8*(1.0-t))
			box(a,105-j,w,1,"2f868e")
			box(a,105-j,w-1,1,"63c9c0")
			box(a+(w-2 if s==1 else 0),105-j,2,1,"ddffe5")
		cut(x+15*s,101-h,3,3,"baf3ec")
		box(x+17*s,98-h,1,2,"e9fff0")
	for i in 21:
		var x := 4+(i*37)%90
		var y := 84+i*13%24
		box(x,y,2,2,"a0f5eb")
		box(x,y,1,1,"fffedc")
	for x in [17,31,67,71]:
		box(x,107,3,x%6+4,"54b4b9")
		box(x,107,1,x%6+3,"defde0")
