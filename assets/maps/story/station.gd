extends Node2D

const Pixels = preload("res://assets/maps/pixels.gd")
var beat := ""
var age := 0.0
var mei
var gap := 0
var dusk := false

func _ready() -> void:
	for key in ["Sky","Hall","Prints","Letter","Roster","Shelf","Badge","Light","Water","Locker","Cable","Hatch","Shoes","Left","Right","Lace"]:
		var part := Pixels.new()
		part.name = key
		add_child(part)
		part.draw.connect(_paint.bind(part))
	present({},false,null)

func present(row: Dictionary, advancing: bool, visitor) -> void:
	beat = row.get("station","")
	mei = visitor
	# The approach is behind the drinks and in front of the wall roster.
	if mei and beat=="check":
		mei.reparent(self,false)
		move_child(mei,$Shelf.get_index())
	age = 0.0 if advancing else 9.0
	dusk = beat in ["lace","quote"]
	$Sky.queue_redraw()
	$Letter.visible = beat=="letter"
	$Roster.visible = beat in ["check","lit"]
	$Badge.visible = not dusk and beat!=""
	$Water.visible = beat in ["check","lit"]
	for part in [$Hatch,$Shoes,$Left,$Right]:part.visible = dusk
	set_process(advancing and beat in ["check","lace"])
	_update()

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		set_process(false)
		return
	age += delta
	_update()

func _update() -> void:
	$Locker.visible = beat=="check" and age<1.55
	$Cable.visible = $Locker.visible and age>=0.55
	$Light.visible = beat=="lit" or (beat=="check" and age>=1.95 and not (is_instance_valid(mei) and mei._walking))
	$Lace.visible = beat=="lace" and age<1.48
	gap = 0
	if $Lace.visible:
		# Two near closures, then reopen for inspection.
		gap = roundi(22*maxf(0,1-absf(fmod(age,0.74)-0.37)/0.29))
	$Left.queue_redraw()
	$Right.queue_redraw()
	if $Light.visible or (dusk and not $Lace.visible):set_process(false)

func _paint(p: Pixels) -> void:
	match p.name:
		"Sky":
			p.box(0,0,384,216,"30283e")
			for j in 15:
				var c := Color("644969" if dusk else "598697").lerp(Color("ff9661" if dusk else "ffdda0"),j/14.0)
				p.box(0,20+j*5,384,5,c.to_html(false))
			for i in 23:
				var x := 17*i
				var y := 42+i*19%26
				p.box(x,y,16,41,"515268")
				p.box(x+1,y,3,40,"936e70")
				for j in 4:p.box(x+6,y+4+j*6,6,2,"f9c587" if (i+j)%4==0 else "817986")
			p.box(0,63,384,6,"343249")
			p.box(0,63,384,1,"e5ac76")
		"Hall": _hall(p)
		"Prints":
			for x in [9,43,77]:
				# Dust and anchor sockets follow the tile seams.
				for j in 18:
					var dx := int(j/4.0)
					p.box(x-dx,107+j,29,1,"796562")
					p.box(x-dx,107+j,1,1,"b49073")
				for y in [112,113]:
					p.box(x-1,y,28,1,"66565b")
				p.box(x-4,124,23,1,"b39775")
				p.box(x+3,107,24,1,"a27e68")
				for dx in [2,23]:
					for dy in [2,13]:
						var leg: int = x+dx-int(dy/4.0)
						p.box(leg,107+dy,4,3,"4a3944")
						p.box(leg+1,108+dy,1,1,"caa279")
				for i in 4:p.box(x-4+i*7,127+i%2,4,1,"907366")
				p.box(x+13,91,6,6,"2c2637")
				p.box(x+14,92,4,2,"b57950")
				p.box(x+16,97,2,5,"242136")
				p.box(x+16,100,7,2,"242136")
				p.box(x+21,99,4,4,"ce8751")
		"Letter":
			p.box(78,73,22,6,"f8df9f")
			for i in 6:
				p.box(78+i*2,73+i,2,1,"c6875d")
				p.box(98-i*2,73+i,2,1,"c6875d")
			p.box(61,77,14,2,"283749")
			p.box(73,77,3,1,"ffdb89")
		"Roster":
			p.cut(260,41,74,37,"292738",2)
			p.box(263,44,68,31,"435566")
			for j in 6:
				p.box(266,46+j*5,59,3,"283645")
				p.box(274,46+j*5,1,3,"617181")
		"Shelf":
			p.box(251,114,114,12,"342539")
			p.box(252,114,112,3,"eda667")
			p.box(255,117,107,5,"925246")
		"Badge":
			p.cut(260,87,38,29,"211e32",3)
			p.cut(262,89,34,24,"c6a776",2)
			p.box(273,90,11,2,"645161")
			p.box(265,95,10,12,"795854")
			for j in 3:p.box(278,96+j*4,14,2,"82654f")
			p.box(263,108,32,4,"353044")
		"Light":
			p.box(265,109,28,2,"82ffcf")
			p.glow(279,110,25,12,"50ffbe66")
		"Water":
			for x in [309,327]:
				p.cut(x,93,13,21,"202535",2)
				p.box(x+2,95,9,16,"6596a3")
				p.box(x+3,98,7,5,"bce4de")
				p.box(x+4,99,3,3,"ffffff")
				p.box(x+7,102,3,3,"caede3")
				p.box(x+3,106,7,1,"8ec2c6")
				p.box(x+2,105,2,5,"aad6d3")
				p.box(x,94,13,2,"e9efda")
		"Locker": _locker(p)
		"Cable":
			p.box(82,91,24,5,"222237")
			p.box(103,92,4,35,"222237")
			p.box(104,96,1,30,"a27462")
			p.box(79,89,12,9,"bc7546")
			p.box(82,90,2,7,"ffbf69")
		"Hatch":
			p.cut(244,59,123,68,"211c2c",5)
			p.cut(247,62,117,61,"a85e43",4)
			p.cut(250,65,111,54,"553441",3)
			p.box(254,70,103,44,"252333")
			p.box(269,70,73,2,"ffdc99")
			p.glow(305,77,41,22,"ffad5d55")
			p.box(253,114,105,4,"dc915f")
			p.box(256,115,99,1,"ffe298")
		"Shoes":
			for x in [279,307]:
				p.cut(x+6,82,17,28,"372535",2)
				p.cut(x+8,84,14,21,"ae623e")
				p.cut(x,99,23,11,"d38c50",3)
				p.box(x+1,108,22,4,"201a2a")
				p.box(x+2,108,20,1,"f6bb77")
				p.box(x+6,82,17,4,"f3b873")
				p.box(x+9,82,11,2,"573642")
				p.box(x+17,87,4,15,"87463d")
				p.box(x+2,101,11,2,"f5af61")
				for j in 4:p.box(x+3+5*j,111,2,1,"c48151")
				for y in [89,93,97]:p.box(x+6,y,10,2,"ffe2a1")
		"Left","Right":
			var x := 254 if p.name=="Left" else 333-gap
			p.box(x,70,24+gap,44,"3b2a3c")
			p.box(x+2,71,20+gap,41,"b36749")
			p.box(x+3,72,2,39,"e49058")
			for j in 4:p.box(x+7+j*3,76,1,31,"884744")
		"Lace":
			for j in 26:p.box(305+roundi(2*sin(j*0.35)),99+j,2,1,"fff1b1")
			p.box(305,123,8,2,"fff1b1")
			p.box(312,122,2,4,"ed934e")

func _hall(p: Pixels) -> void:
	for x in range(5,384,40):
		p.box(x,21,5,65,"342d42")
		p.box(x,21,1,65,"c58665")
	p.box(0,21,384,5,"292539")
	p.box(0,25,384,1,"a37566")
	p.box(0,80,384,136,"584958")
	for y in range(97,216,15):
		p.box(0,y,384,1,"302c41")
		p.box(0,y+1,384,1,"89706a")
		for x in range(y%2*23,384,46):p.box(x,y,1,15,"393044")
	for j in 12:
		p.box(122+j*8,65,5,2,"d5976b")
		p.box(125+j*8,69,1,11,"393044")
	p.box(0,80,384,16,"393346")
	p.box(0,82,384,2,"956458")
	p.box(0,88,384,1,"c08a68")
	for x in [0,227,356]:
		p.box(x,20,23,77,"30273a")
		p.box(x+2,22,18,71,"715058")
		p.box(x+4,23,3,67,"a66c53")
		p.box(x-1,79,25,19,"483548")
		p.box(x-1,79,25,2,"c18462")
	p.box(10,29,104,51,"35283b")
	p.box(16,33,92,42,"91554a")
	p.box(19,37,86,39,"47404d")
	for j in 7:
		p.box(23+j*11,49,9,22,"704c45")
		p.box(25+j*11,51,5,5,"c38a60")
	p.box(18,58,88,3,"342939")
	p.box(20,38,83,36,"65999335")
	for i in 18:
		for x in [25,32,73]:p.box(x+i,72-i*2,3,3,"c3e0db38")
	p.box(57,36,4,38,"372a3b")
	p.box(12,31,101,1,"ca8056")
	p.box(14,33,2,43,"ca8056")
	p.box(105,37,2,39,"bc7257")
	p.box(48,69,22,7,"2c2537")
	p.box(50,70,18,1,"d59865")
	p.box(27,68,10,8,"643c3f")
	for x in [28,31,34]:p.box(x,62+x%3,1,7,"ffca74")
	p.box(84,65,15,10,"353042")
	p.box(86,67,11,6,"578584")
	for j in 3:p.box(88+j*3,69,1,2,"ffd69a")
	p.box(26,35,69,3,"ffe299")
	p.glow(62,41,68,39,"ffb35270")
	p.cut(5,78,115,9,"312336")
	p.box(7,79,111,3,"f2b26e")
	p.box(7,82,111,2,"a86347")

func _locker(p: Pixels) -> void:
	p.cut(4,24,114,109,"1d1c30",3)
	p.box(7,27,108,103,"3d465a")
	for x in range(10,112,12):p.box(x,28,2,99,"293347")
	p.pipe(9,32,104,5)
	p.box(16,120,84,6,"89604e")
	p.box(21,126,7,4,"372839")
	p.box(91,126,7,4,"372839")
	p.cut(25,32,59,88,"1c2130",2)
	p.box(27,34,55,84,"7d9796")
	p.box(30,37,48,79,"293341")
	p.box(31,38,45,76,"496b73")
	p.box(32,38,2,76,"9eb4a2")
	for y in [43,47,51]:p.box(39,y,29,2,"293344")
	p.box(65,61,9,17,"283141")
	p.box(67,63,5,7,"c28a57")
	p.box(67,74,4,2,"859b91")
	p.cut(54,90,15,11,"385463",3)
	p.cut(57,92,9,6,"294552",2)
	p.box(56,99,10,2,"79979a")
	p.box(67,94,2,5,"91a99e")
	p.box(60,101,5,1,"a8b5a3")
	p.box(52,94,4,1,"637f86")
	p.box(79,88,5,11,"282337")
	for y in [44,94]:
		p.box(28,y,5,8,"273349")
		p.box(29,y,2,7,"a3ac96")
	for x in [35,49,57]:
		p.box(x,109-x%5,6,1,"8d9a89")
