extends Node2D

# The market is a second small room in the daytime scene. The day owns stock,
# energy and harvested nodes, so returning through the gate never resets them.
func _draw() -> void:
	_box(0,64,1152,520,"202732")
	_box(192,96,768,456,"573436")
	for j in 17:
		for i in 23:
			_box(208+i*32, 112+j*25, 31, 24, "be9360" if (i+j)%2 else "c89867")
	_box(408, 279, 336, 136, "77433b")
	_box(414, 285, 324, 124, "db9659")
	_box(419, 290, 314, 114, "8b493a")
	for x in [430, 704]:
		for i in 6:
			_box(x, 297+i*18, 15, 9, "d38952")
	for x in [244, 808]:
		_box(x,185,100,250,"4b322c")
		for i in 3:
			_box(x+5,190+i*82,90,74,"9e6441")
			_box(x+9,194+i*82,82,62,"694131")
			_box(x+5,258+i*82,90,5,"e6a75d")
			var id: String = ["rice","tofu","greens"][i] if x == 244 else ["fish","pork","egg"][i]
			for offset in [0, 32]:
				draw_texture_rect(GameState.catalog.icon(id), Rect2(x+18+offset,208+i*82,32,32),false)
	_box(448,148,256,106,"452935")
	_box(456,156,240,90,"653a32")
	for i in 14:
		_box(436+i*20,131,20,40,"df5539" if i%2 else "ffda8b")
		_box(436+i*20,165,20,10,"a83d2e" if i%2 else "e99f62")
	_box(554,178,44,35,"392736")
	_box(560,183,32,25,"ffc290")
	_box(558,180,36,8,"724039")
	for x in [566, 582]:
		_box(x,192,4,5,"412535")
	_box(448,211,256,8,"d18849")
	_box(456,219,240,28,"754132")
	_box(486,458,180,44,"472b30")
	_box(490,462,172,36,"985133")
	_caption(tr("采购食材"), 240, 18)
	_caption(tr("返回花园"), 486, 17)
	_caption(tr("市场"), 122, 18)

func _caption(label: String, y: float, font_size: int) -> void:
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(450,y), label, HORIZONTAL_ALIGNMENT_CENTER,252,font_size,Color("#fff0c4"))

func _box(x: int, y: int, w: int, h: int, color: String) -> void:
	draw_rect(Rect2(x,y,w,h), Color(color))
