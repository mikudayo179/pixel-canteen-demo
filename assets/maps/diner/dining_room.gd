extends "res://assets/maps/diner/interior.gd"

# Only extend the left edge of the original bar or fit the sink at its
# existing tiled end. The counter, shelves, lamps and emblem stay in place.
func _draw() -> void:
	var d = get_parent()
	rng.seed = 707
	match name:
		"Bay":_bay()
		"Aisle":_aisle()
		"Shutter":_rolling(d.shutter)
		"Rack":_rack(322,66)
		"Board":_board(179)
		"Sink":_basin()
		"Seats":
			if d.side_chairs.is_empty():
				_chair(134+d.TABLE_SHIFT,110 if d.close_view else 142)
				_chair(250+d.TABLE_SHIFT,110 if d.close_view else 142)
			else:
				for seat in d.side_chairs:_chair(seat.x,seat.y)
		"WindowTable":_table(150,92 if d.close_view else 123,85)
		"Stools":
			for x in [176,210]:
				for u in [x-9,x+7]:
					box(u,92,4,26,DARK)
					box(u+1,93,2,24,"96533d")
				box(x-7,102,15,3,"683438")
				box(x-7,102,15,1,"c07949")
				cut(x-13,116,27,7,DARK,2)
				box(x-12,117,25,4,"ad563b")
				box(x-10,117,21,1,"ef9e57")

func _bay() -> void:
	box(0,0,100,216,"241b29")
	_glass(0,34,96,76)
	if get_parent().get_node("Uniform").visible:
		# Three companions beyond the glass. Wei is at the borrowed table.
		for pair in [[27,74],[65,76],[81,70]]:
			var x: int = pair[0]
			var y: int = pair[1]
			cut(x-6,y,12,14,"171929",4)
			box(x-5,y+2,9,1,"43455e")
			box(x-4,y+10,8,6,"171929")
			cut(x-10,y+14,20,93-y,"171929",4)
			box(x+4,y+15,4,1,"43455e")
	for x in [17,55,90]:
		box(x,31,5,83,"261f2c")
		box(x+1,32,2,79,"8c4137")
		box(x+1,34,1,73,"b95d42")
	for y in [32,54,107]:
		box(0,y,100,5,DARK)
		box(0,y,100,1,"c1704f")
		box(0,y+1,100,2,"80413b")
	for x in range(0,100,11):
		box(x,36,10,14+x%3,"623451")
		box(x+1,37,2,12,"954558")
		box(x,50+x%3,10,1,"c67367")
		box(x,113,10,33,"582d31")
		box(x+1,115,1,29,"793739")
	for y in range(147,216,9):
		box(0,y,100,8,"442837")
		box(0,y,100,1,"805044")
		box(y%31, y,1,9,DARK)
	_plant(13,108)
	pipe(0,16,100,5)
	glow(48,91,42,44,"56bdd535")

func _aisle() -> void:
	# From the wash station the far counter ends before the tiled wall.
	box(66,88,224,29,DARK)
	box(67,89,220,6,"b2633e")
	box(67,89,220,1,"ffcd7a")
	box(67,94,220,1,"854334")
	for x in range(70,284,14):
		box(x,97,13,17,"623236")
		box(x+1,98,1,14,"924733")
	for x in [87,126,169]:
		cut(x,85,10,5,"f3c688")
		box(x,86,10,1,"954433")
	for y in range(117,180,8):
		box(65,y,319,8,"392535")
		box(65,y,319,1,"71423e")
		for x in range(69+y%37,384,47):
			box(x,y,1,7,"231726")
			box(x+4,y+2,12,1,"4b3038")
	box(136,111,143,2,"b37649")
	for x in [137,191]:
		cut(x-10,99,21,6,DARK,2)
		box(x-9,100,19,3,"9c4036")
		box(x-8,100,17,1,"f0974e")
		box(x-2,105,4,16,DARK)
		box(x-7,120,14,2,DARK)

func _glass(x: int,y: int,w: int,h: int) -> void:
	box(x-4,y-4,w+8,h+9,DARK)
	for j in range(0,h,4):
		box(x,y+j,w,4,Color("302e50").lerp(Color("638691"),float(j)/h).to_html(false))
	for u in range(x,x+w-12,13):
		var top := y+rng.randi_range(6,30)
		box(u,top,12,y+h-top,"31314b")
		box(u+1,top-2,8,2,"666077")
		for v in range(top+4,y+h-3,6):
			box(u+2,v,3,2,"6c8992")
			if rng.randi()%3==0:box(u+7,v,3,2,"e7a664")
	var road := y+int(h*0.58)
	for j in range(7,w,49):
		box(x+j,road,5,y+h-road,"252239")
		box(x+j+1,road,1,y+h-road,"555166")
	for u in range(w):
		var v := road-int(u*0.055)
		box(x+u,v,1,8,"262439")
		box(x+u,v,1,1,"c17b58")
		if u%12<6:box(x+u,v+2,1,1,"748797")
		if u%41==14:
			box(x+u,v-9,1,9,"35344a")
			box(x+u-1,v-10,4,2,"ffd897")
			glow(x+u,v-9,10,10,"ffad5c65")
	for j in range(0,w-33,63):
		for i in 24:
			box(x+j+27-i,y+3+i*2,4,2,"96c8cc1d")
			box(x+j+33-i,y+3+i*2,1,2,"b2dbd920")

func _rolling(drop: int) -> void:
	var edge := 22+drop
	box(0,115,64,16,"332c40")
	box(0,125,64,2,"7196a6")
	for y in range(22,edge,6):
		box(0,y,64,6,"292633")
		box(0,y,63,4,"55515d")
		box(0,y,63,1,"888086")
		box(3,y+1,10,2,"625868")
		box(46,y+1,10,2,"454356")
		box(19+y%13,y+2,11,1,"686373")
	box(0,edge-3,65,6,DARK)
	box(1,edge-3,63,2,"af6745")
	cut(25,edge-8,17,6,DARK)
	box(28,edge-7,11,2,"bf875c")

func _rack(x: int,y: int) -> void:
	box(x-3,y-19,62,24,"242333")
	for i in 6:
		box(x+3+i*9,y-16,2,17,"686c71")
		box(x+4+i*9,y-16,1,17,"bbab94")
	for i in 3:
		cut(x+1+i*5,y-15,6,15,"5b8791",2)
		box(x+2+i*5,y-14,2,12,"f3dfb9")
	box(x-3,y,62,4,"30314a")
	box(x-2,y,60,1,"f1c895")
	box(x-2,y+1,60,2,"847679")
	for u in [x,x+52]:box(u,y+4,3,5,"392534")

func _basin() -> void:
	box(45,67,95,58,"252333")
	for y in range(68,90,6):
		for x in range(46,139,9):box(x,y,8,5,"48404b")
	for x in [46,77,108]:
		box(x,103,30,21,"41374a")
		box(x+1,105,28,18,"302c3b")
		box(x+6,109,17,2,"634852")
		box(x+6,109,17,1,"977065")
	# Spout over the bowl, with a clear strip of floor at the near end.
	cut(71,70,38,6,DARK,3)
	box(73,71,34,4,"66929b")
	box(74,71,31,1,"e5d7ae")
	for x in [71,103]:
		box(x,74,6,6 if x==71 else 15,DARK)
		box(x+1,74,3,5 if x==71 else 14,"739298")
		box(x+1,74,1,5 if x==71 else 14,"dbd4af")
	box(99,79,14,4,"bc6541")
	box(99,79,14,1,"ffba67")
	cut(46,87,83,20,DARK,3)
	box(47,88,81,4,"b3c3b5")
	box(48,89,79,2,"658792")
	box(54,90,68,7,"2f4559")
	box(56,93,64,4,"548994")
	box(49,97,78,8,"456173")
	box(49,97,78,2,"d5dfc1")
	box(49,99,78,2,"80989a")
	box(69,101,33,1,"6d8592")
	for x in [55,116]:pipe(x,105,4,22)
	pipe(78,105,5,13)
	pipe(78,116,28,4)
	if get_parent().page in ["water","wash","sunday"]:
		box(73,80,2,13,"8acdd7")
		box(74,80,1,12,"c4dfd8")
		box(70,92,8,1,"dce8cd")

func _board(x: int) -> void:
	cut(x,78,14,28,"271c2a",2)
	box(x+1,79,12,26,"b0653d")
	box(x+2,79,1,25,"ffbd6b")
	box(x+6,80,2,24,"924433")
	box(x+4,82,6,3,DARK)
	for y in [91,94,97]:box(x+4,y,6,1,"cb8050")

func _chair(x: int,y: int) -> void:
	for u in [x-12,x+10]:
		box(u,y,4,31,DARK)
		box(u+1,y,1,29,"b86740")
	box(x-11,y+17,23,3,"884139")
	box(x-11,y+17,23,1,"d68a4b")
	cut(x-16,y-5,33,8,DARK,2)
	box(x-14,y-4,29,5,"ab4a36")
	box(x-12,y-4,25,1,"fdaf57")

func _table(x: int,y: int,w: int) -> void:
	cut(x-3,y-2,w+6,16,DARK,3)
	box(x-1,y-1,w+2,9,"c87745")
	box(x,y,w,1,"ffcd7f")
	for i in 12:
		box(x+1+rng.randi_range(0,w-16),y+2+i%5,12,1,"ab5736")
	box(x-1,y+8,w+2,4,"723435")
	box(x,y+8,w,1,"ef9c50")
	for u in [x+6,x+w-12]:
		box(u-1,y+13,9,47,DARK)
		box(u,y+13,6,45,"723736")
		box(u+1,y+13,1,44,"ab5d3a")
	box(x+12,y+44,w-23,5,"502d36")
	box(x+12,y+44,w-23,1,"bc7040")
	box(x-6,y+59,w+13,3,"21192b")
