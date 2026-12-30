extends "res://assets/maps/pixels.gd"

# Only the six-slot block overrides Street's original twelve-slot drawing.
const Art = preload("res://assets/maps/district/district_art.gd")

func build(street) -> void:
	var map = street.get_node("Map")
	for path in ["Merchant/Counter","Merchant/CounterTop","Merchant/PricesLabel","CanteenEntrance/EntranceMarker"]:
		map.get_node(path).hide()
	map.get_node("Merchant/MerchantLabel").add_theme_font_size_override("font_size",14)
	for edge in map.get_node("Boundary").get_children():
		if edge is Polygon2D:edge.hide()
	var sign: Label = map.get_node("CanteenEntrance/EntranceLabel")
	sign.position.y = -4
	sign.position.x = -43
	sign.size.x = 102
	sign.add_theme_font_size_override("font_size",16)
	sign.add_theme_color_override("font_color",Color("ffedbc"))
	sign.add_theme_constant_override("outline_size",4)
	for id in ["Shadows","Home","Transit","Stairs","Repair","Clinic","Diner"]:
		add_child(Art.new(id))
	for label in [map.get_node("CollectionPlots/PlotALabel"),map.get_node("CollectionPlots/PlotBLabel")]:
		label.position.y = 170
		label.add_theme_font_size_override("font_size",16)
	# Keep the trays through a harvest. Each load follows the existing spot's
	# lifetime, including queued deletions when a save is restored.
	for spot in street.collection_spots.get_children():
		var id: String = spot.get_meta("ingredient_id")
		var anchor: Vector2 = (spot.position/3.0).round()
		var tray = Art.new("Tray",id)
		tray.position = anchor
		add_child(tray)
		for part in spot.get_children():
			if part is Polygon2D or part is Sprite2D:part.hide()
		var goods = Art.new("Goods",id)
		goods.position = anchor*3-spot.position
		goods.scale = Vector2(3,3)
		spot.add_child(goods)

func _draw() -> void:
	box(0,0,384,216,"1f2030")
	# Two courses of worn paving meet at the original cross street.
	for row in 18:
		for col in 18:
			var x := 12+col*21+row%2*10
			var y := 18+row*10
			var v := (col*13+row*7+col*row)%5
			box(x,y,21,10,"354051")
			box(x,y,20,9,["536172","536172","505d6d","505b6c","4b5869"][v])
			box(x+1,y,7+v*2,1,"63707b")
			if v<2:
				box(x+4+row%8,y+6,3,1,"424c5e")
				box(x+6+row%8,y+7,1,1,"68747d")
	for x in [42,215]:
		box(x,43,127,3,"9ca6a12c")
		for i in 5:box(x+6+i*22,47,12,1,"879a994f")
	# A clearer, well-travelled band joins both alleys at the crossing.
	box(38,99,307,15,"c8af8a14")
	box(169,77,47,87,"efc7980a")
	for x in [41,221]:
		for k in 4:
			var a: int = x+22+k*28
			box(a,100,1,14,"2b354636")
			box(a+1,100,1,14,"a2aaa921")
			box(a+3,112,7,1,"c7ab8429")
	for x in [173,209]:
		for y in [81,93,120,139,156]:
			box(x,y,2,2,"374350")
			box(x,y,2,1,"949182")
	for side in [0,1]:
		var x := 34 if side==0 else 345
		for y in range(25,194,18):
			box(x,y,5,16,"2b3142")
			for j in 5:box(x,y+j*3,5,1,"687079")
		_service_wall(0 if side==0 else 354,side)
	for x in [166,216]:
		for y in range(79,167,14):
			box(x,y,2,7,"c19f70")
			box(x,y+3,1,2,"746658")
	for x in [48,219]:
		for i in 8:box(x+i*15,108,8,1,"a7bfc049")
		_rack(x,x>100)
	for x in [177,204]:
		for y in range(81,170,17):
			box(x,y,1,16,"262b3a39")
			box(x+1,y,1,13,"adb0a321")
	for x in [38,336]:
		for y in [49,99,179]:
			box(x,y,10,1,"313749")
			box(x+1,y+1,5,1,"889096")
			box(x+4,y+2,3,1,"454555")
	for x in [32,345]:
		for y in [33,136]:
			pipe(x,y,8,5)
			box(x+1,y+5,5,1,"2b303e")
			for j in 4:
				box(x+4-j,y+7+j*2,7+j,1,"82959a60")
				box(x+6-j,y+8+j*2,3,1,"343e51")
	for x in [52,231,319]:
		cut(x,102,12,8,"303749",2)
		cut(x+1,103,10,6,"656878",2)
		for j in 4:box(x+2+j*2,104,1,4,"36384a")

func _service_wall(x: int,side: int) -> void:
	box(x,16,30,187,"242233")
	var edge := x+25 if not side else x
	box(edge,21,5,175,"826058")
	box(edge+1,21,1,175,"ce926e")
	pipe(x+9,23,6,168)
	for y in [25,82,139]:
		box(x,y,25,36,"181c2c")
		box(x+2,y+3,21,28,"414357")
		for j in 3:
			box(x+3+j*7,y+6,5,17,"233344")
			box(x+3+j*7,y+7,5,9,"a17758" if j==side else "4e6875")
			box(x+3+j*7,y+14,5,1,"262836")
		for j in 3:box(x,y+1+j*2,26,1,"775060")
		box(x+3,y+26,16,8,"202232")
		for n in 3:box(x+4,y+27+n*2,14,1,"67707b")
		for j in 5:
			box(x+17+j*2,y+31-j%3,3,4,"496762" if j%2 else "719379")
		box(x+17,y+35,11,3,"925744")
		box(edge-1,y+39,7,4,DARK)
		box(edge,y+40,5,1,"ce9470")
	# Old insulated copper elbows and junction boxes in the service recess.
	for y in [66,123,180]:
		pipe(x+2,y,24,5)
		box(x+2,y+1,19,1,"cd8a63")
		cut(x+14,y-3,9,11,DARK)
		box(x+15,y-2,7,8,"63505a")
		box(x+15,y-2,7,1,"ac7961")
		box(x+17,y,3,2,"282b3d")
		box(x+16,y+4,2,1,"ec9f61")

func _rack(x: int,cold: bool) -> void:
	var rim := "7ea5ae" if cold else "b09768"
	cut(x-2,56,119,41,"212235",2)
	box(x,56,115,39,"353845")
	box(x,55,115,1,rim)
	box(x,57,115,9,"273344" if cold else "2a3939")
	for j in 4:
		box(x+91+j*4,59,2,4,"80aaa8" if cold else "90a479")
	for i in 6:
		box(x+56+i*4,59,2,4,"1b2836")
		box(x+56+i*4,63,2,1,"485359")
	box(x+87,58,1,7,"494956")
	if not cold:
		for i in 7:
			box(x+100+i*2,55-i%4,2,3,"70947a")
			box(x+99+i*2,55-i%4,2,1,"9eae73")
	else:
		pipe(x+87,53,25,3)
	for i in 3:
		box(x+4+i*39,95,6,3,"222232")
		box(x+5+i*39,95,4,1,rim)
	box(x,94,115,1,rim)
