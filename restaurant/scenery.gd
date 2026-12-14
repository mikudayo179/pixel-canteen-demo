extends Node2D

@export var indoor := false

func _draw() -> void:
	if indoor:
		_dining_room()
	else:
		_garden()

func _box(x: int, y: int, w: int, h: int, color: String) -> void:
	draw_rect(Rect2(x, y, w, h), Color(color))

func _garden() -> void:
	for x in [0, 1072]:
		_box(x, 64, 80, 520, "1b3331")
		for y in range(70, 580, 46):
			_bush(x+18, y, "365f46")
			_bush(x+52, y+12, "42724e")
	for x in range(110, 1050, 46):
		_bush(x, 85, "41744e")
		if abs(x - 576) > 105:
			_bush(x, 544, "406b47")
	for x in [144, 656]:
		for y in [136, 352]:
			var h := 168 if y == 136 else 160
			_box(x, y, 352, h, "202f28")
			_box(x+4, y+4, 344, h-8, "956444")
			_box(x+8, y+8, 336, h-16, "674531")
			for i in range(12, h-12, 16):
				_box(x+8, y+i, 336, 6, "795139")
				for j in range(18, 333, 34):
					_box(x+j+(i%3)*4, y+i, 6, 2, "a16942")
			for j in range(0, 352, 44):
				_box(x+j+2, y, 40, 4, "d29757")
			for j in range(16, 350, 32):
				_box(x+j, y+h-6, 20, 2, "bc814d")
			for j in range(20, 340, 112):
				_sprout(x+j, y+66)
				_sprout(x+j+72, y+100)
		_box(x+6, 142, 340, 37, "344336")
		_box(x+12, 176, 324, 2, "94a362")
		for i in 3:
			_sprout(x+265+i*28, 163)
	# The pond has a wooden pier. Farm containers are pickup points rather than wild food.
	_box(664, 180, 336, 114, "375d68")
	for row in range(7):
		_box(668, 184+row*15, 328, 14, "538d90" if row%2 else "49838b")
		for k in 4:
			_box(672+(row*33+k*70)%298, 186+15*row, 17, 3, "8ec8b1")
	for x in [718, 830, 942]:
		for y in range(216, 295, 10):
			_box(x-30,y,60,8,"c18556")
	for x in [144,656]:
		_box(x+8,358,336,35,"344336")
	for x in [206,318,430]:
		_box(x-46,412,92,48,"492b2c")
		_box(x-42,416,84,38,"845334")
		_box(x-42,418,84,5,"b07d48")
		_box(x-37,432,74,5,"5c3d2e")
	for x in [718,830,942]:
		_box(x-38,404,76,60,"523432")
		_box(x-34,408,68,52,"a45a3c")
		for h in [418,436,452]:
			_box(x-34,h,68,6,"db9554")
	for x in range(96, 1056, 32):
		_box(x, 304, 30, 46, "b28b56")
		_box(x, 305, 30, 3, "ddae6c")
		_box(x, 345, 30, 4, "946a44")
		_box(x+4, 314+x%9, 12, 3, "be975f")
	for y in range(92, 550, 24):
		_box(544, y, 64, 22, "b58c58")
		_box(544, y, 64, 2, "dfb271")
		_box(548+y%37, y+12, 12, 2, "9b7447")
	for i in 100:
		var x := (i*137) % 950 + 100
		var y := 100 + i*71 % 452
		if y > 297 and y < 360:
			continue
		if x < 140 or x > 1010 or (x > 498 and x < 540) or (x > 611 and x < 652):
			_box(x,y,4,6,"69914d")
			_box(x+4,y-3,4,5,"95b455")
			if i%3 == 0:
				_box(x,y-3,5,5,"ffbc60")
	# Canvas tent, the merchant and a pair of crates.
	_box(508, 110, 136, 34, "442934")
	for i in 9:
		_box(512+i*14, 114, 14, 26, "f9d791" if i%2 else "cc563b")
		_box(512+i*14, 132, 14, 8, "e59d59" if i%2 else "9d4036")
	for x in [520, 624]:
		_box(x, 144, 8, 74, "573325")
		_box(x+2, 144, 4, 74, "9e5c36")
		_crate(x-9, 205)
	_box(560, 150, 32, 30, "322434")
	_box(566, 156, 20, 16, "ffc591")
	_box(558, 148, 36, 10, "e9b561")
	for x in [569, 580]:
		_box(x, 162, 3, 4, "322434")
	_box(566, 172, 20, 6, "77aa86")
	_box(506, 508, 140, 56, "422b30")
	_box(510, 510, 132, 4, "ffcc73")
	for x in [488, 664]:
		_lamp(x, 510)

func _sprout(x: int, y: int) -> void:
	_box(x-8,y+6,18,4,"503828")
	_box(x-2,y,4,8,"679144")
	_box(x-8,y-2,8,6,"83aa4d")
	_box(x+2,y-6,8,8,"a6bc59")
	_box(x+8,y-8,4,4,"d3da77")

func _bush(x: int, y: int, shade: String) -> void:
	_box(x-18, y+12, 42, 22, "1b342c")
	_box(x-12, y+4, 30, 32, shade)
	_box(x-18, y+10, 40, 16, shade)
	_box(x-8, y+2, 18, 4, "6b9350")
	_box(x-12, y+6, 8, 6, "7ca34e")
	_box(x+8, y+16, 10, 4, "2c5338")
	_box(x+12, y+6, 4, 4, "f7b655")
	_box(x-8, y+18, 6, 6, "d86445")

func _dining_room() -> void:
	for x in [0, 1072]:
		_box(x,64,80,520,"27203a")
		for y in range(74, 550, 96):
			_box(x+10,y,60,82,"473044")
			_box(x+14,y+4,52,74,"292337")
			_box(x+18,y+8,44,66,"69404a")
			_lamp(x+40,y+24)
	# Dovetailed boards and square ceramic tiles, leaving clear sight lines.
	for row in 20:
		var y := 80+row*24
		_box(96,y,960,24,"aa6642" if row % 2 else "b47148")
		_box(96,y,960,2,"95523c")
		for x in range(96+(row*43)%100,1054,100):
			_box(x,y,2,24,"914e38")
			_box(x+5,y+5,6,2,"d49058")
			_box(x+8,y+17,18,2,"a35e40")
	_box(120,94,338,458,"633d38")
	for x in range(124, 452, 30):
		for y in range(98, 545, 30):
			_box(x,y,28,28,"cb9963" if (x+y)%60 else "d5a773")
			_box(x+2,y+2,24,2,"e1b480")
	_box(128,98,322,32,"e2b177")
	for y in [164,322,478]:
		_box(232,y-30,136,72,"674037")
		_box(236,y-28,128,66,"8d4836")
		_box(240,y+30,120,6,"e99750")
		for x in [144, 170]:
			_crate(x,y-14)
	for x in [740,960]:
		for y in [258,400]:
			if y == 400 and x == 960 and GameState.table_capacity() == 3:
				continue
			_box(x-76,y-16,152,100,"854a3b")
			_box(x-72,y-12,144,92,"bf7852")
			_box(x-68,y-8,136,84,"a05a44")
			_box(x-18,y-10,36,40,"482c34")
			_box(x-14,y-6,28,28,"e69750")
			_box(x-36,y+56,72,12,"542f31")
			_box(x-30,y+58,60,4,"b97948")
	for x in [480, 1018]:
		_lamp(x,102)
	_box(784,526,132,42,"59343d")
	_box(790,532,120,30,"8b4b45")
	for x in [796,902]:
		_box(x,532,4,30,"e9a05b")

func _crate(x: int, y: int) -> void:
	_box(x,y,26,26,"57332c")
	_box(x+3,y+3,20,20,"995535")
	for i in 3:
		_box(x+3,y+4+7*i,20,4,"da9450")

func _lamp(x: int, y: int) -> void:
	for i in range(5,0,-1):
		draw_rect(Rect2(x-8-i*5,y+14-i*6,16+i*10,i*12),Color(1.0,0.6,0.2,0.044))
	_box(x-10,y-6,20,40,"492437")
	_box(x-14,y,28,28,"d65835")
	_box(x-10,y,20,28,"ff9e44")
	_box(x-6,y+2,12,24,"ffda78")
	_box(x-2,y+34,4,8,"be4031")
