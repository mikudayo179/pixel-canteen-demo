extends Control

# The title and the closing receipt share a little shop at dusk.
# Work on a 288 x 162 grid. Every rectangle covers whole source pixels.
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
	for layer in 2:
		for x in range(0, 288, 3):
			var h := int(67 + 16 * layer + sin(x * .053 + layer * 4) * 9 + cos(x * .123) * 3)
			_box(x, h, 3, 120 - h, "584364" if layer == 0 else "393452")
	_box(0, 113, 288, 49, "241e36")
	for i in 22:
		var x := (i * 41 + 2) % 288
		var y := 59 + (i * 17) % 34
		for k in 7:
			_box(x-k*2, y+k*7, 2+k*4, 8, "25263f" if i % 2 else "302840")
		_box(x-2, y+44, 5, 28, "211d33")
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
