extends "res://assets/maps/pixels.gd"

# Repeated materials across the three angles. The mesh is a strip of exposed
# copper along the rebate, not a field or a projection over the glass.
const WOOD := "663139"
const CUT := "241928"
const BRASS := "de925b"
const EDGE := "a7523e"

func post(x: int,w: int,y: int,h: int) -> void:
	box(x,y,w,h,"1c192a")
	box(x+1,y,w-3,h,WOOD)
	box(x+2,y,2,h,EDGE)
	box(x+4,y,w-7,h,"492635")
	for j in range(y+5,y+h-2,21):
		box(x+2,j,1,7,"803939")
		box(x+4,j+2,1,4,"7e4540")
		box(x+2,j+7,1,1,"c07954")
	for j in [y+3,y+h-8]:
		box(x,j,w,4,"322532")
		box(x+1,j,w-2,1,"805043")
		box(x+2,j+1,1,1,"f0a564")

func seam(x: int,y: int,h: int) -> void:
	box(x,y,4,h,"361f2b")
	box(x,y,1,h,"bc7952")
	for i in range(0,h-2,3):
		box(x+1,y+i,2,1,"a45a43")
		box(x+2,y+1+i,2,1,"734037")
	for j in [y,y+h-3]:
		box(x,j,4,3,"905345")
		box(x+1,j,1,1,"ffbc66")

func bell(x: int,y: int) -> void:
	box(x-6,y-1,12,3,CUT)
	box(x-5,y,10,1,"ce8b5b")
	box(x-1,y+1,2,6,"352131")
	cut(x-4,y+5,9,8,"2c1d29",2)
	cut(x-3,y+6,7,6,"bb6941",2)
	box(x-2,y+7,2,4,"ffe78c")
	box(x+2,y+7,1,4,"7e433c")
	box(x-5,y+11,11,3,CUT)
	box(x-4,y+11,9,1,"ffbd5b")
	box(x,y+13,1,4,"281927")
	box(x-1,y+15,3,2,"dd955e")

func pull(x: int,y: int) -> void:
	cut(x-1,y-1,8,30,"231c29",2)
	box(x+1,y,4,27,"844334")
	for j in [y+1,y+23]:
		box(x,j,6,4,"452936")
		box(x,j,5,1,"ffc37a")
	box(x+1,y+2,3,22,"ad5e3f")
	box(x+1,y+4,1,18,"ffc078")
	box(x+2,y+8,1,6,"ffdf89")

func lamp(x: int,y: int,lit: bool) -> void:
	box(x-1,0,3,y+3,"1b1725")
	cut(x-7,y-3,15,5,CUT)
	cut(x-9,y,19,27,"2c1c29",4)
	cut(x-11,y+4,23,19,"47212d",2)
	cut(x-9,y+1,19,24,"b24832" if lit else "563041",4)
	cut(x-6,y+2,13,22,"ff993d" if lit else "713a44",2)
	box(x-3,y+3,6,19,"ffdb73" if lit else "955044")
	for i in range(5,24,4):box(x-8,y+i,17,1,"8f352f6e")
	box(x-6,y+25,13,4,"211a29")
	box(x-5,y+25,10,1,"a8634a")
	box(x-1,y+29,3,6,"722837")
	if lit:glow(x,y+12,35,31,"ff913d70")

func drape(x: int,y: int,n: int,w: int) -> void:
	for i in n:
		var h := 12+(i*3)%5
		var a := x+i*w
		box(a,y,w-1,h,"331d2b")
		box(a+1,y,w-3,h-2,"873139" if i%2 else "ab4038")
		box(a+2,y,2,h-3,"ce5540")
		box(a+4,y,2,h-4,"8c3037")
		box(a+w-6,y,3,h-2,"562335")
		box(a+1,y+h-5,w-3,1,"f2905c")
		box(a+1,y+h-2,w-3,1,"b35a47")

func glass(x: int,y: int,w: int,h: int,lit: bool,angle := 0) -> void:
	box(x,y,w,h,"6994a53f" if lit else "3c77932d")
	for i in h:
		var a := (i/2+angle+9)%w
		if a+9<w:box(x+a,y+i,9,1,"f5cea734" if lit else "a3e3e724")
		if a+14<w:box(x+a+12,y+i,2,1,"d9ffea3f")
	for i in range(0,w-5,12):
		if i%5==0:continue
		box(x+i,y+h-8-(i%7),5,1,"ffc39242")
	box(x+1,y,1,h,"ffcf8377")
	box(x+w-2,y,1,h,"1923378f")

func panel(x: int,y: int,w: int,h: int) -> void:
	var foot := y+h-20
	for a in [x,x+w-9]:post(a,9,y,h)
	for a in [y,y+17,foot]:
		box(x,a,w,5,CUT)
		box(x+1,a,w-2,2,WOOD)
		box(x+2,a,w-4,1,EDGE)
	for a in range(x+22,x+w-10,17):
		box(a,y+4,3,13,WOOD)
		box(a,y+4,1,13,BRASS)
	box(x+2,foot+4,w-4,15,"341e2b")
	for a in range(x+4,x+w-12,12):
		box(a,foot+5,11,12,WOOD)
		box(a,foot+5,1,10,"9f4f41")
	box(x,foot+18,w,2,"ad6347")
	pull(x+w-12,y+34)

func bowl(x: int,y: int) -> void:
	# The same ivory lip and scallions are visible through the front window.
	cut(x-14,y+10,30,4,"2c182b9f",2)
	box(x-7,y+8,15,4,"32202b")
	box(x-5,y+9,11,2,"f9cc87")
	for i in 9:
		box(x-15+i,y+i,31-i*2,1,"342237")
		box(x-13+i,y+i,27-i*2,1,"f3d696" if i<5 else "d9a172")
		box(x+6,y+i,7-i/2,1,"995455")
	box(x-11,y+4,23,1,"367081")
	cut(x-15,y-3,31,6,"3c2430",2)
	cut(x-14,y-3,29,5,"fff1be",2)
	box(x-11,y-2,22,2,"bd6237")
	for i in 4:
		box(x-8+i*4,y-3+i%2,3,2,"44824c")
		box(x-8+i*4,y-4+i%2,2,1,"d4db6b")

func board(x: int,y: int,raised: bool) -> void:
	if not raised:
		box(x-3,y,51,4,"472630")
		box(x-2,y,49,2,"dc9259")
		box(x+5,y,21,1,"ffe699")
		return
	cut(x,y-31,46,34,CUT,3)
	cut(x+1,y-30,44,31,"9e5237",2)
	cut(x+2,y-30,41,29,"d99052",2)
	box(x+4,y-30,36,1,"ffd58a")
	for i in 7:
		box(x+4+(i*9)%20,y-25+i*3,6+(i*7)%11,1,"a152398c")
		box(x+12+i*4,y-9-i%5,1,4,"e5ab64")
	cut(x+32,y-27,7,4,"66343a")
	box(x+33,y-26,5,2,CUT)
	box(x+1,y,44,2,"754036")

func _bucket(x: int) -> void:
	cut(x-2,126,27,4,"1615269f",2)
	cut(x,104,22,24,"1b1928",3)
	box(x+2,107,18,18,"4c5860")
	box(x+4,107,5,17,"888374")
	box(x+5,109,1,13,"e2af72")
	box(x+15,107,4,18,"353544")
	for y in [110,122]:
		box(x+1,y,20,2,"282434")
		box(x+2,y,16,1,"a19175")
	cut(x-1,103,24,6,"1b1b2b",2)
	box(x,104,22,3,"99746a")
	box(x+2,104,18,2,"274055")
	box(x+4,105,7,1,"92d0cb")
	box(x-1,107,23,1,"ffc580")
	for i in range(-9,10):
		box(x+11+i,110-roundi(sqrt(84-i*i)),1,2,"b4805b")
	box(x+7,100,9,2,"302132")

func _draw() -> void:
	var v = get_parent()
	match name:
		"Door":
			if v.camera=="seat":
				panel(21 if v.opened else 134,27,116,99)
			elif v.camera=="front":
				panel(70 if v.opened else 151,28,82,97)
			else:panel(17,30,88,100)
		"Reflections":
			if v.camera=="seat":
				if not v.opened:glass(143,49,98,57,v.lit)
				glass(260,42,66,76,v.lit)
			elif v.camera=="front":
				for x in [33,244]:
					glass(x,46,107,52,v.sign,29 if v.angle else 0)
				if not v.opened:glass(160,50,64,55,v.sign)
				if v.sign:
					var x := 108 if v.angle else 53
					for i in 7:
						box(x+i%3,51+i*5,12+(i%2)*4,2,"ffc48456")
					glow(x+8,69,31,32,"ff9c5b72")
			else:glass(26,52,70,58,false)
		"Board":
			if v.camera=="bar":board(177,109,v.raised)
			else:board(95 if not v.angle else 112,94,v.raised)
		"Shutter":
			if not v.drop:
				box(5,0,374,19,"211b2a")
				for y in range(1,19,4):box(6,y,372,1,"775861")
				return
			box(5,0,374,23+v.drop,"211b2a")
			for y in range(1,23+v.drop,4):
				box(6,y,372,3,"473644")
				box(6,y,372,1,"8d6261")
				box(9,y,154,1,"ab7260")
			box(4,22+v.drop,376,3,"1c1625")
			box(8,22+v.drop,368,1,"ac6751")
			box(178,22+v.drop,30,3,"422432")
		"Bucket":_bucket(137 if v.wedged else 330)
		"Rain":
			var t: float = v.clock
			for i in 100:
				var x := (i*71)%384
				var y := (i*53+int(t*(85+i%4*22)))%161
				if v.camera=="side" and x<240:continue
				box(x,y,1,3+i%5,"afd8ea69")
				if y>119:box(x-1,y+3,4,1,"b4e0e75d")
		"Shade":
			# Leave the street moving and lit through both panes.
			box(0,0,143,216,"121533bd")
			box(143,0,183,49,"121533b8")
			box(143,49,98,57,"17274035")
			box(241,49,19,57,"121533b8")
			box(260,49,66,57,"17274035")
			box(326,0,58,216,"121533b8")
			box(143,106,183,110,"121533ba")
