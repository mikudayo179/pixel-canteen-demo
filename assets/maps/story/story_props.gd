extends "res://assets/maps/pixels.gd"

# Small still lifes in front of the counter, never stand-ins for a guest.
var kind := ""
var inspected := 0
var seconds := 0.0

func present(prop: String, count: int) -> void:
	kind = prop
	inspected = count
	queue_redraw()

func _process(delta: float) -> void:
	if kind in ["meals","bowl"]:
		seconds += delta
		queue_redraw()

func _draw() -> void:
	if kind.is_empty():
		return
	cut(-23,-1,46,4,"24182b9f",2)
	match kind:
		"egg":
			cut(-14,-4,28,6,"331e31")
			cut(-12,-7,23,7,"fff0bb",2)
			cut(-6,-10,11,6,"f5a243",2)
			box(-5,-9,4,1,"ffe081")
			box(-10,-1,20,1,"42727d")
		"cloth":
			cut(-17,-11,34,13,"291d2e",3)
			cut(-16,-10,32,10,"b18c73",3)
			box(-13,-10,25,2,"f5cf9b")
			for j in 6:
				box(-14+j*2,-9+j,16,1,"e9c79c")
				box(-13+j*2,-9+j,2,1,"8a635c")
			box(6,-10,2,10,"965c50")
		"chip","offline":
			cut(-19,-18,38,19,DARK,2)
			box(-17,-16,34,13,"584452")
			box(-15,-14,30,7,"202e3b")
			for i in (0 if kind=="offline" else 10 if inspected else 8):
				box(-14+3*i,-13,2,4,"7de6c5")
			for i in 4:
				box(-13+4*i,-5,3,1,"d89462")
			if kind=="offline":return
			cut(6,-5,9,6,"241829")
			box(8,-4,5,3,"e49a4f")
			glow(0,-11,29,11,"7eeabf58")
		"slip","tickets","papers":
			for i in (1 if kind=="slip" else 2):
				var x := -19+17*i
				var y := -11+3*i
				cut(x-1,y-1,23,12,"512e38")
				box(x,y,21,10,"ffe5ae" if inspected<=i else "9bddc7")
				for j in 3:
					box(x+2,y+1+3*j,9+j*3,1,"a56a53")
				box(x+16,y+2,4,4,"cb5344")
		"pickup":
			for i in 2:
				var x := -25+26*i
				cut(x,-12,25,13,"291c29",2)
				box(x+2,-9,21,8,"ae5940")
				box(x+1,-11,23,3,"ffdc91")
				box(x+2,-7,21,2,"6e3834")
				for a in [x+4,x+19]:box(a,-11,2,10,"663134")
				cut(x+7,-17,11,5,"663134")
				box(x+8,-17,9,1,"ecaa73")
				box(x+9,-15,7,3,"32202c")
		"offer":
			cut(-22,-10,24,11,"2e2230",2)
			box(-20,-7,20,6,"b86a45")
			box(-22,-10,24,3,"ffdda0")
			if not inspected:
				box(6,-3,16,4,"87bf94")
				box(9,-2,7,1,"418075")
			cut(9,-12,10,11,"402937",2)
			box(10,-10,8,8,"9bc3ba")
			box(10,-11,8,2,"e9d399")
		"lunch":
			for i in 3:
				var x := -18+i*12
				cut(x,-6,12,7,"271f2f")
				box(x+1,-5,10,4,"995842")
				box(x+2,-5,8,2,"e5d4af")
				if inspected:
					box(x+2,-6,7,2,"efa553")
					if i==2:
						box(x+3,-4,3,1,"ef412f")
						box(x+7,-4,2,1,"ef412f")
						box(x+5,-6,1,6,"623546")
		"meals":
			for i in 3:
				var x := -19+5*(i%2)
				var y := -5-i*6
				cut(x,y,34,7,"271f2f")
				box(x+2,y+2,30,4,"b86a45")
				box(x+1,y+1,32,2,"b7ddd0" if i<inspected else "ffdda0")
				box(x+8,y+1,2,5,"91423c")
			_steam(-22)
		"reel":
			cut(-17,-9,32,10,"302439")
			box(-15,-8,28,5,"706176")
			for x in [-8,5]:
				draw_circle(Vector2(x,-13),7,Color("342637"))
				draw_circle(Vector2(x,-13),5,Color("c49975"))
				box(x-2,-15,4,4,"392c3c")
			box(13,-7,4,6,"ffd095")
			glow(17,-4,18,9,"fed88670")
		"bowl":
			cut(-13,-3,26,5,"392137")
			cut(-16,-10,32,10,"9d4231",3)
			box(-16,-9,32,2,"e6a165")
			cut(-14,-12,28,4,"feddae")
			for i in 6:
				box(i*4-11,-12+i%2,3,2,"c08a51" if i%2 else "5e8755")
			_steam(-16)
		"seeds":
			for j in 2:
				for i in 13:
					var x := j*27-22+(i*7)%15
					var y := i%4-5
					box(x,y,3,2,"35202d")
					box(x,y,2,1,"f7cd86")
			box(-24,-8,43,1,"ffc889")
			box(-24,-10,43,1,"ed9d65")
		"plate","gyoza":
			cut(-22,-6,44,8,"352339",3)
			cut(-20,-7,40,7,"eddaba",3)
			cut(-17,-6,34,4,"6c8fa1")
			cut(-15,-5,30,3,"ffe4b8")
			if kind=="gyoza":
				for i in 6:
					var x := -19+6*i
					var y := -10+i%2
					cut(x,y,8,6,"af5734",2)
					cut(x+1,y,6,4,"ffcc7d")
					box(x+3,y,1,2,"d48c4c")

func _steam(y: int) -> void:
	for j in 3:
		for k in 6:
			var rise := fmod(seconds*9+k+j*4,15)
			box(-9+j*8+sin(rise*0.6+j)*2,y-rise,1,2,"ffe4ba77")
