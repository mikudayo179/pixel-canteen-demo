extends RefCounted

# Each scene has a stable key. Only the cursor, decisions and inspected objects
# belong in the player's chapter. Neither translated text nor the book is saved.
const PATH := "res://restaurant/mainline.json"
const SCENE := "res://counter/mainline.tscn"
const START := "noodles"
const FORK := "sunday"
const CHAPTERS := ["重新开门", "同一张餐桌", "被删除的人", "熟悉的座位", "餐馆的选择"]

var book: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PATH))
var state: Dictionary
var page: Dictionary
var lines: Array[String] = []
var actions: Array[Dictionary] = []

func open(saved: Dictionary, tuesday: Dictionary) -> void:
	state = saved
	if not book.has(state.get("id","")) or not state.get("flags") is Dictionary:
		state.clear()
		state.flags = {}
		for key in ["consult_owner", "chase", "drawer"]:
			if tuesday.has(key):
				state.flags[key] = true
		_enter(START)
	else:
		_enter(state.id, true)

func matches(condition: String) -> bool:
	for term in condition.split(",",false):
		if state.flags.has(term.trim_prefix("!")) == term.begins_with("!"):
			return false
	return true

func _enter(id: String, restoring := false) -> void:
	page = book[id]
	if not restoring:
		state.id = id
		state.line = 0
		state.seen = []
		if id == "boxes":
			state.serial = "reported" if state.flags.has("read") else "returned"
		if id == FORK:
			state.before_sunday = state.flags.duplicate()
	lines.clear()
	for text: String in page.lines:
		# A gated line may contain a speaker as well as the actual words.
		if text.begins_with("?"):
			var gate := text.split("|",true,1)
			if not matches(gate[0].substr(1)):
				continue
			text = gate[1]
		lines.append(text)
	state.line = clampi(state.line if state.get("line") is int else 0,0,lines.size()-1)
	if not state.get("seen") is Array or not at_last_line():
		state.seen = []
	var checked: Array = []
	for i in state.seen:
		if i is int and i >= 0 and i < page.get("items",[]).size() and i not in checked \
				and (page.get("free_order",false) or checked.size() == i):
			checked.append(i)
	state.seen = checked
	actions.clear()
	for option: Dictionary in page.get("choices",[]):
		if matches(option.get("if","")):
			actions.append(option)

# Story browsing keeps its longer chapters. At closing, also stop between
# shifts or after a private exchange, never before a choice or an inspection.
func service_pause() -> bool:
	return (page.has("break_after") or page.get("night_pause",false)) \
		and at_last_line() and not inspecting() and actions.is_empty()

func at_last_line() -> bool:
	return state.line == lines.size()-1

func inspecting() -> bool:
	return at_last_line() and state.seen.size() < page.get("items",[]).size()

func pending_item() -> int:
	for i in page.get("items",[]).size():
		if i not in state.seen:
			return i
	return -1

func inspect(index: int) -> bool:
	if not inspecting() or index < 0 or index >= page.items.size() or index in state.seen:
		return false
	if not page.get("free_order",false) and index != pending_item():
		return false
	state.seen.append(index)
	return true

func next(index := -1) -> bool:
	if not at_last_line():
		state.line += 1
		return true
	if inspecting():
		return false
	if not actions.is_empty():
		if index < 0 or index >= actions.size():
			return false
		var action := actions[index]
		if action.has("flag"):
			state.flags[action.flag] = true
		_enter(action.to)
		return true
	if page.has("next"):
		_enter(page.next)
		return true
	for route: Dictionary in page.get("routes",[]):
		if matches(route.get("if","")):
			_enter(route.to)
			return true
	return false

# A temporary stop can only occur after Thursday. The Sunday decision
# changes the shop's future, not the invitation the player already saw.
func advance_service_pause() -> void:
	if not service_pause() or not next():
		return
	if state.id=="thursday" and state.get("retry_from_pause",false):
		# The bridge routes use the same business flags with no movie detour.
		for route: Dictionary in book.bridge.routes:
			if matches(route.get("if","")):
				_enter(route.to)
				break

func revisit_sunday() -> void:
	if page.has("end") and state.has("before_sunday"):
		state.retry_from_pause = page.end=="暂歇"
		state.flags = state.before_sunday.duplicate()
		_enter(FORK)
