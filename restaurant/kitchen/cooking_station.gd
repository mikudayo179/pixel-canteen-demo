extends StaticBody2D

signal meal_ready(station: Node)

@export_enum("wok", "grill", "pot", "prep") var station_id: String = "wok"
@export var display_name: String = "炒锅"
@export var accent_color: Color = Color(0.84, 0.44, 0.32, 1.0)
@export var locked_hint: String = "尚未开放"

const HEAT_WINDOW_START: float = 0.42
const HEAT_WINDOW_END: float = 0.80

@onready var counter_top: Polygon2D = $CounterTop
@onready var tool_shape: Polygon2D = $ToolShape
@onready var tool_detail: Polygon2D = $ToolDetail
@onready var station_label: Label = $StationLabel
@onready var status_label: Label = $StatusLabel
@onready var progress: ProgressBar = $Progress
@onready var meal_icon: TextureRect = $MealIcon

# 每个厨具只保管自己的任务与出锅餐品，因此可以同时做不同的菜。
var job: Dictionary = {}
var ready_meal: Dictionary = {}

func _ready() -> void:
	station_label.text = display_name
	counter_top.color = accent_color
	match station_id:
		"wok":
			tool_shape.polygon = PackedVector2Array([
				Vector2(-24, 7), Vector2(-17, 2), Vector2(17, 2), Vector2(24, 7),
				Vector2(18, 20), Vector2(-18, 20)
			])
			tool_detail.polygon = PackedVector2Array([
				Vector2(18, 8), Vector2(35, 4), Vector2(36, 9), Vector2(18, 13)
			])
		"grill":
			tool_shape.polygon = PackedVector2Array([
				Vector2(-27, 2), Vector2(27, 2), Vector2(27, 21), Vector2(-27, 21)
			])
			tool_detail.polygon = PackedVector2Array([
				Vector2(-20, 8), Vector2(20, 8), Vector2(20, 12), Vector2(-20, 12)
			])
		"pot":
			tool_shape.polygon = PackedVector2Array([
				Vector2(-27, 5), Vector2(27, 5), Vector2(27, 10), Vector2(21, 10),
				Vector2(19, 21), Vector2(-19, 21), Vector2(-21, 10), Vector2(-27, 10)
			])
			tool_detail.polygon = PackedVector2Array([
				Vector2(-21, 4), Vector2(-7, 4), Vector2(-7, 0), Vector2(7, 0),
				Vector2(7, 4), Vector2(21, 4), Vector2(21, 8), Vector2(-21, 8)
			])
		"prep":
			# 浅色砧板和浅盘区分于其他需要加热的厨具。
			tool_shape.color = Color(0.22, 0.32, 0.26, 1.0)
			tool_shape.polygon = PackedVector2Array([
				Vector2(-24, 3), Vector2(26, 3), Vector2(26, 18),
				Vector2(-24, 18), Vector2(-24, 12), Vector2(-33, 12), Vector2(-33, 8), Vector2(-24, 8)
			])
			tool_detail.color = Color(0.76, 0.90, 0.76, 1.0)
			tool_detail.polygon = PackedVector2Array([
				Vector2(-15, 7), Vector2(14, 7), Vector2(18, 10), Vector2(14, 15),
				Vector2(-15, 15), Vector2(-19, 12)
			])
	_show_idle()

func is_idle() -> bool:
	return job.is_empty() and ready_meal.is_empty()

func start_job(recipe_id: String, extra_id: String, seconds: float) -> void:
	# 调用方确认过库存及厨具状态后，才会安排这份任务。
	job = {
		"recipe_id": recipe_id,
		"extra_id": extra_id,
		"seconds": maxf(seconds, 0.01),
		"elapsed": 0.0,
		"timed_well": false
	}
	progress.value = 0
	progress.show()
	meal_icon.hide()
	status_label.text = tr("烹饪中")

func _process(delta: float) -> void:
	if job.is_empty():
		return

	job["elapsed"] = float(job["elapsed"]) + delta
	var ratio := progress_ratio()
	progress.value = ratio * 100.0
	queue_redraw()
	if ratio >= 1.0:
		_finish_job()
	elif can_time_heat():
		status_label.text = tr("火候正好 · 按空格")
	elif bool(job["timed_well"]):
		status_label.text = tr("火候加成")
	else:
		status_label.text = tr("%.1f 秒") % maxf(0.0, float(job["seconds"]) - float(job["elapsed"]))

func progress_ratio() -> float:
	if job.is_empty():
		return 0.0
	return clampf(float(job["elapsed"]) / float(job["seconds"]), 0.0, 1.0)

func can_time_heat() -> bool:
	if job.is_empty() or bool(job["timed_well"]):
		return false
	var ratio := progress_ratio()
	return ratio >= HEAT_WINDOW_START and ratio <= HEAT_WINDOW_END

func try_heat_timing() -> bool:
	# 火候是可选加成，错过时段也可正常完成菜品。
	if not can_time_heat():
		return false
	job["timed_well"] = true
	status_label.text = tr("火候加成")
	return true

func take_meal() -> Dictionary:
	var meal := ready_meal
	ready_meal = {}
	if not meal.is_empty():
		_show_idle()
	return meal

func _finish_job() -> void:
	var recipe_id := str(job["recipe_id"])
	var extra_id := str(job["extra_id"])
	var quality := GameState.catalog.quality_for(recipe_id, extra_id, bool(job["timed_well"]))
	ready_meal = GameState.catalog.meal(recipe_id, extra_id, quality)
	job = {}
	queue_redraw()
	progress.hide()
	meal_icon.texture = GameState.catalog.icon(recipe_id)
	meal_icon.visible = meal_icon.texture != null
	status_label.text = tr("出锅了 · [E] 取餐")
	meal_ready.emit(self)

func _show_idle() -> void:
	progress.hide()
	meal_icon.hide()
	var unlocked: bool = GameState.is_station_unlocked(station_id)
	counter_top.color = accent_color if unlocked else accent_color.lerp(Color(0.53, 0.50, 0.45), 0.70)
	var names := PackedStringArray()
	for id in GameState.active_menu:
		if GameState.catalog.recipes[id]["station"] == station_id:
			names.append(tr(GameState.catalog.recipes[id]["name"]))
	if not unlocked:
		status_label.text = locked_hint
	elif names.is_empty():
		status_label.text = tr("今晚无菜")
	elif names.size() == 1:
		status_label.text = names[0]
	else:
		status_label.text = tr("%d 道菜 · E 查看") % names.size()

func _draw() -> void:
	if job.is_empty():
		return
	var step := int(float(job["elapsed"]) * 16)
	for i in 3:
		var lift := (step + i * 5) % 14
		var x := 34 + i * 7 + (2 if lift % 8 < 4 else -2)
		draw_rect(Rect2(x, -34 - lift, 4, 6), Color(1, 0.95, 0.77, 1.0 - lift / 16.0))
	# The pale ticks bracket the actual bonus window.
	for edge in [HEAT_WINDOW_START, HEAT_WINDOW_END]:
		draw_rect(Rect2(-56 + roundi(112 * edge), 31, 3, 14), Color("#fff4ce"))
