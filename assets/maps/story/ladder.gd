extends Node2D

const Pixels = preload("res://assets/maps/pixels.gd")
const STREET := ["close","street","turn"]
const DAY := ["consult","fill","remove"]
var beat := ""
var age := 0.0
var visitor
var returning := false
var filled := false
var scroll := 0

func _ready() -> void:
	for key in ["Street","Shutters","Rail","Ladder","Window","Booth","Form","Details","Bottom","Ticket"]:
		var part := Pixels.new()
		part.name = key
		add_child(part)
		part.draw.connect(_paint.bind(part))
	present("street",false,null)

func present(cue: String, advancing: bool, actor) -> void:
	beat = cue
	age = 0.0 if advancing else 5.0
	visitor = actor
	returning = advancing and beat=="turn" and is_instance_valid(actor)
	if returning:
		actor.play({"enter_from":{"minato":145}},Vector2(105,43),"stand",true,true)
	for part in [$Street,$Shutters,$Rail,$Ladder]:part.visible = beat in STREET
	$Window.visible = beat not in STREET
	$Booth.visible = $Window.visible
	$Form.visible = beat in DAY
	$Details.visible = beat in ["scroll","buy"]
	$Window.queue_redraw()
	_update()
	set_process(advancing and beat not in ["street","alone","consult"])

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		set_process(false)
		return
	age += delta
	if returning and is_instance_valid(visitor) and not visitor._walking:
		returning = false
		visitor.play({"enter_from":{"minato":105},"expressions":{"minato":"收声"}},Vector2(145,43),"stand",false,true)
	_update()
	if age>=1.6 and not returning:set_process(false)

func _update() -> void:
	filled = (beat=="fill" and age>=0.45) or (beat=="remove" and age<0.35)
	scroll = 24 if beat=="buy" else clampi(int((age-0.2)*32),0,24)
	$Bottom.visible = $Details.visible and scroll==24 and (beat!="buy" or age<0.72)
	$Ticket.visible = beat=="buy" and age>=0.9
	for part in [$Form,$Shutters,$Details]:
		if part.visible:part.queue_redraw()

func _paint(p: Pixels) -> void:
	match p.name:
		"Street": _street(p)
		"Shutters":
			for i in 3:
				var x := 125+i*90
				var h := 68 if beat!="close" else 25+clampi(int((age-0.28*i)*58),0,43)
				p.box(x,32,79,h,"423646")
				for j in range(0,h-3,5):
					p.box(x+1,32+j,77,3,"6e5459")
					p.box(x+2,32+j,76,1,"946b62")
					p.box(x+5,33+j,2,2,"a87a66")
				p.box(x,29+h,79,3,"261f32")
				p.box(x+2,32,2,h-3,"452f40")
				p.box(x+75,32,2,h-3,"4b3240")
				for k in [8,14,58,65]:
					p.box(x+k,24+h-k%6,4,1,"af8070")
				p.box(x+35,28+h,10,3,"b58d6e")
		"Rail":
			for x in range(6,100,30):
				p.box(x,80,5,40,"242335")
				p.box(x+1,80,2,40,"a36d58")
				p.box(x-2,118,9,3,"242134")
			for y in [79,97]:
				p.box(0,y,101,6,"292336")
				p.box(0,y,101,2,"d69969")
				for x in range(3,101,8):p.box(x,y+2,2,2,"f3c084")
		"Ladder":
			for i in 13:
				for x in [234,257]:
					p.box(x-i,34+i*6,5,7,"352132")
					p.box(x-i,34+i*6,3,6,"c68853")
					p.box(x-i,34+i*6,1,6,"ffcd80")
				if i%2==1:
					p.box(237-i,36+i*6,20,4,"452e3a")
					p.box(237-i,36+i*6,20,2,"dc9d63")
		"Window": _window(p)
		"Booth": _booth(p)
		"Form":
			for month in 12:
				for side in 2:
					var x := 202+(month%6)*11
					var y := 44+int(month/6.0)*22+side*8
					p.box(x,y,9,7,"739499")
					p.box(x+1,y+1,7,5,"263d4c")
					if filled and side==0:p.box(x+2,y+2,5,3,"ffc475")
		"Details":
			# Abstract entries move up behind a fixed bezel.
			for j in 8:
				var y := 45+j*7-scroll
				if y<44 or y>79:continue
				p.box(203,y,4,4,"d5aa74")
				p.box(211,y,30+(j*11)%20,2,"81aaa9")
				p.box(211,y+3,21,1,"54777e")
			p.box(267,44,2,38,"1f2538")
			p.box(267,44+scroll,2,14,"ffc27b")
		"Bottom":
			p.cut(165,63,26,12,"f8b669",2)
			p.box(170,68,16,2,"864a45")
		"Ticket":
			# A separate close-up beside the exit, away from the service counter.
			p.cut(298,96,73,38,"221e2d",4)
			p.cut(300,98,69,34,"84504b",3)
			p.box(304,100,61,3,"e0a269")
			p.cut(310,105,48,8,"292536",2)
			p.box(313,106,42,1,"ab7061")
			p.box(360,106,4,3,"8fcab7")
			p.draw_set_transform(Vector2(112,0))
			p.cut(207,108,30,18,"211e2c",2)
			p.cut(208,108,28,16,"ffe0a0",2)
			p.box(210,110,24,3,"bb6046")
			for y in range(114,124,2):p.box(228,y,1,1,"875142")
			for x in [211,213,216,217,220,223]:p.box(x,116,1,5,"60404a")

func _street(p: Pixels) -> void:
	p.box(0,0,384,216,"282738")
	for i in 14:p.box(0,20+5*i,124,5,Color("414765").lerp(Color("c98067"),i/14.0).to_html(false))
	for i in 9:
		var y := 32+(i*19)%22
		p.box(i*14,y,13,59,"35334a")
		for j in 5:p.box(i*14+4,y+3+j*6,6,2,"d99766" if (i+j)%4==0 else "61647a")
	# The lit foyer is across the bend. Its interior is hidden.
	p.box(13,52,66,31,"282639")
	for x in range(18,76,10):
		p.box(x,58,8,22,"83a4a1")
		p.box(x,59,8,4,"ffdd94")
		p.box(x,69,8,2,"4d5965")
	p.box(10,51,72,4,"a5765a")
	p.box(12,52,69,1,"ffe2a1")
	p.glow(45,64,57,29,"fac7794d")
	for j in 34:
		p.box(62+j*2,79+j,39,1,"8f6861")
		p.box(61+j*2,79+j,2,1,"e49d67")
	p.box(114,20,270,82,"302337")
	for i in 3:
		var x := 125+i*90
		p.box(x,32,79,68,"89524a")
		for k in 5:
			p.box(x+4+k*15,58,12,36,"4b3845")
			p.box(x+5+k*15,60,10,14,"ecab62")
		p.box(x,78,79,4,"402d39")
		p.box(x-4,21,87,10,"8f4740")
		p.box(x-3,28,85,2,"e3985c")
		p.pipe(x-8,29,5,72)
	# The pavement bends left and narrows past the last shops.
	for j in 4:
		var x := 71+j*11
		var y := 57+j*5
		p.box(x,y,10,24+j*2,"2c273b")
		p.box(x+1,y+2,7,13+j*2,"784951")
		for k in range(3,14+j*2,3):p.box(x+1,y+k,7,1,"a26c5a")
		p.box(x-1,y,11,2,"d09264")
	p.box(0,101,384,115,"4e4050")
	for y in range(102,216,13):
		p.box(0,y,384,1,"302839")
		p.box(0,y+1,384,1,"765657")
		for x in range(y%2*32,384,64):p.box(x,y,1,13,"352939")
	for x in [116,295]:
		p.cut(x-4,34,11,15,"372538",2)
		p.cut(x-2,36,7,11,"ffb752",2)
		p.box(x,37,3,9,"ffe5a1")
		p.glow(x,43,34,39,"ff9a407a")
	for j in 24:
		p.box(109-j*2,101+j,4,1,"b07958")
		p.box(115-j*2,101+j,2,1,"302637")
	p.cut(316,110,41,12,"2a2334",2)
	for x in range(319,355,4):p.box(x,112,2,8,"715359")
	p.glow(196,116,115,29,"ff99412d")

func _window(p: Pixels) -> void:
	var day := beat in DAY
	p.box(0,0,384,216,"373043")
	for i in 16:
		var a := Color("779da5" if day else "282944")
		var b := Color("f5cb92" if day else "99605d")
		p.box(0,20+5*i,384,5,a.lerp(b,i/16.0).to_html(false))
	for i in 20:
		var x := i*20
		var y := 38+(i*19)%32
		p.box(x,y,18,68,"515166" if day else "2a293d")
		p.box(x+2,y-4,9,5,"444257")
		for j in 6:p.box(x+5,y+4+j*6,7,2,"f6ba7c" if (j+i)%3==0 else "6e7485")
	p.box(0,74,384,6,"29273b")
	p.box(0,74,384,2,"c68a65")
	for x in range(0,384,48):p.pipe(x,19,7,83)
	p.box(0,93,384,123,"554557" if day else "373243")
	for y in range(95,216,14):
		p.box(0,y,384,1,"262439")
		p.box(0,y+1,384,1,"705763")
	p.glow(72,70,88,90,"ffc27447" if day else "53749a33")
	# The public exit stays lit.
	p.box(303,29,62,68,"242335")
	for x in [307,335]:
		p.box(x,34,26,58,"41606b")
		p.box(x+2,36,22,39,"779393")
		p.box(x+3,66,20,2,"f7bd70")
	p.box(308,30,51,3,"ffda8b")
	p.glow(335,32,55,28,"ffc56b47")

func _booth(p: Pixels) -> void:
	p.box(93,22,196,82,"241f30")
	p.box(99,27,184,70,"634958")
	p.box(104,29,173,65,"3d3a4b")
	for x in [94,280]:
		p.box(x,25,9,98,"292437")
		p.box(x+1,25,3,95,"986c60")
	p.box(93,21,196,9,"302839")
	p.box(104,30,172,3,"ffcf86")
	p.glow(154,37,96,36,"ffbf6948")
	for y in range(48,77,4):p.box(107,y,10,2,"232333")
	p.cut(158,37,116,54,"1c1e30",3)
	p.box(161,40,34,47,"35495b")
	p.box(199,40,72,47,"293e50")
	for j in 4:p.box(165,45+4*j,23-j*3,2,"739e9f")
	p.box(157,92,133,34,"453443")
	p.box(156,92,135,5,"c88257")
	p.box(157,92,132,2,"ffcf85")
	p.box(161,98,125,3,"2b2131")
	for x in [162,273]:
		p.box(x,103,9,19,"392f3d")
		p.box(x+1,104,2,17,"755153")
	for y in range(106,119,3):p.box(184,y,69,1,"302737")
	p.box(264,105,3,3,"8fcab7")
	p.box(158,125,131,2,"251f30")
