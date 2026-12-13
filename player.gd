extends CharacterBody2D

@export var move_speed: float = 120.0

var controls_enabled: bool = true
var _facing: int = 0
var _walk_time: float = 0.0

@onready var character_sprite: Sprite2D = $Sprite2D
@onready var interaction_hint: Label = $InteractionHint

func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	_build_walk_frames()
	character_sprite.frame = _facing

func _physics_process(delta: float) -> void:
	if not controls_enabled:
		velocity = Vector2.ZERO
		_update_walk(Vector2.ZERO, delta)
		return

	var arrows := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var keys := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := (arrows + keys).limit_length()
	velocity = direction * move_speed
	move_and_slide()
	_update_walk(direction, delta)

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
