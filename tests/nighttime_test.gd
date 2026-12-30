extends Node

## 测试从哪一天的夜晚开始，可直接观察该天的顾客与桌位。
@export_range(1, 99, 1) var starting_day: int = 1
## 每种食材的预置数量；可设为零验证库存不足。
@export_range(0, 99, 1) var ingredient_quantity: int = 10
## 默认预置本日菜单各一道成品。关闭可测试做菜与取餐。
@export var start_with_meals: bool = true
## 大于零时覆盖营业时长，便于快速验证打烊与结算。
@export_range(0.0, 300.0, 1.0) var service_seconds_override: float = 0.0

func _ready() -> void:
	# 场景树准备完成后再载入正式夜间场景。
	call_deferred("_start_test")

func _start_test() -> void:
	# 使用独立测试数据，避免覆盖玩家从主菜单开始的正式存档。
	var night_scene := load("res://restaurant/shifts/nighttime.tscn") as PackedScene
	if night_scene == null:
		push_error("无法加载夜间测试场景。")
		return

	GameState.start_new_game()
	GameState.saving_enabled = false
	GameState.day_number = starting_day
	GameState.inventory.clear()
	for ingredient_id: String in GameState.catalog.ingredients:
		GameState.add_ingredient(ingredient_id, ingredient_quantity)

	var nighttime := night_scene.instantiate()
	if service_seconds_override > 0.0:
		nighttime.set("service_seconds", service_seconds_override)

	if start_with_meals:
		var meals: Array[Dictionary] = []
		for recipe_id in GameState.active_menu:
			if GameState.is_recipe_unlocked(recipe_id):
				var meal: Dictionary = GameState.catalog.meal(recipe_id, "", 60)
				if not meal.is_empty():
					meals.append(meal)
		nighttime.set("held_meals", meals)

	add_child(nighttime)
