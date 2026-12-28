extends "res://restaurant/street_actor.gd"

var nearby := false
var _marker_blocked := false
var _talking := false

func _init() -> void:
	super("neighbor",preload("res://assets/characters/neighbor/street.png"))

func set_talking(value: bool) -> void:
	_talking = value
	# A short approach can open the dialogue while the hand is still up.
	if track.name != "wave_down":
		rest()

func rest() -> void:
	play("talk" if _talking else "idle")

func wants_rice() -> bool:
	return GameState.requests.rice_run in ["unaccepted","in_progress"]

func watch_player(point: Vector2) -> void:
	var blocked := Rect2(position-Vector2(16,56),Vector2(32,50)).has_point(point)
	if blocked!=_marker_blocked:
		_marker_blocked = blocked
		queue_redraw()
	var distance := position.distance_to(point)
	if distance > 150 or not is_visible_in_tree():
		nearby = false
	elif distance < 122 and not nearby:
		nearby = true
		if GameState.requests.rice_run == "unaccepted" and track.name == "idle_down":
			play("wave")

func _draw() -> void:
	draw_rect(Rect2(-6,6,12,3),Color("12172788"))
	draw_rect(Rect2(-7,7,14,1),Color("12172788"))
	super()
	if wants_rice() and not _marker_blocked:
		draw_rect(Rect2(-1,-18,2,4),Color("ffe49a"))
		draw_rect(Rect2(-1,-13,2,1),Color("ffe49a"))
