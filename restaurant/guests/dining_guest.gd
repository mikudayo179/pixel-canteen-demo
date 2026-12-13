extends Node2D

const GuestOrder = preload("res://restaurant/guests/guest_order.gd")

enum Phase { ARRIVING, WAITING, ORDERED, REACTING, LEAVING }

@onready var status_label: Label = $StatusLabel

var phase: Phase = Phase.ARRIVING
var move_speed: float = 195.0
# 未上菜时为 0，完成订单后记录 1～5 分的评价。
var satisfaction: int = 0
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
	show_status("入店")

func start_departure(route: Array[Vector2]) -> void:
	phase = Phase.LEAVING
	_set_route(route)
	show_status("离店")

func start_reaction(text: String, color: Color) -> void:
	phase = Phase.REACTING
	reaction_left = 1.55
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
	# 方块形的临时像素外观。状态文字和耐心条悬在角色头顶。
	draw_rect(Rect2(-12, 8, 24, 8), Color(0.12, 0.08, 0.07, 0.30))
	draw_rect(Rect2(-10, -1 + bob, 20, 15), Color("#252532"))
	draw_rect(Rect2(-8, 0 + bob, 16, 10), _body_color)
	draw_rect(Rect2(-8, -16 + bob, 16, 15), Color("#382934"))
	draw_rect(Rect2(-6, -12 + bob, 12, 10), Color("#e7af87"))
	draw_rect(Rect2(-4, -8 + bob, 2, 2), Color("#3a2a33"))
	draw_rect(Rect2(2, -8 + bob, 2, 2), Color("#3a2a33"))
	if phase == Phase.WAITING or phase == Phase.ORDERED:
		var ratio := patience_ratio()
		draw_rect(Rect2(-21, -24, 42, 4), Color("#291e29"))
		var bar_color := Color("#edb966") if ratio > 0.35 else Color("#e88178")
		draw_rect(Rect2(-20, -23, floorf(40.0 * ratio), 2), bar_color)
