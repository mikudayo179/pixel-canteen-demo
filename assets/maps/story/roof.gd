extends Node2D

const Deck = preload("res://assets/maps/story/roof_scenery.gd")
const Part = preload("res://assets/maps/story/roof_layers.gd")
const Light = Deck.Light
const FIRST_CALL := 24 # Local test digits only. No queue number in the book.
var photo := preload("res://assets/maps/story/north_photo.gd").new()
var deck := Deck.new()
var ringing := false
var elapsed := 0.0
var rolling := false

func _ready() -> void:
	deck.name = "Deck"
	add_child(deck)
	for id in ["Window","Tag","Windbreak","Cart","Sample","Ledge","Terminal","First","Second","ReturnPipe"]:
		var part := Part.new()
		part.name = id
		add_child(part)
	photo.name = "Photo"
	photo.position = Vector2(119,32)
	add_child(photo)
	photo.hide()
	set_process(false)

# Derive every layer again when going back a line, opening a save or switching
# branches. The optional phone call in expand is before the final two beats.
func present(flow) -> void:
	var page: String = flow.state.id
	var line: int = flow.state.line
	var remaining: int = flow.lines.size()-1-line
	var light := Light.DAY if page=="roof" else Light.DUSK if page in ["cart","expand"] else Light.NIGHT
	var issuing := page=="cargo" and remaining<=1
	var tickets := page in ["ask","short","refund","lost"] or issuing
	var focus: int = flow.state.seen.back() if not flow.state.seen.is_empty() else -1
	var screen := ""
	match page:
		"cart":
			if remaining<=1:screen = "pot"
		"ask","short": screen = "pending"
		"refund": screen = "separate"
		"lost":
			match line if flow.matches("sent") else -1:
				0,1: screen = "one"
				2: screen = "remote"
				3: screen = "table"
				4,5: screen = "boxes"
	var loaded := issuing or (page=="expand" and remaining==0)
	show_platform(light,page in ["expand","cargo"],loaded,tickets,focus)
	photo.present(screen)
	$Terminal.message = screen
	$Terminal.position = Vector2(9,8 if tickets else 24)
	$Terminal.visible = not screen.is_empty()
	$Ledge.visible = tickets or $Terminal.visible
	$Sample.visible = page=="expand" and remaining==1
	if page=="roof":
		$Tag.fastened = remaining==0
		$Window.number = FIRST_CALL if line<2 else FIRST_CALL+2
		ringing = line==1
		set_process(ringing)

func show_platform(light: int, docked: bool, loaded := false, tickets := false, focus := -1) -> void:
	set_process(false)
	rolling = false
	ringing = false
	elapsed = 0
	if deck.light!=light:
		deck.light = light
		deck.queue_redraw()
	$Windbreak.day = light==Light.DAY
	$Window.day = light==Light.DAY
	$Window.number = -1
	$Tag.visible = light==Light.DAY
	$Tag.fastened = false
	$Cart.position = Vector2.ZERO
	$Cart.visible = docked
	$Cart.loaded = loaded
	$Sample.hide()
	$Ledge.visible = tickets
	$Terminal.hide()
	photo.hide()
	for i in 2:
		var ticket := get_node("First" if i==0 else "Second") as Part
		ticket.visible = tickets
		ticket.active = focus==i
		ticket.position = Vector2(260+27*i,101 if ticket.active else 108)
	for child in get_children():
		if child!=deck:child.queue_redraw()

# The walk study can dispatch the entire vehicle. Narrative cuts after cargo
# open on the vacant marks, even when entered directly from a checkpoint.
func depart() -> void:
	if not $Cart.visible or rolling:return
	rolling = true
	elapsed = 0
	set_process(true)

func _process(delta: float) -> void:
	elapsed += delta
	if ringing:
		var next := FIRST_CALL + mini(2,floori(elapsed/0.48))
		if $Window.number!=next:
			$Window.number = next
			$Window.queue_redraw()
		ringing = next<FIRST_CALL+2
	if rolling:
		$Cart.position.x = roundi(elapsed*elapsed*70)
		if $Cart.position.x>=250:
			$Cart.hide()
			rolling = false
	set_process(rolling or ringing)
