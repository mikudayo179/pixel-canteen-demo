extends Control

# 对话最后一句确认后，通知调用它的场景继续游戏。
signal dialogue_finished

@onready var speaker_label: Label = $Panel/Padding/Content/SpeakerLabel
@onready var body_label: Label = $Panel/Padding/Content/BodyLabel
@onready var step_label: Label = $Panel/Padding/Content/Footer/StepLabel
@onready var next_button: Button = $Panel/Padding/Content/Footer/NextButton

var dialogue_lines: Array[Dictionary] = []
var current_line: int = 0
var is_playing: bool = false
var _elapsed := 0.0
var _next_sound := 0.0

func _ready() -> void:
	# 只连接一次按钮点击信号，之后重复播放也不会重复触发。
	next_button.pressed.connect(_advance_dialogue)
	hide()

func play(lines: Array[Dictionary]) -> void:
	# 调用方提供每句对话的 speaker 和 text，不依赖具体剧情。
	dialogue_lines = lines
	current_line = 0
	is_playing = true

	if dialogue_lines.is_empty():
		_finish_dialogue()
		return

	show()
	_render_line()
	# 让按钮获得焦点，玩家可以点击它或按 Enter 继续。
	next_button.grab_focus()

func _render_line() -> void:
	var line: Dictionary = dialogue_lines[current_line]
	speaker_label.text = str(line.get("speaker", ""))
	body_label.text = str(line.get("text", ""))
	step_label.text = "%d/%d" % [current_line + 1, dialogue_lines.size()]
	next_button.text = tr("继续") if current_line == dialogue_lines.size() - 1 else tr("下一条")
	body_label.visible_characters = 0
	_elapsed = 0
	_next_sound = 0

func _process(delta: float) -> void:
	if not is_playing or body_label.visible_characters >= body_label.text.length():
		return
	_elapsed += delta
	var line := dialogue_lines[current_line]
	body_label.visible_characters = mini(int(_elapsed * 48), body_label.text.length())
	if _elapsed >= _next_sound:
		GameState.sound.blip(float(line.get("pitch", 1.0)), int(line.get("tone", 0)))
		_next_sound = _elapsed + clampf(float(line.get("interval", 0.105)), 0.06, 0.5)

func _advance_dialogue() -> void:
	if not is_playing:
		return

	current_line += 1
	if current_line >= dialogue_lines.size():
		_finish_dialogue()
	else:
		_render_line()

func _finish_dialogue() -> void:
	# 同一次播放只发送一次结束信号，并释放按钮焦点。
	if not is_playing:
		return

	is_playing = false
	next_button.release_focus()
	hide()
	dialogue_finished.emit()
