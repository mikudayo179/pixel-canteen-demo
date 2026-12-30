extends Control

@onready var heading: Label = $Center/ResultPanel/Padding/Content/Heading
@onready var orders_label: Label = $Center/ResultPanel/Padding/Content/OrdersLabel
@onready var ingredients_label: Label = $Center/ResultPanel/Padding/Content/IngredientsLabel
@onready var income_label: Label = $Center/ResultPanel/Padding/Content/IncomeLabel
@onready var balance_label: Label = $Center/ResultPanel/Padding/Content/BalanceLabel
@onready var restart_button: Button = $Center/ResultPanel/Padding/Content/RestartButton
@onready var title_button: Button = $Center/ResultPanel/Padding/Content/TitleButton

func _ready() -> void:
	GameState.sound.change_theme("")
	GameState.stage = "summary"
	var tomorrow: Label = $Center/ResultPanel/Padding/Content/Tomorrow
	match GameState.day_number:
		1:
			tomorrow.text = tr("明天解锁辣椒烤肉")
		2:
			tomorrow.text = tr("明天开放冷拌台、两道新菜和第四桌")
		_:
			tomorrow.text = tr("余料和存款会留到明天")

	heading.text = tr("第 %d 天 · 营业结算") % GameState.day_number
	orders_label.text = tr("接待 %d 位   完成 %d 单   失败 %d 单") % [
		GameState.daily_arrivals, GameState.completed_order_count, GameState.daily_failed_orders]
	var consumed := PackedStringArray()
	for id: String in GameState.daily_consumed:
		consumed.append("%s×%d" % [tr(GameState.catalog.ingredients[id]["name"]), GameState.daily_consumed[id]])
	var usage: String = tr("无") if consumed.is_empty() else "   ".join(consumed)
	var average: String = "—"
	if GameState.completed_order_count > 0:
		average = "%d / 100" % roundi(float(GameState.daily_satisfaction_total) / float(GameState.completed_order_count))
	ingredients_label.text = tr("食材消耗  %s\n平均满意度  %s（已上菜订单）") % [usage, average]
	ingredients_label.text += "\n" + tr("食材市价 $%d  ·  仅作参考") % GameState.catalog.market_value(GameState.daily_consumed)
	income_label.text = tr("菜品收入 %d   小费 %d   采购成本 %d") % [
		GameState.daily_income - GameState.daily_tips, GameState.daily_tips, GameState.daily_cost]
	balance_label.text = tr("净利润 %+d    余额 %d") % [GameState.daily_income - GameState.daily_cost, GameState.money]
	restart_button.pressed.connect(_advance.bind(false))
	title_button.pressed.connect(_advance.bind(true))
	restart_button.grab_focus()

func _advance(go_to_title: bool) -> void:
	if restart_button.disabled:
		return
	restart_button.disabled = true
	title_button.disabled = true
	var destination := "res://main_menu.tscn" if go_to_title else "res://restaurant/shifts/daytime.tscn"
	var result := get_tree().change_scene_to_file(destination)
	if result != OK:
		restart_button.disabled = false
		title_button.disabled = false
		heading.text = tr("无法打开下一场景：") + error_string(result)
		return
	# 结算完成后开启下一天并保存当天起点，避免重复结算收入。
	GameState.advance_day()
	var save_result: Error = GameState.save_checkpoint("daytime")
	if save_result != OK:
		push_error(tr("经营存档保存失败：") + error_string(save_result))
