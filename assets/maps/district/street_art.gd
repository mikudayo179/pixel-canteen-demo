extends "res://assets/maps/pixels.gd"

func _draw() -> void:
	box(0,0,384,216,"182233")
	for x in range(0,384,20):
		for y in range(24,192,14):
			box(x,y,19,13,"344356" if (x+y)%3 else "38475a")
			box(x+1,y,8,1,"475770")
			box(x+2,y+2,1,1,"253142")
	for x: int in [6,362]:
		pipe(x,22,7,177)
		pipe(x+7,24,4,169)
		for y in range(33,185,38):
			box(x-4,y,18,19,"1b2335")
			for i in 5:
				box(x-1,y+3+i*3,12,1,"607384")
			box(x+11,y+1,2,1,"f49565")
	for x: int in [31,349]:
		box(x,27,3,162,"57b5b5")
		glow(x,110,18,110,"45c5e332")
	for x: int in [169,210]:
		for y in range(29,185,11):
			box(x,y,2,6,"c6a26c")
	for x: int in [47,218]:
		for y: int in [45,117]:
			cut(x-2,y-1,120,57,"171b2d",3)
			box(x,y,116,51,"566778")
			box(x+1,y+1,114,14,"243042")
			box(x+1,y+15,114,35,"222c3b")
			for i in 3:
				var px := x+3+i*37
				var pond := x > 200 and y == 45
				var crop := x < 200
				var edge := "69dfda" if pond else ("92b79a" if crop else "ffa55e")
				box(px,y+17,35,31,"294e64" if pond else ("334749" if crop else "625044"))
				for b in 4:
					box(px+3,y+19+b*6,30,1,"497789" if pond else "252d3770")
				if crop:
					for n in 7:
						box(px+4+n*4,y+21+n%3,2,3,"6a976e" if y==45 else "bd8f85")
				for dy in [18,46]:
					box(px+1,y+dy,4,1,edge)
					box(px+30,y+dy,4,1,edge)
				glow(px+18,y+18,21,18,edge+"24")
			pipe(x,y+51,115,4)
			for i in 5:
				box(x+109-i*3,y+6,1,4,"8ac6c5")
	box(169,36,46,26,"131e30")
	box(171,37,42,2,"74e4e0")
	for i in 7:
		box(171+i*6,40,6,8,"427e8c" if i%2 else "275365")
	pipe(166,48,6,26)
	pipe(212,48,6,26)
	for x: int in [161,217]:
		box(x,169,7,14,"392532")
		box(x+1,171,5,10,"ffb668")
		glow(x+4,176,25,22,"ff744f6e")
	box(170,169,44,19,"733931")
	box(171,170,42,2,"ffd38c")
	for i in 16:
		box(48+i*18,108,9,1,"7fc0c544")
