extends Node2D

const Room = preload("res://assets/maps/story/office_room.gd")
const Records = preload("res://assets/maps/story/office_records.gd")
var display := ""
var paper := ""
var unread := 0

func _ready() -> void:
	for key in ["Windows","Partition","Frost","Tracks","Desk","Phone","Monitor","Tray"]:
		var part := Room.new()
		part.name = key
		add_child(part)
	for key in ["Display","Shared","Left","Right","Middle","Ink"]:
		var part := Records.new()
		part.name = key
		add_child(part)
	move_screen(202)
	show_desk("")

func move_screen(x: int) -> void:
	$Shared.position.x = x

func present(flow) -> void:
	show_desk(flow.state.id,flow.state.line,flow.state.seen,flow.matches("signed"))

# Redraw from the chapter cursor, including a restored checkpoint or Previous.
# These seven pages have no conditional lines. Cast cues stay in ChapterCast.
func show_desk(page: String, line := 0, seen := [], signed_page := false) -> void:
	display = ""
	paper = ""
	unread = 0
	$Frost.visible = page=="six"
	$Windows.modulate = Color({"report":"ac9aba","sign":"e6bfaa","agent":"fff2c7"}.get(page,"ffffff"))
	match page:
		"seven","blanket":
			paper = "pair"
			display = "compare"
			if page=="blanket" and line>=2:display = "transfer"
		"report":
			display = "second" if line>=5 else "first"
			paper = "filed" if line>=9 else ("piles" if line>=7 else "hold")
		"six":
			if line==0:paper = "match"
			if line>=3:display = "anonymous"
			if line>=8:paper = "scope"
		"reply":
			paper = "letter" if line<2 else ("group" if line>=4 else "reply")
		"sign":
			if signed_page:paper = "added" if line>=3 else "addendum"
		"agent":
			if line>=1:paper = "filled" if 1 in seen else "forms"
			if line==2:
				unread = 10 if 0 in seen else 9
				if unread==9:display = "mail"
	$Display.visible = not display.is_empty()
	$Left.visible = not paper.is_empty()
	$Right.visible = paper in ["pair","match","letter","piles","filed","forms","filled"]
	$Middle.visible = paper in ["piles","filed"]
	$Ink.visible = paper in ["match","scope","letter","group","added","filled"]
	$Left.revealed = page=="blanket" or 0 in seen
	$Right.revealed = page=="blanket" or 1 in seen
	for part in [$Display,$Shared,$Left,$Right,$Middle,$Ink]:
		if part.visible:part.queue_redraw()
