extends "res://assets/maps/pixels.gd"

# Small rehearsal set. The chair travels with the employee, the desk stays put.
var chair_x := 129

func _draw() -> void:
	box(0,0,288,162,"242538")
	for i in 11:
		box(0,7*i,288,7,Color("2c3752").lerp(Color("de8e72"),i/10.0).to_html(false))
	for i in 23:
		var top := 13+(i*37)%35
		var x := i*14-3
		box(x,top,12,74-top,"4f516a")
		box(x+1,top-1,8,1,"aca29e")
		for j in range(top+3,72,5):
			box(x+2,j,8,1,"73768b")
			if (i+j)%3==1:box(x+4,j,3,1,"ffc892")
	for i in 12:
		var top := 31+(i*31)%21
		var x := i*26-7
		box(x,top,21,82-top,"32364d")
		box(x+3,top-3,13,3,"3f4058")
		box(x+14,top-8,1,6,"4c4560")
		box(x+14,top-9,1,1,"fa8870")
		box(x+19,top,2,51,"52566c")
		for j in range(top+4,79,5):
			for k in 4:
				box(x+2+k*4,j,2,2,"efb28b" if (j+k*7)%5==2 else "51647b")
	for x in [4,73,145,217,281]:
		box(x,0,5,79,"222637")
		box(x+4,0,1,79,"64607a")
	for y in [0,5,10,15]:
		box(0,y,288,3,"232539")
		box(0,y+3,288,1,"5a5770")
	box(0,75,288,48,"22273b")
	box(0,75,288,2,"89829a")
	box(0,78,288,4,"41475e")
	for x in range(2,288,25):
		box(x,87,23,24,"31354b")
		box(x,87,23,1,"4a5166")
	box(0,123,288,39,"39364b")
	for y in [125,130,137,146,157]:
		box(0,y,288,1,"292738")
		box(0,y+1,288,1,"494258")
		for x in range((y*17)%91,288,91):box(x,y+1,1,6,"302c42")
	# Cabinets, files and a pair of status lights.
	for x in [7,39,246]:
		cut(x,64,31,66,"1b1d2c")
		box(x+1,65,29,62,"454960")
		box(x+2,66,27,1,"73728a")
		for y in [70,89,108]:
			box(x+2,y,27,17,"242738")
			box(x+3,y+1,25,14,"363c53")
			box(x+10,y+4,11,3,"69677b")
			box(x+11,y+5,9,1,"adadb4")
		for j in 5:
			box(x+4+4*j,49+j,4,15-j,"40394d")
			box(x+4+4*j,49+j,3,14-j,"875658" if j==1 else "65758b")
			box(x+4+4*j,53+j,3,3,"e3c3a4")
	# The working display, recessed keyboard and a tea mug.
	cut(147,128,84,5,"1d1e3090")
	box(165,90,5,39,"181b2a")
	box(166,91,2,34,"66677b")
	box(207,89,21,40,"1b1d30")
	for y in [92,104,116]:
		box(208,y,18,11,"41455c")
		box(213,y+2,8,1,"a78e83")
	cut(151,84,82,7,"1d1e2d")
	box(152,85,80,2,"e2ae82")
	box(152,87,80,2,"855950")
	box(185,70,4,14,"252838")
	box(177,82,21,2,"555771")
	cut(166,47,43,30,"131827",2)
	cut(167,48,41,28,"52627c")
	box(169,50,37,23,"172b3c")
	box(170,51,35,2,"427a8b")
	for j in 5:
		box(171,55+j*3,4,1,"e6ba79" if j==2 else "5c9ca6")
		box(177,55+j*3,6+j*3,1,"7bcec6")
		box(198,55+j*3,5,1,"7697bd")
	box(171,71,32,1,"50718b")
	cut(152,82,21,2,"8691a3")
	cut(216,76,7,8,"dca56e")
	box(217,77,5,1,"784146")
	cut(222,78,4,4,"dca56e")
	box(223,79,2,2,"252637")
	var x := chair_x
	cut(x-22,129,44,4,"19192998")
	for s in [-1,1]:
		cut(x+13*s-3,125,6,6,"171a24")
		cut(x+13*s-1,127,2,2,"69738a")
	box(x-15,124,31,2,"50495c")
	box(x-2,105,5,19,"1a1a2e")
	box(x-1,108,2,15,"898599")
	cut(x-18,99,33,8,"1a1b28",2)
	cut(x-17,100,31,5,"6b4550")
	box(x-15,100,27,1,"c87a5f")
	cut(x-21,64,14,37,"151727",3)
	cut(x-20,65,12,35,"6a424c",3)
	box(x-18,68,2,25,"a85d52")
