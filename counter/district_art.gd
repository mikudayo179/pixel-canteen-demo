extends "res://counter/pixels.gd"

var part: String
var food: String

func _init(layer: String,ingredient := "") -> void:
	part = layer
	food = ingredient
	name = layer+ingredient

func _draw() -> void:
	match part:
		"Shadows":_shadows()
		"Home","Transit":_north(part=="Home")
		"Stairs":_stairs()
		"Repair","Clinic":_shop(part=="Clinic")
		"Diner":_diner()
		"Tray":_tray()
		"Goods":_goods()

func _shadows() -> void:
	# Broken shadows of the elevated beams. No part blocks the crossroad.
	for y in range(21,195):
		var dx := floori(y*0.51)
		for x in [41,192]:
			box(x+dx,y,28,1,"1b20353b")
			box(x+dx+32,y,4,1,"1c213645")
			box(x+dx+43,y,1,1,"2021384a")
		box(30,y,4,1,"19192b55")
		box(350,y,4,1,"19192b55")
	for x in [46,217]:
		box(x+2,96,117,3,"1c20364a")
		box(x+5,166,118,5,"1b1b2c52")
		box(x+6,171,116,2,"1b1b2c24")
	for x in [36,214]:
		box(x,37,133,5,"171b2c48")
		box(x+8,42,98,1,"171b2c30")
	for x in [72,239,300]:
		for j in 5:
			box(x+j*4,49+j%3,12-j,1,"8cb5bd49")
			box(x+j*4,50+j%3,8-j,1,"38506393")

func _north(home: bool) -> void:
	var x := 38 if home else 221
	var door := 91 if home else 293
	var wall := "654454" if home else "3a4656"
	box(x,20,125,17,DARK)
	box(x+1,21,123,14,wall)
	for i in 9:
		var u := x+3+i*13
		box(u,24,11,10,"202437")
		box(u+1,25,9,7,"ae805f" if home and i%3==1 else "486179")
		box(u+5,25,1,8,"2e2b3c")
		box(u,29,11,1,"332f40")
		box(u,34,11,1,"8d756a")
	for i in [0,120]:
		pipe(x+i,22,5,18)
	for i in [0,1,2]:box(x,20+i*2,125,2,["362735","905e4f","443040"][i] if home else ["242635","687681","363749"][i])
	box(x,24,125,1,"c58961" if home else "95a6a4")
	var plaque := 49 if home else 249
	cut(plaque,25,37,10,"222033",1)
	box(plaque+2,35,33,1,"915a49")
	for n in [0,34]:box(plaque+1+n,29,1,2,"916e56")
	# The actual landing is y=41. Keep the ground clear to y=56.
	box(door-13,37,26,2,"897574")
	box(door-11,39,22,1,"514853")
	if home:
		# Small flat with an amber sidelight and a plant on the sill.
		box(door-5,23,13,14,"261e30")
		box(door-4,24,10,13,"88523c")
		box(door-3,25,8,7,"432e35")
		for i in 3:box(door-2+i*2,26,1,5,"ffcf80")
		box(door+3,33,2,1,"ffd486")
		box(door+8,25,4,10,"432937")
		box(door+9,26,2,8,"ffdb86")
		glow(door+10,31,14,14,"ffad4e71")
		for i in 6:box(107+i*2,33-i%3,3,4,"56705b" if i%2 else "90a05e")
		box(108,36,10,3,"994e39")
		box(107,36,12,1,"df865b")
	else:
		box(door-12,24,25,13,DARK)
		for i in 5:box(door-9+i*4,25,2,11,"505266")
		for u in [door-12,door+9]:
			box(u,26,4,11,"707585")
			box(u,26,4,4,"171b28")
			box(u+1,27,2,1,"534554")
		for i in 18:
			box(door-9+i,26+floori(i*0.5),1,2,"d2905d")
			box(door-9+i,34-floori(i*0.5),1,2,"efb979")
		box(door-2,29,5,4,"ac4137")
		box(door-1,30,3,2,"eb7350")

func _stairs() -> void:
	cut(168,35,48,41,"151e2e",3)
	box(169,36,46,10,"123442")
	box(170,36,44,1,"7bcdcb")
	box(172,46,40,28,"162637")
	for i in 7:
		var w := 18+i*3
		var x := 192-floori(w*0.5)
		var y := 49+i*4
		box(x,y,w,4,"203949" if i<4 else "2a5361")
		box(x,y,w,2,"457b83" if i<4 else "659599")
		box(x,y,w,1,"63a5a8" if i<4 else "9ad6c8")
		box(x+4+i,y+1,3,1,"396578")
	for side in [-1,1]:
		for n in 4:
			var post: int = 191+side*(12+n*3)
			box(post,48+n*6,2,9,"234651")
			box(post,48+n*6,1,9,"5b9697")
		for i in 12:
			var x: int = 190+side*(11+i)
			box(x,46+i*2,4,7,"142936")
			box(x+1,46+i*2,2,3,"56d9cd")
			box(x+1,46+i*2,1,2,"b1ffe5")
		var u: int = 189+side*22
		cut(u,68,6,9,DARK)
		box(u+1,69,4,6,"41757d")
		box(u+1,69,4,2,"99f9e2")
		glow(u+3,71,13,13,"4cead454")
	box(173,76,38,1,"94d8c7")

func _shop(clinic: bool) -> void:
	var x := 216 if clinic else 45
	var trim := "507179" if clinic else "8f5544"
	cut(x,116,120,47,"1b1b29",2)
	box(x+2,118,116,43,"374d59" if clinic else "493642")
	box(x+3,118,114,10,"1b2634" if clinic else "2a2432")
	for i in 10:
		box(x+3+i*11,129,10,30,"405763" if clinic else "57424a")
	for j in [4,111]:pipe(x+j,126,5,35)
	for j in [0,1,2]:
		box(x-1,114+j*2,122,2,["2e2534",trim,"201e30"][j])
	for j in 15:box(x+j*8,115,6,1,"7d9da0" if clinic else "b9805c")
	for end in [x+7,x+96]:
		box(end,120,16,6,"282837")
		box(end,120,16,1,trim)
		for j in 4:box(end+2+j*3,122,1,3,"556570" if clinic else "80594c")
	box(x+3,128,114,1,trim)
	box(x+2,160,116,2,"201f2f")
	box(x+31,161,58,3,"62626c")
	box(x+33,161,54,1,"999493")
	if clinic:
		box(x+39,130,42,31,DARK)
		for u in [x+40,x+60]:
			box(u,131,19,28,"57797e")
			box(u+1,132,17,18,"84a5a3")
			box(u+1,132,17,3,"597d89")
			for i in 12:box(u+12-i,136+i,3,1,"a8beb2")
			box(u+2,151,15,1,"365565")
			box(u+8,153,5,1,"c4c1a0")
		for u in [x+14,x+88]:
			cut(u,134,17,17,"1c3641",2)
			box(u+6,137,5,11,"71d5bd")
			box(u+3,140,11,5,"71d5bd")
			glow(u+8,142,15,16,"4fffdc36")
			for i in 3:box(u+1,154+i*2,15,1,"253647")
		box(x+47,130,26,1,"8ef4d6")
		glow(x+60,131,24,13,"62dbd43e")
		# A warm duty light behind the frosted door.
		box(x+44,148,12,1,"ffe2a1")
		glow(x+49,146,12,10,"ffd38d53")
		for u in [x+42,x+60]:
			box(u+2,136,15,1,"658a90")
			box(u+12,132,1,17,"698788")
	else:
		box(73,129,64,32,DARK)
		for n in 7:
			box(75,130+n*4,60,3,"69585b" if n%2 else "564850")
			box(75,130+n*4,60,1,"917363")
			box(80+n*2,131+n*4,7,1,"493843")
		for i in 7:box(78+i*8,157,4,2,"c49256")
		for u in [56,65,135,144]:
			var y: int = 142+u%6
			cut(u,y,11,14,"181e2b")
			box(u+1,y+1,9,11,"89624f")
			for j in 3:box(u+2,y+3+j*2,6,1,"392d38")
			box(u+2,y+10,2,1,"d08952")
		box(100,129,10,1,"ffc374")
		glow(105,130,24,12,"df813850")
		for i in 5:
			box(118+i*2,152-i%3,1,4,"373341")
			box(119+i*2,151-i%3,1,3,"87604d")
		for n in 20:
			box(55+n,132+floori(4*sin(n*0.16)),1,1,"1b1b2c")
			box(134+n,130+floori(7*sin(n*0.16)),1,1,"242131")
func _diner() -> void:
	# A short tiled brow, indigo split curtain and the bowl light from the shop.
	box(165,165,54,27,"2a1c2c")
	box(166,167,52,23,"703e36")
	box(171,168,42,22,"241e30")
	for x in [172,194]:
		box(x,169,18,20,"a85a36")
		box(x+1,170,16,14,"e7924f")
		for i in 3:box(x+3+i*5,170,2,15,"743b2d")
		box(x,177,18,2,"733725")
	box(170,189,44,3,"be7650")
	box(167,192,50,2,"805048")
	box(170,189,44,1,"ffd488")
	for x in [166,214]:
		box(x,167,4,23,"74382e")
		box(x,167,1,22,"de8049")
	for i in 4:
		var x := 174+i*9
		box(x,167,8,12+i%2,"254066")
		box(x+1,168,4,10+i%2,"3c577b")
		box(x,177+i%2,8,1,"93aaa6")
	box(162,164,60,4,"452536")
	for i in 15:
		box(163+i*4,163,3,3,"a04e3a")
		box(163+i*4,163,3,1,"e7884a")
	for x in [160,217]:
		cut(x-1,168,8,15,"382035",2)
		cut(x,169,6,12,"e86c33",2)
		box(x+1,170,4,10,"ffa748")
		for j in 3:box(x,172+j*3,6,1,"d76a39")
		glow(x+3,175,21,21,"ff83257e")
	box(172,165,2,7,"612d2b")
	box(184,165,2,7,"612d2b")
	cut(168,167,22,13,"422438",3)
	for j in 4:box(171+j,173+j,16-j*2,1,"ffbd58")
	box(170,172,18,1,"fff3ba")
	box(176,177,6,1,"ffecad")
	for x in [175,179,183]:
		for j in 4:box(x+int(j in [1,2]),167+j,1,1,"ffe5ac")
	glow(179,173,20,15,"ff963957")

func _tray() -> void:
	var cold := food in ["fish","egg","pork"]
	cut(-18,-10,36,27,"192533",2)
	box(-17,-9,34,25,"47636f" if cold else "755448")
	box(-16,-8,32,16,"273f52" if cold else "382d31")
	box(-16,8,32,1,"97b1ad" if cold else "b38558")
	box(-16,9,32,6,"29313b")
	for i in 4:
		box(-14,-6+i*3,28,1,"385564" if cold else "4d3b38")
	if cold:
		for i in 7:
			var x := -13+i*4
			var y := -5+(i*7)%11
			box(x,y,2,2,"547f8c")
			box(x,y,1,1,"a5c7c4")
	else:
		for i in 5:
			box(-13+i*5,3+i%3,3,1,"91674b")
			box(-11+i*5,2+i%3,1,1,"775347")

func _goods() -> void:
	if food in ["fish","egg","pork"]:
		for n in 15:
			var x := -15+n*2
			box(x,2+n%4,2,3,"699299" if n%2 else "9fbcb8")
	match food:
		"greens":
			for x in [-10,0,10]:
				for j in 3:
					var u: int = x+j*3-3
					var y: int = -3-j%2*3
					cut(u-2,y,5,7,"589057" if j!=1 else "8fb44f",1)
					box(u-1,y,3,1,"b7d460")
					box(u,y+2,1,6,"add05e")
				box(x-1,2,3,4,"cbd88b")
		"chili":
			for x in [-12,-4,4,12]:
				var y: int = -6+absi(x)%4+int(x>0)
				box(x-2,y-2,4,2,"798b4c")
				cut(x-2,y,5,6,"b7382f")
				box(x-1,y,2,4,"ff7440")
				box(x-3,y+5,3,2,"e54a30")
				box(x-4,y+6,2,1,"ef5635")
				box(x-4,y+7,1,1,"ff9660")
		"mushroom":
			for x in [-10,0,10]:
				var y: int = -2 if x else -5
				cut(x-2,y+3,5,6,"deb996")
				box(x-1,y+4,2,4,"fff0c4")
				cut(x-5,y,10,5,"ac7066",2)
				box(x-3,y,6,2,"e69974")
				box(x-4,y+4,8,1,"75414a")
				box(x-1,y+1,2,1,"ffe1b2")
		"fish":
			for y in [-5,1]:
				cut(-9,y,19,5,"83bfca",2)
				box(-6,y,13,1,"408298")
				box(-5,y+3,12,1,"d7e7ce")
				box(6,y+1,1,2,DARK)
				box(-11,y+1,3,3,"68a5ac")
				box(-12,y,2,5,"6faabd")
		"egg":
			for j in 2:
				for i in 4:
					var x := -14+i*7+j
					var y := -6+j*5
					cut(x,y,6,7,"ce9861",2)
					cut(x,y,5,6,"ffe6ae",1)
					box(x+1,y+1,2,2,"fff6d5")
		"pork":
			for x in [-12,-4,4]:
				cut(x,-5,10,10,"ba5555",2)
				box(x+2,-4,6,7,"ef8270")
				box(x+2,-5,6,2,"ffe1af")
				for y in 5:box(x+2+floori(y*0.6),y-2,2,1,"ffc19f")
