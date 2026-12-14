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
var _walk_time: float = 0.0

@onready var character_sprite: Sprite2D = $Sprite2D
@onready var interaction_hint: Label = $InteractionHint

func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	_build_walk_frames()
	character_sprite.frame = _facing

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
		_update_walk(Vector2.ZERO, delta)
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
	_update_walk(direction, delta)

func _follow_route(delta: float) -> void:
	var distance := _route[_waypoint] - global_position
	if distance.length() <= 0.8:
		_waypoint += 1
		if _waypoint == _route.size():
			var arrived := _target
			cancel_walk()
			velocity = Vector2.ZERO
			_update_walk(Vector2.ZERO, delta)
			if is_instance_valid(arrived) and not arrived.is_queued_for_deletion():
				reached.emit(arrived)
			return
		distance = _route[_waypoint] - global_position
	velocity = distance.limit_length(move_speed * delta) / delta
	var before := position
	move_and_slide()
	_update_walk(velocity, delta)
	queue_redraw()
	_blocked_time = _blocked_time + delta if before.distance_to(position) < 0.1 else 0.0
	if _blocked_time >= 0.3:
		cancel_walk()
		unreachable.emit()

func _update_walk(direction: Vector2, delta: float) -> void:
	if direction.is_zero_approx():
		_walk_time = 0.0
		character_sprite.frame = _facing
		return
	if absf(direction.x) >= absf(direction.y):
		_facing = 2 if direction.x < 0.0 else 3
	else:
		_facing = 1 if direction.y < 0.0 else 0
	_walk_time = fmod(_walk_time + delta, 0.40)
	var row: int = 1 + int(_walk_time / 0.20)
	character_sprite.frame = row * 4 + _facing

func _build_walk_frames() -> void:
	# 复用已有的四向占位画。第二、三行交替抬起一只脚，保持原尺寸和像素边缘。
	var base: Image = character_sprite.texture.get_image()
	var atlas := Image.create_empty(64, 60, false, Image.FORMAT_RGBA8)
	atlas.blit_rect(base, Rect2i(0, 0, 64, 20), Vector2i.ZERO)
	for step in range(2):
		var y: int = (step + 1) * 20
		atlas.blit_rect(base, Rect2i(0, 0, 64, 20), Vector2i(0, y))
		for facing in range(4):
			var x: int = facing * 16 + (3 if step == 0 else 8)
			atlas.fill_rect(Rect2i(x, y + 17, 5, 3), Color.TRANSPARENT)
			atlas.blit_rect(base, Rect2i(x, 17, 5, 3), Vector2i(x, y + 16))
	character_sprite.texture = ImageTexture.create_from_image(atlas)
	character_sprite.hframes = 4
	character_sprite.vframes = 3

func set_interaction_hint(text: String) -> void:
	if interaction_hint.text != text:
		interaction_hint.text = text
		interaction_hint.visible = not text.is_empty()
