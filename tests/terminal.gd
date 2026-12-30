extends "res://tests/counter_story.gd"

var apt
var ui
var notes
var args := OS.get_cmdline_user_args()
var home_file := "res://home/apartment.tscn"

func _seed() -> void:
	GameState.start_edition()
	GameState.story.run.erase("mail") # Pre-private-message fixture.
	GameState.saving_enabled = true
	GameState.day_number = 1
	GameState.stage = "home"
	GameState.minute = 1380
	for event in ["SC-1-02","bar_handover","prologue","first_open","tuesday_end","serial_unlocked"]:
		GameState.mark_story_event_seen(event)
	GameState.story.run.log = {"lin":"22:35","tao":"18:55","jiang":"20:45"}
	GameState.story.run.tasks.serial = GameState.story.tuesday.quest.duplicate()
	GameState.story.run.ledger = {"jiang":"cash_next","due":16}
	GameState.story.run.served_first = true
	GameState.story.run.cursor = GameState.story.supper.size()-1
	GameState.story.mail_read.assign(["tao","jiang","lin","saeki"])
	notes = GameState.story.notebook

func _reload(save := true, delay := 29) -> bool:
	if save and not _check(GameState.save_checkpoint("home")==OK,"save home"):return false
	if not _check(GameState.load_checkpoint()=="home","read disk checkpoint"):return false
	get_tree().change_scene_to_file(home_file)
	await get_tree().scene_changed
	apt = get_tree().current_scene
	ui = apt.device
	notes = ui.notes
	await _frames(delay)
	return true

func _pc(button: Control) -> bool:
	await _press(button)
	if not await _until(func():return apt.terminal.visible,"pc ready"):return false
	await _frames(8)
	return true

func _shut() -> bool:
	_key(KEY_ESCAPE)
	await _frames(5)
	return _check(not apt.terminal.visible and apt.links.pc.has_focus(),"back in the room")

func _mask(except: Array) -> void:
	notes.sync(GameState.story)
	for key in notes.versions:
		if key in except:continue
		# A completed choice episode always includes a saved answer.
		if notes.episodes.has(key) and not notes.responses(key).is_empty():
			notes.state.answers[key] = 0
		notes.mark(key)
	for key in except:
		notes.state.seen.erase(key)
		notes.state.told.erase(key)
	notes.refresh()

func _mark_page(id: String, bits: Dictionary, index := 999) -> void:
	var run := GameState.story.run
	var flow := Main.new()
	flow.open({"service_version":1,"id":id,"flags":bits,"line":index,"seen":[],"serial":"reported" if bits.has("read") else "returned"},run.flags)
	if index==999:flow.state.seen = range(flow.page.get("items",[]).size())
	run.mainline = flow.state
	notes.sync(GameState.story)

const Main = preload("res://restaurant/mainline.gd")

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://terminal_%d_%d.cfg" % [OS.get_process_id(),Time.get_ticks_usec()]
	GameState.checkpoint_path = _checkpoint_path
	GameState.set_language("en" if "--en" in args else "zh")
	for arg in args:
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
	if "--first" in args or "--resume" in args:
		await _restart()
		return
	_seed()
	if not await _resume():return
	if not await _notices():return
	if not await _routes():return
	if not await _view():return
	print("TERMINAL_PASS ",_assertions)
	_exit(0)

# Run --first then --resume in two processes in one isolated test project.
func _restart() -> void:
	var slot := "user://test_third_round_restart.cfg"
	if "--first" in args:
		if not _check(not FileAccess.file_exists(slot),"clean restart fixture"):return
		_checkpoint_path = slot
		GameState.checkpoint_path = slot
		_seed()
		if not await _reload() or not await _pc(apt.notice):return
		await _press(ui.entries.s1)
		await _press(ui.advance)
		_key(KEY_2)
		await _frames(7)
		if not await _shut():return
		if not _check(notes.answer("s1")==1 and not notes.done("s1"),"leave half-read"):return
		_checkpoint_path = ""
		print("RESTART_SAVED ",_assertions)
	else:
		GameState.checkpoint_path = slot
		if not await _reload(false):return
		if not _check(not apt.notice.visible and apt.light.visible,"cold start keeps marker only"):return
		if not await _pc(apt.links.pc):return
		await _press(ui.entries.s1)
		if not _check(ui.offset==6 and notes.answer("s1")==1 and ui.replies.is_empty(),"cold start keeps page and answer"):return
		_checkpoint_path = slot
		print("RESTART_PASS ",_assertions)
	_exit(0)

func _resume() -> bool:
	if not await _reload(true,4):return false
	if not _check(not apt.notice.visible,"home has settled before hint"):return false
	apt.choice.present("床","测试",{"sleep":"睡觉"})
	await _frames(54)
	if not _check(not apt.notice.visible and not notes.fresh.is_empty(),"never over sleep"):return false
	apt.choice.hide()
	await _frames(36)
	if not _check(apt.notice.visible and apt.light.visible and not notes.done("j1") and not ui.shell.visible and notes.episodes.size()==2,"legacy read flags cannot consume stories"):return false
	var batch: Array = apt.burst.duplicate()
	await _capture("notice")
	if not await _pc(apt.notice):return false
	if not _check(ui.entries.size()==batch.size() and ui.entries.has_all(batch) and notes.unread.size()==batch.size(),"count equals destinations"):return false
	await _press(ui.tabs.inbox)
	await _press(ui.contacts.saeki)
	if not _check(notes.unread.size()==batch.size() and notes.state.offset.is_empty(),"browsing never consumes"):return false
	await _press(ui.entries.s1)
	await _press(ui.advance)
	if not _check(not notes.done("s1") and ui.replies.size()==2 and not notes.state.answers.has("s1"),"stopped before answer"):return false
	await _capture("question")
	if not await _shut() or not await _reload(false):return false
	if not _check(apt.light.visible and not apt.notice.visible and notes.unread==batch,"no second notification"):return false
	if not await _pc(apt.links.pc):return false
	await _capture("resume")
	await _press(ui.entries.s1)
	await _frames(6)
	if not _check(ui.replies.size()==2 and ui.offset==3,"restart at question"):return false
	_key(KEY_2)
	await _frames(8)
	if not _check(notes.answer("s1")==1 and not notes.done("s1"),"answer is not completion"):return false
	await _capture("answer")
	if not await _shut() or not await _reload(false):return false
	if not await _pc(apt.links.pc):return false
	await _press(ui.entries.s1)
	if not _check(ui.offset==6 and ui.replies.is_empty() and notes.answer("s1")==1,"saved reply"):return false
	for tick in 8:
		if notes.done("s1"):break
		await _press(ui.advance)
	if not _check(notes.done("s1") and notes.unread.size()==batch.size()-1 and not notes.episodes.has("s2"),"one completion before boxes"):return false
	await _press(ui.tabs.inbox)
	await _press(ui.contacts.saeki)
	await _press(ui.entries.s1)
	var cash := GameState.money
	for step in 8:
		if not is_instance_valid(ui.advance):break
		if not _check(ui.replies.is_empty(),"reread bypasses choice"):return false
		await _press(ui.advance)
	if not _check(notes.answer("s1")==1 and GameState.money==cash and notes.unread.size()==batch.size()-1,"no change on reread"):return false
	if not await _shut():return false
	_mark_page("boxes",{"read":true})
	if not _check(notes.episodes.has("s2") and not notes.episodes.has("s3") and notes.versions.quest=="reported","same character new episode"):return false
	_mark_page("curtain",{"read":true})
	if not _check(not notes.episodes.has("s3"),"late does not skip s2"):return false
	notes.mark("s2")
	notes.sync(GameState.story)
	return _check(notes.episodes.has("s3"),"late catch up without business")

func _notices() -> bool:
	_seed()
	_mask(["j1"])
	if not await _reload():return false
	await _capture("one")
	if not _check(apt.notice.visible and apt.burst==["j1"] and apt.notice.text.contains(tr("江岚")),"single named story"):return false
	apt.cook.position.x = 258
	_key(KEY_E)
	if not await _until(func():return apt.terminal.visible,"keyboard terminal"):return false
	if not _check(ui.opened=="j1" and not notes.done("j1"),"direct to episode"):return false
	await _capture("direct")
	if not await _shut():return false
	# Older unread items are still present. Clicking in the last instant
	# must take us to this one, even from the far side of the room.
	notes.state.seen.erase("p.tao")
	notes.state.told.j1 = ""
	if not await _reload():return false
	apt.cook.position.x = 90
	apt.remaining = 0.15
	await _press(apt.notice)
	if not await _until(func():return apt.terminal.visible,"finish long walk"):return false
	if not _check(ui.opened=="j1" and not notes.done("p.tao"),"direct click survives walking past deadline"):return false
	if not await _shut():return false
	for id in ["p.tao","quest"]:
		_mask([id])
		if not await _reload():return false
		await _capture("only-"+id)
		if not _check(apt.burst==[id] and apt.notice.visible,"one target "+id):return false
		if not await _pc(apt.notice):return false
		if not _check(ui.opened==id and notes.done(id),"only target viewed "+id):return false
		if not await _shut():return false
	_mask([])
	if not await _reload():return false
	GameState.money += 1
	GameState.minute+=1
	GameState.inventory.tofu+=1
	await _frames(51)
	if not _check(not apt.light.visible and not apt.notice.visible,"inventory and clock silent"):return false
	if not await _pc(apt.links.pc):return false
	await _press(ui.tabs.stock)
	GameState.story.run.ledger.jiang="paid"
	await _frames(29)
	if not _check(ui.page=="stock" and ui.tabs.profile.text.contains("•") and not apt.notice.visible,"refresh while open"):return false
	if not await _shut():return false
	if not _check(not apt.notice.visible and notes.fresh.is_empty(),"no extra toast on closing"):return false
	await _frames(170)
	if not _check(not apt.notice.visible and apt.light.visible,"fade with persistent marker"):return false
	if not await _pc(apt.links.pc):return false
	if not _check(ui.page=="new" and not notes.done("p.jiang"),"after fade a directory is not a read"):return false
	if not await _shut():return false
	return true

func _routes() -> bool:
	_seed()
	notes.sync(GameState.story)
	if not _check(not notes.people.has("minato") and not notes.people.has("ahe") and "压在" not in notes.people.jiang.bio,"no old name or credit spoiler"):return false
	notes.state.visits.paid = "stale"
	notes.state.visits.first_memory = "stale"
	notes.sync(GameState.story)
	if not _check(not notes.facts.has("paid") and not notes.people.has("ahe"),"visit cannot invent a branch"):return false
	notes.state.answers.s1 = 77
	notes.mark("s1")
	notes.sync(GameState.story)
	if not _check(not notes.done("s1") and notes.answer("s1")==-1,"bad answer never counted as a read"):return false
	for bits in [{},{"read":true}]:
		_mark_page("boxes",bits)
		if not _check(notes.facts.has("outside")==bits.has("read") and notes.facts.has("giveback")!=bits.has("read"),"serial outcomes mutually exclusive"):return false
		if not _check("验过" not in notes.people.lin.bio,"not examined on day of reading"):return false
	for bits in [{"packed":true},{"short_pantry":true},{}]:
		_mark_page("boxes",bits)
		var detail: String = notes.people.apprentice_short.bio
		if not _check(("辣椒" in detail)==bits.has("packed") and ("缺料" in detail)==bits.has("short_pantry"),"meal proofs "+str(bits)):return false
	for bits in [{"lent":true},{}]:
		_mark_page("report",bits)
		if not _check(notes.people.has("fan_box")==bits.has("lent") and ("三个碗" in notes.people.fan_four.bio)!=bits.has("lent"),"table outcome"):return false
	_mark_page("name",{"called":true})
	if not _check(notes.people.has("ahe") and not notes.people.has("minato") and not notes.episodes.has("o1"),"do not label the stranger"):return false
	_mark_page("delivery",{"called":true},0)
	if not _check(not notes.people.has("minato"),"wait for delivery scene to finish"):return false
	_mark_page("distant",{"called":true})
	if not _check(notes.people.minato.name=="许平" and "空箱" in notes.people.minato.bio and "十分钟" not in notes.people.minato.bio,"ordinary encounter"):return false
	for bits in [{"private":true,"movie":true},{"private":true,"safe":true},{"private":true},{}]:
		_mark_page("cart",bits)
		if not _check(("电影" in notes.people.saeki.bio)==bits.has("movie") and "湊" not in str(notes.people) and ("十分钟" in notes.people.minato.bio)==bits.has("private"),"permission "+str(bits)):return false
		if not _check(("影院" not in str(notes.people)) and ("停用" not in str(notes.people)),"no audience-only history"):return false
	var before: Array = notes.versions.keys()
	_mark_page("stop",{"expand":true})
	var first: Array = notes.versions.keys()
	_mark_page("sunday",{})
	if not _check(first==notes.versions.keys() and before.size()<=first.size(),"retry does not reveal a route"):return false
	GameState.saving_enabled = false
	notes.sync(GameState.story)
	if not _check(notes.versions.is_empty() and notes.reply(GameState.story.run,"lin")=="","no preview access"):return false
	GameState.saving_enabled = true
	if not await _reload(false):return false
	return _check(notes.people.has("jiang") and not notes.people.has("minato") and not notes.episodes.has("s2"),"back to earlier slot")

func _view() -> bool:
	_seed()
	GameState.day_number = 9
	GameState.story.run.ledger.jiang = "paid"
	GameState.story.note("tao").seen.append("wrist_chat")
	_mark_page("sunday",{"read":true,"called":true,"sorry":true,"lent":true,"private":true,"truth":true,"movie":true,"relayed":true})
	if not await _reload():return false
	if not _check(apt.burst.size()==notes.versions.size() and notes.people.size()==18,"one merged migration"):return false
	await _capture("migration")
	if not await _pc(apt.notice):return false
	await _press(ui.tabs.profile)
	await _frames(6)
	await _capture("people")
	for step in 15:
		_key(KEY_DOWN)
		await _frames(3)
	var y: int = ui.directory_scroll.scroll_vertical
	if not _check(y>0 and ui.entries.values().has(get_viewport().gui_get_focus_owner()),"keyboard scroll"):return false
	await _capture("scrolled")
	_key(KEY_ENTER)
	await _frames(5)
	if not _check(ui.opened.begins_with("p."),"enter profile"):return false
	_key(KEY_BACKSPACE)
	await _frames(9)
	if not _check(ui.page=="profile" and ui.directory_scroll.scroll_vertical>0,"back to scroll"):return false
	for id in ["lin","wei","jiang","tao","saeki","ahe","minato"]:
		ui.entries["p."+id].grab_focus()
		await _frames(6)
		await _press(ui.entries["p."+id])
		if not _check(ui.opened=="p."+id and ui.messages.get_h_scroll_bar().max_value<=ui.messages.size.x+1,"sized "+id):return false
		await _capture("profile-"+id)
		await _press(ui.back)
	await _press(ui.tabs.inbox)
	await _press(ui.contacts.lin)
	await _capture("by-lin")
	_click(Vector2(117,574))
	await _frames(5)
	return _check(apt.terminal.visible and apt.target=="" and not apt.choice.visible,"modal blocks apartment")
