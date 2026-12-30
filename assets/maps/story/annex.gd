extends Node2D

# A local overlay. The parent keeps the bar, the original stove and the cast.
const Pixels = preload("res://assets/maps/pixels.gd")
const WALL := 220
const POT := 366
var mode := ""
var tick := 0
var elapsed := 0.0

func _ready() -> void:
	for key in ["Wall","Door","Wet","Kitchen","Opening","Boxes","Ladle","FarPot","NearPot","Recount","Carton"]:
		var part := Pixels.new()
		part.name = key
		add_child(part)
		part.draw.connect(_paint.bind(part))
	# Keep the paper, strike-through and carton together above the choices at y=356.
	$Recount.position.y = -6
	$Carton.position.y = -6
	present("")

func present(page: String, last := false) -> void:
	mode = page
	elapsed = 0.0
	tick = 0
	visible = page in ["kitchen","rent","sublet"]
	set_process(visible)
	if not visible:return
	var rented := page in ["rent","sublet"]
	$Wall.show()
	$Door.visible = not rented
	$Wet.visible = not rented
	for part in [$Kitchen,$Opening,$Boxes,$Ladle,$NearPot]:part.visible = rented
	$FarPot.visible = page=="rent"
	$Recount.visible = page=="sublet"
	$Carton.visible = $Recount.visible and last
	for part in get_children():part.queue_redraw()

func _process(delta: float) -> void:
	if not is_visible_in_tree():return
	elapsed = fmod(elapsed+delta,4.0)
	var frame := int(elapsed*15)
	if tick==frame:return
	tick = frame
	for part in [$Wet,$NearPot,$FarPot]:
		if part.visible:part.queue_redraw()

func _paint(p: Pixels) -> void:
	match p.name:
		"Wall":
			p.box(WALL,22,65,87,"372837")
			for y in range(29,106,7):
				for x in range(WALL,281,9):
					p.box(x,y,8,6,"675050" if (x+y)%3 else "795953")
					p.box(x,y,8,1,"976c57")
			p.box(WALL,22,64,7,"422536")
			p.box(WALL,26,64,1,"bc7950")
			p.pipe(221,26,5,83)
			p.box(227,100,56,9,"46323d")
			p.box(227,100,56,2,"a16a4b")
			for x in [232,275]:
				for y in [38,90]:p.box(x,y,2,2,"352436")
		"Door":
			# Before signing, the adjacent range is seen past the door jamb.
			p.box(284,21,100,139,"201e2e")
			p.box(290,28,88,104,"414251")
			for y in range(42,102,7):
				for x in range(293,373,10):
					p.box(x,y,9,6,"51545c")
					p.box(x,y,9,1,"697578")
			p.pipe(300,26,12,28)
			p.pipe(356,26,12,28)
			p.box(294,42,80,15,"262938")
			for y in range(45,53,3):p.box(298,y,69,1,"495362")
			p.box(298,54,72,2,"ffdb91")
			p.glow(333,55,53,26,"f8b45c65")
			p.pipe(298,64,71,4)
			for x in [284,376]:
				p.box(x,21,8,114,"362a39")
				p.box(x+1,22,4,109,"94605a")
				p.box(x+1,22,1,109,"e2a265")
			for y in [38,111]:
				p.box(283,y,10,6,"2e2634")
				p.box(284,y+1,6,2,"d08b58")
			p.box(369,29,7,102,"503843")
			p.box(371,30,2,100,"a06b54")
			p.cut(367,76,8,23,"241d2e")
			p.box(368,78,3,19,"f6b566")
			p.box(363,78,8,3,"cd8351")
			p.box(363,94,8,3,"cd8351")
			p.box(284,22,100,6,"4b3440")
			p.box(284,26,100,1,"bf8058")
			p.box(292,94,75,28,"252536")
			p.box(292,95,74,6,"65565a")
			p.box(293,95,73,1,"dfaa70")
			for x in [297,334]:
				p.box(x,104,29,16,"41424e")
				p.box(x+5,107,18,3,"262330")
				for y in range(114,120,3):p.box(x+3,y,23,1,"2c2c38")
			p.box(292,122,77,9,"644b51")
			p.box(292,126,77,1,"342739")
			for i in 9:
				p.box(301-i,122+i,2,1,"342739")
				p.box(354+i,122+i,2,1,"342739")
			p.box(283,131,101,4,"916354")
			p.box(292,122,77,9,"644b51")
			p.box(292,126,77,1,"342739")
			for i in 9:
				p.box(301-i,122+i,2,1,"342739")
				p.box(354+i,122+i,2,1,"342739")
			p.box(283,131,101,1,"ecac6c")
			_range(p,330,92)
		"Wet":
			p.cut(314,85,32,7,"211f2c",3)
			p.cut(317,86,25,4,"68858a")
			p.box(320,86,12,1,"fcda99")
			p.box(335,88,5,1,"a5c6bd")
			for x in [311,315,344]:p.box(x,92,3,1,"99b0a5")
			_steam(p,330,84,2)
		"Kitchen":
			p.box(228,34,54,60,"252736")
			for x in range(229,279,8):
				for y in range(43,80,6):
					p.box(x,y,7,5,"505363")
			p.box(230,38,49,4,"704e46")
			p.box(232,40,45,2,"ffda8d")
			p.glow(255,46,31,20,"ffab5270")
			p.pipe(232,48,47,3)
			p.box(229,78,50,14,"44313b")
			p.box(230,78,48,2,"be835b")
			_range(p,247,76)
		"Opening":
			for x in [226,278]:
				p.box(x,30,6,68,"271d2d")
				p.box(x+1,31,3,65,"8f5443")
				p.box(x+1,31,1,65,"f5aa60")
			p.box(225,31,59,6,"37202c")
			p.box(225,32,59,2,"bd7952")
			p.cut(223,90,62,9,"2b1c2b",2)
			p.box(224,90,60,2,"ffcd81")
			p.box(224,92,60,3,"ba6843")
			p.box(229,96,50,1,"7e4540")
		"Boxes":
			for i in 3:
				var y := 85-4*i
				p.cut(257,y,20,5,"4c3341")
				p.box(258,y,18,2,"f4ca8b")
				p.box(259,y+2,16,2,"b47652")
				p.box(263,y,3,2,"ffe4a6")
		"Ladle":
			for i in 19:
				p.box(342+int(i/3.0),62+i,3,2,"251e2b")
				p.box(342+int(i/3.0),62+i,1,1,"cd9060")
			p.cut(344,80,10,9,"332939",2)
			p.cut(345,80,8,7,"bf9470",2)
			p.box(347,81,4,4,"775654")
			p.box(346,86,5,1,"ffce85")
		"FarPot":_pot(p,247,76)
		"NearPot":_pot(p,POT,104)
		"Recount":
			# The order changes on the following line.
			p.cut(224,108,28,15,"412939",2)
			p.cut(225,107,26,14,"f7d799",2)
			for y in [110,113,116]:p.box(228,y,18,1,"8c5b4e")
			p.cut(209,109,12,10,"352335",2)
			p.cut(210,110,10,7,"e09644",2)
			p.box(213,112,4,3,"714240")
			p.box(219,115,3,2,"dbbd74")
		"Carton":
			for j in 17:p.box(229+j,110+int(j/4.0),2,1,"af493d")
			p.cut(258,101,23,19,"37212c",2)
			p.box(259,102,21,15,"b6754e")
			p.box(260,102,19,3,"f2b768")
			p.box(267,102,4,15,"e8b982")

func _range(p: Pixels,x: int,y: int) -> void:
	p.box(x-14,y,28,6,"252432")
	p.box(x-12,y+2,24,3,"514654")
	p.box(x-10,y+2,4,1,"a5b5a4")

func _pot(p: Pixels,x: int,y: int) -> void:
	p.cut(x-11,y-15,22,14,"312636",2)
	p.box(x-10,y-12,20,9,"9d6652")
	p.box(x-9,y-11,4,8,"e3a267")
	p.box(x+6,y-11,3,8,"74414a")
	p.box(x-14,y-10,4,3,"2b2031")
	p.box(x+10,y-10,4,3,"2b2031")
	p.box(x-11,y-15,22,2,"ffdf97")
	p.box(x-9,y-15,18,1,"b46039")
	for j in 4:
		var h := (tick+j*3)%4
		p.box(x-8+j*5,y-15-h,2,2,"fff2b8")
		p.box(x-9+j*5,y-2,3,2,"ed7842")
		p.box(x-8+j*5,y-1,2,2,"ffdc72")
	p.glow(x,y-1,18,9,"ff883d48")
	_steam(p,x,y-17,3)

func _steam(p: Pixels,x: int,y: int,count: int) -> void:
	for j in count:
		var rise := (tick+j*7)%20
		var curl := roundi(sin(rise*0.5)*2)
		p.box(x-5+j*5+curl,y-rise,2,4,"ffedc88c" if rise<12 else "ffe8be46")
