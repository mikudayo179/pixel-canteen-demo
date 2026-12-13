extends Control

# 预加载通用对话框脚本，方便访问它的播放方法和完成信号。
const DialogueBox = preload("res://dialogue_box.gd")

## 首晚直接营业时预置的原材料数量（供后续调整上手难度）。
@export_range(0, 99, 1) var first_night_a: int = 3
@export_range(0, 99, 1) var first_night_b: int = 4

## 临时开场文字。以后只需替换说话人和台词，就可以使用正式剧情。
@export var opening_lines: Array[Dictionary] = [
	{"speaker": "SPEAKER A (TEMP)", "text": "Opening dialogue placeholder 1."},
	{"speaker": "SPEAKER B (TEMP)", "text": "Opening dialogue placeholder 2. Continue to begin the first evening shift."}
]

@onready var dialogue_box: DialogueBox = $DialogueBox

func _ready() -> void:
	# 游戏开始后立即播放开场对话，并监听对话完成信号。
	dialogue_box.dialogue_finished.connect(_on_dialogue_finished)
	dialogue_box.play(opening_lines)

func _on_dialogue_finished() -> void:
	# 等对话结束，延迟到场景树安全时进入第一晚。
	call_deferred("_start_first_night")

func _start_first_night() -> void:
	# 第一晚跳过白天采集，给新玩家准备可用于烹饪的初始食材。
	GameState.start_new_game()
	GameState.material_a_count = first_night_a
	GameState.material_b_count = first_night_b

	var result := get_tree().change_scene_to_file("res://nighttime.tscn")
	if result == OK:
		# 为正式新游戏建立首晚起始检查点；直接运行场景时不会写入存档。
		var save_result: Error = GameState.save_checkpoint("first_night")
		if save_result != OK:
			push_error("Could not save the first night: %s" % error_string(save_result))
	else:
		push_error("Could not start the first night: %s" % error_string(result))
