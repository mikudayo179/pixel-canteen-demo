extends Node2D

const Room = preload("res://assets/maps/story/depot_room.gd")
const Paper = preload("res://assets/maps/story/depot_paper.gd")
const TURN_TIME := 0.82
var wide := false
var turn := 0.0
var study := ""

func _ready() -> void:
	for key in ["Hall","Loft","Call","Tables","Lamp","Table","Desk","Bunk","Curtain"]:
		var part := Room.new()
		part.name = key
		add_child(part)
	for key in ["Bundle","Reply","MealA","MealB","West","South","Dates","Ink","Results"]:
		var part := Paper.new()
		part.name = key
		add_child(part)
	set_process(false)

# Both fourth-morning alternatives occupy the same filtered slot. Only an
# actual Forward turns the vouchers. Restore and Previous are instant.
func present(flow, advancing: bool) -> void:
	var line: int = flow.state.line
	if flow.state.id=="depot":
		if line==1:show_plate("month")
		elif line>=4:show_plate("waiting")
		else:show_plate("supper")
	elif flow.state.id=="after_c":
		match line:
			0: show_plate("arrival")
			1: show_plate("face")
			2:
				show_plate("reverse")
				if advancing:
					set_turn(0.0)
					set_process(true)
			3: show_plate("pages")
			_: show_plate("results")

# Book, reply and bunk are separate art studies, never cuts from the diner.
func show_plate(mode: String) -> void:
	set_process(false)
	study = mode
	wide = mode in ["supper","arrival","hall"]
	var bunk := mode in ["bunk","private"]
	for key in ["Hall","Loft","Call","Tables","Lamp","Table"]:
		get_node(key).visible = wide
	$Desk.visible = not wide and not bunk
	$Bunk.visible = bunk
	$Curtain.visible = mode=="private"
	$Bundle.visible = mode=="book"
	$Reply.visible = mode=="reply"
	$MealA.visible = mode in ["arrival","supper","month","face","reverse"]
	$MealB.visible = mode in ["arrival","face","reverse"]
	$West.visible = mode in ["supper","month","waiting","face","reverse","pages","results","blank","mixed"]
	$South.visible = $West.visible
	$Results.visible = mode=="results"
	set_turn(1.0 if mode=="reverse" else 0.0)
	for part in [$MealA,$MealB]:
		if part.visible:part.queue_redraw()

func set_turn(progress: float) -> void:
	turn = clampf(progress,0,1)
	var slide := smoothstep(0.65,1.0,turn)
	for i in 2:
		var slip := $South if i else $West
		var t := clampf((turn-i*0.29)/0.36,0,1)
		slip.back = t>=0.5 or (study=="mixed" and i==1)
		slip.fold = absf(1.0-2.0*t)
		var x := lerpf(207 if i else 41,161 if i else 87,slide)
		slip.position = Vector2.ZERO if wide or study in ["pages","results"] else Vector2(roundf(x),54-roundf(sin(t*PI)*7))
		slip.queue_redraw()
	$Dates.visible = study in ["month","waiting","face"] or (study=="reverse" and not $South.back)
	$Ink.visible = study=="reverse" and $West.back
	$Dates.queue_redraw()
	$Ink.queue_redraw()

func _process(delta: float) -> void:
	set_turn(turn+delta/TURN_TIME)
	set_process(turn<1.0)
