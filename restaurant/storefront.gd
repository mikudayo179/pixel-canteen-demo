extends Control

# The title and the closing receipt share a little shop at dusk.
# Work on a 288 x 162 grid. Every rectangle covers whole source pixels.
@export var lower_block := false
var tick := 0
var _elapsed := 0.0

func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= 0.14:
		_elapsed = fmod(_elapsed, 0.14)
		tick += 1
		queue_redraw()

func _box(x: int, y: int, w: int, h: int, ink: String) -> void:
	draw_rect(Rect2(x * 4, y * 4, w * 4, h * 4), Color(ink))

func _draw() -> void:
	for i in 12:
		var sky := Color("#191a39").lerp(Color("#e78877"), i / 11.0)
		draw_rect(Rect2(0, 36*i, 1152, 36), sky)
	for i in 54:
		var x := (i * 89 + 17) % 288
		var y := (i * i * 17 + i * 11 + 13) % 53
		_box(x, y, 1, 1, "ffedba" if (floori(tick / 4.0) + i) % 7 == 0 else "b994af")
	for i in range(-11, 12):
		var width := roundi(sqrt(132 - i * i))
		_box(244 - width, 24 + i, width * 2, 1, "ffdf9a")
	for i in 16:
		var x := (i * 71 + 7) % 288
		var y := 22 + ((i * i * 11) % 45)
		_box(x, y, 12 + i % 5, 1, "c07c98")
		_box(x + 5, y - 1, 3 + i % 6, 1, "c07c98")
	# Rooftops, a lit tram line and a few reflections behind the old storefront.
	for i in 21:
		var x := i*14-1
		var y := 38+(i*47+13)%35
		_box(x,y,13,115-y,"554465")
		_box(x+3,y-6,8,7,"554465")
		_box(x+5,y-12,1,9,"554465")
		_box(x+5,y-13,1,1,"fda28c")
		for row in range(y+4,106,6):
			for j in 3:
				_box(x+2+j*4,row,2,2,"b67884" if (i+j+row)%3 else "77afbd")
	for i in 13:
		var x := 24*i-3
		var y := 54+(i*31+4)%34
		_box(x,y,22,115-y,"292842")
		_box(x+4,y-3,14,4,"292842")
		for row in range(y+3,108,7):
			_box(x+2,row,18,4,"20233b")
			for j in 4:
				if (i+row+j)%4:
					_box(x+3+j*4,row+1,2,2,"ebb48a" if j%2 else "765a75")
	_box(0,78,288,7,"161e33")
	_box(0,79,288,1,"5c899e")
	for j in 5:
		var x := (tick*3+17*j)%388-96
		_box(x,70,16,8,"363652")
		_box(x+1,71,14,1,"afa0a5")
		for i in 3:
			_box(x+1+i*5,73,4,3,"96ded4")
	_box(0,113,288,49,"241e36")
	_box(263,49,10,48,"211d33")
	_box(264,50,8,45,"a1436f")
	for y in [53,63,73,83]:
		_box(266,y,4,7,"ffac91" if tick%23 else "db6385")
		_box(265,y+2,6,2,"ffcada")
	for i in 8:
		_box(261+i%4,117+4*i,12-i,1,"944663")
	for i in 6:
		_box(0, 116 + i*8, 288, 1, "3e2a42")
		for j in 10:
			_box(j*32-i%2*16, 117+i*8, 1, 7, "1b192b")
	for i in range(13):
		_box(161-i*3, 117+i*4, 77+i*6, 3, "71414b" if i < 5 else "463047")
		_box(172-i*2, 117+i*4, 16+i*2, 1, "aa5850" if i < 5 else "674053")
	_shop()
	for x in [121, 260, 270, 8, 27, 47, 87]:
		_bush(x, 119 + (x * 7) % 22)

	if lower_block:
		_utility_line()
		_rain_screen()

func _utility_line() -> void:
	# The diary and handover share the same worn frontage.
	for x in [4,12,278]:
		_box(x,3,7,148,"151628")
		_box(x+1,4,4,145,"383649")
		_box(x+4,4,1,145,"64536a")
		for y in range(14,144,24):
			_box(x-1,y,9,5,"171a2c")
			_box(x,y,7,1,"8d625e")
			_box(x+1,y+2,5,1,"494257")
	for y in [98,107]:
		_box(8,y,71,8,"171628")
		_box(10,y+1,66,4,"49384b")
		_box(11,y+1,66,1,"997165")
		for x in [22,52,66]:
			_box(x,y-1,3,10,"252338")
	_box(33,76,3,59,"191728")
	_box(63,76,3,59,"191728")
	_box(27,75,45,20,"191828")
	_box(28,76,43,18,"734455")
	_box(29,77,41,16,"2b2238")
	for i in 5:
		_box(31,79+i*3,37,2,"3e3546")
		_box(32,79+i*3,23+i%3,1,"5f4653")
	for i in 50:
		_box(2*i,10+roundi(sin(i*0.063)*12),2,1,"211a30")

func _rain_screen() -> void:
	# Projected light is broken up by the rain. No copy or identity in the glass.
	_box(0,0,288,162,"19244038")
	for y in range(13,109):
		var x := 20+y/5
		var w := 100-y/4
		_box(x,y,w,1,"80d9f52e" if y%4 else "addff82a")
		if y%6==0:_box(x+7,y,w-19,1,"c3f6fa39")
	for i in 19:
		var x := 39+(i*5+tick*2)%75
		_box(x,25+(i%3)*3,4,1,"c5fbff76")
	# Water under the eave and its broken blue reflection on the paving.
	for i in 23:
		_box(30+(i*19)%56,118+i*2,6+(i*17)%27,1,"81c4d057")
	for i in 173:
		var x := (i*59+5)%288
		var y := (i*31+tick*(7+i%5))%156
		if x>124 and x<263 and y>40 and y<122:continue
		var h := 2+i%5
		_box(x,y,1,h,"b3eaff99" if x<117 and y<95 else "9ed4f353")
		if y>119 and i%3==0:_box(x-2,y+h,5,1,"b4e7fe78")
	for x in [123,127,260,264]:
		_box(x,76,1,5+(tick+x)%4,"96cce5ba")
		_box(x,84+(tick*5+x)%34,1,3,"add6e6cc")
	for x in [142,212]:
		_box(x,81,31,23,"ffc47934")
		for i in 12:_box(x+17-i,84+i,2,1,"fff4ca87")
	# Door hardware stays on the 4x grid above the step.
	_box(180,88,26,11,"53415466")
	_box(203,91,3,10,"311e30")
	_box(203,92,1,8,"ffca71")
	_box(199,87,1,3,"382237")
	_box(198,89,3,3,"fdb159")
	_box(197,91,5,1,"ffda80")
	_box(199,92,1,2,"422230")
	for i in 12:_box(177,89+i*2,1,1,"df8251")
	_box(176,117,34,1,"ffbf6e")
	_box(172,120,42,1,"bf6844")

func _shop() -> void:
	_box(151, 38, 12, 22, "322237")
	_box(149, 35, 16, 5, "201c31")
	for i in 4:
		var lift := (tick + i * 7) % 29
		_box(153 + int(sin(lift * .31) * 3), 32-lift, 5 + i, 3, "c9a1ad77")
	_box(132, 63, 122, 57, "221a2c")
	_box(135, 67, 116, 48, "8f4240")
	for i in range(11):
		_box(136, 71+i*4, 114, 1, "64303a")
	for x in [141, 212]:
		_box(x, 79, 33, 27, "391e2a")
		_box(x+2, 81, 29, 23, "ff994e")
		_box(x+2, 89, 29, 14, "ffcb6c")
		for j in 3:
			_box(x+4+j*9, 81, 1, 23, "cc6340")
		_box(x+15, 81, 2, 23, "743234")
		_box(x+2, 89, 29, 2, "813838")
		for j in 7:
			_box(x+2+j*4, 101-j%3, 4, 3+j%3, "743234")
		_box(x-2, 106, 37, 2, "dc6d3d")
	_box(177, 75, 32, 42, "381e29")
	_box(180, 79, 26, 36, "eda457")
	for i in 5:
		_box(181+i*5, 79, 2, 36, "984638")
	_box(177, 100, 32, 3, "55283a")
	_box(176, 117, 34, 3, "da7852")
	_box(172, 120, 42, 2, "874448")
	# Tiled roof, shadow under the eaves, cloth curtains and two lit lanterns.
	for row in 10:
		var x := 151 - row*3
		var y := 44 + row*3
		var w := 84 + row*6
		_box(x, y, w, 4, "211d32")
		_box(x+1, y, w-2, 1, "75607c" if row < 3 else "5e506c")
		for k in range(0, w-3, 7):
			_box(x+k+1, y+1, 5, 1, "423850")
	_box(121, 72, 144, 4, "291e32")
	_box(122, 72, 142, 1, "df7147")
	for i in 4:
		_box(173+i*10, 76, 9, 12, "4f2435")
		_box(173+i*10, 76, 9, 10, "bc4342")
		_box(175+i*10, 81, 5, 2, "f3aa64")
	for x in [133, 253]:
		_box(x-1, 76, 2, 22, "291d2b")
		_box(x-4, 80, 8, 15, "592534")
		_box(x-5, 82, 10, 11, "f56936")
		_box(x-3, 82, 6, 11, "ffba50")
		_box(x-2, 83, 4, 8, "ffe091" if tick % 12 > 1 else "ffcd68")
		_box(x-1, 96, 2, 4, "d34437")
	_box(179, 48, 28, 26, "281d2c")
	_box(180, 49, 26, 24, "ffc56a")
	_box(181, 50, 24, 22, "422335")
	for i in 4:
		_box(184+i*2, 62+i*2, 18-i*4, 2, "fa8051")
	_box(184, 61, 18, 2, "ffdf92")
	for i in 3:
		_box(188+i*4, 56, 2, 3, "fff0b8")
		_box(189+i*4, 54, 2, 2, "fff0b8")

func _bush(x: int, y: int) -> void:
	for i in 5:
		var h := (x+i*3) % 6
		_box(x+i*4, y-h, 7, 8+h, "1b192e")
		_box(x+i*4, y-h, 5, 3, "52445d")
		_box(x+i*4, y-h+2, 5, 3, "323247")
		if i % 2:
			_box(x+i*4, y-h+3, 2, 2, "db7453")
