extends Control

@onready var days_label: Label = $Center/ResultPanel/Padding/Content/DaysLabel
@onready var orders_label: Label = $Center/ResultPanel/Padding/Content/OrdersLabel
@onready var income_label: Label = $Center/ResultPanel/Padding/Content/IncomeLabel
@onready var balance_label: Label = $Center/ResultPanel/Padding/Content/BalanceLabel
@onready var note_label: Label = $Center/ResultPanel/Padding/Content/NoteLabel
@onready var menu_button: Button = $Center/ResultPanel/Padding/Content/MenuButton
@onready var error_label: Label = $Center/ResultPanel/Padding/Content/ErrorLabel

func _ready() -> void:
	# 汇总本次体验版已经记录的营业数据和最终余额。
	days_label.text = "Days completed: %d" % GameState.day_number
	orders_label.text = "Orders completed: %d / %d" % [
		GameState.run_completed_orders,
		GameState.run_total_orders
	]
	income_label.text = "Total income: %d" % GameState.run_total_income
	balance_label.text = "Final balance: %d" % GameState.money

	# 旧存档和开发测试可能缺少前几天的营业记录，注明统计范围。
	note_label.visible = GameState.recorded_days < GameState.day_number
	if note_label.visible:
		note_label.text = "Recorded statistics cover %d shift(s)." % GameState.recorded_days

	# 回车和鼠标均可操作返回主菜单按钮。
	menu_button.pressed.connect(_on_menu_pressed)
	menu_button.grab_focus()

func _on_menu_pressed() -> void:
	# 场景切换时禁用按钮，避免连续触发。
	menu_button.disabled = true
	error_label.hide()
	var result := get_tree().change_scene_to_file("res://main_menu.tscn")
	if result != OK:
		# 切换失败时保留总结界面并允许再次尝试。
		error_label.text = "Could not open main menu: %s" % error_string(result)
		error_label.show()
		menu_button.disabled = false
		menu_button.grab_focus()
