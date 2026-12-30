extends "res://assets/maps/story/east_goods.gd"

# Looking out, the warm edge of the screen is on the right. Project the
# exterior [213,227) doorway and [227,270) panel at twice their width.
const EDGE := 240
const OPEN := 28
var gaze := "down"

func look(state: String) -> void:
	if gaze==state:return
	gaze = state
	queue_redraw()

func _draw() -> void:
	match name:
		"Cabin":_cabin()
		"Canopy":_canopy()
		"Brush":
			draw_set_transform(Vector2(316,28),0,Vector2(-0.5,0.5))
			_brush()
		"Partition":_screen()
		"Rack":_empty_rack()
		"Seats":
			_bench(-8,91,96)
			_bench(201,98,99)
		"Passengers":_pair()
		"Palm":_kittens()
		"Rail":_rail()

func _cabin() -> void:
	box(0,0,384,216,"191b2d")
	box(0,26,384,91,"4c5a68")
	box(0,36,384,51,"2b3044")
	for x in [-21,42,105,286,349]:
		cut(x,37,60,49,"171c30",3)
		cut(x+2,39,56,43,"736674",2)
		box(x+4,41,52,39,"59667e")
		box(x+4,41,52,19,"ae8b81")
		for i in 5:
			var u: int = x+5+i*10
			var h := 7+(u*13+1000)%12
			box(u,65-h,9,h+13,"52536c")
			box(u+2,68-h,3,2,"bb937e")
		for i in 14:
			box(x+38-i*2,42+i*2,3,2,"c7d5d531")
			box(x+44-i*2,42+i*2,6,2,"c7d5d51c")
		box(x+3,54,54,3,"2b3146")
		box(x+4,55,52,1,"a78474")
		box(x+3,74,54,2,"927574")
		box(x+6,79,48,1,"dda47b")
	for x in [33,98,130,292,346]:
		box(x,32,7,70,"30283b")
		box(x+1,34,4,68,"805a57")
		box(x+1,36,1,65,"d39970")
	box(0,85,384,3,"c39770")
	box(0,88,384,2,"68414a")
	for x in range(0,384,13):box(x,93,11,18,"3c455a")
	box(0,112,384,4,"272639")
	box(0,116,384,100,"483b49")
	for i in 10:
		var y := 116+i*6+i*i
		box(0,y,384,1,"2d283a")
		box(0,y+1,384,1,"60505a")
	for i in range(-6,7):
		for j in 45:
			box(180+i*34+roundi(i*j*0.4),116+j*2,2,2,"2b23384b")
	for j in 32:
		box(133-j,116+j,130+j,1,"dd9d5921")
	for x in [102,130,169,184,268]:
		for j in 3:box(x+j*2,121+j*5,8,1,"ad826453")
	box(0,20,384,15,"352e41")
	box(0,24,384,3,"926354")
	box(0,27,384,1,"e0a378")
	box(0,30,384,3,"201d30")
	for x in [10,112,311]:
		cut(x,24,55,8,"242438",2)
		box(x+4,26,47,3,"ffdf9c")
		glow(x+27,34,46,23,"ffac5944")
	for x in [17,79,119,302,367]:
		box(x+4,31,3,10,"362637")
		cut(x,39,11,10,"201f30",2)
		cut(x+1,40,9,8,"ecac65",2)
		box(x+3,41,5,5,"494557")
	# Second door, closed. Its central seam continues below the glass.
	for x in [25,86]:
		box(x,36,4,67,"1f2132")
		box(x+1,36,1,67,"858294")
	box(28,81,59,3,"bb8868")

func _canopy() -> void:
	box(EDGE,46,OPEN,70,"c29074")
	box(EDGE,68,OPEN,48,"68627a")
	for j in 4:
		box(EDGE+7*j,71+j%3*3,6,23,"49435d")
		box(EDGE+7*j,76+j%3*3,3,2,"d7a06d")
	box(EDGE,89,OPEN,4,"382f45")
	box(EDGE,94,OPEN,22,"87594d")
	for i in 4:
		var x := EDGE+i*7
		cut(x,45,7,10,"663744")
		box(x+1,46,6,8,"ffbd43" if i%2 else "e6862d")
		box(x+2,47,4,2,"ffd36b")
	# Sliver of enamel jaw at the brush pivot.
	cut(256,49,13,9,"242033",2)
	box(258,50,10,5,"71b5a5")
	box(259,55,9,2,"ffe6ad")
	glow(253,63,32,45,"ffbf6450")

func _screen() -> void:
	for x in [143,268]:
		box(x,30,14,88,"211b30")
		box(x+2,32,10,84,"795860")
		box(x+4,35,4,78,"463448")
		box(x+3,44,2,67,"edb479")
		for y in [48,94]:
			box(x+2,y,9,6,"262236")
			box(x+4,y+1,3,2,"957572")
	box(143,30,139,16,"211d34")
	box(146,32,133,10,"6f5058")
	box(150,34,125,6,"383248")
	box(152,35,121,2,"997270")
	cut(216,29,42,6,"ffd78b")
	glow(238,35,35,15,"ffb35052")
	for y in [116,120]:
		box(144,y,134,4,"242234")
		box(147,y,128,1,"c08765")
		box(149,y+1,124,1,"784e51")
	# Same two leaves, fasteners, recessed pull and copper binding as 05.
	box(154,48,86,70,"242032")
	box(158,50,79,66,"516375")
	box(161,54,72,44,"596e7b")
	box(161,58,72,2,"778591")
	box(158,100,78,4,"3f4b63")
	box(161,106,72,8,"38465c")
	box(234,48,6,70,"ad7c64")
	box(238,50,2,64,"edc18b")
	for x in [166,228]:
		for y in [54,94]:box(x,y,2,2,"b89c81")
	box(202,50,2,66,"31344a")
	box(200,50,2,64,"78838a")
	box(162,72,26,6,"28263b")
	box(164,72,22,2,"d3a879")

func _empty_rack() -> void:
	for j in 3:
		var y := 51+j*24
		box(309,y,75,17,"26283b")
		for i in 5:box(312+i*15,y+2,2,14,"394456")
		box(305,y+16,79,6,"1a1d31")
		box(306,y+16,78,2,"a58073")
		for i in 4:box(309+i*21,y+18,8,2,"56647a")
	for x in [304,375]:
		pipe(x,44,6,79)
		box(x+1,48,1,72,"c99773")
		cut(x-1,121,8,6,"19192c",2)
		box(x+1,123,4,2,"686479")
	for x in [318,354]:
		box(x,54,3,6,"956d68")
		box(x-2,60,7,2,"c4926b")
	box(304,43,80,4,"342638")
	box(305,43,79,1,"dda77b")

func _bench(x: int,y: int,w: int) -> void:
	for u in [x+7,x+w-12]:
		pipe(u,y+10,6,21)
		box(u-2,y+29,11,3,"1c1d2d")
	cut(x,y-16,w,26,"242234",3)
	cut(x+2,y-14,w-4,21,"72404b",3)
	for u in range(x+5,x+w-5,10):
		box(u,y-12,7,16,"8b5052")
		box(u,y-12,7,1,"c87b5b")
		box(u,y-10,1,12,"a26055")
	cut(x-1,y+6,w+2,12,"201e30",3)
	cut(x,y+7,w,8,"ac604f",2)
	box(x+3,y+7,w-6,2,"e3996a")
	box(x+4,y+13,w-8,1,"713844")
	box(x+4,y+16,w-8,1,"bc8864")
	for u in [x+1,x+w-5]:
		pipe(u,y-16,4,24)
		box(u+1,y-13,1,18,"d4a573")
		cut(u-1,y-18,6,5,"ab8170")

func _rail() -> void:
	# Top edges of the two transverse seats from the last passenger's eye line.
	for x in [-12,289]:
		cut(x,126,108,44,"1c1c2e",5)
		cut(x+2,128,104,38,"623a48",5)
		box(x+6,129,96,2,"ab6759")
		for j in 12:box(x+7+j*8,133,6,31,"77444a")
		box(x+1,169,107,6,"282336")
	for x in [8,366]:
		pipe(x,23,7,110)
		box(x+2,29,2,95,"d9a475")
		for y in [60,112]:
			box(x-1,y,9,7,"322438")
			box(x,y+1,7,1,"b5836c")

# Anonymous passengers share the same seat anchors in all three views.
# Only their inclination and gaze change. No per-passenger count is stored.
func _pair() -> void:
	for side in [-1,1]:
		var x: int = 241+side*20
		var coat := "566878" if side<0 else "966047"
		var shade := "344557" if side<0 else "65404a"
		var seam := "71868b" if side<0 else "c28754"
		cut(x-12,124,28,4,"201d2eb5",2)
		for dx in [-7,4]:
			cut(x+dx-2,101,11,24,"1d1c2d",2)
			box(x+dx,104,7,18,"38354b")
			box(x+dx,105,6,3,"505062")
			box(x+dx+2,110,5,2,"27273a")
			box(x+dx,117,7,1,"565368")
			box(x+dx+1,105,2,14,"525166")
			cut(x+dx-4,121,13,6,"191b2c",2)
			box(x+dx-2,122,8,2,"795654")
			box(x+dx-3,125,10,1,"aa8871")
		cut(x-15,77,30,29,"1d1b2f",5)
		cut(x-13,79,26,24,shade,4)
		cut(x-10,78,20,22,coat,3)
		box(x-8,80,15,2,seam)
		box(x-1,84,2,16,shade)
		box(x-11,101,22,2,shade)
		cut(x-7,70,14,13,"322336",2)
		box(x-5,71,10,10,"bf7656")
		cut(x-10,78,20,6,"342937",2)
		box(x-8,79,16,3,"8d6a65" if side<0 else "d38b56")
		box(x-4,79,8,2,"603b3c")
		for j in 4:
			box(x-11+j,82+j,3,2,seam)
			box(x+8-j,82+j,3,2,shade)
		for j in 3:box(x-1,86+j*4,2,1,"c39570")
		box(x-8,88,6,1,shade)
		box(x+4,89,6,1,seam)
		box(x+side*12,84,2,9,seam)
		box(x+side*12,90,2,3,shade)
		# Sleeves angle in towards the shared palm.
		var u: int = x-5 if side<0 else x-15
		cut(u,93,20,10,"241d30",3)
		cut(u+1,94,18,7,coat,2)
		box(u+4,94,12,1,seam)
		box(u+6,99,10,2,shade)
		box(u+4,96,3,2,shade)
		box(u+11,97,4,1,seam)
		var cuff: int = x-side*12
		box(cuff-2,93,5,8,"413242")
		cut(cuff-4,94,9,6,"bd775d",2)
		box(cuff-3,94,6,2,"ffc38c")
		_head(x,side)
	# A palm cupped below the light, the other sleeve resting on a knee.
	box(234,96,9,3,"512c38")
	box(234,94,9,3,"bd7456")
	box(235,93,7,2,"ffd196")
	box(235,91,2,3,"e59765")
	box(242,92,2,4,"f9b570")
	box(238,96,5,1,"86494a")
	box(247,96,4,1,"8e513f")

func _head(x: int,side: int) -> void:
	var down := gaze=="down"
	var facing := -side if down else (-1 if gaze=="lift" else side)
	var y := (62 if down else 58)+(2 if side>0 else 0)
	var cx := x+facing*(4 if down else 2)
	var hair := "453348" if side<0 else "292435"
	var skin := "e5a271" if side<0 else "bc7954"
	cut(cx-11,y-2,22,22,"19192a",5)
	cut(cx-10,y,20,17,hair,4)
	if gaze!="turn":
		var u := cx-8+facing*3
		cut(u,y+5,16,15,"442d39",3)
		cut(u+1,y+6,14,12,skin,3)
		box(u+3,y+16,9,2,"af614b")
		box(cx+facing*10,y+12,2,3,skin)
		var eye := u+7+facing*3
		var ey := y+(13 if down else 10)
		box(eye-2,ey-2,5,1,"512f33")
		box(eye,ey,3,2,"272031")
		if not down:
			box(eye+1,ey,1,1,"fff1bc")
			box(eye-1,ey+3,4,1,"de8766")
			box(eye,ey+5,3,1,"693d3c")
		box(u+2,y+7,12,1,"ae634f")
		box(u+3,y+15,4,1,"f6bc81" if side<0 else "d79167")
		box(cx-facing*4,y+7,2,5,hair)
		box(cx-facing*3,y+8,2,2,hair)
		cut(cx-facing*6-2,y+10,4,6,skin)
		box(cx-facing*6-1,y+11,2,3,"894539")
		box(cx-facing*6,y+14,1,1,"eeb577")
	else:
		box(cx-8,y+13,16,4,hair)
		box(cx-6,y+16,12,2,"281f30")
		box(cx+facing*9,y+10,2,5,skin)
		for j in 4:box(cx-7+j*4,y+10+j%3,2,5,"352c40")
		box(cx+facing*9,y+12,1,2,"a05843")
		box(cx+facing*8,y+14,2,1,"e89862")
		box(cx-6,y+5,11,2,"493649")
		box(cx-7,y+7,5,1,"594157")
		box(cx-4,y+15,2,3,hair)
		box(cx+3,y+15,3,2,hair)
	if side<0:
		cut(cx-11,y-4,22,11,"242333",3)
		cut(cx-9,y-3,18,9,"636673",3)
		box(cx-7,y-2,12,2,"928683")
		box(cx-5,y,3,2,"827985")
		box(cx+3,y-2,2,5,"4f485c")
		box(cx-10,y+3,20,3,"494456")
		box(cx-10+facing*4,y+5,20,2,"231d32")
	else:
		cut(cx-8,y-3,16,10,hair,3)
		cut(cx+3,y-6,9,8,"211d30",2)
		box(cx+4,y-2,6,2,"ad694e")
		box(cx-6,y,9,2,"614150")
		box(cx-4,y+2,4,1,"8a5051")
		box(cx+1,y+3,3,2,"49364b")
		box(cx+6,y-4,4,1,"604653")
		box(cx-facing*7,y+4,3,9,hair)

func _kittens() -> void:
	glow(241,89,22,17,"ffae4e9e")
	for i in 3:
		var x := 233+i*6
		var y := 86-i%2*4
		box(x,y,1,3,"ffda92")
		box(x+4,y,1,3,"ffda92")
		box(x,y+2,5,3,"ffeab2")
		box(x+1,y+3,1,1,"995552")
		box(x+3,y+3,1,1,"995552")
		box(x+1,y+5,3,2,"e7904a")
	box(235,93,11,1,"fff3b4")
