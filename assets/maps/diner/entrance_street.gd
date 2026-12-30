extends "res://assets/maps/pixels.gd"

# View through the opening. Only the lights move, even after the diner closes.
var rng := RandomNumberGenerator.new()

func _draw() -> void:
	var view = get_parent()
	var night: bool = view.camera=="seat"
	if name=="Traffic":
		_traffic(view,night)
		return
	rng.seed = 209
	var top := Color("151a38" if night else "6899ac")
	var low := Color("ba6871" if night else "ffe4b6")
	for i in 37:box(0,i*3,384,3,top.lerp(low,smoothstep(0,35,i)).to_html(false))
	glow(201 if night else 287,68,94,48,"ee976144" if night else "fff6bf69")
	for i in 23:
		box(rng.randi_range(115,360),rng.randi_range(28,68),rng.randi_range(5,38),1,"ffeccb26")
	for i in 19:
		var x := i*14+121
		var y := rng.randi_range(38,65)
		_tower(x,y,15,"75465d" if night else "9caeb0",false)
	for p in [[118,31,32],[148,54,20],[171,47,19],[193,66,20],[221,51,23],[239,32,24],[271,15,23],[296,36,33],[325,49,20],[351,20,34]]:
		_tower(p[0],p[1],p[2],"37334d" if night else "617883",true)
	for x in range(119,384):
		var sag := sin((x-119)*0.017)*12
		box(x,33+sag,1,1,"28263c")
		box(x,36+sag,1,1,"28263c")
		if x%37==0:box(x,32+sag,2,6,"28263c")
	# Deck above the road narrows towards the pillars at the bend.
	for x in range(121,384):
		var dist := maxf(0,x-205)
		var h := floori(4+dist*0.063)
		var y := 66-floori(dist*dist*0.0012)
		box(x,y,1,h+2,"202034" if night else "334358")
		box(x,y,1,1,"b77162" if night else "f3c98e")
		box(x,y+2,1,h-2,"514154" if night else "506373")
		box(x,y-3,1,1,"323149")
		if x%10==0:box(x,y-4,1,6,"262337")
		if x%26==0:box(x,y+1,3,1,"ffd781")
	for x in [137,254,323,379]:
		var y := 67-floori(pow(maxi(x-205,0),2)*0.0012)
		box(x,y,8,109-y,"272538")
		box(x,y,2,109-y,"694859" if night else "938584")
		for j in 8:box(x+j-8,y+j+3,24-j*2,1,"252438")
		box(x-2,89,12,3,"262537")
	box(0,96,384,120,"363047" if night else "6d7380")
	for y in [99,107,116]:
		box(80,y,304,1,"252538")
		box(80,y+1,304,1,"cda08168")
	for i in 57:
		box(rng.randi_range(108,381),rng.randi_range(98,124),rng.randi_range(2,16),1,"bda3a035")
	# Transfer canopy has lights, no destination, gates or business text.
	var sx := 284 if not night else 183
	box(sx,76,57,21,"222238")
	box(sx+2,77,53,17,"385162" if night else "63818b")
	for x in range(sx+3,sx+55,9):
		box(x,80,6,14,"202638")
		box(x,80,6,3,"78adb1")
		box(x,86,6,1,"d19a66")
	for x in [sx,sx+53]:
		box(x,73,3,26,"171c30")
		box(x,76,1,19,"99766f")
	cut(sx-4,72,63,5,"1a192d")
	box(sx-3,72,61,1,"b27159")
	box(sx-1,74,57,1,"d3a477")
	for x in range(125,375,29):
		box(x,97,2,10,"252339")
		box(x,97,1,2,"fcbc68")
	box(125,100,254,1,"252337")

func _tower(x: int,y: int,w: int,ink: String,near: bool) -> void:
	box(x,y,w,100-y,ink)
	box(x+3,y-4,w-9,4,ink)
	box(x+5,y-9,1,7,ink)
	if not near:return
	box(x+5,y-10,1,1,"ffa370")
	box(x+w-5,y,5,96-y,"14182950")
	box(x-1,y+1,w+1,2,"23233a72")
	for j in range(y+5,95,6):
		box(x+1,j+3,w-3,1,"15183240")
		for a in range(x+2,x+w-4,5):
			var c: String = ["f2b47a","7395a1","2124406e","deb17d","1c1e3766"][rng.randi()%5]
			box(a,j,3,2,c)
			box(a,j+1,3,1,"532c4956")

func _traffic(view,night: bool) -> void:
	var sx := 183 if night else 284
	if view.arrival:
		box(sx,74,54,1,"bffff0")
		for j in 7:box(sx+3+j*7,75,5,1,"88e1ce")
		glow(sx+25,75,43,13,"68f3e087")
	# A service on the upper deck continues independently of the last bus.
	var head := (int(view.clock*24)+140)%285+55
	for i in 3:
		var x := head+27*i
		if x<114 or x>360:continue
		var y := 57-floori(pow(maxi(x-192,0),2)*0.0012)
		cut(x,y,26,8,"28263e",2)
		box(x+2,y,20,1,"d69876")
		for j in 5:box(x+2+j*4,y+2,3,2,"ffce89" if j%3 else "92bfc0")
		box(x+1,y+5,24,1,"845258")
	if not night or not (view.arrival or view.departing):return
	var x := 0
	if view.departing:
		x = 262+int(view.since_cut*18)
		if view.lit:x = mini(x,312)
		if x>328:return
	elif view.arrival:
		x = (199 if view.washed else 177)+mini(22,int(view.since_cut*14))
	var y := 84-maxi(0,x-238)/6
	var w := 45-maxi(0,x-238)/3
	cut(x,y,w,13,"191a2b",2)
	box(x+1,y+1,w-3,9,"3b5263")
	box(x+2,y+1,w-5,1,"899599")
	for i in range(6,w-4,6):
		box(x+i,y+3,4,4,"b0e2d5" if view.washed else "f8c682")
		box(x+i,y+6,4,1,"b37659")
	box(x+1,y+8,w-2,1,"92565b")
	for a in [x+3,x+w-10]:
		cut(a,y+10,6,5,"171627")
		box(a+1,y+11,3,2,"473749")
	for a in [x+1,x+4]:
		box(a,y+7,2,3,"fb6041")
		box(a,y+7,2,1,"ffcc76")
	box(x+w-2,y+8,2,1,"fce6a9")
	glow(x+2,y+8,16,10,"ff592ec4")
	if view.departing:
		box(x-2,y+8,9,2,"ff643e")
		box(x-1,y+8,6,1,"ffca7d")
	for i in 3:box(x+i,y+16+i*2,7-i,1,"ed685965")
