extends RefCounted

## 订单由菜名或口味决定。口味单也记一份菜单中的可行参考，方便调试。
var order_id := ""
var customer_id: String
var wait_elapsed: float = 0.0
var outcome: String = "open"
var delivered_recipe_id: String = ""
var recipe_id: String
var recipe_name: String
var budget: int
var requested_tag: String
var liked_tags: Array[String] = []
var avoided_tags: Array[String] = []
var wrong_dish_attempts: int = 0

func _init(id: String, dish: Dictionary, spending_limit: int, profile: Dictionary = {}, unique_customer_id: String = "") -> void:
	customer_id = unique_customer_id
	recipe_id = id
	recipe_name = tr(dish.get("name", id))
	budget = spending_limit
	requested_tag = str(profile.get("request", ""))
	liked_tags.assign(profile.get("likes", []))
	avoided_tags.assign(profile.get("avoids", []))

func advance_wait(seconds: float) -> void:
	# 顾客入座后才开始累计时间，离店或完成订单后保留最终值。
	if outcome == "open" and seconds > 0.0:
		wait_elapsed += seconds

func complete(delivered_id: String) -> bool:
	if outcome != "open" or delivered_id.is_empty():
		return false
	outcome = "completed"
	delivered_recipe_id = delivered_id
	return true

func fail() -> bool:
	if outcome != "open":
		return false
	outcome = "failed"
	return true

func request_label() -> String:
	return recipe_name if requested_tag.is_empty() else tr("%s口味的菜") % tr(requested_tag)

func matches(meal: Dictionary, active_menu: Array[String]) -> bool:
	var id := str(meal.get("id", ""))
	if requested_tag.is_empty():
		return id == recipe_id

	# 口味单只查成品标签，所以加料改变口味后也会影响是否能上菜。
	var tags: Array = meal.get("tags", [])
	return active_menu.has(id) and tags.has(requested_tag)

func preference_hint() -> String:
	var hints := PackedStringArray()
	for tag: String in liked_tags:
		hints.append("+" + tr(tag))
	for tag: String in avoided_tags:
		hints.append("-" + tr(tag))
	return "  ".join(hints)

func satisfaction(meal: Dictionary, patience_ratio: float) -> int:
	# 先完成订单的硬性要求，再按喜忌、品质、耐心和上错菜次数评为 1～5 分。
	var tags: Array = meal.get("tags", [])
	# A guest with a specific preference saves the top grade for a good match.
	var score := 4 if liked_tags.is_empty() else 3
	if _has_any(tags, liked_tags):
		score += 1
	if _has_any(tags, avoided_tags):
		score -= 2
	var quality := clampi(int(meal.get("quality", 60)), 0, 100)
	if quality >= 80:
		score += 1
	elif quality < 55:
		score -= 1
	if patience_ratio < 0.25:
		score -= 2
	elif patience_ratio < 0.55:
		score -= 1
	score -= mini(wrong_dish_attempts, 2)
	return clampi(score, 1, 5)

func payment_for(menu_price: int, rating: int) -> int:
	# 1 分只付半价，2 分付四分之三，3～5 分付全价。实收受预算上限约束。
	var payment := clampi(menu_price, 0, budget)
	if rating == 1:
		return floori(float(payment) * 0.5)
	if rating == 2:
		return floori(float(payment) * 0.75)
	return payment

func tip_for(rating: int, payment: int) -> int:
	var unspent_budget := maxi(budget - payment, 0)
	if rating == 5:
		return mini(3, unspent_budget)
	if rating == 4:
		return mini(1, unspent_budget)
	return 0

func _has_any(actual: Array, wanted: Array[String]) -> bool:
	for tag in wanted:
		if actual.has(tag):
			return true
	return false
