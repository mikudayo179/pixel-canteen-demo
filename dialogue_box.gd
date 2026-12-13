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
	next_button.text = "CONTINUE" if current_line == dialogue_lines.size() - 1 else "NEXT"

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
