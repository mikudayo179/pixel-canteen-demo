extends "res://assets/maps/pixels.gd"

func _draw() -> void:
	var state := get_parent()
	match name:
		"Wallet":
			cut(265,113,65,21,"1e1c30",3)
			cut(266,114,63,18,"874548",3)
			box(268,116,59,11,"45263a")
			box(267,124,61,5,"a35142")
			for i in 12:box(269+i*5,129,3,1,"e5965d")
			cut(291,126,12,6,"412333")
			box(295,127,4,3,"da8d4e")
		"TicketA","TicketB":
			cut(-14,-6,29,15,"271b2c",2)
			cut(-13,-5,27,12,"ffda93")
			box(-12,-4,24,1,"ffedbb")
			box(-10,-2,12,2,"9e4643")
			box(-10,2,9,1,"be805d")
			for y in [-5,-2,1,4]:box(5,y,1,2,"793c40")
			box(8,-2,3,6,"b24b40")
			box(-13,0,2,2,"271b2c")
			box(12,0,2,2,"271b2c")
		"Pass":
			for i in state.uses:
				var x: int = i*8-7
				cut(x-1,-4,9,9,"562d38",3)
				cut(x,-3,7,7,"ff7131",2)
				cut(x+1,-2,5,5,"ffc15c")
				box(x+2,-1,3,3,"66333a")
				glow(x+3,0,11,10,"ff84324a")
		"Sticker": _sticker(state.sticker=="rail")
		"Foreground":
			# Two staggered rows in front of the pair at the aisle.
			for j in 2:
				for i in 10:
					if i in [1,2]:continue
					var x := i*46-14-j*18
					var y := 119+j*13
					cut(x,y,46,38,"14162a",5)
					cut(x+2,y+2,42,33,"582637" if j==0 else "392038",5)
					cut(x+4,y+3,38,28,"793040" if j==0 else "42213a",4)
					box(x+9,y+3,27,1,"b75049")
					box(x+10,y+8,26,1,"512137")
					box(x+8,y+9,2,18,"562239")
			box(0,167,384,49,"181725")

func _sticker(peeled: bool) -> void:
	# One removable fabric patch. Its lettering never belongs to the set.
	cut(-7,-1,15,14,"472833",2)
	cut(-6,-1,13,13,"f6c87e")
	var rows := [
		"01001111110","01001000010","11101111110","11001000010",
		"11001111110","01000000000","01011111111","01010101001",
		"01011111111","01001000100","01000111000","01011000111"]
	for y in rows.size():
		for x in 11:
			if rows[y][x]=="1":box(x-5,y,1,1,"682b30")
	if peeled:
		box(5,-2,4,3,"ef9a56")
		box(6,-3,3,2,"fff4c2")
