extends Node2D

# Optional reverse shot. Only the review scene mounts it over after_c.
const Pixels = preload("res://assets/maps/pixels.gd")
const LINE := 163
const SILL := 181
const TURN := 222
const DESK := 253
const PAGE := Rect2i(282,73,27,17)

func _ready() -> void:
	for key in ["Waiting","Frame","Counter","Page","Partition","Table","Photo","Shift","Returned"]:
		var part := Pixels.new()
		part.name = key
		add_child(part)
		part.draw.connect(_paint.bind(part))
	$Shift.hide()
	$Returned.hide()

func _paint(p: Pixels) -> void:
	match p.name:
		"Waiting": _waiting(p)
		"Frame": _frame(p)
		"Counter": _counter(p)
		"Page":
			# Blank stock only. The partition must cover even the bottom edge.
			p.box(PAGE.position.x,PAGE.position.y,PAGE.size.x,PAGE.size.y,"ffe5b2")
		"Partition":
			p.cut(271,43,52,65,"211e30",3)
			p.box(273,45,48,60,"455863")
			p.box(275,46,44,15,"799392")
			p.box(275,47,44,2,"abd1bd")
			p.box(275,51,44,1,"95b3ac")
			p.box(274,62,46,3,"293541")
			for x in range(276,320,5):
				p.box(x,66,3,35,"394954")
				p.box(x,66,1,35,"596b6c")
			p.box(272,46,2,57,"d59463")
			p.box(268,103,58,5,"282437")
			p.box(269,104,56,1,"a27862")
		"Table":
			p.box(88,99,8,30,"2b2638")
			p.box(90,100,2,27,"856462")
			p.box(126,99,6,30,"292537")
			p.box(88,114,44,3,"4b3845")
			p.cut(79,89,62,13,"292337",2)
			p.box(80,90,60,7,"b47150")
			p.box(81,90,58,2,"ffd186")
			p.box(81,98,58,1,"884e46")
			p.box(83,127,54,3,"2b273a")
			p.glow(110,89,44,22,"ffb85647")
		"Photo": _photo(p)
		"Shift","Returned": _sleeve(p,p.name=="Returned")

func _waiting(p: Pixels) -> void:
	p.box(0,0,384,216,"322d40")
	for i in 16:
		p.box(0,20+i*5,172,5,Color("587489").lerp(Color("e6ac7a"),i/16.0).to_html(false))
	for i in 10:
		var x := i*18
		var y := 34+i*17%24
		p.box(x,y,17,55,"505267")
		p.box(x+4,y-4,7,4,"505267")
		p.box(x,y,3,45,"9c7570")
		for j in 5:p.box(x+6,y+4+j*6,7,2,"efb570" if (j+i)%4==1 else "74798a")
	for y in [58,64]:
		p.box(0,y,175,5,"313344")
		p.box(0,y,175,1,"efb879")
	for x in [0,34,83,131,161]:
		p.box(x,20,6,62,"292738")
		p.box(x+1,21,2,60,"9e7568")
	for x in [10,43,92,138]:
		for i in 15:
			p.box(x+i,67-i*2,3,3,"e3d8ba29")
			p.box(x+6+i,65-i*2,1,3,"e3d8ba21")
	p.box(0,76,176,32,"544354")
	p.box(0,76,176,5,"302539")
	p.box(0,76,176,1,"ab7566")
	p.pipe(0,101,175,6)
	p.box(0,108,384,108,"514858")
	for y in range(109,216,17):
		p.box(0,y,384,1,"30293e")
		p.box(0,y+1,384,1,"77616a")
		for x in range(y%2*25,384,51):p.box(x,y,1,17,"3b3345")
	for x in [LINE-4,LINE]:
		p.box(x,108,2,108,"e3a653")
	for i in 16:p.box(LINE-4,113+i*6,6,1,"715254")
	p.box(0,21,171,6,"302437")
	p.box(0,26,171,1,"bd8668")
	p.box(108,27,2,11,"32263a")
	p.cut(99,37,21,6,"36283a",2)
	p.box(102,42,15,2,"ffd681")
	p.glow(109,47,41,49,"ffbe696e")
	for j in 45:
		p.box(101-int(j/3.0),44+j,16+int(j/1.5),1,"ffd69415")

func _frame(p: Pixels) -> void:
	p.box(168,21,216,88,"272637")
	p.box(188,28,186,79,"46505f")
	for x in range(189,374,14):p.box(x,30,1,75,"363e50")
	p.box(189,78,183,27,"394152")
	p.box(189,78,183,3,"252536")
	p.box(189,78,183,1,"9f7463")
	p.box(187,108,197,25,"454354")
	p.box(187,122,197,1,"262636")
	p.box(171,21,12,91,"865654")
	p.box(174,23,3,86,"cb8658")
	p.box(181,25,5,83,"332b40")
	p.box(185,28,3,79,"9c7866")
	p.box(182,21,198,8,"2c2538")
	p.box(183,28,195,2,"b7876c")
	for y in [36,88]:
		p.box(171,y,10,6,"382c3a")
		p.box(172,y,8,2,"dca666")
	p.box(176,108,11,27,"231e31")
	p.box(177,109,7,25,"98776a")
	p.box(SILL,109,2,25,"ebbc82")
	for i in range(0,33,3):
		p.box(187+i,109+int(i/3.0),3,2,"7d726b")
	p.box(187,133,197,2,"262134")
	for x in [192,238]:
		p.pipe(x,32,5,46)
		p.box(x+1,34,2,40,"686577")
	p.box(198,32,37,2,"70677a")
	p.box(199,34,34,1,"948480")
	for i in 3:
		p.box(177,113+i*7,7,1,"504152")
		p.box(170,118+i*4,4,1,"91715c")
	for i in 12:
		p.box(186+i*6,116+i%4*3,5,1,"89776c73")
	p.box(167,24,21,3,"b57751")
	p.box(172,56,9,24,"382738")
	p.box(173,57,5,21,"a67557")
	p.box(174,59,2,15,"f2b571")
	p.glow(184,92,33,45,"ffc07721")

func _counter(p: Pixels) -> void:
	p.box(264,30,112,60,"202738")
	p.box(268,34,103,48,"395262")
	p.box(269,35,102,4,"91bbb4")
	p.glow(321,39,64,31,"85c6b94a")
	for x in [269,322,365]:
		p.box(x,39,5,47,"2b3347")
		p.box(x+1,39,1,47,"788884")
	for y in range(49,70,4):p.box(343,y,14,2,"1e3040")
	p.box(264,90,120,35,"312d41")
	p.box(264,90,120,6,"856561")
	p.box(264,90,120,2,"d6a473")
	p.box(265,98,119,3,"211e31")
	p.box(330,104,45,14,"252539")
	for j in 3:p.box(334,106+j*4,37,1,"52475b")
	p.pipe(374,30,8,95)

func _photo(p: Pixels) -> void:
	p.cut(93,76,35,20,"573741",3)
	p.cut(93,74,34,20,"e3b780",3)
	p.cut(95,75,30,17,"f8dea4",2)
	for x in [93,122]:
		for y in [74,89]:
			for i in 4:
				var w := 4-i if y==74 else i+1
				p.box(x+(5-w if x==93 else 0),y+i,w,1,"b78c6e")
			p.box(x+1,y+2,3,1,"fff1bb")
	p.box(99,91,17,1,"d6aa78")
	p.box(98,76,15,1,"fff1c8")
	p.box(119,88,4,1,"d9bb93")
	p.box(96,81,1,5,"dcbb8d")
	for i in 4:
		p.box(97+i,79-i,1,1,"b69674")
		p.box(122-i,79-i,1,1,"c39f77")
		p.box(97+i,88+i,1,1,"d4a77e")
		p.box(122-i,88+i,1,1,"c6a477")

func _sleeve(p: Pixels, returned: bool) -> void:
	var x := 109 if returned else 81
	var y := 72 if returned else 76
	p.cut(x,y,28,20,"302536",2)
	p.cut(x+1,y+1,26,17,"c68b61" if returned else "659592")
	p.box(x+2,y+2,24,13,"efd3a1")
	if returned:
		p.box(x+3,y-5,21,15,"b16b4f")
		p.box(x+5,y-3,17,9,"ffe5b6")
		p.box(x+2,y+6,24,11,"d49668")
		p.box(x+3,y+6,22,1,"ffca86")
	else:
		for j in 8:
			p.box(x+2+j,y+2+j,24-2*j,1,"85b0a1")
		p.box(x+18,y+9,6,9,"385462")
