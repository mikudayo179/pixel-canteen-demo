extends "res://assets/maps/story/roof_layers.gd"

# A single 4:3 enlargement, keyed to the handset, not a new location.
var framed := true
var empty := false

func present(photo: String) -> void:
	message = photo
	visible = photo in ["pot","table","boxes"]
	queue_redraw()

func _draw() -> void:
	if not visible:return
	if framed:
		box(-3,-2,127,96,"15132299")
		box(-2,-2,124,94,"342737")
		box(-1,-1,122,92,"efcf99")
	if message=="pot":
		_soup()
		return
	var low := message=="boxes"
	_bay(low)
	if not empty:
		if low:_delivery()
		else:_papers()
	_edge(10 if low else 55)

func _bay(low: bool) -> void:
	var horizon := 56 if low else 42
	box(0,0,120,90,"303044")
	for x in [4,26,88,110]:
		box(x,0,6,horizon,"1b2030")
		box(x+1,0,2,horizon,"546474")
		for y in range(4,horizon,7):box(x+2,y,2,3,"212437")
	for y in [14,34]:
		box(0,y,120,5,"202435")
		box(0,y,120,2,"8c6050")
		box(12,y-10,13,10,"64505a")
		box(15,y-9,2,9,"a98063")
		box(93,y-6,14,6,"526371")
	box(0,horizon,120,90-horizon,"675661")
	for y in range(horizon,90):
		var x := 104-(y-horizon)/3.0
		box(x,y,1,1,"ae8066")
		box(x+1,y,2,1,"392e40")
	for x in range(120):
		var y := 81-floori(x/15.0)
		box(x,y,1,1,"403547")
		box(x,y+1,1,1,"987365")
	for i in 35:box(i*53%116,horizon+i*13%(89-horizon),3,1,"302c423d")
	box(0,0,120,4,"1c1d2d")
	box(40,0,43,6,"6f5047")
	cut(43,1,37,5,"ffcc74",2)
	box(47,2,29,3,"fff6c2")
	for i in 7:box(32+i*3,i*2,59-i*6,2,Color("ffaf46").lerp(Color("ffaf4600"),0.75+i*0.04).to_html())
	if not low:
		for y in range(24,55):
			var x := 24-floori((y-24)*0.65)
			box(x,y,121-2*x,1,"b47049" if y%9 else "7e4940")
			box(x+1,y,3,1,"edaa62")
		for i in 24:box(26+i*13%61,25+i*7%29,9,1,"552d3a47")
		box(24,24,73,1,"ffb975")
	else:
		box(6,24,108,28,"18172967")

func _edge(y: int) -> void:
	# Both views share the enamel chip, brass pin and worn lower rail.
	for x in [12,100]:
		box(x,y+7,9,83-y,"202537")
		box(x+1,y+7,6,83-y,"376066")
		box(x+1,y+9,2,81-y,"76918a")
		box(x+1,y+15,4,3,"cc8355")
		box(x+2,y+17,2,4,"985442")
		box(x+1,y+23,2,1,"e4af6e")
		if y<20:box(x-1,84,11,5,"242235")
	box(4,y,113,10,"231d2c")
	box(5,y,111,5,"8f4540")
	box(5,y,111,1,"ffc47a")
	box(6,y+5,109,2,"532e34")
	for x in [14,103]:
		box(x,y+2,3,2,"482734")
		box(x,y+2,2,1,"fbc377")
	box(25,y,10,2,"b48766")
	box(28,y+1,4,2,"d7a87a")

func _papers() -> void:
	# A stack and a loose sheet passed across it. No readable fields.
	for i in 4:
		var x := 55+i*2
		var y := 28-i
		box(x,y,32,24,"613b3d")
		box(x,y,32,22,"e7b982")
		box(x,y,32,20,"ffde9f")
	for i in 4:box(72,29+i*3,17-i,1,"c18965")
	for y in range(15,49):
		var x := 28+floori((y-15)*0.25)
		box(x,y,33,1,"794849")
		box(x,y,31,1,"fff0bb")
		if y in [19,20,23,29,33,37,41,45]:box(x+4,y,14 if y<21 else 23,1,"a35642" if y<21 else "ceaa78")
		if y>=26:box(x+10,y,1,1,"d8b07f")
	# Upper sleeve and thumb hold the top corner.
	for i in 15:
		var x := 83-floori(i*1.4)
		box(x,i,23,1,"2b3646")
		box(x+2,i,4,1,"465262")
	box(66,11,16,2,"192638")
	box(68,11,11,1,"668087")
	cut(61,11,18,9,"754039",3)
	cut(62,10,16,8,"cf7951",2)
	cut(56,14,12,6,"8e493d",2)
	cut(56,14,11,4,"ffbd79",2)
	for i in 3:box(69+i*3,15,2,6-i,"ea955c")
	# Receiving hand enters from the left.
	cut(14,37,22,13,"81453c",4)
	cut(15,36,21,11,"e19765",3)
	for i in 3:
		cut(29,42+i*3,14-i*2,3,"a25947")
		box(30,42+i*3,11-i*2,1,"ffbf80")
	cut(25,35,15,6,"a05743",2)
	cut(25,34,14,5,"ffb678",2)
	box(34,35,4,2,"ffdb93")
	box(0,38,18,16,"243044")
	box(14,38,6,15,"477175")
	box(18,39,2,12,"98a18a")

func _delivery() -> void:
	box(27,18,68,22,"292338")
	for x in [22,79]:
		cut(x,22,21,58,"242235",6)
		cut(x+2,23,17,50,"3c4050",5)
		box(x+4,26,4,27,"555466")
		box(x+4,30,12,2,"676174")
		box(x+8,33,9,2,"2e3042")
		box(x+3,48,2,15,"4a4d61")
		box(x+3,63,13,2,"242539")
		box(x+5,65,11,1,"585568")
		box(x+4,68,12,3,"292839")
		cut(x-1,71,23,13,"1a1928",4)
		box(x+1,80,19,1,"77605c")
		box(x+2,75,8,1,"514353")
		for j in 2:box(x+5,71+j*2,10,1,"856051")
	box(34,78,53,6,"271e3199")
	for i in 2:
		var x := 35+i*26
		for j in range(2,-1,-1):
			var y := 40+i*2+j*13
			cut(x,y,25,15,"321f2d",2)
			box(x+2,y+4,21,9,"b35b39")
			box(x+3,y+10,18,2,"7a3c36")
			cut(x+1,y+1,23,5,"ffe2a2" if i==0 else "ffbf79")
			box(x+3,y+1,19,1,"fff1ba")
			for u in [4,19]:box(x+u,y+4,2,8,"85403c")
			box(x+7,y+4,11,8,"f4bf7f")
			box(x+8,y+4,9,1,"fff4b3")
			_grooves(x+12,y+5,i+1)
	# Same cuff, resting on the lid. Leave both grooves below the fingertips.
	box(56,19,17,14,"2b3646")
	box(57,19,3,12,"556070")
	box(54,28,19,5,"1d2636")
	box(55,28,17,1,"73727a")
	cut(49,32,20,9,"a45640",3)
	cut(49,32,18,7,"e99358",2)
	cut(43,35,13,5,"ffb772",2)
	for i in 4:
		cut(48+i*4,36,4,9-i%3,"8a4436")
		cut(48+i*4,36,3,8-i%3,"f7af6b")
		box(48+i*4,37,2,3,"ffca84")

func _oval(x: int,y: int,w: int,h: int,ink: String) -> void:
	for i in range(-h,h+1):
		var span := roundi(w*sqrt(1.0-pow(float(i)/(h+0.3),2)))
		box(x-span,y+i,2*span+1,1,ink)

func _soup() -> void:
	box(0,0,120,90,"523642")
	for y in range(0,46,15):
		for x in range(-15 if y==15 else 0,120,30):
			var left := maxi(x,0)
			var width := mini(x+29,120)-left
			box(left,y,width,14,"406269")
			box(left,y,width-1,1,"73918a")
	box(0,41,120,49,"93513f")
	for y in range(43,90,10):box(0,y,120,2,"663640")
	_oval(58,78,51,9,"40293a")
	_oval(58,71,39,11,DARK)
	box(19,33,79,39,DARK)
	_oval(58,70,37,10,"405162")
	box(21,34,75,38,"617d80")
	for stripe in [[22,3,"384759"],[27,5,"92a8a0"],[34,2,"d6c89d"],[37,9,"9faca0"],[71,11,"476071"],[84,7,"304258"],[93,2,"e99964"]]:
		box(stripe[0],38,stripe[1],34,stripe[2])
	for x in [7,91]:
		cut(x,40,19,10,DARK,3)
		box(x+2,41,14,2,"ba7a52")
		box(x+7,45,6,2,"78483d")
	_oval(58,33,39,14,DARK)
	_oval(58,32,39,13,"ffe3a1")
	_oval(58,32,36,11,"5f3f40")
	_oval(58,34,35,9,"d98239")
	for i in 20:
		var x := 31+i*13%52
		var y := 29+i*7%10
		box(x,y,3+i%3,2,"ffce6c" if i%3 else "798645")
	for i in 30:
		box(68+i,34-i,6,3,"493342")
		box(68+i,33-i,4,2,"e1c38c" if i<17 else "8f4538")
	_oval(65,34,10,5,"354353")
	_oval(65,33,9,4,"f6d999")
	_oval(65,34,7,3,"a95832")
	for x in [36,52,71]:
		for i in 7:box(x+sin(i)*2,24-i*3,3,3,"fff0bf45")
