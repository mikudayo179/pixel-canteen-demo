extends RefCounted

# Only new editions opt in. A local vignette, even a completed one, never
# provides an address, a sent line or credit for a conversation in service.
var book: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/story/messages.json"))
var topics: Dictionary = book.topics
var people: Dictionary = book.people
var box: Dictionary:
	get: return GameState.story.run.get("mail",{})
var inbox: Dictionary:
	get: return box.get("threads",{})

static func start() -> Dictionary:
	return {"threads":{},"nights":0,"last":0,"since":{}}

func enabled() -> bool:
	return GameState.saving_enabled and GameState.story.run.get("mail") is Dictionary

func repair(run: Dictionary) -> void:
	if not run.has("mail"):return
	var data: Variant = run.mail
	if not data is Dictionary or not data.get("threads") is Dictionary or not data.get("since") is Dictionary \
			or not data.get("nights") is int or not data.get("last") is int:
		run.mail = start()
		return
	for key in data.since.keys():
		if not data.since[key] is int:data.since.erase(key)
	if not data.get("paid_day") is int:data.erase("paid_day")
	for key in ["mei","sunday","son","address"]:
		if data.get(key)!=true:data.erase(key)
	for id in data.threads.keys():
		var row: Variant = data.threads[id]
		if not topics.has(id) or not row is Dictionary or row.get("person")!=topics[id].person \
				or not row.get("day") is int or not row.get("lines") is Array or row.lines.is_empty() \
				or not row.lines.all(func(line):return line is Array and line.size()==4 and line[0] in [row.person,"player"] and line[1] is String and line[2] is int and line[3] is String):
			data.threads.erase(id)
			continue
		for key in ["read","told","late"]:
			if key=="read" or row.has(key):row[key] = row.get(key)==true
		if not row.get("visits",[]) is Array:row.erase("visits")
		# Invalid optional state cannot invent speech or unlock a sequel.
		var sent: Variant = row.get("sent")
		if sent==null and not row.has("sent_night") and not row.has("follow"):continue
		if not row.get("sent_night") is int or sent not in (["ask"] if id=="08" else ["A","B"]) \
				or not row.lines.any(func(line):return line[0]=="player"):
			row.erase("sent")
			row.erase("sent_night")
			row.erase("follow")
			row.expired = row.day
		elif row.has("follow") and (row.follow!=true or not topics[id].has("follow_"+sent)):
			row.erase("follow")

func contacts() -> Dictionary:
	var result := {}
	var keys := inbox.keys()
	keys.reverse()
	for id in keys:
		var who: String = inbox[id].person
		if not result.has(who):result[who] = []
		result[who].append(id)
	return result

func unreads(who: String) -> Array:
	return contacts().get(who,[]).filter(func(id):return not inbox[id].get("read",false))

func _add(row: Dictionary, words: Array, sending := false) -> void:
	for i in words.size():
		row.lines.append(["player" if sending and i==0 else row.person,words[i],GameState.day_number,GameState.time_text()])

func _deliver(id: String) -> void:
	var topic: Dictionary = topics[id]
	var row := {"person":topic.person,"day":GameState.day_number,"lines":[],"read":false,"told":false}
	inbox[id] = row
	box.latest = topic.person
	if id in ["04","08"]:
		var earlier: String = "02" if id=="04" else "07"
		if id=="04":_add(row,topic.opening)
		_add(row,topic["if_"+inbox.get(earlier,{}).get("sent","none")])
		if id=="04":_add(row,topic.rest)
	else:
		_add(row,topic.opening)

# One tick per actual homecoming. The chapter trail is the one just played,
# not a projected next scene, a read-ahead menu, or the list of profiles.
func homecoming(notes) -> void:
	if not enabled() or box.last>=GameState.day_number:return
	var day := GameState.day_number
	var run := GameState.story.run
	var mark: Dictionary = run.get("mainline",{})
	var scene: String = mark.get("id","")
	if run.has("cleared_ending") or mark.has("before_sunday") or scene=="sunday" or box.has("sunday"):
		negotiation()
		return
	box.last = day
	box.nights += 1
	var n: int = box.nights
	var since: Dictionary = box.since
	if not notes.permits("current first saeki"):return
	if day==1:
		box.address = true
		_deliver("01")
		return
	if not box.has("address"):return
	if notes.permits("extra/plain/wrist_chat tao") and not since.has("tao"):since.tao = n
	if notes.permits("eleven leaflet") and not since.has("fish"):since.fish = n
	if day==2:
		if notes.permits("jiang"):_deliver("02")
		return
	if scene in ["report","reply","father","sign","name","distant","invite","safe","flat","plate","price"]:return
	# Short windows close first, then prefer a different sender.
	var ready := []
	if notes.permits("home blanket !report") and scene!="report":ready.append("10")
	if box.has("mei") and notes.permits("page call/own"):ready.append("11")
	var ordinary := []
	if notes.permits("lin reported/returned"):ordinary.append("06")
	if since.has("tao") and n>since.tao:ordinary.append("07")
	if notes.permits("paid jiang") and box.has("paid_day") and day>box.paid_day:ordinary.append("04")
	if since.has("fish") and n>since.fish:ordinary.append("09")
	if notes.permits("together/projector"):ordinary.append("03")
	# Count from sending, not from arrival. 05 leaves two entire nights in
	# between. 08 may arrive at the end of the second night of testing.
	if n>=inbox.get("07",{}).get("sent_night",n)+2:ordinary.append("08")
	if n>inbox.get("04",{}).get("sent_night",n)+2:ordinary.append("05")
	for same in [false,true]:
		for id in ordinary:
			if (topics[id].person==box.get("latest"))==same:ready.append(id)
	for id in ready:
		if not inbox.has(id):
			_deliver(id)
			return

func _expire(id: String) -> void:
	if not inbox.has(id):return
	var row: Dictionary = inbox[id]
	if row.has("expired"):return
	row.expired = GameState.day_number
	if not row.has("sent") and topics[id].has("close"):_add(row,topics[id].close)

func morning() -> void:
	if not enabled():return
	for id in inbox:
		if id in ["02","11"]:continue
		if id in ["01","10"] or GameState.day_number>inbox[id].day+1:_expire(id)

func leave_home() -> void:
	if enabled() and GameState.day_number>=4:_expire("02")

func negotiation() -> void:
	if not enabled():return
	box.sunday = true
	for id in inbox:_expire(id)

func _variant(id: String) -> String:
	var row: Dictionary = inbox[id]
	if row.has("sent"):
		return "follow_"+row.sent
	if id=="06" and GameState.day_number>row.day:return "late_"
	return ""

func options(id: String) -> Array:
	if not enabled() or not inbox.has(id):return []
	var row: Dictionary = inbox[id]
	if row.has("expired") or row.has("follow"):return []
	var key := _variant(id)
	if row.has("sent"):
		return [topics[id][key][0]] if row.day==GameState.day_number and topics[id].has(key) else []
	if id=="08":return [topics[id].ask[0]]
	return [topics[id][key+"A"][0],topics[id][key+"B"][0]]

func send(id: String, index: int) -> bool:
	if index<0 or index>=options(id).size():return false
	var row: Dictionary = inbox[id]
	if not row.read or (GameState.stage!="home" and not GameState.story.morning_home):return false
	var key := _variant(id)
	if row.has("sent"):
		row.follow = true
	else:
		row.sent = "ask" if id=="08" else ["A","B"][index]
		row.sent_night = box.nights
		row.late = key=="late_"
		key += row.sent
	_add(row,topics[id][key],true)
	if id=="08" and "wrist_chat" in GameState.story.run.memory.get("tao",{}).get("seen",[]):
		_add(row,topics[id].wrist)
	return true

const VISITS := {"saeki":"01","jiang":"02","lin":"06","tao":"07"}

func seated(who: String) -> void:
	if not enabled() or who not in ["lin","tao"]:return
	var row: Dictionary = inbox.get(VISITS[who],{})
	if not row.has("sent") or row.has("heard"):return
	if not row.has("visits"):row.visits = []
	if GameState.day_number not in row.visits:row.visits.append(GameState.day_number)

# Checking a possible line does not consume it. Main business and wrist
# dialogue win; only a displayed sentence is committed by the caller.
func visit(who: String, repaid: bool) -> String:
	if not enabled() or not VISITS.has(who):return ""
	var id: String = VISITS[who]
	var row: Dictionary = inbox.get(id,{})
	if not row.has("sent") or row.has("heard"):return ""
	if id=="01" and box.has("son"):return ""
	if id=="02" and (not repaid or box.get("paid_day")!=GameState.day_number or inbox.has("04")):return ""
	if id in ["06","07"] and row.get("visits",[]).size()>2:return ""
	if id=="07" and inbox.has("08"):return ""
	var key: String = "late" if row.late else ("follow_" if row.has("follow") else "")+row.sent
	return topics[id].visit.get(key,"")

func heard(who: String) -> void:
	inbox[VISITS[who]].heard = GameState.day_number
