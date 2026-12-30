extends Node2D

# Optional cutaway. The port shot and its routes remain independent.
const Pixels = preload("res://assets/maps/pixels.gd")
const LOAD := Vector2i(48,19)
const GAP := 26
var blowing := true
var sideways := false

func _ready() -> void:
	for key in ["Dock","Hull","Birds","Homes","Bed","Vent","Flaps","Bellows"]:
		var part := Pixels.new()
		part.name = key
		add_child(part)
		part.draw.connect(_paint.bind(part))

func pose(wind: bool, turned: bool) -> void:
	blowing = wind
	sideways = turned
	$Flaps.queue_redraw()
	$Bellows.queue_redraw()

func _paint(p: Pixels) -> void:
	match p.name:
		"Dock": _dock(p)
		"Hull": _hull(p)
		"Birds":
			for x in [34,44,61]:
				p.cut(x,33,6,4,"353144")
				p.box(x+4,31,3,3,"353144")
				p.box(x+7,32,1,1,"353144")
				p.box(x-2,33,3,1,"353144")
		"Homes": _homes(p)
		"Bed": _bed(p)
		"Vent": _vent(p)
		"Flaps":
			for x in range(308,371,11):
				for j in 12:
					var dx := roundi(0.18*j*j) if blowing else 0
					var y := 96+roundi(j*0.58) if blowing else 96+j
					p.box(x-dx,y,8,2,"d69a6b" if j<10 else "884b4f")
					p.box(x-dx,y,2,2,"ffe1a2")
		"Bellows": _bellows(p)

func _dock(p: Pixels) -> void:
	p.box(0,0,384,216,"39374b")
	for i in 12:p.box(0,15+i*5,384,5,Color("637f91").lerp(Color("f8cd91"),i/11.0).to_html(false))
	p.glow(48,41,70,55,"fff7c87f")
	for x in [2,18,81,342,373]:p.pipe(x,15,5,70)
	p.box(0,37,384,4,"393347")
	p.box(0,37,384,1,"ffd698")
	for i in 22:
		var x := i*18
		var y := 48+(i*13)%14
		p.box(x,y,17,60,"595571")
		p.box(x+4,y-4,6,6,"595571")
		p.box(x+1,y,3,47,"92757b")
		for j in 3:p.box(x+6,y+4+j*6,7,2,"ce9775")
	# Loading deck above the far doors, with an uninterrupted parapet.
	p.box(8,55,92,6,"29283c")
	for x in range(12,99,12):p.box(x,46,2,10,"504453")
	p.box(10,46,88,1,"514856")
	for x in [54,65,76]:
		p.box(x,49,10,6,"885456")
		p.box(x,49,10,1,"f0b376")
		p.box(x+4,50,1,5,"d29b68")
	p.box(0,84,384,132,"655260")
	for j in 9:
		var y := 90+j*14
		for x in range((j%2)*38,384,76):
			p.box(x,y,1,14,"493c4c")
			p.box(x+1,y,1,14,"8b6963")
	p.glow(185,124,118,52,"e59c5e5f")
	for y in [88,94,103,117,137,166,207]:
		p.box(0,y,384,1,"493c4c")
		p.box(0,y+1,384,1,"b5896d")
	for i in 84:
		p.box((i*71)%384,94+i*37%119,2+i%9,1,"513f5099")
	for j in 34:
		p.box(175-j*3,126+j,6,1,"c28c68")
		p.box(190-j*3,126+j,3,1,"493348")
	p.pipe(0,183,384,10)
	p.pipe(0,200,384,7)

func _hull(p: Pixels) -> void:
	# Riveted belly seated on stacked blocks with paired shores.
	for i in range(0,260,2):
		var x := 83+i
		var drop := roundi(32*(1-pow(absf(i-130)/130,2)))
		p.box(x,0,2,25+drop,"241e31")
		p.box(x,0,2,20+drop,"513044")
		p.box(x,0,2,14+drop,"874448")
		p.box(x,10+drop,2,2,"b05c4a")
		p.box(x,17+drop,2,1,"ab6052")
		if i%12==0:p.box(x,13+drop,1,1,"e38c5c")
		if i%42<4:p.box(x,0,2,21+drop,"452839")
		if i%6==0 and drop>16:p.box(x,5+drop,1,1,"af6453")
		if drop>11:p.box(x,7+drop,2,1,"60313d")
		if i%42==4 and drop>10:p.box(x,23,1,drop-4,"b4624f")
	for x in [157,207,257]:
		p.cut(x,22,14,6,"592f3a",2)
		p.box(x+2,23,10,3,"311f31")
		p.box(x+3,27,8,1,"ca7653")
	p.box(183,54,60,5,"1f1d2c")
	for x in [108,304]:
		for j in 23:
			var offset := j if x==108 else -j
			p.box(x-offset,39+j*2,10,3,"252436")
			p.box(x-offset+2,39+j*2,2,3,"a16b56")
		p.box(x-4,38,20,5,"372938")
		p.box(x-4,39,20,1,"b37a5e")
	for x in [160,250]:
		for j in 7:
			p.box(x-j,53+j*5,18+2*j,5,"232134")
			p.box(x-j+1,54+j*5,16+2*j,3,"644452")
			p.box(x-j+1,54+j*5,6,3,"966859")

func _house(p: Pixels,x: int,y: int,w: int,h: int,ink: String) -> void:
	p.box(x,y,w,h,"292536")
	p.box(x+2,y+3,w-4,h-5,ink)
	p.box(x-2,y,w+4,4,"282638")
	p.box(x-2,y,w+4,1,"c18a6e")
	p.box(x+5,y+6,12,h-6,"332938")
	p.box(x+6,y+7,9,h-8,"87504a")
	p.box(x+6,y+8,2,h-9,"c8835b")
	p.box(x+12,y+h-8,2,2,"ffdd94")
	var n := int((w-24)/7)
	for i in n:
		p.box(x+20+7*i,y+6,6,10,"332937")
		p.box(x+21+7*i,y+7,5,7,"ffce82" if i%3 else "d98655")
		p.box(x+21+7*i,y+10,5,1,"995454")
	p.box(x+18,y+15,w-19,2,"452f40")
	p.glow(x+24,y+10,26,20,"ffad4f55")

func _homes(p: Pixels) -> void:
	for x in [29,71,113,155,207,249,291,333]:_house(p,x,62,40,24,"615263")
	for x in [15,72,129,223,280,337]:_house(p,x,74,54,30,"785054")
	# The near wall returns across the direct route.
	_house(p,204,86,69,34,"5c4957")
	p.box(194,91,12,29,"3a3246")
	p.pipe(196,90,5,29)
	p.box(192,118,81,3,"382d3e")
	p.box(192,118,81,1,"d89b64")
	for x in [100,157,250]:
		p.box(x,95,9,6,"603341")
		for i in 4:p.box(x+i*2,90-i%3,2,6+i%3,"869059" if i%2 else "596c55")
	# Clothes hung across a window, clear of the path.
	p.box(65,78,63,1,"34283b")
	for i in 4:
		var x := 74+i*12
		p.box(x,79,9,9+i%2*4,["cf9573","6e9393","ded1a3","95494e"][i])
		p.box(x+2,78,1,9,"52344860")

func _bed(p: Pixels) -> void:
	p.box(0,63,81,71,"302635")
	p.box(0,66,77,58,"72434a")
	p.box(3,67,65,42,"ae6350")
	p.box(0,61,85,6,"342639")
	p.box(0,62,85,2,"c47e56")
	p.box(70,66,7,60,"4c3541")
	p.box(71,66,2,60,"dd955c")
	p.box(44,66,1,12,"332638")
	p.cut(39,76,11,6,"653a39",2)
	p.box(40,81,9,2,"fff1aa")
	p.glow(44,83,46,39,"ffb345ac")
	p.box(0,107,62,18,"482e3a")
	p.cut(0,98,61,12,"e7b57b",2)
	p.cut(3,93,20,7,"ffe0a2",2)
	p.cut(24,96,38,13,"48626b",2)
	for x in [27,30,54]:p.box(x,97,2,11,"78a099")
	for x in range(0,61,15):
		p.box(x,110,14,11,"a96049")
		p.box(x,110,14,2,"e7a467")
	for x in [17,38]:p.box(x,112,5,2,"392b36")
	p.box(0,118,61,1,"804543")
	p.box(0,121,62,2,"281e2e")
	p.box(0,101,24,1,"fbd79d")
	p.box(31,99,20,1,"6f9190")
	for x in [3,55]:p.box(x,120,3,4,"b8754d")
	p.box(0,124,81,4,"35293a")
	for x in [75,86,102,110]:
		var w := 10 if x<100 else 7
		p.cut(x,124,w,6,"342437")
		p.box(x+1,124,w-3,4,"b34e42" if w==7 else "41616b")
		p.box(x+2,123,w-3,3,"ab6655" if w==7 else "708894")
		p.box(x+3,123,w-5,2,"312535")
		p.box(x+1,127,3,1,"f2b272")
		p.box(x,129,w,1,"efb776")

func _vent(p: Pixels) -> void:
	p.box(273,84,GAP,29,"393647")
	p.box(274,83,24,2,"e4a563")
	p.box(277,86,2,21,"6e5c63")
	p.box(281,88,15,17,"29293b")
	p.box(281,105,15,1,"ba845d")
	for y in [109,115,122]:p.box(274,y,24,2,"846357")
	p.box(299,58,85,74,"222333")
	p.box(302,60,82,68,"414153")
	p.pipe(303,59,6,69)
	p.pipe(375,56,7,74)
	p.cut(312,65,61,34,"201d2d",2)
	for y in range(68,95,5):
		p.box(314,y,57,3,"895053")
		p.box(314,y,57,1,"de8557")
	p.box(312,94,61,3,"ba7559")
	p.glow(341,93,48,25,"ff80473b")
	for i in 3:p.pipe(311,111+i*5,66,4)

func _bellows(p: Pixels) -> void:
	var x := 276 if sideways else 159
	var y := 101 if sideways else 107
	var w := LOAD.y if sideways else LOAD.x
	p.cut(x-2,y+22,w+5,4,"291f31a0",1)
	p.cut(x,y,w,24,"201f30",2)
	p.box(x+2,y+2,w-4,19,"977160")
	p.box(x+2,y+2,w-4,2,"ffc979")
	for i in range(4,w-4,3):
		p.box(x+i,y+5,2,15,"423144")
		p.box(x+i,y+5,1,14,"c47349")
	for i in [2,w-6]:
		p.box(x+i,y+2,4,20,"38404c")
		p.box(x+i,y+2,1,19,"89a0a0")
		p.box(x+i+1,y+8,2,2,"ffbc67")
	p.box(x+6,y+11,w-12,2,"392d3f")
	p.cut(x+int(w/2)-5,y-3,10,5,"242233")
	p.box(x+int(w/2)-3,y-2,6,2,"967562")
	p.box(x+int(w/2)-2,y+10,4,4,"e4aa63")
