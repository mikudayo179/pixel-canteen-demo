extends RefCounted

# A missing chapter means an older sandbox save. Its scene and tickets stay intact.
const QUEST := "quest_old_power_module"
const ITEM := "item_old_power_module"
const DOCTOR := "npc_doctor"
const STATES := ["unaccepted","in_progress","carrying","delivered","completed","refused"]
const CHECKS := ["fridge","tools","menu","seats"]
var book: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://restaurant/chapter.json"))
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
	return {"quest_id":QUEST,"quest":quest,"accepted_day":accepted_day,"delivered_day":delivered_day,
		"rewarded":rewarded,"items":items,"trust":trust,"morning_home":morning_home,
		"checked":checked,"radio":radio,"mail_read":mail_read}

static func valid(data: Variant, stage: String, day: int) -> bool:
	if not data is Dictionary:
		return false
	if data.is_empty():
		return true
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
	return tr(book.quest.hints[quest])

func read_mail(id: String) -> void:
	if id not in mail_read:
		mail_read.append(id)

func on_return() -> void:
	if GameState.has_seen_story_event("bar_access") and not GameState.has_seen_story_event("archive_unlocked"):
		GameState.mark_story_event_seen("archive_unlocked")
