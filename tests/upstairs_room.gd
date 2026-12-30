extends "res://assets/maps/diner/dining_room.gd"

# Optional reverse, no player or borrowed equipment upstairs.
func _draw() -> void:
	rng.seed = 19
	box(0,0,384,216,"51333b")
	for y in range(140,216,10):
		box(0,y,384,9,"372735")
		box(0,y,384,1,"724343")
		for x in range(y%57,384,57):box(x,y,2,9,DARK)
	for x in range(0,384,17):
		box(x,90,16,48,"713d38")
		box(x+1,91,1,47,"96513c")
	box(230,11,151,102,"2b2630")
	box(234,14,143,95,"bda681")
	box(238,18,135,84,"d0c195")
	glow(304,66,83,53,"a1ffcb70")
	_glass(8,23,212,70)
	box(8,23,212,70,"c9e6db33")
	for x in [11,24,67,123,146,172,204]:
		box(x,26+x%14,2,12+x%17,"fff1ce38")
	for i in 21:box(90+i*2,46+floori(i*0.34)+int(i>14),3,3,"344355")
	for x in [74,151]:
		box(x,21,6,74,"41242e")
		box(x,21,1,74,"b76441")
	box(2,94,223,4,"b36a48")
	box(2,94,223,1,"fcc97d")
	pipe(0,6,384,6)
	for x in [42,178]:
		box(x,12,2,21,DARK)
		cut(x-8,29,18,7,"72443a",3)
		box(x-6,35,14,2,"ffdb83")
		glow(x,37,43,36,"ffb0489a")
	# Low shelf and a socket, still unoccupied.
	_table(300,127,67)
	cut(350,114,10,8,"cf9d74")
	for x in [352,356]:box(x,116,2,3,DARK)
	for x in [79,149]:
		_chair(x,118)
		for u in [x-13,x+11]:box(u,101,3,19,"3a2232")
		cut(x-15,98,31,7,DARK,2)
		box(x-13,99,27,4,"894434")
		box(x-10,99,21,1,"b97340")
	_table(38,114,158)
	for x in [58,96,144,176]:
		cut(x-4,109,9,7,DARK)
		box(x-3,110,7,5,"9ac5b3")
		box(x-3,110,7,1,"f9e1ae")
		box(x-2,111,5,1,"713b30")
	cut(111,103,18,13,DARK,3)
	cut(112,104,16,10,"bc5c35",3)
	box(114,105,10,2,"ed9a51")
	box(118,101,4,2,"ffc584")
	for i in 6:box(107+i,104+i,3,3,"cc713d")
	cut(127,104,7,8,"894131",2)
	box(129,106,3,4,"51333b")
	for x in [65,164,241]:
		_chair(x,142)
		for u in [x-13,x+11]:box(u,119,3,24,"34212b")
		cut(x-15,115,31,9,DARK,2)
		box(x-13,116,27,6,"aa5035")
		box(x-12,116,25,1,"e08e4a")
	cut(232,113,20,29,"273045",3)
	box(235,114,14,3,"617887")
	box(244,120,5,25,"3c5261")
	box(233,121,3,16,"425567")
