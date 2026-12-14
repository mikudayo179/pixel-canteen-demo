extends Node2D

const GuestOrder = preload("res://restaurant/guests/guest_order.gd")

enum Phase { ARRIVING, WAITING, ORDERED, REACTING, LEAVING }

@onready var status_label: Label = $StatusLabel

var phase: Phase = Phase.ARRIVING
var move_speed: float = 195.0
# 未上菜时为 0，完成订单后记录 1～5 分的评价。
var satisfaction: int = 0
var served_icon: Texture2D
var order: GuestOrder
var profile_id: String
var guest_name: String
var seat_index: int
var patience_left: float
var starting_patience: float
var reaction_left: float
var _route: Array[Vector2] = []
var _route_index: int
var _body_color := Color("#647e83")
var _walk_elapsed: float = 0.0

func start_arrival(origin: Vector2, route: Array[Vector2], color: Color) -> void:
	position = origin
	_body_color = color
	phase = Phase.ARRIVING
	_set_route(route)
	show_status("")

func start_departure(route: Array[Vector2]) -> void:
	phase = Phase.LEAVING
	_set_route(route)
	show_status("")

func start_reaction(text: String, color: Color) -> void:
	phase = Phase.REACTING
	reaction_left = 2.4
	show_status(text, color)

func advance_movement(delta: float, speed: float) -> bool:
	# 每一段路都按速度依序走完，帧间隔较长时也不会跳过转弯处。
	var remaining := delta * speed
	while _route_index < _route.size():
		var target := _route[_route_index]
		var distance := position.distance_to(target)
		if distance > remaining:
			position = position.move_toward(target, remaining)
			_walk_elapsed += delta
			queue_redraw()
			return false
		position = target
		remaining -= distance
		_route_index += 1
	_walk_elapsed = 0.0
	queue_redraw()
	return true

func patience_ratio() -> float:
	return clampf(patience_left / maxf(starting_patience, 0.01), 0.0, 1.0)

func show_status(text: String, color: Color = Color("#eef1cf")) -> void:
	status_label.text = text
	status_label.add_theme_color_override("font_color", color)
	queue_redraw()

func _set_route(route: Array[Vector2]) -> void:
	_route = route
	_route_index = 0

func _draw() -> void:
	var bob := 0.0
	if phase == Phase.ARRIVING or phase == Phase.LEAVING:
		bob = roundf(sin(_walk_elapsed * 24.0) * 1.5)
	if phase == Phase.REACTING and served_icon != null:
		bob = roundf(sin(reaction_left * 11.0) * 2.0)
	draw_rect(Rect2(-12, 8, 24, 8), Color(0.12, 0.08, 0.07, 0.30))
	draw_rect(Rect2(-10, -1 + bob, 20, 15), Color("#252532"))
	draw_rect(Rect2(-8, 0 + bob, 16, 10), _body_color)
	draw_rect(Rect2(-8, -16 + bob, 16, 15), Color("#382934"))
	draw_rect(Rect2(-6, -12 + bob, 12, 10), Color("#e7af87"))
	draw_rect(Rect2(-10, -18 + bob, 18, 6), Color("#402934"))
	draw_rect(Rect2(-6, -20 + bob, 12, 4), Color("#402934"))
	draw_rect(Rect2(-6, -16 + bob, 6, 2), Color("#704843"))
	draw_rect(Rect2(-10, 1 + bob, 3, 7), _body_color.lightened(0.2))
	draw_rect(Rect2(7, 1 + bob, 3, 7), _body_color.darkened(0.2))
	draw_rect(Rect2(-3, 0 + bob, 6, 3), Color("#ffd49b"))
	if profile_id == "rush":
		draw_rect(Rect2(-10, -16 + bob, 23, 4), Color("#c27673"))
	elif profile_id != "local":
		draw_rect(Rect2(4, -17 + bob, 6, 6), Color("#ffd36c"))
		draw_rect(Rect2(6, -15 + bob, 2, 2), Color("#ce593e"))
	draw_rect(Rect2(-4, -8 + bob, 2, 2), Color("#3a2a33"))
	draw_rect(Rect2(2, -8 + bob, 2, 2), Color("#3a2a33"))
	if phase == Phase.REACTING and served_icon != null:
		draw_texture_rect(served_icon, Rect2(-12, 14, 24, 24), false)
	if phase == Phase.WAITING or phase == Phase.ORDERED:
		if phase == Phase.ORDERED and order.requested_tag == "":
			draw_rect(Rect2(-15, -55, 30, 29), Color("#392432"))
			draw_texture_rect(GameState.catalog.icon(order.recipe_id), Rect2(-12, -53, 24, 24), false)
		var ratio := patience_ratio()
		draw_rect(Rect2(-21, -24, 42, 4), Color("#291e29"))
		var bar_color := Color("#edb966") if ratio > 0.35 else Color("#e88178")
		draw_rect(Rect2(-20, -23, floorf(40.0 * ratio), 2), bar_color)
