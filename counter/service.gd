extends RefCounted

const Order = preload("res://restaurant/guests/guest_order.gd")
const PEOPLE := ["mint", "amber", "violet"]

# One sitting. The real recipe, tag, quality, cost and cash rules stay in V3.
# The story has no patience deadline. Listening cannot hurt a guest's score.
var people := PEOPLE.duplicate()
var orders := {}
var accepted := {}
var stations := {}
var assigned := {}
var tray: Dictionary = {}
var carrying := ""
var payments := {}
var ratings := {}
var dining := {}
var house := false
var preferred := ""
var guests := {}

func setup(profiles: Dictionary, kitchen: Dictionary) -> void:
	house = not GameState.story.run.is_empty()
	if house and GameState.day_number==1 and not GameState.story.early():
		people = ["mint","violet","amber"]
	if GameState.story.continuous() and GameState.day_number==1:
		people.append_array(["green","red"])
	if GameState.story.early():people = ["mint"]
	stations = kitchen
	guests = profiles
	if profiles.has("colleague"):
		people.append("colleague")
	if not GameState.sitting.is_empty():
		_restore(GameState.sitting)
		return
	var stock := GameState.inventory.duplicate()
	# A preordered shared dish gets its ingredients before walk-ins. The
	# reservation is a planning copy. Only start() spends real inventory.
	var queue := people.duplicate()
	for seat: String in people:
		if profiles[seat].get("reserved_dish",false):
			queue.erase(seat)
			queue.push_front(seat)
	for key: String in queue:
		var profile: Dictionary = profiles[key]
		var options := GameState.active_menu.duplicate()
		if profile.dish in options:
			options.erase(profile.dish)
			options.push_front(profile.dish)
		if profile.get("reserved_dish",false):
			options = options.filter(func(id):return id==profile.dish)
		for id: String in options:
			var recipe: Dictionary = GameState.catalog.recipes[id]
			if not stations.has(recipe.station) or not _reserve(stock, GameState.catalog.cost(id)):
				continue
			var taste := str(profile.get("request", ""))
			if not taste.is_empty() and not recipe.tags.has(taste):
				profile = profile.duplicate()
				profile.erase("request")
			orders[key] = Order.new(id, recipe, int(profile.get("budget",35)), profile, profile.get("id","counter-" + key))
			orders[key].order_id = "%d/%s" % [GameState.day_number,key]
			break

func _reserve(stock: Dictionary, cost: Dictionary) -> bool:
	for item: String in cost:
		if stock.get(item, 0) < cost[item]:
			return false
	for item: String in cost:
		stock[item] -= int(cost[item])
	return true

# A second customer may use a vacated stool, never its order or payment.
func seat_index(key: String) -> int:
	if key=="green":return 0
	if key=="red":return 1
	return people.find(key)

func take(key: String) -> void:
	if orders.has(key) and not accepted.has(key):
		accepted[key] = true
		GameState.chime("pick")

func pending(key: String) -> bool:
	return accepted.has(key) and not payments.has(key) and not dining.has(key) and orders[key].outcome=="open"

func tickets() -> Dictionary:
	var result := {}
	for key: String in people:
		if pending(key):
			result[seat_index(key)+1] = orders[key]
	return result

func tool_for(key: String) -> String:
	return GameState.catalog.recipes[orders[key].recipe_id].station

# Can an extra be offered without using another guest's last portion?
func spare_for(key: String, extra: String) -> bool:
	var stock := GameState.inventory.duplicate()
	for guest: String in orders:
		if guest in assigned.values() or guest==carrying or orders[guest].outcome!="open":continue
		if not _reserve(stock,GameState.catalog.cost(orders[guest].recipe_id,extra if key==guest else "")):
			return false
	return true

func plan_order(id: String, extra: String) -> Dictionary:
	var dish := GameState.catalog.meal(id, extra, 60)
	var target := ""
	# Reserve a real diner for each job. A flexible taste ticket may also match
	# another table's plate, so named orders get first choice.
	var candidates := people.duplicate()
	if house and preferred in candidates:
		candidates.erase(preferred)
		candidates.push_front(preferred)
	for key: String in candidates:
		if not pending(key) or key in assigned.values() or key == carrying:
			continue
		var order: Order = orders[key]
		if order.matches(dish, GameState.active_menu):
			target = key
			if order.requested_tag.is_empty():
				break
	if target == "":
		return {"reason":tr("这道菜暂时没有客人点。")}
	var stock := GameState.inventory.duplicate()
	var cost := GameState.catalog.cost(id,extra)
	if not _reserve(stock, cost):
		return {"reason":tr("剩余食材不足。")}
	for key: String in orders:
		if key == target or key in assigned.values() or key == carrying or payments.has(key):
			continue
		if orders[key].outcome!="open":
			continue
		if not _reserve(stock, GameState.catalog.cost(orders[key].recipe_id)):
			return {"reason":tr("这份菜会占用另一桌预留的食材。")}
	return {"target":target,"table":seat_index(target)+1,"left":stock,"cost":cost}

func start(tool: String, id: String, extra: String) -> String:
	var recipe: Dictionary = GameState.catalog.recipes.get(id, {})
	if id not in GameState.active_menu or recipe.get("station") != tool or not stations[tool].is_idle():
		return tr("无法开始。请确认食材、厨具与当前菜单。")
	var plan := plan_order(id,extra)
	if plan.has("reason"):
		return plan.reason
	if not GameState.consume_ingredients(plan.cost):
		return tr("剩余食材不足。")
	assigned[tool] = plan.target
	stations[tool].start_job(id,extra,recipe.seconds)
	GameState.chime("cook")
	return ""

func collect(tool: String, manual := true) -> bool:
	if not tray.is_empty() or stations[tool].ready_meal.is_empty():
		return false
	tray = stations[tool].take_meal()
	carrying = assigned[tool]
	assigned.erase(tool)
	if manual:
		GameState.chime("collect")
	return true

func serve(key: String) -> bool:
	if not pending(key) or tray.is_empty():
		return false
	var order: Order = orders[key]
	if (house and carrying!=key) or not order.matches(tray, GameState.active_menu):
		order.wrong_dish_attempts += 1
		return false
	# When two identical orders exchange places, keep the other job assigned.
	if key != carrying:
		var replacement = assigned.find_key(key)
		if replacement != null:
			var job = stations[replacement]
			var other: Dictionary = job.ready_meal
			if other.is_empty():
				other = GameState.catalog.meal(job.job.recipe_id, job.job.extra_id, 60)
			if not orders[carrying].matches(other, GameState.active_menu):
				return false
			assigned[replacement] = carrying
		elif not GameState.can_consume(GameState.catalog.cost(orders[carrying].recipe_id)):
			return false
	if not order.complete(tray.id):
		return false
	dining[key] = tray
	tray = {}
	carrying = ""
	if house:
		GameState.chime("serve")
	else:
		settle(key)
	return true

# Handoff, meal and payment are separate checkpoints. Only a plated meal can settle.
func settle(key: String, credit := false) -> void:
	if not dining.has(key):
		return
	var order: Order = orders[key]
	var dish: Dictionary = dining[key]
	dining.erase(key)
	var patience := float(guests[key].get("patience",120))
	var rating := order.satisfaction(dish,1.0-order.wait_elapsed/patience)
	var price := order.payment_for(dish.price,rating) if not credit else 0
	var tip := order.tip_for(rating,price) if not credit else 0
	if house and GameState.day_number==1 and not GameState.story.early():
		tip = maxi(tip,1) if key=="violet" else 0
	var profile: Dictionary = guests[key].duplicate()
	profile.id = profile.get("id","counter_" + key)
	# GuestOrder rates from 1 to 5. The shared ledger and affinity use percentages.
	GameState.record_service(price,tip,rating * 20,profile.id)
	if not house:
		GameState.queue_gift(profile)
	ratings[key] = rating
	payments[key] = price + tip
	if house:
		if payments[key] > 0:
			GameState.chime("paid")
	else:
		GameState.chime("happy" if rating >= 4 else "serve")

# Store values only. Orders have to be reconstructed from their original recipe
# IDs, not re-rolled from inventory that has already paid for meals.
func snapshot() -> Dictionary:
	var tickets_by_guest := {}
	for key: String in orders:
		var order: Order = orders[key]
		tickets_by_guest[key] = {"id":order.recipe_id,"tag":order.requested_tag,
			"wait":order.wait_elapsed,"failed":order.outcome=="failed","served":order.delivered_recipe_id,"mistakes":order.wrong_dish_attempts}
	var tools := {}
	for tool: String in assigned:
		tools[tool] = {"job":stations[tool].job, "plate":stations[tool].ready_meal}
	return {"dining":dining,"orders":tickets_by_guest,"tools":tools,"accepted":accepted,"assigned":assigned,
		"carrying":carrying,"tray":tray,"payments":payments,"ratings":ratings}.duplicate(true)

func _plate(saved: Dictionary) -> Dictionary:
	if saved.is_empty():
		return {}
	return GameState.catalog.meal(saved.id,saved.extra,saved.quality)

func _restore(saved: Dictionary) -> void:
	for key: String in saved.orders:
		var ticket: Dictionary = saved.orders[key]
		var order := Order.new(ticket.id,GameState.catalog.recipes[ticket.id],int(guests[key].get("budget",35)),guests[key],guests[key].get("id","counter-" + key))
		order.order_id = "%d/%s" % [GameState.day_number,key]
		order.wait_elapsed = ticket.get("wait",0.0)
		if ticket.get("failed",false):
			order.fail()
		order.requested_tag = ticket.tag
		order.wrong_dish_attempts = ticket.mistakes
		if not ticket.served.is_empty():
			order.complete(ticket.served)
		orders[key] = order
	for tool: String in saved.tools:
		stations[tool].job = saved.tools[tool].job.duplicate()
		stations[tool].ready_meal = _plate(saved.tools[tool].plate)
	for key in saved.get("dining",{}):
		dining[key] = _plate(saved.dining[key])
	accepted = saved.accepted.duplicate()
	assigned = saved.assigned.duplicate()
	carrying = saved.carrying
	tray = _plate(saved.tray)
	payments = saved.payments.duplicate()
	ratings = saved.ratings.duplicate()
