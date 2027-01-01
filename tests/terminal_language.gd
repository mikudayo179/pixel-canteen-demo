extends "res://tests/private_mail.gd"

# Check rendered text as well as the language-neutral checkpoint. Synthetic
# deliveries exercise layout only. mail_route checks actual eligibility.
var han := RegEx.create_from_string("[一-鿿]")

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://terminal_language_%d_%d.cfg" % [OS.get_process_id(),Time.get_ticks_usec()]
	GameState.checkpoint_path = _checkpoint_path
	GameState.set_language("zh")
	_start_mail()
	mail._deliver("11")
	var original: String = mail.topics["11"].opening[0]
	if not await _reload() or not await _pc(apt.notice):return
	await _press(ui.entries["m.mei"])
	if not _check(_shows(ui.messages,original) and ui.replies[0].text.ends_with(mail.topics["11"].A[0]),"Chinese before switch"):return
	if not await _shut():return
	GameState.set_language("en")
	if not await _reload() or not await _pc(apt.links.pc):return
	mail = notes.mail
	if not _translated(mail.topics) or not _translated(notes.book):return
	ui.show_page("new")
	if not _english(ui.feed,"unread list"):return
	ui._open("m.mei")
	if not _check(_shows(ui.contacts.mei,tr(original)) and _shows(ui.messages,tr(original)),"Mei preview and opening"):return
	await _press(ui.replies[0])
	if not _check(_shows(ui.messages,tr(mail.topics["11"].A[0])),"sent bubble in English"):return
	var saved: Array = mail.inbox["11"].lines.duplicate(true)
	if not _check(saved[0][1]==original and saved[3][1]==mail.topics["11"].A[0],"checkpoint holds original text"):return
	if not await _shut():return
	GameState.set_language("zh")
	if not await _reload() or not await _pc(apt.links.pc):return
	mail = notes.mail
	ui._open("m.mei")
	if not _check(mail.inbox["11"].lines==saved and ui.replies.is_empty() and _shows(ui.messages,saved[3][1]),"same reply and history after reload in Chinese"):return
	GameState.set_language("en")
	for id in mail.topics:
		for pick in [0,1]:
			if id=="08":
				mail._deliver("07")
				if not _check(_pick("07",pick),"seed Tao reply"):return
			mail._deliver(id)
			var who: String = mail.topics[id].person
			ui._letters(who,id)
			if not _view_ok(id):return
			await _press(ui.replies[mini(pick,ui.replies.size()-1)])
			if not _view_ok(id):return
			if not ui.replies.is_empty():
				await _press(ui.replies[0])
				if not _view_ok(id):return
	ui.show_page("profile")
	if not _english(ui.feed,"profile list"):return
	for person in notes.people:
		ui._open("p."+person)
		if not _english(ui.feed,"profile "+person):return
	if not await _shut():return
	_seed()
	if not await _reload() or not await _pc(apt.notice):return
	ui._open("s1")
	if not _english(ui.feed,"legacy opening"):return
	await _press(ui.advance)
	if not _view_ok("s1") or not _check(ui.replies.size()==2,"legacy replies"):return
	print("TERMINAL_LANGUAGE_PASS ",_assertions)
	_exit(0)

func _shows(parent: Node, words: String) -> bool:
	return parent.find_children("*","Label",true,false).any(func(label):return label.text.replace("\n","")==words)

func _english(parent: Node, where: String) -> bool:
	for c in parent.find_children("*","Control",true,false):
		if (c is Label or c is Button) and c.is_visible_in_tree() and han.search(c.text):
			return _check(false,where+" still in Chinese: "+c.text)
	return _check(true,"English "+where)

func _view_ok(id: String) -> bool:
	if not _english(ui.feed,id):return false
	for b in ui.replies:
		var style: StyleBox = b.get_theme_stylebox("normal")
		var width: float = b.get_theme_font("font").get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,b.get_theme_font_size("font_size")).x
		if not _check(width+style.get_minimum_size().x<=b.size.x,"reply fits "+b.text):return false
	return true

func _translated(value: Variant) -> bool:
	if value is Dictionary:return _translated(value.values())
	if value is Array:
		for part in value:
			if not _translated(part):return false
	elif value is String:
		for part in value.split("|"):
			if part!="我" and han.search(part) and (tr(part).is_empty() or han.search(tr(part))):
				return _check(false,"missing English: "+part)
	return true
