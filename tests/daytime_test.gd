extends Node

## 白天测试时预置的金钱，可在 Inspector 中修改。
@export_range(0, 999, 1) var starting_money: int = 35

func _ready() -> void:
	# 等待场景树准备完成，再启动测试。
	call_deferred("_start_test")

func _start_test() -> void:
	# 从场景树获取自动加载的 GameState 节点，设置测试余额。
	var game_state := get_node_or_null("/root/GameState")
	if game_state == null:
		push_error("GameState autoload is missing. Please reopen the Godot project.")
		return

	game_state.set("money", starting_money)
	print("Daytime test balance: %d" % starting_money)

	# 切换到正式白天场景，直接使用实际游戏逻辑。
	var result := get_tree().change_scene_to_file("res://restaurant/shifts/daytime.tscn")
	if result != OK:
		push_error("Daytime test could not load scene: %s" % error_string(result))
