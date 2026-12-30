extends "res://assets/maps/pixels.gd"

# All marks are local to the furniture. The HUD owns the text, choices
# and close reading. Nothing here reads a contact, address or message.
func _draw() -> void:
	var s = get_parent()
	match name:
		"Night":_night(s)
		"Traffic":_traffic(s)
		"Terminal":_terminal(s.page=="dream")
		"Display":_display(s.display)
		"Recorder":_recorder(s.recording,s.elapsed)
		"Glass":_glass()
		"Meter":_meter(s.meter)
		"FarPalm":_print(-1,"76c2d46c","bfebe897")
		"NearPalm":_print(1,"f7b07253","ffe2a777")
		"Alarm":_alarm(s.elapsed)

func _night(s) -> void:
	var dark: bool = s.page=="dream"
	var late: bool = s.page in ["record","tape"]
	# Pools of light pick up the original lamp shades, photo and radio.
	glow(29,91,67,63,"ff8d3820" if late or dark else "ff984e41")
	glow(190,107,99,67,"539cbb25" if late else "5778ab1c")
	for x in [107,272]:
		box(x-3,52,7,1,"9b675c" if late or dark else "e8bc83")
	# The lower strip is visible through the two horizontal mullions.
	for span in [[127,33],[163,61],[227,33]]:
		var x: int = span[0]
		var w: int = span[1]
		box(x,106,w,14,"172237cf")
		box(x,116,w,2,"34445b")
		box(x,118,w,1,"11192c")
		for j in range(3,w-2,14):
			box(x+j,110,2,1,"bf9268")
			box(x+j-1,117,4,1,"897169")
	if dark:
		box(0,21,384,170,"17163147")
		return
	glow(270,105,56,46,"ffa7504e" if not late else "ed8c3829")
	glow(322,93,52,44,"58cbbc30" if not late else "6aa7cb30")
	box(271,81,1,37,"cf8c5f")
	for i in 4:
		box(270+i,118-i*7,1,2,"f5ba7b")
	# Worn book spines and a loose cable dropping behind the desk.
	for i in [0,1]:
		box(288,50+i*22,69,2,"1b182b6a")
	for i in 8:box(324+i*3,129+mini(i,7-i)*2,3,2,"272036")
	box(302,128,2,16,"161729")
	box(304,140,19,2,"171626")
	if late:
		box(123,40,140,61,"192b4d42")
		for i in 16:
			box(198-i,40+i*3,2,3,"85bddd20")
			box(204-i,40+i*3,5,3,"85bddd0c")

func _traffic(s) -> void:
	# Draw through the gaps only. Out-of-frame lamp columns get clipped.
	var stopped: bool = s.traffic=="stop"
	var t: float = clampf(s.elapsed/s.STOP,0,1)
	var head := roundi(lerpf(118,189,1.0-(1.0-t)*(1.0-t))) if stopped else roundi(271-s.elapsed*94)
	for x in range(127,260):
		if x in [160,161,162,224,225,226]:continue
		var d := head-x if stopped else x-head
		if d<0 or d>=74:continue
		box(x,108,1,9,"171e30")
		box(x,107,1,1,"797884")
		box(x,114,1,1,"b7755b")
		if d>3 and d%12<9:
			box(x,109,1,4,"91a6a7" if d%24<10 else "dfae79")
			box(x,109,1,1,"f1d091")
		if d<4:
			box(x,112,1,3,"ffda8b")
			box(x,117,1,1,"f8ae65")
		if d>=16 and d<=23:
			box(x,109,1,7,"342d41" if d in [16,19,20,23] else "af785b")
			if s.lamp>0:box(x,107,1,2,"ffeb99")
	if stopped and t>=0.96:
		glow(head,113,17,11,"ffc66269")
		if s.lamp>0:
			glow(head-19,111,21,17,"ffad639e")
			box(166,126,14,1,"ffc485")

func _terminal(asleep: bool) -> void:
	# Same case footprint as the daily computer, with a pull-out work surface.
	cut(296,78,51,37,DARK,3)
	cut(298,80,47,33,"796973" if not asleep else "4a404f",2)
	box(300,80,40,1,"b38977" if not asleep else "72606b")
	cut(300,82,39,28,"212030",2)
	box(302,84,35,24,"182536" if not asleep else "141525")
	box(303,85,33,1,"2d3444")
	for y in [86,96,101]:box(341,y,2,3,"392c3a")
	for j in 6:box(326+j*2,111,1,2,"38293d")
	box(307,115,25,4,"292335")
	box(291,118,37,3,"805c54")
	box(333,118,6,3,"9c7464")
	if asleep:return
	box(341,86,2,3,"ffd18b")
	box(344,91,1,15,"59454f")
	# Folding brace and matte keys under the character's actual hand.
	for i in 11:box(258+i*2,126+i,4,2,"62404a")
	cut(227,120,63,7,"201c30",2)
	box(228,120,61,2,"b6805d")
	box(232,122,50,2,"704349")
	box(239,121,17,1,"ffd58c")
	for i in 9:
		box(232+i*4,118,3,2,"a4968a")
		box(232+i*4,118,3,1,"efbb7c")
	glow(241,119,24,14,"ffb25f52")
	cut(263,111,9,9,"402b39",2)
	box(264,112,7,7,"b76f51")
	cut(270,113,5,5,"dc9267")
	box(270,114,3,3,"55394a")
	box(264,111,7,2,"ffd195")
	box(265,112,5,1,"603746")

func _display(mode: String) -> void:
	if mode=="dim":
		box(305,104,4,1,"9cbdac")
		return
	if mode in ["reply","letter"]:
		var ink := "dba978" if mode=="letter" else "72b9b5"
		box(305,88,3,3,ink)
		box(310,89,14,1,ink)
		for i in 3:box(305,94+i*3,[27,23,15][i],1,"79a3ab")
		box(320,104,13,1,"b48461")
		return
	if mode=="reason":
		for i in 3:box(305,88+i*4,24-i*5,1,"8bbaba")
		box(305,102,29,3,"355065")
		box(313,102,1,3,"ffca8f")
		return
	# Enlarged local viewer under the inspection panel. Only the second
	# inspection exposes the row of matching cells and two pinholes.
	cut(250,101,62,28,"171724",2)
	cut(252,102,58,25,"425260",2)
	box(253,103,56,22,"142836")
	box(256,126,48,1,"a46d55")
	for k in 3:
		var x := 255+k*18
		var y: int = 105 if mode=="aligned" else 105+[2,-1,1][k]
		cut(x,y,16,18,"dfb480" if k==2 else "cabda2")
		box(x+2,y+2,10,1,"836153")
		box(x+2,y+4,7,1,"947565")
		box(x+2,y+7,12,1,"a2866b")
		if mode=="aligned":
			box(x+3,115,9,7,"865f4f")
			box(x+4,116,7,5,"b78865")
			if k<2:
				box(x+6,117,3,3,"fff2b0")
				box(x+7,118,1,1,"ffffff")
				glow(x+7,118,7,6,"ffed939a")
		else:
			box(x+3,y+12,9,2,"926551")
	box(306,89,23,1,"8db6bb")
	box(306,93,18,1,"527e88")

func _recorder(mode: String,t: float) -> void:
	# A steady square is a stopped, locally retained take.
	var stopped := mode=="local"
	var lit := stopped or fmod(t,1.2)<0.88
	cut(249,108,43,12,"1c1c2e",2)
	box(251,109,39,9,"473344")
	box(252,110,37,7,"201c2c")
	if stopped:
		box(254,112,4,4,"efc17c")
	else:
		cut(253,111,6,6,"ff8354" if lit else "ad4939")
		if lit:glow(256,114,12,10,"ef74336d")
	var peaks: Array = {"start":[],"clear":[],"first":[1,2,1,2,3,1,1,2,2],"second":[2,1,3,2,1,1,2,3,1,2,1,1],"local":[2,1,3,2,1,1,2,3,1,2,1,1]}[mode]
	box(261,114,26,1,"534554")
	for i in peaks.size():
		var h: int = peaks[i]
		box(262+i*2,114-h,1,h*2,"e9b577" if stopped else "7ec0b8")

func _glass() -> void:
	# Reflections bend at the two overlapping edges of the closed panes.
	box(35,31,136,99,"27395480")
	box(39,35,129,90,"32496345")
	for j in 12:
		box(40,41+j*7,124,7,Color("59727925").lerp(Color("25365342"),j/11.0).to_html())
	for x in [32,161]:
		cut(x,28,11,108,"171b2a",2)
		box(x+2,31,6,100,"485368")
		box(x+2,31,1,99,"948682")
		box(x+5,34,2,96,"303443")
		for y in [46,117]:
			box(x+1,y,9,8,"272637")
			box(x+3,y+2,3,2,"ac8970")
	for x in [46,59,116,124]:
		for j in 34:
			var u: int = x+13-floori(j*0.62)
			if u>42:box(u,43+j*2,4 if x==59 else 2,2,"a9d8df24")
	for x in [98,102]:
		box(x,40,3,90,"202438")
		box(x,41,1,89,"92b4b8")
	for x in [65,135]:
		cut(x,71,7,35,"132038",2)
		box(x+1,75,4,26,"5f747e")
		box(x+2,76,1,23,"b4bdac")
		for y in [73,101]:box(x+1,y,5,2,"ac846b")
	for y in [32,129]:
		box(32,y,139,6,"191e2d")
		box(36,y+1,131,2,"66717b")
		box(39,y+3,128,1,"373546")
	glow(98,92,34,42,"92d5d736")
	box(43,128,118,1,"7a979d")
	for i in 9:box(43+i*13,125-i%3,6,1,"8ca8b932")

func _meter(count: int) -> void:
	cut(61,27,76,16,"171c2d",3)
	box(63,29,72,12,"5e5054")
	box(65,30,68,9,"251f30")
	for i in 8:
		box(68+i*8,32,6,5,"ffc17c" if i<count else "64484a")
		if i<count:box(68+i*8,32,6,1,"fff5bb")
	glow(65+count*8,34,22,11,"ffa15058")

func _print(facing: int,base: String,rim: String) -> void:
	# Both pressure marks share the same local wrist origin.
	glow(0,-3,13,17,"ffe2af32" if facing==1 else "9fd7ff42")
	cut(-3,-6,7,7,base,2)
	for i in 4:
		var x := facing*(i*2-3)
		var y: int = [-9,-12,-13,-11][i]
		box(x,y,1,-y-4,base)
		box(x,y,1,2,rim)
	for i in 3:box(facing*(3+i),-2-i,1,2,base)
	box(facing*5,-5,1,2,rim)
	box(-2,0,5,1,rim)

func _alarm(t: float) -> void:
	# First glint on the bedside radio, then the wall is bare.
	if t>=0.86:return
	var strength := 1.0-t/0.86
	glow(148,114,24,21,Color(1.0,0.69,0.36,strength*0.72).to_html())
	box(146,112,9,2,"fff5ae")
