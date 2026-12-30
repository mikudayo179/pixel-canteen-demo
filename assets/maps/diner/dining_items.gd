extends "res://assets/maps/pixels.gd"

# The old exterior study still shows the coat hanging in the doorway.
static func coat(canvas, x: int,y: int) -> void:
	canvas.cut(x-13,y,27,30,DARK,4)
	canvas.cut(x-12,y+1,25,27,"23518a",3)
	canvas.box(x-11,y+4,5,23,"2b77ac")
	canvas.box(x+7,y+4,4,22,"173358")
	canvas.box(x-5,y+7,1,20,"6bb5c9")
	canvas.box(x-9,y+1,17,3,"498fd2")
	canvas.box(x-5,y,11,4,"132540")
	canvas.box(x+1,y+10,6,5,"17457a")
	canvas.box(x+1,y+10,6,1,"94d1d2")
	canvas.box(x+2,y+8,4,1,"edb75e")

func _draw() -> void:
	var d = get_parent()
	match name:
		"Uniform":
			# The reader goes into the clerk's pocket. Only his log stays on the desk.
			cut(199,120,29,7,DARK,2)
			box(201,121,25,4,"e1be82")
			for i in 4:box(204+5*i,121,2,3,"95513c")
		"Water":
			# Rim at (57,90), matching the tip in the seated writing clip.
			cut(53,87,9,10,DARK)
			box(54,88,7,8,"508392")
			box(55,90,5,5,"7ebaba")
			box(54,89,7,1,"e2f5dc")
			box(55,91,1,3,"b4ddd4")
		"Spatulas":
			for side in [-1,1]:
				var x: int = 221+side*13
				for j in 24:
					var u: int = x+side*floori(j/4.0)
					box(u-1,100-j,3,1,DARK)
					box(u,100-j,1,1,"be774d" if j<15 else "bfccd1")
				box(x-1,99,4,2,"d7804c")
				box(x,99,2,1,"ffb975")
				x += side*6
				cut(x-4,69,9,10,DARK,2)
				cut(x-3,70,7,7,"91a2aa",1)
				box(x-2,70,5,1,"f9e2be")
				if side==1:
					for dx in [-2,0,2]:box(x+dx,72,1,3,"384558")
		"Shoes":
			for x in [20,39]:
				box(x,95,8,23,"302c43")
				cut(x-6,113,15,9,DARK,2)
				box(x-4,115,11,4,"75453e")
				box(x-5,120,13,1,"edb568")
				box(x,115,5,1,"daa16c")
		"Meals":
			var y := 94 if d.close_view else 125
			_soup(165,y)
			if d.meals=="waiting":
				box(207,y-4,18,2,"e2b371")
				box(207,y-1,18,1,"edcf7b")
				cut(212,y-6,4,9,"565d65")
			elif d.meals!="single":_soup(199,y)
			if d.meals=="last":
				for x in [176,210]:
					box(x,y-8,1,13,"562e32")
					box(x+2,y-8,1,13,"542432")
		"Seeds":
			for pile in d.seeds:
				for j in (6 if d.seeds==2 else 12):
					var x: int = 218+pile*11+(j%3)*3
					var y := 124+int(j/3.0)*2+j%2
					box(x,y,3,2,"362331")
					box(x,y,2,1,"ffda90")
		"Packing":
			if d.packed==3:
				# All boxes are already in the partner's hands.
				cut(186,104,15,7,"a4cfcc",2)
				box(188,105,11,3,"8c3329")
				return
			for i in d.packed:
				var x: int = 184+i*30
				cut(x,101,28,11,DARK,2)
				box(x+1,103,26,7,"be7549")
				box(x+2,104,24,3,"f8d590")
				for j in 3:
					box(x+4+j*7,100+j%2,6,4,"9c4330")
					box(x+4+j*7,100+j%2,5,1,"ffc066")
				if i==0:box(x+9,100,4,3,"ffdc95")
				if i==1:box(x+3,103,21,2,"813332")
		"Menu":
			cut(164,95,55,32,"50252a",3)
			cut(166,96,51,29,"ffe2a3",2)
			for j in (3 if d.turned else 8):
				box(170,99+j*3,16+j%3*4,1,"964938")
				box(201,99+j*3,9+j%2*2,1,"b45e3c")
			box(167,97,1,26,"b26743")
		"Dish":
			match d.plate:
				"basin":_dish(81+d.BASIN_SHIFT,93)
				"rack":
					var at := Vector2(360,65)
					draw_set_transform(at,0,Vector2(1,-1))
					_dish(0,4)
		"Spill":
			# Follow the low edge of the held plate down to the shoes.
			var phase: float = d._spill_time
			for i in range(clampi(int((phase-0.31)*80),0,21),clampi(int((phase-0.09)*80),0,21)):
				box(151-int(i/5.0),85+i*2,2,2,"87cad9")
				if i%3:box(153-int(i/4.0),86+i*2,1,2,"c3e9d5")
			if phase<0.35:return
			if phase<0.56:
				for i in 6:box(142+i*3,121+i%3,1,2,"a1d7dc")
			box(136,128,22,1,"80a4b6")
			box(146,129,18,1,"508198")

func _soup(x: int,y: int) -> void:
	cut(x-9,y,19,4,"673536",2)
	cut(x-9,y-6,18,9,DARK,2)
	cut(x-8,y-5,16,7,"6f9d9e",2)
	box(x-6,y-1,12,2,"b2d0bf")
	box(x-7,y-6,14,4,"ffebb5")
	box(x-5,y-5,10,2,"d8813d")
	for i in 3:
		box(x+i*4-5,y-11-i%2,1,4,"ffdfa55d")
		box(x+i*4-4,y-14-i%2,1,3,"ffdfa543")

func _dish(x: int,y: int) -> void:
	cut(x-13,y-6,27,8,DARK,3)
	cut(x-12,y-6,25,7,"578498",3)
	box(x-11,y-5,23,4,"f2e2ba")
	box(x-8,y-1,17,1,"a2c6bd")
	for u in [x-7,x,x+7]:
		box(u-1,y-4,3,1,"b45047")
		box(u,y-5,1,3,"a74240")
		box(u,y-4,1,1,"f8b352")
