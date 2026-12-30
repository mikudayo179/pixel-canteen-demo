extends RefCounted

# Only the little ledger lives in run. Rebuild what Lu can know from this
# bookmark each time, including a pre-notebook save. Never consult a preview.
const Story = preload("res://restaurant/mainline.gd")
const Mail = preload("res://restaurant/mail.gd")
var mail := Mail.new()
const FILE := "res://assets/story/evenings.json"
var book: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FILE))
var state: Dictionary
var facts := {}
var people := {}
var episodes := {}
var versions := {}
var fresh := []
var unread := []

static func repair(run: Dictionary) -> Dictionary:
	var data: Variant = run.get("notebook")
	if not data is Dictionary:data = {}
	for part in ["seen","told","answers","offset","echo","visits"]:
		if not data.get(part) is Dictionary:data[part] = {}
		for key in data[part].keys():
			var value: Variant = data[part][key]
			if not (key is String or key is StringName) or (not value is int if part in ["answers","offset"] else not value is String):
				data[part].erase(key)
	run.notebook = data
	return data

# Up to Sunday each divergence has a saved choice, including an explicit
# unflagged default. Use the real conditional exits for the old table order.
# No information from one of the four possible futures goes into this index.
func _route(run: Dictionary) -> void:
	var mark: Dictionary = run.get("mainline",{})
	if mark.is_empty():return
	var flow := Story.new()
	if not flow.book.has(mark.get("id","")) or not mark.get("flags") is Dictionary:return
	flow.open(mark.duplicate(true),run.flags,run.has("mail"))
	var saved := flow.state
	var stop: String = saved.id
	var finished := flow.at_last_line() and not flow.inspecting() and flow.actions.is_empty()
	var node := "noodles"
	var trail := {}
	while node!="" and node not in trail:
		if node==stop:
			if finished:trail[node] = true
			break
		trail[node] = true
		if node=="sunday":break
		flow._enter(node)
		flow.state.line = flow.lines.size()-1
		flow.state.seen = range(flow.page.get("items",[]).size())
		if flow.actions.is_empty():
			node = flow.automatic_target()
		else:
			var target := ""
			for action in flow.actions:
				if not action.has("flag"):
					target = action.to
				elif saved.flags.has(action.flag):
					target = action.to
					break
			node = target
	# A legacy bookmark inside a divergent order might not be reachable in
	# the modern order. Do not guess its missing visits.
	if node!=stop and node!="sunday":return
	if trail.has("first"):facts.first_memory = true
	trail.erase("first")
	facts.merge(trail)
	for flag in ["packed","short_pantry","read","movie","safe","private","lent","truth","signed","relayed"]:
		if saved.flags.has(flag):facts["+"+flag] = true

func permits(needs: String) -> bool:
	for test in needs.split(" ",false):
		var ok := false
		for option in test.split("/",false):
			if facts.has(option.trim_prefix("!")) != option.begins_with("!"):ok = true
		if not ok:return false
	return true

func sync(chapter) -> void:
	people.clear()
	versions.clear()
	episodes.clear()
	facts.clear()
	var run: Dictionary = chapter.run
	if run.is_empty() or not GameState.saving_enabled:
		state = {}
		fresh.clear()
		unread.clear()
		return
	state = repair(run)
	for key in chapter.contacts():facts[key] = true
	if GameState.has_seen_story_event("tuesday_end"):facts.first = true
	if run.get("service_first",false):facts.current = true
	if run.get("served_first",false) and run.get("service_first",false):facts.green = true
	if run.ledger.get("jiang")=="paid":facts.paid = true
	if facts.has("green") and state.visits.get("green_stir")=="heard":facts.green_stir = true
	var tao: Dictionary = run.memory.get("tao",{})
	if "wrist_chat" in tao.get("seen",[]):facts.wrist_chat = true
	if tao.get("tofu") is Dictionary:
		facts["extra" if tao.tofu.get("extra")==true else "plain"] = true
	_route(run)
	if run.tasks.has("serial"):
		var serial: String = run.get("mainline",{}).get("serial","")
		if serial not in ["reported","returned"]:
			serial = "met" if GameState.has_seen_story_event("serial_met") or run.has("mainline") else ("later" if run.get("skipped_meeting",false) else "appointment")
		versions["quest"] = serial
		facts[serial] = true
	for key in book.people:
		var entry: Dictionary = book.people[key]
		if not permits(entry.when):continue
		var info: Array = []
		var rev := "1"
		for row in entry.notes:
			if permits(row[0]):
				info.append(row[1])
				rev += "."+row[0]
		people[key] = {"name":entry.name,"bio":"\n\n".join(info),"tag":entry.tag}
		versions["p."+key] = rev
	if mail.enabled():
		for who in mail.contacts():versions["m."+who] = "1"
		refresh()
		return
	for key in book.stories:
		var item: Dictionary = book.stories[key]
		if not permits(item.when) or not people.has_all(item.cast):continue
		if item.has("prev") and not done(item.prev):continue
		if item.has("options"):
			var pick: int = state.answers.get(key,-1)
			if pick<0 or pick>=item.options.size():
				state.answers.erase(key)
				state.seen.erase(key)
		episodes[key] = item
		versions[key] = "1"
	refresh()

func done(id: String) -> bool:
	if id.begins_with("m."):return mail.unreads(id.substr(2)).is_empty()
	return versions.has(id) and state.seen.get(id)==versions[id]

func refresh() -> void:
	unread.clear()
	fresh.clear()
	for key in versions:
		if done(key):continue
		unread.append(key)
		if key.begins_with("m."):
			for id in mail.unreads(key.substr(2)):
				if not mail.inbox[id].told:
					fresh.append(key)
					break
		elif state.told.get(key)!=versions[key]:fresh.append(key)

func notify(keys: Array) -> void:
	for key in keys:
		if key.begins_with("m."):
			for id in mail.unreads(key.substr(2)):mail.inbox[id].told = true
		elif versions.has(key):state.told[key] = versions[key]
	refresh()

func mark(id: String) -> void:
	state.seen[id] = versions[id]
	state.told[id] = versions[id]
	state.offset.erase(id)
	refresh()

func responses(id: String) -> Array:
	return episodes[id].get("options",[])

func answer(id: String) -> int:
	var index: int = state.answers.get(id,-1)
	return index if index>=0 and index<responses(id).size() else -1

func lines(id: String) -> Array:
	var item: Dictionary = episodes[id]
	var rows: Array = item.lines.duplicate()
	if item.has("carry"):
		var pick := answer(item.carry)
		if pick>=0:rows.append_array(item.variants[pick])
	if answer(id)>=0:
		var reply: Array = responses(id)[answer(id)]
		rows.append("我|"+reply[0])
		rows.append_array(reply.slice(1))
	if responses(id).is_empty() or answer(id)>=0:rows.append_array(item.get("end",[]))
	return rows

# Service owns this operation. Only the completed answer in this particular
# save may come back, after the player deliberately asks for conversation.
func reply(run: Dictionary, person: String) -> String:
	if run.has("mail") or not run.has("notebook") or not GameState.saving_enabled:return ""
	var saved: Dictionary = run.notebook
	for id in book.stories:
		var row: Dictionary = book.stories[id]
		if not row.get("echo",{}).has(person) or saved.seen.get(id)!="1":continue
		var token: String = id+"."+person
		if saved.echo.has(token):continue
		var pick: int = saved.answers.get(id,-1)
		var results: Array = row.echo[person]
		if pick>=0 and pick<results.size():
			saved.echo[token] = str(GameState.day_number)
			return results[pick]
	return ""
