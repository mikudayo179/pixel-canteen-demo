extends RefCounted

# A missing chapter means an older sandbox save. Its scene and tickets stay intact.
const QUEST := "quest_old_power_module"
const ITEM := "item_old_power_module"
const DOCTOR := "npc_doctor"
const STATES := ["unaccepted","in_progress","carrying","delivered","completed","refused"]
const CHECKS := ["fridge","tools","menu","seats"]
var book: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://restaurant/chapter.json"))
var edition: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://restaurant/saeki.json"))
var tuesday: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://restaurant/tuesday.json"))
# Empty on legacy saves. Keys in flags and memory never depend on a display name.
var run: Dictionary = {}
# V4 saves without this marker keep their original event indices.
var supper: Array = JSON.parse_string(FileAccess.get_file_as_string("res://restaurant/supper.json"))

# Never reinterpret an in-progress first night against a reordered event list.
var supper_v2: Array = JSON.parse_string(FileAccess.get_file_as_string("res://restaurant/supper_v2.json"))
var supper_v1: Array = JSON.parse_string(FileAccess.get_file_as_string("res://restaurant/supper_v1.json"))

func continuous() -> bool:
	return paced() and run.get("continuous",false)==true

func night_rows(state: Dictionary) -> Array:
	if not state.get("paced",false):return tuesday.events
	if not state.get("continuous",false):return supper_v1
	return supper if state.get("service_first",false)==true else supper_v2

func paced() -> bool:
	return run.get("paced",false) == true

func early() -> bool:
	return paced() and GameState.day_number==1 and run.get("early",false) == true

func contacts() -> Dictionary:
	var entries: Dictionary = edition.directory.duplicate(true)
	if paced():
		if not run.log.has("jiang"):
			entries.erase("jiang")
		else:
			entries.jiang.lines = [263,264,314,315]
		entries.tao.lines = [60,61,62,63]
		entries.lin.lines = [392,393,394]
	# The directory is populated from settled visits, including old first nights.
	if not run.is_empty():
		for id in entries.keys():
			if id=="saeki" and GameState.has_seen_story_event("bar_handover"):continue
			if id in run.log or GameState.has_seen_story_event("tuesday_end"):continue
			if id=="lin" and run.tasks.has("serial"):continue
			entries.erase(id)
	return entries

func begin() -> void:
	active = true
	radio = true
	run = {"paced":true,"continuous":true,"service_first":true,"name":tr("陆闻"), "page":0,
		"cursor":0,"flags":{},"choices":{},"tasks":{},"memory":{},"ledger":{},"log":{}}

func can_play() -> bool:
	return not run.is_empty() and GameState.day_number == int(tuesday.day) and GameState.stage=="night" \
		and GameState.has_seen_story_event(tuesday.requires) and GameState.has_seen_story_event("prologue") \
		and GameState.has_seen_story_event("bar_handover") and (paced() or checked.size()==CHECKS.size()) \
		and not GameState.has_seen_story_event("tuesday_end")

const Mainline = preload("res://restaurant/mainline.gd")

func serial_note() -> String:
	var state: Dictionary = run.get("mainline",{})
	match state.get("serial",""):
		"reported":
			return tr("核过十位原号，原件已交还。是否通过验手，以本人回话为准。")
		"returned":
			return tr("原件已交还林澄。店里没有读号。")
	return tr("已与林澄见面。回街区按 J 继续谈芯片。")

# Keep the player's street clock, purchases and active tickets separate
# from dates inside the narrative, including for saves past Wednesday.
func mainline_available() -> bool:
	return GameState.stage == "daytime" and not morning_home and not run.is_empty() \
		and run.tasks.has("serial") and GameState.has_seen_story_event("tuesday_end") \
		and GameState.has_seen_story_event("serial_unlocked") \
		and (GameState.has_seen_story_event("serial_met") or GameState.day_number > int(tuesday.quest.day))

func closing_story() -> bool:
	return not run.is_empty() and GameState.stage=="night" and GameState.day_number>1 \
		and run.get("closing_day",0)==GameState.day_number

func in_mainline() -> bool:
	return closing_story() or (mainline_available() and run.get("mainline_open",false) == true)

# Inspect a copy while the kitchen is open. Nothing in the bookmark changes
# until the player actually closes service. Never advance a choice or an item.
func next_service_story() -> Mainline:
	if run.is_empty() or GameState.stage!="night" or GameState.day_number<2 or not run.tasks.has("serial") \
			or not GameState.has_seen_story_event("serial_unlocked") or run.has("cleared_ending"):
		return null
	var flow := Mainline.new()
	flow.open(run.get("mainline",{}).duplicate(true),run.flags)
	if flow.at_last_line() and flow.page.has("end"):
		if flow.page.end!="暂歇":
			return null
		flow.revisit_sunday()
	else:
		flow.advance_service_pause()
	return flow

func toggle_mainline(enabled: bool) -> Error:
	if not mainline_available() or not GameState.saving_enabled:
		return ERR_UNAVAILABLE
	var before: bool = in_mainline()
	run.mainline_open = enabled
	var error := GameState.save_checkpoint("daytime")
	if error == OK:
		error = GameState.enter_stage()
	if error != OK:
		run.mainline_open = before
		GameState.save_checkpoint("daytime")
	return error

# The meeting and the decision to read the chip are separate events.
const VISIT_SCENE := "res://counter/appointment.tscn"

func visit_pending() -> bool:
	return not run.is_empty() and run.tasks.has("serial") and GameState.stage=="daytime" \
		and GameState.has_seen_story_event("tuesday_end") and GameState.has_seen_story_event("serial_unlocked") \
		and GameState.day_number==int(tuesday.quest.day) and not GameState.has_seen_story_event("serial_met")

func visit_minute() -> int:
	var parts := String(tuesday.quest.time).split(":")
	return int(parts[0])*60+int(parts[1])

func visiting() -> bool:
	return visit_pending() and GameState.has_seen_story_event("serial_entered") and GameState.minute>=visit_minute()

# The title can also show this scene for older saves that skipped straight to service.
func can_revisit(progress: Dictionary) -> bool:
	var seen: Array = progress.get("seen",[])
	if "tuesday_end" not in seen or "serial_unlocked" not in seen:
		return false
	if not progress.get("chapter",{}).get("run",{}).get("tasks",{}).has("serial"):
		return false
	var day := int(tuesday.quest.day)
	return "serial_met" in seen or progress.day>day or (progress.day==day and progress.stage!="daytime")

func weather() -> String:
	if run.is_empty():
		return "rain"
	var day := GameState.day_number
	if GameState.stage!="daytime":
		if day==int(tuesday.day):
			return tuesday.weather
		if float((day % 7)+1) in edition.rain_nights:
			return "rain"
	return edition.day_sky[(day-1)%edition.day_sky.size()]

func note(id: String) -> Dictionary:
	if not run.memory.has(id):
		run.memory[id] = {"met":false,"last":-1,"day":0,"seen":[]}
	return run.memory[id]

func sleep_event(_day: int) -> String:
	return ""

var active := false
var morning_home := false
var checked: Array[String] = []
var quest := "unaccepted"
var accepted_day := 0
var delivered_day := 0
var rewarded := false
var items: Dictionary = {}
var radio := false
var mail_read: Array[String] = []
var trust := 0

func save() -> Dictionary:
	if not active:
		return {}
	return {"run":run,"quest_id":QUEST,"quest":quest,"accepted_day":accepted_day,"delivered_day":delivered_day,
		"rewarded":rewarded,"items":items,"trust":trust,"morning_home":morning_home,
		"checked":checked,"radio":radio,"mail_read":mail_read}

static func valid(data: Variant, stage: String, day: int) -> bool:
	if not data is Dictionary:
		return false
	if data.is_empty():
		return true
	var state: Variant = data.get("run",{})
	if not state is Dictionary:
		return false
	if not state.is_empty():
		if not state.get("name") is String or not state.get("cursor") is int or not state.get("page") is int:
			return false
		if not state.get("visit_step","opening") is String:
			return false
		for field in ["flags","choices","tasks","memory","ledger","log"]:
			if not state.get(field) is Dictionary:
				return false
	if data.get("quest_id") != QUEST or data.get("quest") not in STATES:
		return false
	for key in ["checked","mail_read"]:
		if not data.get(key) is Array:
			return false
		for value in data[key]:
			if not value is String or (key=="checked" and value not in CHECKS):
				return false
	for key in ["accepted_day","delivered_day","trust"]:
		if not data.get(key) is int or data[key] < 0:
			return false
	for key in ["rewarded","radio","morning_home"]:
		if not data.get(key) is bool:
			return false
	if data.morning_home and (stage!="daytime" or day==1):
		return false
	if not data.get("items") is Dictionary or data.items != ({ITEM:1} if data.quest=="carrying" else {}):
		return false
	if data.checked.size()>CHECKS.size() or data.trust>0 and not data.rewarded:
		return false
	for key: String in data.checked:
		if data.checked.count(key)!=1:
			return false
	if data.delivered_day!=0 and data.delivered_day<=data.accepted_day:
		return false
	if data.rewarded != (data.quest=="completed") or data.delivered_day > day or data.accepted_day > day:
		return false
	return (data.delivered_day>0) == (data.quest in ["delivered","completed"]) and (data.accepted_day>0) == (data.quest not in ["unaccepted","refused"])

func restore(data: Dictionary) -> void:
	active = not data.is_empty()
	if active:
		run = data.get("run",{})
		# Keep the V4 field for older readers, never reuse a custom name.
		if not run.is_empty():
			run.name = tr("陆闻")
			run.page = mini(run.page,edition.prologue.size()-1) if not paced() else run.page
		# A damaged optional bookmark must not strand the rest of a V4 save.
		if not run.get("mainline",{}) is Dictionary:
			run.erase("mainline")
			run.erase("mainline_open")
		elif run.has("mainline") and not run.has("cleared_ending"):
			# Old saves may already be on the last line of a formal ending.
			var saved := Mainline.new()
			saved.open(run.mainline.duplicate(true),run.flags)
			if saved.at_last_line() and saved.page.has("end") and saved.page.end!="暂歇":
				run.cleared_ending = saved.page.end
		checked.assign(data.checked)
		mail_read.assign(data.mail_read)
		for key in ["quest","accepted_day","delivered_day","items","rewarded","trust","morning_home","radio"]:
			set(key,data[key])

func decide(accept: bool) -> void:
	if quest != "unaccepted":
		return
	quest = "in_progress" if accept else "refused"
	accepted_day = GameState.day_number if accept else 0

func search() -> bool:
	if quest != "in_progress" or GameState.day_number <= accepted_day:
		return false
	items[ITEM] = 1
	quest = "carrying"
	return true

func deliver() -> bool:
	if quest != "carrying" or items.get(ITEM,0) != 1:
		return false
	items.erase(ITEM)
	quest = "delivered"
	delivered_day = GameState.day_number
	return true

# Award at the end of the conversation. The caller saves this and the event in one checkpoint.
func thank() -> bool:
	if rewarded or quest!="delivered" or GameState.stage!="night":
		return false
	rewarded = true
	quest = "completed"
	GameState.money += int(book.quest.cash)
	trust += int(book.quest.trust)
	GameState.relationships[DOCTOR] = GameState.relationships.get(DOCTOR,0) + int(book.quest.trust)
	return true

func objective() -> String:
	if not run.is_empty():
		if visit_pending():
			if paced():return tr("南边是食堂。十点五十见林澄，也可以直接营业。")
			return tr("《序列号》  周三 %s  ·  去南边食堂见林澄。") % tuesday.quest.time
		if mainline_available():
			if not run.has("cleared_ending"):
				var mark: Dictionary = run.get("mainline",{})
				if run.get("counter_note","")=="boxes" and mark.get("id","") in ["outside","giveback"]:
					return tr("晚饭订了盘煎豆腐。记得留一块。")
				if mark.get("id","")=="boxes" and run.get("counter_note","")=="onion":
					return tr("那盒饭，师傅吃上了吗？") if mark.flags.has("packed") else tr("那张订餐单还空着日期。")
				return tr("收店时接着讲。也可以按 J 先看。")
			if paced():return tr("今天想做点什么？")
			return tr("按 J 继续主线，或进店营业。")
		return tr("备好食材，回食堂营业。")
	return tr(book.quest.hints[quest])

func read_mail(id: String) -> void:
	if id not in mail_read:
		mail_read.append(id)

func on_return() -> void:
	run.erase("closing_day")
	if GameState.has_seen_story_event("bar_access") and not GameState.has_seen_story_event("archive_unlocked"):
		GameState.mark_story_event_seen("archive_unlocked")
