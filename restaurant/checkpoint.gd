extends RefCounted

# 新经营模式使用单独的文件，保留旧版三日原型的存档。
const PATH := "user://restaurant_progress.cfg"
const SECTION := "restaurant"
const VERSION := 1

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
	if file.load(path) != OK or file.get_value(SECTION, "version", 0) != VERSION:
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
	for key: String in ["inventory", "relationships"]:
		for item: Variant in data[key]:
			if not item is String or not data[key][item] is int or int(data[key][item]) < 0:
				return {}
	return data
