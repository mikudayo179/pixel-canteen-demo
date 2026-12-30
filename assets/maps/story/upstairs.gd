extends "res://assets/maps/pixels.gd"

# Seen through the clear strip between the sign, bell and door handle.
enum Pane { CLEAR, MIST, TRACE }
var pane := Pane.CLEAR
var occupied := false

func present(state: Pane, watching: bool) -> void:
	pane = state
	occupied = watching
	queue_redraw()

func _draw() -> void:
	_clear()
	if occupied:_table()
	if pane>=Pane.MIST:_mist()
	if pane==Pane.TRACE:_trace()
	_frame()

func _clear() -> void:
	_street()
	# Amber kitchen light falls off towards the blank projection wall.
	box(1,3,28,15,"b17557")
	box(2,4,26,12,"e8ab68")
	box(3,5,19,8,"ffdb8b")
	box(21,5,7,9,"c9cf9e")
	box(2,4,26,1,"8d584b")
	for x in [6,17]:
		box(x,4,1,2,"5c4342")
		box(x-1,6,3,1,"fff5c4")

func _frame() -> void:
	for x in [1,10,21,28]:
		box(x,3,1,15,"503e43")
		box(x,3,1,2,"9e6555")
	box(1,17,28,1,"664048")
	box(0,18,30,1,"bc7860")

func _street() -> void:
	box(0,0,30,63,"242238")
	box(0,0,30,1,"8e6670")
	box(1,1,28,1,"594254")
	box(1,20,28,40,"43364a")
	# Two darker storeys and the stair off the pavement.
	for y in [22,42]:
		box(0,y-1,30,1,"705362")
		box(1,y,27,17,"212236")
		for x in [2,11,20]:
			box(x,y+2,7,13,"385163")
			box(x,y+2,7,2,"566276")
			box(x,y+6,7,1,DARK)
			box(x+3,y+3,1,12,"222738")
			box(x,y+13,7,2,"30344a")
		box(0,y+16,30,1,"865d61")
	box(1,38,28,1,"52465a")
	for x in range(2,28,4):box(x,34,1,4,"211e32")
	box(1,33,28,1,"181930")
	box(1,32,27,1,"765763")
	box(3,25,2,3,"c98a65")
	box(12,30,2,4,"84616a")
	box(2,43,17,15,"192138")
	box(2,43,16,2,"733d44")
	box(3,44,13,1,"ce8059")
	for i in 8:
		box(2+i*2,56-i,2,i+1,"394052")
		box(2+i*2,55-i,2,1,"908584")
		box(2+i*2,51-i,2,1,"202235")
	box(4,46,3,1,"ffcf7d")
	box(3,47,5,2,"fd9e5633")
	box(3,49,3,1,"bd665332")
	box(18,43,1,16,"74606a")
	box(20,48,7,3,"835153")
	box(20,50,7,1,"422d41")
	box(23,46,4,2,"ffbd75")
	box(1,60,28,1,"566479")
	box(4,61,11,1,"3a495e")

func _table() -> void:
	box(22,5,6,8,"a1d6ac")
	box(2,14,26,2,"7e5143")
	box(2,14,26,1,"ffcf80")
	# The far end has slumped down. No faces or legible screen content.
	for p in [Vector2i(3,11),Vector2i(8,10),Vector2i(17,10),Vector2i(24,12)]:
		box(p.x-1,p.y,3,3,"48404a")
		box(p.x-2,p.y+3,5,17-p.y-3,"3d3745")
		box(p.x-1,p.y,2,1,"74514c")
	box(5,13,1,4,"9f785d")
	box(22,13,2,1,"47504e")
	box(12,12,3,2,"994e3c")
	box(13,11,1,1,"74483d")
	box(11,12,1,1,"74483d")
	box(19,14,2,1,"fff0b7")
	box(6,14,2,1,"fff0b7")

func _mist() -> void:
	box(2,5,26,11,"d1e2d24d")
	for x in range(2,28):
		var depth := 2+roundi(1.4*sin(x*0.83))
		box(x,5,1,depth,"f5f1dc55")
		box(x,16-depth,1,depth,"acc7c245")
	for x in [3,9,12,20,26]:
		box(x,7+x%4,1,2,"faf4d990")
	box(11,6,10,4,"f7f2d52b")

func _trace() -> void:
	for p in [Vector2i(12,9),Vector2i(14,8),Vector2i(16,7),Vector2i(18,7)]:
		box(p.x,p.y,2,1,"88634c")
		box(p.x,p.y+1,2,1,"fff3cc")
	if occupied:
		box(18,12,2,2,"54444a")
		box(19,9,1,4,"57444a")
		box(19,7,1,2,"664748")
		box(20,8,1,2,"864e40")
