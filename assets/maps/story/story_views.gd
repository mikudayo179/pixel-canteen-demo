extends "res://assets/maps/pixels.gd"

# Fixed reverse angles for places outside the walkable street. The same
# elevated freight line crosses the market, old harbour and loading roof.
var view := ""
var seconds := 0.0
var rng := RandomNumberGenerator.new()
var roof := preload("res://assets/maps/story/roof.gd").new()
var depot := preload("res://assets/maps/story/depot.gd").new()
var office := preload("res://assets/maps/story/office.gd").new()
var east := preload("res://assets/maps/story/east.gd").new()
var hall := preload("res://assets/maps/story/ladder.gd").new()
var station := preload("res://assets/maps/story/station.gd").new()
var flat := preload("res://assets/maps/story/flat.gd").new()
var cinema := preload("res://assets/maps/story/cinema.gd").new()

func _ready() -> void:
	hall.name = "Hall"
	add_child(hall)
	hall.hide()
	station.name = "Station"
	add_child(station)
	station.hide()
	flat.name = "Flat"
	add_child(flat)
	flat.hide()
	roof.name = "Roof"
	add_child(roof)
	roof.hide()
	depot.name = "Depot"
	add_child(depot)
	depot.hide()
	office.name = "Office"
	add_child(office)
	office.hide()
	east.name = "East"
	add_child(east)
	east.hide()
	cinema.name = "Cinema"
	add_child(cinema)
	cinema.hide()

func show_view(shot: String) -> void:
	view = shot
	hall.visible = shot=="hall"
	station.visible = shot=="shoes"
	flat.visible = shot=="flat"
	roof.visible = shot=="roof"
	depot.visible = shot=="depot"
	office.visible = shot=="office"
	east.visible = shot=="east"
	cinema.visible = shot=="cinema"
	queue_redraw()

func _process(delta: float) -> void:
	if visible and view not in ["roof","awning","depot","office","east","cinema","flat","shoes","hall"]:
		seconds += delta
		queue_redraw()

func _draw() -> void:
	if view in ["roof","awning","depot","office","east","cinema","flat","shoes","hall"]:return
	rng.seed = 681
	var sun := view=="port"
	box(0,0,384,216,"252538")
	for i in 16:
		var top := Color("496478" if sun else "24203e")
		var base := Color("f9b570" if sun else "af5465")
		box(0,18+6*i,384,6,top.lerp(base,i/16.0).to_html(false))
	glow(236,70,120,54,"fda06366")
	if sun:
		draw_circle(Vector2(235,53),15,Color("ffe0a0"))
	for k in 2:
		for x in range(-9,384,18+k*11):
			var y := rng.randi_range(32,74)+18*k
			var ink := "414158" if k==0 else "29263e"
			box(x,y,19+k*10,110,ink)
			box(x+4,y-4,7,5,ink)
			box(x+6,y-14,1,12,ink)
			box(x+6,y-14,1,1,"ff9065")
			for j in range(y+4,109,7):
				if rng.randi()%3:
					box(x+2,j,6,2,"e6b777" if rng.randi()%3 else "6396a1")
					box(x+10,j,3,2,"736879")
	box(0,83,384,5,"17192b")
	box(0,83,384,1,"e89769")
	for x in range(14,388,73):
		box(x,88,5,39,"242238")
	var train := int(seconds*28)%530-130
	for i in 3:
		var x := train+i*37
		cut(x,74,36,9,"392739",2)
		box(x+2,75,32,1,"e57d50")
		for w in 5:
			box(x+3+w*6,77,4,3,"ffc67f" if w!=2 else "8ec3bf")
	for i in 3:
		for x in 384:
			box(x,24+i*4+sin(x*0.014)*13,1,1,"171926")
	match view:
		"port": _port()
	# A foreground ledge for the player's slips, boxes and ticket stubs.
	box(0,121,384,25,"271f32")
	box(0,121,384,2,"ba7654")
	for x in range(0,384,52):
		box(x,124,51,13,"62363a")
		box(x+3,125,27,1,"a45240")
		box(x+8,129,1,2,"c98054")
	box(0,137,384,79,"151526")

func _port() -> void:
	box(0,85,384,36,"3c5a72")
	for j in 75:
		var x := rng.randi_range(-5,389)+sin(seconds*2+j)*4
		box(x,rng.randi_range(86,124),rng.randi_range(3,21),1,"d39c6e" if j%3 else "629595")
	var ferry := int(seconds*6)%520-119
	cut(ferry,98,112,10,"1d263c",4)
	box(ferry+27,91,69,9,"bc674a")
	for x in 8:
		box(ferry+31+7*x,93,4,3,"ffe09f")
	for x in [0,111,335,370]:
		pipe(x,0,10,123)
	for side in [0,341]:
		box(side,20,43,101,"261c31")
		for x in 4:
			box(side+x*10,21,8,96,"5f3b44")
			box(side+2+x*10,21,2,93,"9a5350")
	box(0,116,384,6,"553240")
