extends StaticBody2D

# 顾客等候超时离开时，通知食堂统计订单状态。
signal patience_expired

## 顾客需要的第一份菜品编号，可在 Inspector 中选择菜品 1 或菜品 2。
@export_enum("Dish 1:1", "Dish 2:2") var required_dish: int = 1

## 第一份菜之后的后续订单，只填写菜品编号 1 或 2。
@export var additional_orders: Array[int] = []

## 顾客吃完一份菜后，等待提出下一份订单的秒数。
@export_range(1.0, 15.0, 0.5) var eating_seconds: float = 3.0

## 顾客每份订单最多等待的秒数，可在 Inspector 中调整。
@export_range(5.0, 180.0, 1.0) var patience_seconds: float = 60.0

## 快速完成每份订单时，顾客额外支付的小费金额。
@export_range(0, 20, 1) var tip_amount: int = 2

## 获得小费所需的最低剩余耐心比例，例如 0.5 表示至少剩下一半。
@export_range(0.0, 1.0, 0.05) var tip_min_patience_ratio: float = 0.5

## 顾客收到全部餐品后播放的对话，每句填写 speaker 和 text，留空则不播放。
@export var after_service_lines: Array[Dictionary] = []

## 非空编号表示跨天只播放一次的剧情事件，留空则允许重复播放。
@export var story_event_id: String = ""

## 顾客是否已经收到全部菜品。
var is_served: bool = false
# 顾客是否已经因为等待超时离开。
var has_left: bool = false
# 当前顾客完整订单，以及已经送达的份数。
var order_sequence: Array[int] = []
var served_order_count: int = 0
# 顾客用餐时暂不接收新菜，也不消耗等待时间。
var is_eating: bool = false

@onready var order_label: Label = $OrderLabel
@onready var body: Polygon2D = $Body
@onready var body_detail: Polygon2D = $BodyDetail
@onready var customer_label: Label = $CustomerLabel
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var patience_timer: Timer = $PatienceTimer
@onready var eating_timer: Timer = $EatingTimer

func _ready() -> void:
	# 先记录第一份订单，再加入有效的后续菜品编号。
	order_sequence.append(required_dish)
	for dish in additional_orders:
		if dish == 1 or dish == 2:
			order_sequence.append(dish)

	# 等待与用餐分别使用独立的计时器。
	patience_timer.timeout.connect(_on_patience_expired)
	eating_timer.timeout.connect(_on_eating_finished)
	patience_timer.start(patience_seconds)
	_refresh_order_label()

func _process(_delta: float) -> void:
	# 等候或用餐期间，持续显示当前状态与剩余时间。
	_refresh_order_label()

func _refresh_order_label() -> void:
	if is_eating:
		order_label.text = "EATING | %ds" % ceili(eating_timer.time_left)
	else:
		order_label.text = "ORDER: D%d | %ds" % [required_dish, ceili(patience_timer.time_left)]

func get_total_orders() -> int:
	return order_sequence.size()

func get_remaining_orders() -> Array[int]:
	# 已送达的订单不会再计入剩余需求，尚未提出的后续订单仍然需要考虑。
	var remaining: Array[int] = []
	if has_left:
		return remaining

	for index in range(served_order_count, order_sequence.size()):
		remaining.append(order_sequence[index])
	return remaining

func calculate_tip() -> int:
	# 只有仍在等待当前订单的顾客，才可能支付快速送餐的小费。
	if is_served or has_left or is_eating or patience_seconds <= 0.0:
		return 0
	if patience_timer == null or patience_timer.is_stopped():
		return 0

	# 必须在送达时计算，送餐完成后耐心计时器会停止。
	var remaining_ratio: float = patience_timer.time_left / patience_seconds
	return tip_amount if remaining_ratio >= tip_min_patience_ratio else 0

func mark_served() -> void:
	# 离开、已完成订单或正在用餐的顾客不能再次接收餐品。
	if is_served or has_left or is_eating:
		return

	patience_timer.stop()
	served_order_count += 1

	# 最后一份菜送达后，顾客的所有订单都完成了。
	if served_order_count >= order_sequence.size():
		is_served = true
		set_process(false)
		order_label.text = "SERVED"
		body.color = Color(0.38, 0.62, 0.46, 1.0)
		return

	# 还有后续订单时，先让顾客用餐，再提出新需求。
	is_eating = true
	eating_timer.start(eating_seconds)
	_refresh_order_label()

func _on_eating_finished() -> void:
	if is_served or has_left or not is_eating:
		return

	# 用餐结束后切换到下一份订单，并重新开始完整的耐心倒计时。
	required_dish = order_sequence[served_order_count]
	is_eating = false
	patience_timer.start(patience_seconds)
	_refresh_order_label()

func _on_patience_expired() -> void:
	if is_served or has_left or is_eating:
		return

	# 顾客离开后隐藏外观、解除碰撞，并保留离开文字提示。
	has_left = true
	patience_timer.stop()
	set_process(false)
	body.hide()
	body_detail.hide()
	customer_label.hide()
	order_label.text = "LEFT"
	collision_shape.set_deferred("disabled", true)
	patience_expired.emit()
