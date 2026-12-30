extends "res://assets/maps/pixels.gd"

# Keep the clerk and all three layers of her booth on the same camera offset.
const LANDING_SHIFT := -18

func _draw() -> void:
	var close: bool = get_parent().shot=="landing"
	match name:
		"Lobby": _lobby(close)
		"Window": _window(LANDING_SHIFT if close else 0)
		"Glass": _glass(LANDING_SHIFT if close else 0)
		"Board": _board(LANDING_SHIFT if close else 0)
		"Stairs": _stairs(close)
		"Slide": _slide(close)
		"Scanner": _scanner(close)
		"Pad": _pad(close)
		"Auditorium": _hall()
		"Seats": _seats()
		"Lights": _lights()
		"Bridge": _bridge()
		"Rail": _rail()
		"Belt": _belt()
		"Bay": _bay()
		"Fork": _fork()
		"Socks","Cup": _billboard(name=="Socks")
		"Strip1","Strip2","Strip3": _strip(str(name).to_int()-1)

func _lobby(close: bool) -> void:
	box(0,0,384,216,"262538")
	for y in range(22,103,4):
		box(0,y,384,4,Color("484156").lerp(Color("293147"),y/103.0).to_html(false))
	# A glazed return passage bends behind the open concourse.
	var x := 49 if close else 99
	for i in 6:
		var a := x+i*23
		cut(a,32,22,56,"212134",3)
		box(a+2,35,18,49,"506379")
		box(a+2,50,18,22,"897985")
		box(a+2,62,18,15,"c28d79")
		var h := 13+(i*7)%16
		box(a+2,84-h,18,h,"454459")
		box(a+7,78-h,4,8,"454459")
		box(a+10,71-h,1,8,"454459")
		for j in 3:
			box(a+4,83-h+j*5,7,2,"b88c74")
			box(a+13,83-h+j*5,4,2,"717987")
		box(a+2,73,18,2,"353349")
		box(a+1,36,1,48,"b38b79")
		box(a+2,46,18,1,"313448")
	box(x-2,85,145,4,"201f32")
	box(x-2,85,145,1,"ca8760")
	for i in 13:box(x+i*11,89,8,10,"423b50")
	for a in [x-8,x+134]:
		box(a,25,12,78,"2b2437")
		box(a+2,31,8,68,"744551")
		box(a+4,33,2,64,"ac6b5d")
		box(a-2,92,16,9,"433041")
		box(a-2,92,16,1,"cf8856")
	box(0,0,384,25,"302538")
	box(0,21,384,2,"b96b4c")
	box(0,25,384,4,"734050")
	box(0,29,384,2,"271f33")
	for a in range(x,244,11):
		box(a,25,4,2,"ffcc74")
		glow(a+2,26,10,8,"ffac4433")
	# Both the short crossing and the way round the rail are open.
	box(0,100,384,116,"594454")
	for y in [101,106,114,126,143,166,197]:
		box(0,y,384,1,"362d43")
		box(0,y+1,384,1,"946458")
	for j in range(-8,9):
		for y in range(101,216,2):
			box(183+j*(22+(y-100)*0.42),y,1+abs(j)*0.4,2,"382e425e")
	for i in 7:
		for j in 4:
			box(x+i*20+j*2,102+j*3,12-j*2,1,"e6a06644")
	for i in 4:
		# Curved brass inlay, following the back of the ticket queue.
		var radius := 39+i*2
		for y in range(0,radius):
			var dx := roundi(sqrt(radius*radius-y*y))
			box(x+80+dx,104+y*0.42,4,1,"ca8b59" if i==1 else "463243")
		box(x-43,104+radius*0.42,126,1,"ca8b59" if i==1 else "463243")
	for a in [x+21,x+85]:
		cut(a-5,106,13,3,"221f31")
		box(a,80,3,27,"2b2539")
		box(a+1,80,1,25,"db9760")
		cut(a-1,78,5,5,"e6ad6c")
	for j in 62:
		var h := roundi(sin(j*PI/62)*7)
		box(x+24+j,83+h,1,3,"6b323f")
		box(x+24+j,83+h,1,1,"b25346")
	for j in 14:
		cut(j*31-9,172,13,7,"744952",3)
		box(j*31-4,174,3,3,"ae765b")
	glow(x+96,79,95,65,"f9ac5624")

func _window(x: int) -> void:
	box(x,18,90,109,"241c31")
	box(x+2,24,86,99,"6e3a46")
	for a in [x+3,x+79]:
		box(a,28,7,95,"af6149")
		box(a+1,29,2,92,"df965c")
		box(a+5,29,1,93,"763f45")
	cut(x-3,19,94,18,"391e33",3)
	cut(x-2,21,92,14,"c66943",3)
	cut(x,23,88,10,"75343c",2)
	for i in 11:
		cut(x+3+i*8,26,4,4,"ffe39c")
		glow(x+5+i*8,28,10,9,"ffaf4966")
	box(x+12,37,67,48,"2c2032")
	box(x+14,40,63,41,"284154")
	box(x+16,42,59,3,"b5967c")
	for j in 3:
		box(x+19,52+j*8,21,5,"292b40")
		for k in 4:box(x+21+k*4,53+j*8,3,3,"ad8069")
	box(x+44,44,1,35,"6c6062")
	box(x+48,51,25,28,"293448")
	box(x+49,53,3,23,"565166")
	cut(x+54,71,16,8,"171c2d")
	box(x+56,72,12,2,"ce7451")
	box(x+59,76,7,1,"ffe2a4")
	box(x+9,82,73,11,"553040")
	box(x+9,83,73,2,"d28954")
	cut(x+27,86,36,6,"201627",2)
	box(x+31,89,28,1,"ffce86")
	cut(x+4,93,84,7,"2a1c30")
	box(x+5,94,82,2,"eea35f")
	box(x+6,96,80,2,"954948")
	for j in 14:
		box(x+11+j*5,101,3,18,"4b2e40")
		box(x+11+j*5,101,1,17,"a05245")
	box(x+3,119,83,3,"d18754")
	box(x+2,122,86,4,"342334")
	glow(x+44,90,44,19,"ffb15a40")

func _glass(x: int) -> void:
	box(x+14,40,63,41,"5596a232")
	# The return rail appears in the glass at a shallower angle.
	for i in 30:
		box(x+16+i*2,65+roundi(sin(i*0.1)*4),2,1,"b0807566")
	for i in 3:
		box(x+19+i*26,65+3*(i%2),1,12,"a182835e")
	for i in 34:
		box(x+29-floori(i*0.43),41+i,4,1,"d1e7d71e")
		box(x+34-floori(i*0.43),41+i,1,1,"b6eef642")
		box(x+71-floori(i*0.43),41+i,6,1,"89c5c820")
	box(x+14,40,1,41,"c1d9c8")
	box(x+16,41,59,1,"c4ccc3")

func _board(x: int) -> void:
	var t: float = clampf(get_parent().elapsed/0.3,0,1)
	var h := maxi(1,roundi(absf(t*2-1)*6))
	box(x+62,36,1,12,DARK)
	box(x+73,36,1,12,DARK)
	cut(x+56,48-h,24,h*2,"241d31")
	box(x+57,49-h,22,h*2-1,"a04038" if t>=0.5 else "317975")
	if h>3:
		box(x+60,47,16,2,"ffc36b")
		box(x+60,50,9,1,"ffe8a6")

func _stairs(close: bool) -> void:
	var top := 292 if close else 253
	box(top-16,32,159,69,"28283d")
	box(top-11,21,81,28,"30263a")
	box(top-4,24,62,20,"987163")
	box(top-2,25,58,19,"2b2537")
	for j in 2:
		var a := top+j*28
		box(a,27,25,17,"545766")
		box(a+3,28,19,8,"ffca7c")
		box(a+4,29,17,5,"d2895e")
		box(a+6,37,15,1,"d59c74")
		box(a+10,40,6,1,"181f31")
	glow(top+26,34,54,26,"ffb55938")
	box(top-15,44,103,7,"16192a")
	box(top-14,44,102,2,"e49a62")
	for j in 13:
		var x := top+32+j*3
		var y := 46+j*5
		box(x,y,79,6,"1a1a2b")
		box(x+2,y,75,4,"605164")
		box(x+2,y,75,1,"ac8a7a")
		box(x+5,y+1,5,1,"ffca69")
		box(x+64,y+1,4,1,"ffca69")
		if j%3==1:
			box(x-2,y-16,3,18,"27273c")
			box(x-1,y-16,1,17,"b78164")
	for j in 66:
		var x := top+30+floori(j*0.6)
		box(x,29+j,5,1,"221e32")
		box(x+1,29+j,2,1,"dc8b5b")
	box(top+67,94,5,19,"362636")
	cut(top+66,92,7,5,"ffbc6c")

func _slide(close: bool) -> void:
	var start := 144 if close else 164
	var end := 300 if close else 265
	var width := 23 if close else 16
	for x in range(start,end):
		var t := float(x-start)/(end-start)
		var y := 105-roundi(61*smoothstep(0.09,0.96,t))
		if (x-start)%37==11:
			box(x,y,7,112-y,"1e2031")
			box(x+1,y,2,111-y,"83545a")
			cut(x-3,110,14,4,"251e31")
		box(x,y-7,1,width+12,"211f32")
		box(x,y-5,1,width+7,"44747d")
		box(x,y-5,1,2,"abd2ba")
		box(x,y-2,1,3,"315166")
		box(x,y+1,1,width-5,"91544f")
		box(x,y+2,1,width-9,"d18558")
		box(x,y+2,1,2,"ffc16d")
		if x%27==0:box(x,y+4,1,width-10,"a76754")
		if x%53<24:box(x,y+5,1,1,"f3aa67")
		if close and x%37<28:box(x,y+9,1,2,"ac5e52")
		box(x,y+width-6,1,2,"82b7a6")
		box(x,y+width-4,1,3,"376171")
		if x%14==3:box(x,y+width-3,1,1,"e9cd91")
	cut(start-4,99,7,width+8,DARK,2)
	box(start-3,101,4,width+4,"639699")
	box(start-2,103,2,width,"9dc6aa")
	for j in 2:
		var x := end-10+j*18
		box(x,32,3,18,"201b30")
		box(x+1,33,1,16,"72a2a0")
		cut(x-1,31,5,4,"da9a62")
	box(end-9,31,20,2,"c27853")

func _scanner(close: bool) -> void:
	var x := 295 if close else 260
	var count: int = get_parent().uses
	box(x,35,4,20,DARK)
	cut(x-7,28,18,11,"201a2d",2)
	box(x-5,29,14,1,"cf8b6a")
	cut(266,86,6,31,"221e2e")
	cut(257,82,25,16,"241e30",2)
	cut(258,83,23,14,"995248",2)
	cut(259,84,21,12,"442639",2)
	box(268,98,2,16,"a66953")
	cut(260,114,18,4,"2d2435")
	for i in 2:
		var ink := "ff883c" if i<count else "634451"
		cut(x-4+i*7,32,5,5,ink)
		cut(261+i*10,86,7,8,ink,2)
		if i<count:
			cut(262+i*10,87,5,6,"ffcb71")
			cut(263+i*10,88,3,4,"6f343a")
			glow(264+i*10,90,12,11,"ff672557")

func _pad(close: bool) -> void:
	var x := 80 if close else 108
	var w := 108 if close else 83
	cut(x-3,116,w+7,20,"211f31",4)
	cut(x,115,w,18,"81373e",3)
	cut(x+2,115,w-4,15,"c26343",3)
	cut(x+4,116,w-8,12,"963d39",2)
	for j in range(7,w-7,5):
		box(x+j,117,3,1,"f9b463")
		box(x+j,120,1,5,"783035")
		box(x+j+1,120,1,5,"b65441")
		box(x+j,127,3,1,"70383b")
	for a in [x+6,x+w-12]:box(a,120,5,5,"813942")
	box(x+8,131,w-16,1,"68323b")

func _hall() -> void:
	box(0,0,384,216,"161728")
	for x in range(0,384,13):
		box(x,0,12,90,"38253f")
		box(x+1,0,4,90,"4d2d48")
		box(x+7,0,3,90,"291e38")
	for y in [25,31,66]:
		box(0,y,384,3,"1c1c32")
		box(0,y,384,1,"764455")
	for x in [26,134,242,350]:
		box(x-6,32,14,36,"242038")
		box(x-4,32,10,31,"593646")
		for j in 3:box(x-3+j*3,36,2,21,"352636")
		cut(x-9,43,20,5,"7e4c48")
	box(0,85,384,131,"241e32")
	for j in 9:
		var y := 80+j*13
		box(74-j*7,y,51+j*7,5,"362941")
		box(74-j*7,y,51+j*7,1,"644053")
		cut(79-j*7,y+2,6,2,"f3a051")
		cut(116,y+2,6,2,"f3a051")
	glow(8,55,235,105,"81bddc47")

func _seat(x: int,y: int,w: int,h: int) -> void:
	cut(x,y,w,h,"171829",4)
	cut(x+2,y+2,w-4,h-4,"652940",4)
	cut(x+4,y+3,w-8,h-9,"913d4d",3)
	box(x+7,y+3,w-14,1,"ce635a")
	for a in [x+6,x+w-9]:
		box(a,y+9,2,h-19,"63243c")
		box(a+2,y+10,1,h-21,"af514d")
	box(x+3,y+h-7,w-6,4,"432538")
	cut(x+1,y+h-8,6,7,"242339")
	box(x+2,y+h-7,4,1,"bd7253")

func _seats() -> void:
	for i in 12:
		if i not in [2,3]:_seat(i*34-17,56,34,33)
	for i in 11:
		if i not in [2,3,4]:_seat(36*i-9,66,36,39)
	for x in [-14,25,154,191,228,265,302,339,376]:
		_seat(x,67,37,44)
		cut(x+1,104,36,7,"331f31")
		box(x+2,104,33,2,"bb4f4e")
		box(x+8,111,6,10,"18182b")
	# An open end seat, with the shared armrest well below shoulder height.
	for x in [154,190,226]:
		cut(x-2,96,7,16,"211e2d")
		box(x-1,96,5,2,"d88262")
	box(159,104,26,1,"843340")
	box(165,105,15,1,"e37457")
	for i in 29:
		box(154+i,76+floori(i/3.0),1,7,"b5dce441")
	if get_parent().shot=="dark":
		box(0,46,384,89,"18204661")
	glow(80,79,177,53,"8bc7f332")

func _lights() -> void:
	for x in [26,134,242,350]:
		cut(x-6,33,14,14,"cb7446",3)
		cut(x-5,34,12,10,"ffdd87",2)
		for j in 3:box(x-3+j*4,34,1,10,"feb458")
		glow(x,44,51,47,"ff9e4c85")
	box(0,26,384,2,"ffc078")
	glow(178,102,225,114,"ff94532d")

func _bridge() -> void:
	for j in 27:
		box(0,8*j,384,8,Color("414362").lerp(Color("efa473"),minf(1,j/13.0)).to_html(false))
	glow(235,61,151,70,"ffb7784e")
	for i in 20:
		var x := i*20-6
		var y := 34+(i*13)%37
		box(x,y,19,64,"474459")
		box(x+3,y-6,8,6,"474459")
		box(x+1,y,3,61,"796070")
		for j in 6:
			box(x+6,y+3+j*6,8,2,"d59972" if (j+i)%4==0 else "686685")
			box(x+16,y+3+j*6,2,2,"92828a")
	# Distant service viaduct and the lower, through-traffic lane.
	box(0,68,384,11,"302f44")
	box(0,69,384,2,"988087")
	for x in range(0,384,16):
		box(x,73,12,4,"55536b")
		box(x,73,3,2,"efad72")
	box(0,102,384,114,"393446")
	for y in range(104,216,15):
		box(0,y,384,2,"211f31")
		box(0,y+2,384,1,"625564")
		for x in range(y%2*32,384,64):box(x,y+3,1,12,"28263a")
	for i in 19:
		box(i*21,146,14,2,"ab7962")
		box(i*21,149,14,1,"6e5357")
	for y in [161,188]:pipe(0,y,384,7)

func _billboard(socks: bool) -> void:
	for x in [145,179]:pipe(x,48,5,18)
	cut(131,22,66,30,"302839",2)
	box(133,24,62,26,"a67562")
	box(134,25,60,24,"375463" if socks else "934e43")
	for x in [136,189]:
		box(x,27,3,1,"ffc980")
		box(x,46,3,1,"ffc980")
	if socks:
		for x in [150,166]:
			cut(x+4,28,9,16,"f4c383")
			cut(x-2,39,15,7,"f4c383",2)
			box(x+4,30,9,2,"bf604a")
			box(x+4,33,9,1,"bf604a")
			box(x-1,41,3,4,"db7c54")
	else:
		cut(169,35,9,8,"ffcb83",2)
		box(171,37,5,4,"934e43")
		cut(152,34,20,11,"ffe2a3",2)
		box(150,45,26,1,"ffbc77")
		for x in [157,163,169]:
			box(x,28,2,4,"ffc690")
			box(x-1,30,2,3,"ffc690")
	glow(164,36,52,30,"ffb77638")

func _belt() -> void:
	var phase := int(get_parent().elapsed*80)%12
	box(0,104,105,32,DARK)
	box(0,106,102,27,"495162")
	for x in range(phase,102,12):
		box(x,107,1,25,"282b3c")
		box(x+1,107,1,25,"707782")
	for y in [108,131]:box(0,y,103,1,"c18e58")
	box(102,104,4,32,"b58d65")
	# Return drum ends at the same seam as the treads.
	box(0,80,96,26,"313046")
	cut(84,80,22,26,DARK,6)
	cut(0,82,103,21,"525366",5)
	for x in range(phase,87,12):box(x,87,2,14,"3f4258")
	box(0,81,97,2,"dda066")
	box(0,84,97,1,"95655c")
	cut(88,87,12,12,"232338",3)
	cut(91,90,6,6,"bd815a",2)

func _strip(i: int) -> void:
	var x := 65+13*i
	var on: bool = get_parent().shot!="hand" or get_parent().elapsed >= 0.18+i*0.20
	box(x-1,111,7,19,DARK)
	box(x,112,5,17,"ffb336" if on else "79604a")
	if on:
		box(x+1,112,2,17,"ffe48b")
		glow(x+2,120,13,20,"ffac3655")

func _bay() -> void:
	box(106,101,118,33,"76575a")
	for y in [105,117,129]:
		box(106,y,118,2,"503e50")
		box(106,y+2,118,1,"a57663")
		for x in range(113+y%8*4,217,36):box(x,y+3,1,9,"584652")
	box(106,133,118,2,"cc9267")
	box(106,135,118,2,DARK)
	glow(165,115,75,34,"ffae583d")

func _rail() -> void:
	box(104,94,123,4,"2d293d")
	box(104,94,123,1,"a37471")
	for x in [106,161,219]:
		box(x,81,7,27,DARK)
		box(x+1,82,3,25,"826279")
		box(x+1,84,1,19,"db9a74")
		cut(x-3,106,13,3,"272438")
	box(103,78,125,8,"241f33")
	box(103,79,125,3,"b8735e")
	box(103,79,125,1,"f9c684")
	for x in [107,219]:
		box(x,76,6,3,"ffd191")
		glow(x,78,17,14,"ffa15b55")

func _fork() -> void:
	# Loading passage continues at grade under a corrugated canopy.
	box(293,30,91,82,"222236")
	box(298,40,86,58,"313349")
	for x in range(301,384,14):
		box(x,43,3,55,"404459")
		box(x+3,43,1,55,"282939")
	pipe(303,51,81,5)
	for x in [295,369]:
		pipe(x,32,10,81)
		box(x-2,90,14,23,DARK)
		for i in 3:
			box(x,92+i*7,10,3,"d79556")
	box(289,23,95,15,DARK)
	for x in range(291,384,7):
		box(x,24,5,10,"625568")
		box(x,24,1,10,"967370")
	box(289,36,95,1,"d4956b")
	box(322,38,29,3,"a0dad0")
	glow(337,41,52,32,"6ededd4a")
	for x in [307,352]:
		cut(x,81,16,23,"201f31")
		box(x+2,83,12,15,"745052")
		box(x+3,86,10,2,"b17d64")
		box(x+7,83,2,15,"4e3844")
	for y in [115,130]:
		box(300,y,84,2,"191b2b")
		box(300,y+2,84,1,"88818a")
		for x in range(303,384,10):box(x,y,3,1,"bfa58c")
	# Open stair, rising behind the level route.
	for j in range(10,-1,-1):
		var x := 218+j*6
		var y := 120-j*5
		box(x,y,47,7,"2a2538")
		box(x+1,y,45,1,"f3b976")
		box(x+1,y+1,45,2,"98635b")
	for j in 11:
		if j%5==0:pipe(221+j*6,88-j*5,4,31)
		for k in 6:
			box(220+j*6+k,86-j*5-k,1,5,DARK)
			box(220+j*6+k,86-j*5-k,1,2,"df9867")
