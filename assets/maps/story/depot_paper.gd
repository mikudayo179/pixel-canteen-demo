extends "res://assets/maps/pixels.gd"

var back := false
var fold := 1.0
const RED := "a44136"
const BLUE := "225764"

func _draw() -> void:
	var depot = get_parent()
	match name:
		"MealA","MealB":
			var plain := name=="MealB"
			if depot.wide:
				_meal(320 if plain else 295,111 if plain else 106,plain,1)
			else:
				_meal(325 if plain else 298,99 if plain else 63,plain,2)
		"West","South":
			var right := name=="South"
			if depot.wide:
				_stack(265 if right else 228,111 if right else 107,right)
			elif depot.study in ["pages","results"]:
				_application(171 if right else 79,right)
			else:
				if depot.study in ["month","waiting"]:_leaves(right)
				_surface(right)
		"Dates","Ink":
			for slip in [depot.get_node("West"),depot.get_node("South")]:
				if slip.back!=(name=="Ink"):continue
				var right: bool = slip.name=="South"
				draw_set_transform(slip.position+Vector2(37,0),0,Vector2(maxf(0.02,slip.fold),1))
				if slip.back:_signature(right)
				else:_date(-37,15 if right else 14,right)
		"Results":_results()
		"Bundle":_bundle()
		"Reply":_reply()

func _meal(x: int,y: int,plain: bool,s: int) -> void:
	draw_set_transform(Vector2(x,y),0,Vector2(s,s))
	cut(0,11,25,6,"271b2cb4",2)
	cut(0,3,24,12,DARK,2)
	box(2,6,20,7,"993d32")
	box(2,8,20,2,"d26036")
	cut(0,1,24,7,"532637",2)
	cut(1,0,22,6,"ffdb90",2)
	box(3,1,17,3,"ed9148")
	box(2,5,20,1,"fff0b0")
	box(10,0,4,14,"752c32")
	box(11,0,2,13,"d3a875")
	if plain:
		cut(15,1,6,4,"fff3c3")
		box(19,3,2,2,"b5a584")
	for i in 2:
		for j in 9:
			box(5+11*i+sin(j*0.73+i)*2,-1-j,1,1,"ffe2b995" if j<6 else "fff1c758")

func _stack(x: int,y: int,right: bool) -> void:
	cut(x-2,y+6,32,9,"291a2c9f",2)
	for i in 4:
		var a := x+i%2*2
		var b := y+6-i*2
		box(a,b,27,8,"7c4235")
		box(a,b,27,7,"d6a870" if right else "eabb80")
	box(x+2,y,27,7,"ffe6ac")
	box(x+4,y+1,3,5,BLUE if right else RED)
	if right:box(x+8,y+1,2,5,BLUE)
	for j in 2:box(x+12,y+2+2*j,14-4*j,1,"aa6741")

func _leaves(right: bool) -> void:
	for j in 4:
		var x := (j%2*3+1)*(1 if right else -1)
		var y := 10-j*2
		cut(x-1,y-1,76,70,"48303a",3)
		cut(x,y,74,68,"b48962" if right else "d19c62",2)
		box(x+1,y+62,72,3,"ffe3a3")

func _surface(right: bool) -> void:
	draw_set_transform(Vector2(37,0),0,Vector2(maxf(0.02,fold),1))
	cut(-36,3,74,68,"2b1e32a0",3)
	cut(-37,0,74,68,"9e704c",2)
	cut(-37,0,74,66,"efc288" if not back else "e0b478",2)
	box(-35,1,70,63,"ffe5af" if not back else "f7d49b")
	box(-34,1,68,1,"fff6cb")
	# The same clipped edge swaps sides as the slip turns over.
	var a := 29 if back else -34
	for i in (2 if right else 1):
		box(a,7+i*6,5,4,BLUE if right else RED)
		box(34 if back else -37,8+i*6,3,2,"624336")
	for y in range(4,63,4):box(24 if not back else -25,y,1,2,"d0a572")
	for j in 5:box(-35,26+j*7,70,1,"d6a972")
	box(-35,35,70,1,"edc286")
	box(-35,36,70,1,"fff2bd")
	if back:
		box(-20,43,44,14,"e8be82")
		box(-19,44,42,11,"ffe2a6")
		box(-16,53,37,1,"99634d")
	else:
		box(-24,7,22,14,"edd098")
		box(-24,22,43,1,"a6694b")
		for x in [-19,1,15]:box(x,26,1,29,"d3a16f")
		for i in 6:box(27,5+i*10,4,3,"b18b64")
		for i in 7:box(-34,57+i,i+1,1,"e5b273")

# Calendar and countersign are removable. No IDs or names in the paper stock.
func _date(x: int,day: int,right: bool) -> void:
	var ink := BLUE if right else RED
	for i in 2:
		var digit := 1 if i==0 else day%10
		var rows: Array = {1:[2,6,2,2,7],4:[5,5,7,1,1],5:[7,4,7,1,7]}[digit]
		for j in 5:
			for bit in 3:
				if rows[j] & (4>>bit):box(x+17+i*8+bit*2,9+j*2,2,2,ink)
	for j in 4:
		box(x+21,29+j*7,8+j%2*4,2,"ac7554")
		box(x+41,29+j*7,7-j%3,2,"97684c")
	for j in 4:box(x+38+j*5,10,3,6 if j%2 else 3,ink)
	box(x+11,59,41,1,ink)

func _signature(right: bool) -> void:
	# Waiting pay is complete, the deposit moves to the following shift.
	var ink := BLUE if right else RED
	box(-19,11,36,6,"dbb17b")
	box(-18,12,34,4,ink)
	box(-19,20,36,5,"dbb17b")
	box(-18 if not right else 0,21,16,3,ink)
	for i in 8:
		box(-14+i*2,50-i/2,2,2,"503338")
		box(-7+i,46+i%6,2,1,"503338")
		box(2+i*2,49+sin(i*2)*2,3,1,"503338")
	box(2,51,15,1,"503338")
	if get_parent().turn>=1.0:
		for i in 38:
			var a := i*PI/37.0
			var x := (-37+sin(a)*10) if right else (36-sin(a)*10)
			box(x,33+cos(a)*11,2,2,RED)

func _application(x: int,right: bool) -> void:
	cut(x+2,49,79,79,"1d1826a8",3)
	cut(x,46,79,79,"e6be87",2)
	box(x+2,47,75,74,"ffdfac")
	box(x+6,53,66,4,BLUE if right else RED)
	for j in 6:
		box(x+8,62+j*5,52-j%3*8,1,"bb855d")
		box(x+63,61+j*5,7,2,"c89562")
	box(x+5,91,69,1,"c59d6e")
	box(x+4,93,71,1,"fff4c8")
	for i in (2 if right else 1):cut(x+10+i*9,41,6,14,DARK,2)
	for i in (2 if right else 1):box(x+11+i*9,42,3,10,"afbbc1")
	box(x+7,113,26,1,"a06f57")

func _results() -> void:
	# One circular punch, one returned corner with a red folded insert.
	for r in [12,10,8,6]:
		draw_circle(Vector2(134,104),r,Color("287673" if r%4==0 else "ffdfac"))
	box(130,102,8,4,"276960")
	for i in 23:
		box(249-i,102+i,i+1,1,"cd6946" if i<3 else "9d4140")
		box(248-i,101+i,2,1,"ffeeb4")
	box(185,98,32,9,"cf6045")
	box(188,101,26,2,"ffbb72")

func _bundle() -> void:
	cut(79,41,153,98,"201c2b",5)
	for i in 6:
		cut(80,52-i*2,147,83,"a46944",2)
		box(82,53-i*2,143,80,"ecc28a")
	cut(76,41,151,83,"572832",3)
	box(79,42,145,79,"864135")
	box(82,45,138,73,"442739")
	box(84,47,134,69,"704143")
	box(92,50,109,59,"995348")
	for x in [102,181]:
		box(x,39,8,95,"532735")
		box(x+1,40,6,92,"e6b471")
		box(x+3,41,2,90,"ffe5a4")
		cut(x-5,67,18,21,"692e38",2)
		cut(x-3,68,14,17,"d27542")
		box(x,71,7,10,"f8c983")
		box(x+1,74,5,4,"904133")
	box(117,58,57,29,"d4a376")
	box(120,61,51,23,"f2d7a5")

func _reply() -> void:
	cut(91,59,142,63,"211c2b",3)
	cut(87,54,142,63,"e8b97e",3)
	box(90,56,136,58,"ffdd9e")
	for i in 65:
		box(90+i,57+i/2,5,2,"b67a57")
		box(221-i,57+i/2,5,2,"b67a57")
	for i in 2:
		var x := 104+i*56
		box(x,44,48,32,"995c4c")
		box(x+1,45,46,29,"f5e9c4")
		box(x+4,48,40,3,BLUE)
		for j in 12:box(x+5+j*3,55,1+(j+i)%2,10,"484250")
		for j in 6:box(x+4+j*7,69,4,1,"b49072")
