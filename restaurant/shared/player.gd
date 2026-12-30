extends CharacterBody2D

@export var move_speed: float = 120.0

const WalkGrid = preload("res://restaurant/walk_grid.gd")
signal reached(target: Node2D)
signal unreachable

var controls_enabled: bool = true:
	set(value):
		controls_enabled = value
		if not value:
			cancel_walk()

var _navigation: WalkGrid
var _route := PackedVector2Array()
var _target: Node2D
var _blocked_time := 0.0
var _waypoint := 0

var _facing: int = 0
const FACING := ["down","up","left","right"]
var _track := preload("res://restaurant/pixel_track.gd").new("street")

@onready var character_sprite: Sprite2D = $Sprite2D
@onready var interaction_hint: Label = $InteractionHint

func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	_update_walk(Vector2.ZERO)

func configure_room(room: Node) -> void:
	cancel_walk()
	_navigation = WalkGrid.new(room, $CollisionShape2D.shape.size / 2.0)

func walk_to(point: Vector2, target: Node2D = null, reach := 0.0) -> void:
	cancel_walk()
	if not controls_enabled or not _navigation:
		return
	_target = target
	_route = _navigation.path(global_position, point, reach)
	if _route.is_empty():
		cancel_walk()
		unreachable.emit()
	queue_redraw()

func cancel_walk() -> void:
	if _route.is_empty() and _target == null:
		return
	_target = null
	_waypoint = 0
	_blocked_time = 0
	_route.clear()
	queue_redraw()

func walking() -> bool:
	return not _route.is_empty()

func _draw() -> void:
	if walking():
		var at := to_local(_route[-1]).round()
		var ink := Color("#ffde85") if is_instance_valid(_target) else Color("#f2ffdc")
		for dx in [-1, 1]:
			for dy in [-1, 1]:
				draw_rect(Rect2(at + Vector2(dx*7-2, dy*7-2), Vector2(4, 4)), ink)

func _physics_process(delta: float) -> void:
	if not controls_enabled:
		velocity = Vector2.ZERO
		_update_walk(Vector2.ZERO)
		return

	var arrows := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var keys := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := (arrows + keys).limit_length()
	if not direction.is_zero_approx():
		cancel_walk()
	elif walking():
		_follow_route(delta)
		return
	velocity = direction * move_speed
	move_and_slide()
	_update_walk(get_position_delta())

func _follow_route(delta: float) -> void:
	var distance := _route[_waypoint] - global_position
	if distance.length() <= 0.8:
		_waypoint += 1
		if _waypoint == _route.size():
			var arrived := _target
			cancel_walk()
			velocity = Vector2.ZERO
			_update_walk(Vector2.ZERO)
			if is_instance_valid(arrived) and not arrived.is_queued_for_deletion():
				reached.emit(arrived)
			return
		distance = _route[_waypoint] - global_position
	velocity = distance.limit_length(move_speed * delta) / delta
	var before := position
	move_and_slide()
	_update_walk(get_position_delta())
	queue_redraw()
	_blocked_time = _blocked_time + delta if before.distance_to(position) < 0.1 else 0.0
	if _blocked_time >= 0.3:
		cancel_walk()
		unreachable.emit()

func _update_walk(motion: Vector2) -> void:
	var moving := not motion.is_zero_approx()
	if moving:
		# Tiny position rounding on a diagonal should not restart a different stride.
		if absf(motion.x) + 0.0001 >= absf(motion.y):
			_facing = 2 if motion.x < 0.0 else 3
		else:
			_facing = 1 if motion.y < 0.0 else 0
	_track.select(("move_" if moving else "stopped_") + FACING[_facing])
	var previous := _track.index
	_track.advance(0.0,motion.length())
	if moving and is_visible_in_tree():
		GameState.sound.stride(_track,previous)
	character_sprite.frame = _track.cell

func set_interaction_hint(text: String) -> void:
	if interaction_hint.text != text:
		interaction_hint.text = text
		interaction_hint.visible = not text.is_empty()
