extends RefCounted

# 新经营模式使用单独的文件，保留旧版三日原型的存档。
const PATH := "user://bar_story_v32.cfg"
const CHAPTER := "user://bar_story_ch1.cfg"
const PREVIOUS := "user://bar_story.cfg"
const LEGACY := "user://restaurant_progress.cfg"
const SECTION := "restaurant"
const VERSION := 4

static func write(progress: Dictionary, path: String = PATH) -> Error:
	var temporary_path := path + ".tmp"
	var file := ConfigFile.new()
	file.set_value(SECTION, "version", VERSION)
	file.set_value(SECTION, "progress", progress)
	var result := file.save(temporary_path)
	if result != OK:
		return result
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary_path), ProjectSettings.globalize_path(path))

static func read(path: String = PATH) -> Dictionary:
	var file := ConfigFile.new()
	if file.load(path) != OK or file.get_value(SECTION, "version", 0) not in [1,2,3,VERSION]:
		return {}
	var data: Variant = file.get_value(SECTION, "progress", {})
	if not data is Dictionary:
		return {}
	if not data.get("day") is int or int(data["day"]) < 1:
		return {}
	if not data.get("money") is int or int(data["money"]) < 0:
		return {}
	if not data.get("inventory") is Dictionary or not data.get("menu") is Array or not data.get("relationships") is Dictionary:
		return {}
	if not data.get("gifts", {}) is Dictionary:
		return {}
	for key: Variant in data.get("gifts", {}):
		var gift: Variant = data.gifts[key]
		if not key is String or not gift is Dictionary or not gift.get("day") is int:
			return {}
		if not gift.get("name") is String or not gift.get("item") is String:
			return {}
	if not data.get("seen", []) is Array:
		return {}
	for key: String in ["run_completed_orders", "run_total_orders", "run_total_income", "recorded_days", "last_recorded_day"]:
		if not data.get(key, 0) is int or int(data.get(key, 0)) < 0:
			return {}
	if data.get("stage","daytime") not in ["daytime","night","home"]:
		return {}
	if not data.get("position",Vector2.ZERO) is Vector2 or not data.get("home_x",0.0) is float:
		return {}
	for key in ["minute","stamina"]:
		if not data.get(key,0) is int:
			return {}
	for key in ["harvested","maps"]:
		if not data.get(key,[]) is Array:
			return {}
	for v in data.get("harvested",[]):
		if not v is Vector2:
			return {}
	for id in data.get("maps",[]):
		if not id is String:
			return {}
	for key in ["requests","sitting","stock","ledger","consumed"]:
		if not data.get(key,{}) is Dictionary:
			return {}
	for status in data.get("requests",{}).values():
		if not status is String:
			return {}
	for key: String in ["inventory", "relationships","stock","ledger","consumed"]:
		for item: Variant in data.get(key,{}):
			if not item is String or not data[key][item] is int or int(data[key][item]) < 0:
				return {}
	return data

# Reject dangling orders or kitchen assignments before enabling Continue.
static func valid_sitting(state: Dictionary, recipes: Dictionary) -> bool:
	for field in ["orders","tools","accepted","assigned","payments","ratings","tray","heard"]:
		if not state.get(field) is Dictionary:
			return false
	if not state.get("carrying") is String or not state.get("conversation") is String:
		return false
	if not state.get("cook_x") is float or not state.get("owner_x") is float:
		return false
	for id in state.orders:
		var ticket: Variant = state.orders[id]
		if not ticket is Dictionary or not recipes.has(ticket.get("id")):
			return false
		if not ticket.get("tag") is String or not ticket.get("served") is String or not ticket.get("mistakes") is int:
			return false
	for id in state.accepted:
		if not state.orders.has(id):
			return false
	for id in state.payments:
		if not state.orders.has(id) or not state.ratings.has(id) or not recipes.has(state.orders[id].served):
			return false
	if not state.get("dining",{}) is Dictionary:
		return false
	for key in state.get("dining",{}):
		if not state.orders.has(key) or state.payments.has(key) or not _valid_plate(state.dining[key],recipes):
			return false
	if state.carrying.is_empty() != state.tray.is_empty():
		return false
	if not state.tray.is_empty() and (not state.orders.has(state.carrying) or not _valid_plate(state.tray,recipes)):
		return false
	if state.tools.size() != state.assigned.size():
		return false
	for key in state.assigned:
		if not state.orders.has(state.assigned[key]) or not state.tools.get(key) is Dictionary:
			return false
		var station: Dictionary = state.tools[key]
		if not station.get("job") is Dictionary or not station.get("plate") is Dictionary:
			return false
		var job: Dictionary = station.job
		if job.is_empty():
			if not _valid_plate(station.plate,recipes) or recipes[station.plate.id].station != key:
				return false
		elif not recipes.has(job.get("recipe_id")) or recipes[job.recipe_id].station != key:
			return false
		elif not job.get("seconds") is float or not job.get("elapsed") is float or not job.get("timed_well") is bool or not job.get("extra_id") is String:
			return false
	return true

static func _valid_plate(plate: Dictionary, recipes: Dictionary) -> bool:
	return recipes.has(plate.get("id")) and plate.get("extra") is String and plate.get("quality") is int
