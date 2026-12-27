extends "res://counter/panel_ui.gd"

# A local transcript, not an incoming network message. Reuse the actual lines heard.
signal closed
signal read_changed
var shell: Panel
var tabs := {}
var contacts := {}
var feed: Control
var current := ""
var profiles: Dictionary
var transcripts := {}
var story := GameState.story

func build() -> Panel:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	profiles = JSON.parse_string(FileAccess.get_file_as_string("res://restaurant/counter.json")).cast
	shell = _panel(self,Rect2(76,72,1000,474),"101c2afc")
	shell.add_theme_stylebox_override("panel",_style("101c2afc","68cdbf",2))
	_label(shell,Rect2(26,12,420,41),22,"a8f1dc").text = tr("私人终端") + "    /    " + story.run.name
	_label(shell,Rect2(747,14,180,36),15,"80b8c5").text = tr("本地档案")+"   ·   "+GameState.time_text()
	_button(shell,Rect2(938,14,40,34),"×").pressed.connect(func(): closed.emit())
	var titles := {"inbox":"对话记录","quest":"调查资料","stock":"工作记录","profile":"个人档案","news":"城市新闻"}
	for key: String in titles:
		var button := _button(shell,Rect2(24+191*tabs.size(),61,182,36),tr(titles[key]))
		button.pressed.connect(show_page.bind(key))
		tabs[key] = button
	feed = Control.new()
	feed.position = Vector2(25,112)
	feed.size = Vector2(950,344)
	feed.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shell.add_child(feed)
	for row in story.night_rows(story.run):
		if row.has("who"):
			transcripts[int(row.n)] = [row.who,row.text,row.en]
	shell.hide()
	return shell

func show_page(id: String) -> void:
	for key in tabs:
		tabs[key].modulate = Color.WHITE if key==id else Color("9ba5ad")
	for child in feed.get_children():
		feed.remove_child(child)
		child.queue_free()
	contacts.clear()
	if id=="inbox":
		var directory: Dictionary = story.contacts()
		for key: String in directory:
			var entry: Dictionary = directory[key]
			var button := _button(feed,Rect2(0,6+81*contacts.size(),219,70),"")
			contacts[key] = button
			_face(button,entry.role,9,9,key)
			button.pressed.connect(_open.bind(key))
			button.text = "       "+tr(entry.name)+("   •" if key not in story.mail_read else "")
		var next := current if current!="" else "lin"
		for key in contacts:
			if key not in story.mail_read:
				next = key
				break
		_conversation(next)
		return
	var heading := _label(feed,Rect2(20,8,910,42),22,"ffcd89")
	var details := _label(feed,Rect2(20,65,910,272),18,"c9e5e3")
	details.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	details.add_theme_constant_override("line_spacing",7)
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	match id:
		"quest":
			heading.text = tr("委托")
			if story.run.tasks.has("serial"):
				var task: Dictionary = story.run.tasks.serial
				heading.text = "《"+tr(task.name)+"》"
				details.text = tr("林澄  /  第一周  周三")+"   "+task.time+"   ·   "+tr(task.place)
				details.text += "\n\n"+tr("先读出编号就行。不用修。")+"  "+tr("先放你这儿。别联网。")
				if GameState.has_seen_story_event("serial_met") or not story.run.get("mainline",{}).is_empty():
					details.text += "\n\n"+story.serial_note()
				elif story.run.get("skipped_meeting",false):
					details.text += "\n\n"+tr("在街区按 J 回看周三的约见。")
				elif story.can_revisit(GameState.read_progress()):
					details.text += "\n\n"+tr("可在主菜单回看这次约见。")
				else:
					details.text += "\n\n"+tr("开店前去南边的食堂赴约。早到可以在门口等。")
		"stock":
			heading.text = tr("第 %d 天") % GameState.day_number+"   /   "+tr("工作记录")
			details.text = tr("上菜 %d 份     收入 $%d     其中小费 $%d") % [GameState.completed_order_count,GameState.daily_income,GameState.daily_tips]
			details.text += "\n"+tr("进货 $%d     营业净额 $%d") % [GameState.daily_cost,GameState.daily_income-GameState.daily_cost]
			if story.run.ledger.get("jiang")=="paid":
				details.text += "\n"+tr("面一份，江。")+"    /    "+tr("已付款")
			elif story.run.ledger.get("jiang") in ["tab","cash_next"]:
				details.text += "\n"+tr("面一份，江。")+"    /    "+tr("未收款")
			var i := 0
			for key in GameState.inventory:
				var icon := TextureRect.new()
				icon.texture = GameState.catalog.icon(key)
				icon.position = Vector2(20+181*(i%5),195+41*(i/5))
				feed.add_child(icon)
				_label(feed,Rect2(icon.position+Vector2(25,-8),Vector2(151,32)),15,"e3dabd").text = tr(GameState.catalog.ingredients[key].name)+" ×"+str(GameState.inventory[key])
				i += 1
		"profile":
			heading.text = story.run.name
			details.text = tr("佐伯食堂")+"    /    "+tr("店主")+"\n\n"+tr("第 %d 天") % GameState.day_number+"    ·    $"+str(GameState.money)
		"news":
			heading.text = tr("城市新闻")
			details.text = tr("暂无新消息。")

func _face(parent: Control, role: String, x: int, y: int, contact: String = "") -> void:
	var crop := Control.new()
	crop.position = Vector2(x,y)
	crop.size = Vector2(52,52)
	crop.clip_contents = true
	crop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(crop)
	var face := preload("res://counter/person.tscn").instantiate()
	var profile: Dictionary = profiles.get(role,{}).duplicate()
	# A contact button has an explicit identity. Transcript rows can belong
	# to anyone in the live directory, including another person's replies.
	if not contact.is_empty():
		profile.id = contact
	else:
		for id: String in story.edition.directory:
			if story.edition.directory[id].role==role:
				profile.id = id
				break
	face.setup(role,profile,Vector2(26,0),false,"portrait" if profile.get("id") in ["lin","jiang","tao","saeki","han"] else "side")
	face.scale = Vector2(2,2) if role=="cook" or face.lin_art or face.jiang_art or face.tao_art or face.owner_art or face.diner_art else Vector2(1.55,1.55)
	if face.owner_art:
		face.position.x += 9 # Centre his forward-leaning head inside the contact crop.
	if face.tao_art:
		face.position.x -= 3 # Leave room for the receiver behind his left ear.
	if face.lin_art or face.jiang_art:
		face.position.x += 5 # Keep the knot or ponytail in the 52 px crop.
	crop.add_child(face)

func _open(id: String) -> void:
	for child in feed.get_children():
		if child not in contacts.values():
			feed.remove_child(child)
			child.queue_free()
	_conversation(id)

func _conversation(id: String) -> void:
	current = id
	story.read_mail(id)
	var entry: Dictionary = story.contacts()[id]
	for key in contacts:
		contacts[key].modulate = Color.WHITE if key==id else Color("9ba5ad")
	contacts[id].text = "       "+tr(entry.name)
	var stamp: String = story.run.log.get(id,"17:45")
	_label(feed,Rect2(251,0,676,37),17,"82d8d1").text = tr(entry.name)+"     /     "+tr("周二")+"    "+stamp+"    ·    "+tr("离线摘记")
	var lines: Array = story.edition.handover.slice(-4) if id=="saeki" else []
	for n in entry.lines:
		lines.append(transcripts[int(n)])
	for i in lines.size():
		var row: Array = lines[i]
		var mine: bool = row[0]=="cook"
		var y := 44+i*73
		_face(feed,row[0],878 if mine else 250,y)
		var bubble := _panel(feed,Rect2(385 if mine else 313,y,482,56),"245459" if mine else "27384a",0)
		var text := _label(bubble,Rect2(15,2,450,52),16,"e4f1ea")
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.text = (row[2] if row.size()>2 and GameState.language=="en" else tr(row[1])).replace("{name}",tr("陆闻"))
	read_changed.emit()
