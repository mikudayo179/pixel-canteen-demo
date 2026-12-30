extends RefCounted

# Each scene has a stable key. Only the cursor, decisions and inspected objects
# belong in the player's chapter. Neither translated text nor the book is saved.
const PATH := "res://assets/story/mainline.json"
const SCENE := "res://counter/mainline.tscn"
const START := "noodles"
const FORK := "sunday"
const CHAPTERS := ["重新开门", "同一张餐桌", "被删除的人", "熟悉的座位", "餐馆的选择"]

var book: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PATH))
var state: Dictionary
var page: Dictionary
var lines: Array[String] = []
var thoughts: Array[int] = []
var actions: Array[Dictionary] = []

var with_mail := false

func open(saved: Dictionary, tuesday: Dictionary, letters := false) -> void:
	with_mail = letters
	state = saved
	if not book.has(state.get("id","")) or not state.get("flags") is Dictionary:
		state.clear()
		state.flags = {}
		for key in ["consult_owner", "chase", "drawer"]:
			if tuesday.has(key):
				state.flags[key] = true
		state.service_version = 1
		_enter(START)
	else:
		if not state.has("service_version"):
			if state.id in ["tell","confide","quiet","report","six","reply","father","lend","uniform","football","ribs","projector","together"]:
				state.flags.legacy_table = true
			# Saves inside the original doorstep conversation still have the
			# private cutaway before the next break, whichever answer was given.
			if state.id in ["father_msg","invite","safe"]:
				state.flags.legacy_door = true
			# Preserve the old inspection at its own cursor, including free order.
			if state.id in ["boxes","eleven"]:
				state.flags.old_boxes = true
				if state.id=="eleven" or 0 in state.get("seen",[]):
					state.flags.packed = true
			state.service_version = 1
		_enter(state.id, true)

func matches(condition: String) -> bool:
	for term in condition.split(",",false):
		# Edition gate only, never stored as a player decision.
		if term=="mail" and with_mail:continue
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
	if matches("legacy_table") and id in ["tell","father","lend","projector","together","record"]:
		page = page.duplicate(true)
		match id:
			"tell":
				page.lines[0] = "?checked|修一翻过折页。我画的那几只小孔旁边，刚添了“代收”两个字。"
				page.lines[1] = "?!checked|我在折页背面写了“代收”。修一凑过来看。"
				page.lines[2] = "陆闻|替人作证惹上麻烦，连封申诉信都得送上楼。要是这儿能代收……"
			"father":page.break_after = "明早再答复魏师傅"
			"lend":page.lines[0] = "“代收”那两个字被划掉了。门上还空着。魏师傅带了另外三个人的准信，来问今晚。"
			"projector","together":page.break_after = "回家找出那封信"
			"record":page.lines[0] = "收完碗回到家，那封旧信还在屏幕上。"
	if matches("legacy_door") and id in ["invite","safe"]:
		page = page.duplicate(true)
		page.next = "flat"
		page.erase("break_after")
	if id=="boxes" and matches("old_boxes"):
		page = page.duplicate(true)
		page.lines[0] = "两个年轻人来吃饭。第三盒带走。师傅在家试衣裳，说要叫人一眼看出她是带班的。"
		page.items[0] = {"name":"装好第三盒","detail":"两只辣椒压进饭底下。橡皮筋往盒上绕了一圈。"}
	elif id=="boxes" and matches("packed"):
		# The handoff happened at the counter. Don't ask to pack it again.
		page = page.duplicate(true)
		page.erase("items")
		page.lines[0] = "两个年轻人来吃饭，师傅还在家试衣裳。小的去揭师傅那盒的盖，高个子拿胳膊肘一挡。"
	elif id=="boxes" and matches("short_pantry"):
		page = page.duplicate(true)
		page.lines[0] = "两个年轻人没吃上煎豆腐，店里缺了料。小的把三个空盒套好，说改天叫上师傅再来。"
	elif id=="eleven" and matches("packed"):
		page = page.duplicate(true)
		page.lines[0] = "小徒弟|老板，上回我带的那俩辣椒呢？"
		page.lines[1] = "陆闻|师傅那盒。压在底下了。"
		page.lines[2] = "小徒弟|听见没，师傅？您还说我记错了，就一只。"
	elif id=="stop" and matches("served_runner"):
		page = page.duplicate(true)
		page.place = "车站发车时　·　食堂"
		page.lines[0] = "他从车窗背后朝我晃了晃饭盒。"
		page.lines[1] = "隔壁的租还差一截。我拿抹布揩掉杯底那圈水。"
	lines.clear()
	thoughts.clear()
	var original := -1
	for text: String in page.lines:
		original += 1
		# A gated line may contain a speaker as well as the actual words.
		if text.begins_with("?"):
			var gate := text.split("|",true,1)
			if not matches(gate[0].substr(1)):
				continue
			text = gate[1]
		for cue in page.get("thoughts",[]):
			if int(cue)==original:thoughts.append(lines.size())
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
	if state.id=="boxes" and index==0 and matches("old_boxes"):
		state.flags.packed = true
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
	var target := automatic_target()
	if target.is_empty():return false
	_enter(target)
	return true

# The next location and the actual cut must use the same filtered route.
func automatic_target() -> String:
	if not at_last_line() or inspecting() or not actions.is_empty():return ""
	if page.has("next"):return page.next
	for route: Dictionary in page.get("routes",[]):
		if matches(route.get("if","")):return route.to
	return ""

# A temporary stop can only occur after Thursday. The Sunday decision
# changes the shop's future, not the invitation the player already saw.
func advance_service_pause() -> void:
	if not service_pause() or not next():
		return
	if state.id=="thursday" and (state.get("retry_from_pause",false) or matches("expand,!movie")):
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
