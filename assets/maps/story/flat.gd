extends Node2D

const Pixels = preload("res://assets/maps/pixels.gd")
const TAPE_X := 289
var elapsed := 0.0
var zoom := 0
var age := 0.0
var enlarging := false

func _ready() -> void:
	for key in ["Sky","Water","Ferry","Room","Paper","Commute"]:
		var layer := Pixels.new()
		layer.name = key
		add_child(layer)
		layer.draw.connect(_paint.bind(layer))
	$Commute.position.y = -12
	$Commute.hide()

func present(row: Dictionary, advancing: bool) -> void:
	if row.get("south_window",false):
		elapsed = 0.0
		$Ferry.queue_redraw()
	var cue: String = row.get("commute","")
	$Commute.visible = cue!=""
	enlarging = advancing and cue=="zoom"
	age = 0.0
	zoom = 0 if enlarging else 2
	$Commute.queue_redraw()

func _process(delta: float) -> void:
	if not is_visible_in_tree():return
	var before := int(elapsed*8)
	elapsed += delta
	if before!=int(elapsed*8):
		$Paper.queue_redraw()
		if elapsed<26:$Ferry.queue_redraw()
	if enlarging:
		age += delta
		var level := int(age>=0.22)+int(age>=0.48)
		if level!=zoom:
			zoom = level
			$Commute.queue_redraw()
			enlarging = zoom<2

func _paint(p: Pixels) -> void:
	match p.name:
		"Sky": _sky(p)
		"Water": _water(p)
		"Ferry": _ferry(p)
		"Room": _room(p)
		"Paper": _paper(p)
		"Commute": _map(p)

func _sky(p: Pixels) -> void:
	p.box(0,0,384,216,"565668")
	for i in 22:
		p.box(20,15+i*4,300,4,Color("79a0ac").lerp(Color("ffce91"),minf(1,i/12.0)).to_html(false))
	p.glow(86,45,80,52,"ffde9b9b")
	for a in [[45,35,44],[73,33,22],[176,42,50],[191,39,22],[247,29,41]]:
		p.box(a[0],a[1],a[2],2,"ffebba95")
	for i in 24:
		var x := 23+i*12
		var y := 44+(i*17)%15
		p.box(x,y,11,48,"827785")
		p.box(x,y,3,41,"b89183")
		p.box(x+3,y-3,5,3,"827785")
		for j in 3:p.box(x+5,y+3+j*4,4,1,"ffd796")
	for x in range(40,310,51):
		p.box(x,60,6,16,"524f64")
		p.box(x-3,60,12,4,"665d6c")
	p.box(22,56,290,6,"46495e")
	p.box(22,56,290,1,"f2b679")
	for x in range(24,310,13):p.box(x,58,10,2,"82737c")
	for x in [30,108,199,231,273]:
		var y: int = 65+x%9
		p.box(x,y,29,36,"434459")
		p.box(x,y,6,36,"825e62")
		p.box(x-1,y,31,2,"e19b6c")
		p.box(x+8,y-5,11,5,"565369")
		p.box(x+8,y-5,11,1,"f4b578")
		for i in 3:p.box(x+9,y+5+5*i,16,2,"8f7674")

func _water(p: Pixels) -> void:
	for i in 7:
		p.box(35,73+i*4,235,4,Color("84b4b0").lerp(Color("36647a"),i/6.0).to_html(false))
	for i in 63:
		p.box(36+i*37%220,74+i*7%23,3+i%10,1,"fbd6a0" if i%3==0 else "9ec5bc")

func _ferry(p: Pixels) -> void:
	var x := 56+int(elapsed*8)
	if x<255:
		for j in 3:p.box(x-12+j*5,87+j,19-j*4,1,"fff0c4")
		p.cut(x,83,26,5,"303b51",2)
		p.box(x+4,79,16,5,"ffda98")
		p.box(x+3,78,17,2,"b45340")
		for i in 3:p.box(x+6+i*4,81,3,2,"475564")
	for a in [[62,47],[73,42],[81,45]]:
		p.box(a[0],a[1],2,1,"48505e")
		p.box(a[0]+2,a[1]+1,2,1,"48505e")
		p.box(a[0]+4,a[1],2,1,"48505e")

func _room(p: Pixels) -> void:
	p.box(0,0,384,21,"382e41")
	p.box(0,21,32,87,"654552")
	p.box(294,21,90,87,"94605a")
	p.box(300,21,54,87,"d68e63")
	p.box(303,21,47,87,"f6b675")
	p.box(309,21,2,87,"ffda91")
	p.box(354,21,30,87,"513b4a")
	p.pipe(360,21,7,86)
	p.box(0,97,384,20,"905855")
	p.box(0,110,384,7,"563748")
	p.box(0,117,384,99,"694855")
	for y in range(117,216,10):
		p.box(0,y,384,1,"3f3041")
		p.box(0,y+1,384,1,"9f6557")
		for x in range(y*3%83,384,83):p.box(x,y,1,10,"442f41")
	for i in 85:
		var x := 36+i*2
		p.box(x,117+i,254,1,"ffb65b60")
		for j in [69,138,218]:p.box(x+j,117+i,9,1,"673b495f")
	for x in [29,101,153,174,247,288]:
		p.box(x,21,8,77,"352e40")
		p.box(x+1,21,4,77,"885551")
		p.box(x+1,21,1,77,"ffc378")
		p.box(x+6,21,1,77,"d58554")
	for y in [22,93]:
		p.box(29,y,267,5,"372c40")
		p.box(30,y,264,1,"f6ad64")
		p.box(30,y+2,264,1,"986057")
	for x in [39,111,185,258]:
		p.box(x,27,29,66,"c1edef18")
		for i in 30:
			p.box(x+i,86-i*2,3,5,"ffe7ac3b")
			p.box(x+i+4,88-i*2,1,4,"fff1b938")
	p.cut(22,97,280,7,"422d3e")
	p.box(23,97,278,2,"ffcc80")
	p.box(24,99,276,2,"c57e54")
	p.cut(178,65,5,14,"30293a")
	p.box(179,66,2,10,"f8b763")
	p.glow(167,74,46,64,"ffbb583c")
	# Short tape left by the next viewers.
	p.box(TAPE_X,121,52,2,"3b2a39")
	p.box(TAPE_X,119,50,3,"ffd179")
	for i in 16:p.box(TAPE_X+1+3*i,119,1,1+i%2,"945142")
	p.cut(TAPE_X+45,112,14,11,"372939",2)
	p.cut(TAPE_X+47,113,10,8,"c76c41",2)
	p.box(TAPE_X+50,115,4,4,"613e48")

func _paper(p: Pixels) -> void:
	var lift := 3+roundi(2*sin(elapsed*3)+sin(elapsed*5))
	p.box(181,96,24,2,"68453d")
	p.box(181,94,23,2,"fff1c6")
	for i in 13:
		var y := 94-roundi(lift*i*i/144.0)
		p.box(204+i,y,1,3,"e9ac6f")
		p.box(204+i,y,1,1,"fff2c7")

func _map(p: Pixels) -> void:
	p.box(192,104,13,26,"3a3040")
	p.box(193,108,3,19,"886161")
	p.box(199,108,4,19,"513d4a")
	p.cut(178,127,42,5,"33293b",2)
	p.cut(156,64,86,47,"282536",3)
	p.cut(158,66,82,43,"685664",2)
	p.box(161,69,76,36,"98d1dc")
	# Enlarge around the unscheduled water, independently of the view outside.
	var scale_factor: float = [1.0,1.45,2.0][zoom]
	for j in 36:
		var edge := 174+roundi((25+floorf((j-18)/scale_factor/5)*3)*scale_factor)
		if edge<237:p.box(edge,69+j,237-edge,1,"efe1ae")
		if edge<233:
			p.box(edge,69+j,2,1,"75a99f")
			p.box(edge+4,69+j,1,1,"fff3ca")
		if edge<225 and j%8==2:p.box(edge+5,69+j,230-edge,1,"fff2cf")
		if edge<221:p.box(228,69+j,2,1,"c5b890")
	for i in 5:
		var x := 174+roundi((28+i*3)*scale_factor)
		var y := 87+roundi((i*7-14)*scale_factor)
		if x>233 or y<72 or y>101:continue
		if i<4 and y<90:p.box(x,y,2,roundi(7*scale_factor),"a36c52")
		p.box(x-2,y-2,5,5,"77575b")
		p.box(x-1,y-1,3,3,"f9c680")
	p.box(162,70,73,1,"cbebda")
	p.box(227,107,5,1,"fdb877")
