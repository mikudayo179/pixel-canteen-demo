extends "res://assets/maps/pixels.gd"

func _draw() -> void:
	match name:
		"Sky": _sky()
		"Platform": _platform()
		"Car": _car()
		"Door": _door()
		"Partition": _partition()
		"Signal": _hand()
		"Awning": _awning()
		"Chute": _chute()
		"Pool": _pool()
		"Flowers": _flowers()

func _sky() -> void:
	box(0,0,384,216,"46556f")
	for i in 18:
		box(0,12+4*i,384,4,Color("617e96").lerp(Color("ffd099"),i/17.0).to_html(false))
	glow(246,54,100,58,"ffce8966")
	draw_circle(Vector2(244,53),17,Color("ffe6ac"))
	for i in 2:
		for j in 22:
			var x := j*19-5*i
			var y := 31+(j*37+13*i)%29+i*19
			var ink := "6b6979" if i==0 else "44455e"
			if j in [11,12,13,14]:y += 19
			box(x,y,18,58,ink)
			box(x+3,y-5,9,5,ink)
			box(x+1,y,2,40,"b6908744")
			if j%3==0:
				box(x+5,y-16,1,12,ink)
				box(x+5,y-16,1,1,"ffc37a")
			for k in 5:
				box(x+4,y+k*6+3,8,2,"8a8290" if (k+j)%3 else "e6b17b")
				box(x+13,y+k*6+3,2,2,"988791")
	# Distant overhead line, separate from the market's receiving chute.
	for j in 5:
		var x := j*87
		box(x,74,7,35,"34324b")
		box(x+1,74,1,33,"7f6470")
		for i in 5:box(x-10+2*i,73+i*2,27-4*i,2,"3c374e")
	box(0,67,384,7,"39394f")
	box(0,67,384,1,"d69671")
	for j in 49:box(j*8,64,1,4,"554357")
	box(0,64,384,1,"514253")
	for x in [169,286,371]:
		box(x,4,4,64,"40394f")
		box(x+1,6,1,59,"967478")
		box(x-8,26,20,3,"393449")
	for i in 2:
		for x in range(91,384):
			box(x,22+4*i+sin((x-169)*PI/117.0)*5,1,1,"363549")
	glow(239,56,47,32,"ffb77746")

func _platform() -> void:
	box(0,88,384,128,"4b4052")
	box(0,84,384,5,"272c41")
	box(0,84,384,1,"cd9075")
	for i in 8:
		var y: int = [89,94,100,108,119,135,157,187][i]
		box(0,y,384,1,"342c41")
		box(0,y+1,384,1,"735965")
	for i in 11:
		for j in range(0,128,2):
			box(192+(i-5)*(24+j*0.58),89+j,1,2,"332d40")
	for y in [96,102]:
		box(0,y,384,3,"202036")
		box(0,y,384,1,"987370")
	for x in range(0,384,17):
		box(x,107,14,2,"d29865")
		box(x+2,109,12,1,"70555b")
	for i in 71:
		var x := (i*113)%380
		var y := 114+(i*41)%90
		box(x,y,2+i%9,1,"82676b80")
	for x in [34,284,359]:
		for i in 6:box(x-i*4,116+i*3,i*6+4,1,"cd8c662e")
	for i in 25:
		box(i*17,148,15,7,"282639")
		box(i*17,148,15,1,"897078")
		for j in 3:box(i*17+2+4*j,150,2,4,"171a2c")
	box(0,155,384,2,"302839")
	for x in [10,290]:
		box(x,159,69,2,"272636")
		for i in 4:box(x+i*9,161,4,25,"30273c")
	glow(196,95,103,46,"ffb96925")

func _car() -> void:
	cut(188,99,188,7,"23172b9f",3)
	for x in [201,316,335]:
		cut(x,90,19,13,"171829",4)
		cut(x+5,93,9,8,"63505a",3)
		box(x+8,95,3,4,"26263d")
	cut(188,40,176,58,"1b1c2e",6)
	cut(190,42,172,52,"486773",5)
	cut(196,37,76,8,"2c3046",3)
	box(200,38,66,2,"7d787e")
	for j in 9:box(204+6*j,40,4,2,"23253b")
	cut(190,43,170,42,"bd966f",4)
	box(194,43,162,3,"efc58b")
	box(191,47,168,2,"98665b")
	box(191,51,169,29,"475564")
	for x in [193,277,304,331]:
		var w := 12 if x==193 else 24
		cut(x,52,w,25,"212236",2)
		cut(x+2,54,w-4,21,"3d4b60")
		box(x+2,55,w-4,7,"5c6476")
		for j in 5:box(x+3+j,67-j*2,2,2,"99b3af49")
		box(x+2,73,w-4,1,"967175")
		box(x+2,62,w-4,1,"292840")
	box(191,79,169,2,"e5b780")
	box(191,82,169,2,"b45b47")
	box(191,85,169,7,"355063")
	for x in [194,279,303,327,351]:
		box(x,85,1,7,"232738")
		box(x+1,85,1,7,"66818a")
	for y in [87,89]:box(281,y,18,1,"212536")
	cut(192,93,169,4,"1a1b2d")
	box(194,93,163,1,"745661")
	cut(192,81,10,10,DARK,2)
	box(194,83,6,3,"f16b43")
	box(194,87,6,2,"ffcd7d")
	glow(197,85,14,9,"ff794744")

func _door() -> void:
	cut(205,45,71,53,"191d30",3)
	box(207,47,67,48,"795860")
	box(210,49,61,45,"191b2d")
	box(211,50,58,6,"343249")
	box(213,51,52,1,"927375")
	box(211,55,4,37,"795763")
	box(212,56,1,36,"f6b672")
	box(217,56,2,35,"383550")
	for y in [90,94,98]:
		box(207,y,65,4,"202234")
		box(208,y,63,1,"be8664")
		box(209,y+1,61,1,"735459")
	cut(218,46,21,3,"ffdc8d")
	glow(228,48,19,10,"fec17336")

func _partition() -> void:
	# A solid folded panel, with no window onto the inward-facing seat.
	box(227,55,43,35,"242032")
	box(228,56,40,33,"516375")
	box(230,58,36,22,"596e7b")
	box(230,60,36,1,"778591")
	box(229,81,38,2,"3f4b63")
	box(230,84,36,4,"38465c")
	box(227,55,3,35,"ad7c64")
	box(227,56,1,32,"edc18b")
	for x in [232,263]:
		for y in [58,78]:box(x,y,1,1,"b89c81")
	box(245,56,1,33,"31344a")
	box(246,56,1,32,"78838a")
	box(253,67,13,3,"28263b")
	box(254,67,11,1,"d3a879")

func _hand() -> void:
	# Standalone silhouette for the empty set. In play the child's own
	# raised sleeve runs inside Doorway when the corresponding cue exists.
	for j in 6:
		box(218-j,74+j*2,7,4,"152036")
		box(219-j,74+j*2,5,3,"3e8692")
	box(219,71,6,5,"302335")
	box(220,71,4,4,"ebae72")
	cut(217,66,8,7,"352432")
	box(218,66,6,6,"faaf70")
	for i in 3:box(218+i*2,63-i%2,1,5,"ffdb91")
	box(216,68,3,2,"ffcb8b")

func _awning() -> void:
	pipe(92,16,8,123)
	box(95,43,2,78,"c38755")
	for y in [46,76,117]:
		box(89,y,13,5,"292334")
		box(89,y,13,1,"c08561")
		box(93,y+2,2,1,"957071")
	for i in 18:box(65+i*2,40+i,5,2,"493443")
	box(0,0,119,34,"4e303b")
	for j in 7:
		var x := j*18-7
		for y in range(0,29):
			box(x+(28-y)*0.28,y,17,1,"e59733" if j%2 else "c46a30")
		cut(x,26,18,18,DARK,3)
		cut(x+1,25,16,17,"ffbd43" if j%2 else "e6862d",3)
		box(x+2,28,14,3,"ffd36b" if j%2 else "f4a43d")
		box(x+2,32,2,7,"ffd36b" if j%2 else "f4a43d")
		box(x+5,40,9,1,"a95032")
	box(0,23,120,3,"8d4430")
	box(0,23,120,1,"ffcf61")
	box(0,43,91,2,"382536")
	cut(12,44,49,5,"332433")
	box(15,45,43,2,"ffda7b")
	glow(36,48,56,23,"ffb34649")

func _chute() -> void:
	# The chute terminates over the tank on the stall side of the post.
	for i in 20:
		var x := i*4-6
		var y := 49+i
		box(x,y,4,18,"201f30")
		box(x,y+1,4,2,"b4856a")
		box(x,y+3,4,10,"475161")
		box(x,y+5,4,4,"26283b")
		box(x,y+14,4,2,"8f665e")
		if i%3==0:box(x,y+3,1,10,"907469")
	for x in [21,75]:
		box(x,50,4,59,"282538")
		box(x+1,50,1,57,"bb7956")
		cut(x-3,65,10,8,DARK,2)
		cut(x-1,66,6,6,"947065")
		box(x+1,68,2,2,"342637")

func _pool() -> void:
	box(0,95,102,45,"241f32")
	box(0,96,100,4,"965553")
	box(0,100,100,11,"255168")
	for i in 17:
		box(i*6,101+i%3*3,5,1,"70bdb7")
		if i%3==1:box(i*6,103+i%3*3,3,1,"ffe5a5")
	box(0,109,103,5,"1c1e30")
	box(0,110,102,2,"e69757")
	box(0,113,102,22,"783c42")
	for x in [-5,31,67]:
		cut(x,114,34,18,"2c2236",2)
		box(x+2,116,30,14,"245369")
		box(x+2,116,30,3,"41979b")
		box(x+3,117,11,1,"a7d6b4")
		for i in 5:box(x+5+i*2,128-i*2,3,2,"86cbc441")
		box(x+27,121,2,2,"6ba8ac")
		box(x+25,125,1,1,"e5d09c")
	box(0,133,103,3,"382433")
	box(0,136,98,1,"aa6251")
	cut(-6,138,116,5,"251f32")
	for i in 13:box(i*7,144+i%3,8,1,"588b9755")

func _flowers() -> void:
	box(363,27,6,102,"372438")
	box(364,31,2,97,"926055")
	box(329,23,55,8,"543242")
	for x in [330,345,360,375]:
		cut(x,22,15,15,"432438",2)
		cut(x+1,22,13,13,"bf5f54",2)
		box(x+2,25,11,2,"f59c65")
		box(x+4,32,8,1,"dc795a")
	for j in 2:
		var x := 347+26*j
		for i in 11:
			var a := x+(i*11)%31-16
			var y := 74+(i*13)%24-j*7
			for k in 15:
				box(lerpf(a,x,k/15.0),y+2*k,2,3,"304349")
			box(a-4,y+7,6,3,"437164")
			box(a+2,y+5,5,3,"7e9157")
			cut(a-5,y-4,11,10,"522e43",3)
			cut(a-4,y-3,9,7,["f38461","eda641","ebbc8b","bc4c58"][i%4],2)
			box(a-2,y-4,4,2,"ffd78b")
			box(a-2,y-1,3,2,"943e43")
		cut(x-13,104,27,31,DARK,3)
		cut(x-11,107,23,25,"526071",2)
		box(x-9,110,4,18,"869291")
		box(x+7,109,4,20,"36384e")
		box(x-12,106,25,2,"d1956f")
		box(x-9,129,17,1,"c38b70")
	box(324,134,60,14,"633b43")
	box(325,135,59,2,"d08051")
