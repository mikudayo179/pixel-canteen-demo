extends "res://counter/pixels.gd"

func _draw() -> void:
	cut(-7,4,15,4,"12172788")
	for x in [-4,1]:
		box(x,2,4,5,DARK)
	cut(-6,-3,13,7,DARK)
	box(-5,-2,11,5,"a14f3b")
	box(-4,-2,2,5,"d98543")
	cut(-5,-10,11,9,DARK,2)
	box(-4,-8,9,6,"e5a575")
	for x in [-2,2]:
		box(x,-6,1,2,DARK)
	box(-5,-10,11,3,"1c3344")
	box(-3,-11,7,2,"478285")
	box(-5,-8,10,1,"78ccc0")
	box(0,-2,2,4,"ffbd65")
	if GameState.requests.rice_run in ["unaccepted","in_progress"]:
		box(0,-18,2,4,"ffe49a")
		box(0,-13,2,1,"ffe49a")
