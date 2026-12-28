extends "res://counter/panel_ui.gd"

# These are excerpts from known conversations, not a network inbox.
signal closed
signal read_changed
var shell: Panel
var shade: ColorRect
var tabs := {}
var contacts := {}
var feed: Control
var current := ""
var profiles: Dictionary
var transcripts := {}
var story := GameState.story
var messages: ScrollContainer
var directory_scroll: ScrollContainer
var directory_y := 0
var task_note: Label
var stamp: Label
var close: Button
var page := ""
var portraits := {}
var unread := {}

func build() -> Panel:
	size = Vector2(1152,648)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	profiles = JSON.parse_string(FileAccess.get_file_as_string("res://restaurant/counter.json")).cast
	shade = ColorRect.new()
	shade.color = Color("040b17b9")
	shade.size = size
	shade.mouse_filter = MOUSE_FILTER_STOP
	add_child(shade)
	shell = _panel(self,Rect2(76,55,1000,538),"101e2dfc")
	_panel(shell,Rect2(1,1,998,66),"142937",0)
	_panel(shell,Rect2(0,0,182,3),"82d9bf",0)
	_label(shell,Rect2(26,9,450,48),22,"f0e9d6").text = tr("私人终端")+"    /    "+story.run.name
	stamp = _label(shell,Rect2(470,12,380,42),16,"8ddac7")
	stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	close = _quiet(shell,Rect2(870,15,110,36),tr("关闭")+"   Esc")
	close.focus_mode = FOCUS_ALL
	close.pressed.connect(func(): closed.emit())
	_panel(shell,Rect2(183,68,1,468),"334955",0)
	var titles := {"inbox":"交谈摘记","quest":"委托资料","stock":"食堂账本","profile":"人物档案"}
	for key: String in titles:
		var button := _button(shell,Rect2(14,95+58*tabs.size(),155,48),tr(titles[key]))
		button.focus_mode = FOCUS_ALL
		button.pressed.connect(show_page.bind(key))
		tabs[key] = button
	_label(shell,Rect2(32,464,140,38),15,"8da6b3").text = tr("第 %d 天") % GameState.day_number
	feed = Control.new()
	feed.position = Vector2(204,86)
	feed.size = Vector2(775,428)
	shell.add_child(feed)
	for row in story.night_rows(story.run):
		if row.has("who"):
			transcripts[int(row.n)] = [row.who,row.text,row.en]
	shell.visibility_changed.connect(_visibility)
	shell.hide()
	return shell

func _visibility() -> void:
	shade.visible = shell.visible
	if not shell.visible:return
	refresh_status()

func refresh_status() -> void:
	var failed := GameState.last_save_error!=OK
	stamp.add_theme_color_override("font_color",Color("ffb19a" if failed else "8ddac7"))
	stamp.text = tr("暂时无法存档，请检查磁盘。") if failed else tr("仅限本机")+"     /     "+GameState.time_text()

func _input(event: InputEvent) -> void:
	if not shell.visible or not event is InputEventKey or not event.pressed:return
	if event.keycode in [KEY_ESCAPE,KEY_E]:
		get_viewport().set_input_as_handled()
		closed.emit()
	elif event.keycode in [KEY_PAGEUP,KEY_PAGEDOWN] and is_instance_valid(messages):
		messages.scroll_vertical += 246 if event.keycode==KEY_PAGEDOWN else -246
		get_viewport().set_input_as_handled()

func _active(button: Button, selected: bool) -> void:
	var flat := _style("254651" if selected else "142432","29414e",0)
	flat.border_color = Color("88d7c3")
	flat.border_width_left = 3 if selected else 0
	button.add_theme_stylebox_override("normal",flat)
	button.add_theme_color_override("font_color",Color("a7f3d8" if selected else "b5c9d3"))

func _scroll(rect: Rect2) -> ScrollContainer:
	var area := ScrollContainer.new()
	area.position = rect.position
	area.size = rect.size
	area.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	area.follow_focus = true
	feed.add_child(area)
	return area

func _page_title(title: String, note := "") -> void:
	_label(feed,Rect2(12,1,438,47),23,"ffcf91").text = title
	var right := _label(feed,Rect2(445,1,309,47),16,"95d6c6")
	right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right.text = note
	_panel(feed,Rect2(12,56,742,1),"344854",0)

func show_page(id: String) -> void:
	if not tabs.has(id):return
	if is_instance_valid(directory_scroll):directory_y = directory_scroll.scroll_vertical
	directory_scroll = null
	messages = null
	page = id
	for key in tabs:_active(tabs[key],key==id)
	for child in feed.get_children():
		feed.remove_child(child)
		child.queue_free()
	contacts.clear()
	unread.clear()
	match id:
		"inbox":_inbox()
		"quest":_quest()
		"stock":_ledger()
		"profile":_profile()

func _inbox() -> void:
	var directory := story.contacts()
	if directory.is_empty():
		_page_title(tr("交谈摘记"))
		_label(feed,Rect2(12,76,718,62),18,"afc0c7").text = tr("还没有留下摘记。")
		return
	_label(feed,Rect2(6,5,180,38),16,"8db4bd").text = tr("联系人")+"   /   "+str(directory.size())
	directory_scroll = _scroll(Rect2(0,58,203,362))
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation",7)
	directory_scroll.add_child(list)
	for key: String in directory:
		var entry: Dictionary = directory[key]
		var b := _button(list,Rect2(),"")
		b.custom_minimum_size = Vector2(181,73)
		b.focus_mode = FOCUS_ALL
		contacts[key] = b
		_face(b,entry.role,7,8,key)
		_label(b,Rect2(64,12,110,43),16,"e8e9dc").text = tr(entry.name)
		unread[key] = _label(b,Rect2(161,0,14,24),16,"f7bb76")
		unread[key].text = "•"
		b.pressed.connect(_open.bind(key))
	directory_scroll.set_deferred("scroll_vertical",directory_y)
	_open(current if directory.has(current) else directory.keys()[0])

func _open(id: String) -> void:
	if not contacts.has(id):return
	current = id
	if is_instance_valid(messages):
		feed.remove_child(messages)
		messages.queue_free()
	var fresh := id not in story.mail_read
	story.read_mail(id)
	for key in contacts:
		_active(contacts[key],key==id)
		unread[key].visible = key not in story.mail_read
	var entry: Dictionary = story.contacts()[id]
	messages = _scroll(Rect2(214,0,561,427))
	var thread := VBoxContainer.new()
	thread.custom_minimum_size.x = 538
	thread.add_theme_constant_override("separation",10)
	messages.add_child(thread)
	var head := _label(thread,Rect2(),17,"85cdbe")
	head.custom_minimum_size.y = 45
	head.text = tr(entry.name)+"     /     "+tr("周二")+"    "+story.run.log.get(id,"")+"     ·     "+tr("离线摘记")
	var lines: Array = story.edition.handover.slice(-4) if id=="saeki" else []
	for n in entry.lines:
		if transcripts.has(int(n)):lines.append(transcripts[int(n)])
	for row in lines:
		var mine: bool = row[0]=="cook"
		var words: String = (row[2] if GameState.language=="en" else row[1]).replace("{name}",tr("陆闻"))
		var font := head.get_theme_font("font")
		var width := clampf(font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+36,76,428)
		var height := maxf(56,font.get_multiline_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,width-30,18).y+27)
		var line := Control.new()
		line.custom_minimum_size.y = height
		thread.add_child(line)
		_face(line,row[0],482 if mine else 0,0)
		var bubble := _panel(line,Rect2(470-width if mine else 63,0,width,height),"224e50" if mine else "223548",0)
		bubble.mouse_filter = MOUSE_FILTER_IGNORE
		var body := _label(bubble,Rect2(15,5,width-30,height-10),18,"f2eee5")
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.text = words
	if fresh:read_changed.emit()

func _quest() -> void:
	if not story.run.tasks.has("serial"):
		_page_title(tr("委托资料"))
		_label(feed,Rect2(12,88,730,50),19,"c8d7db").text = tr("没有待办的委托。")
		return
	var task: Dictionary = story.run.tasks.serial
	var state: Dictionary = story.run.get("mainline",{})
	var met := GameState.has_seen_story_event("serial_met") or not state.is_empty()
	var done: bool = state.get("serial","") in ["reported","returned"]
	var deferred: bool = story.run.get("skipped_meeting",false)
	var status := "已交还" if done else ("已见面" if met else ("待回看" if deferred else "待赴约"))
	_page_title("《"+tr(task.name)+"》",tr(status))
	_line_item(75,"委托人",tr("林澄"))
	_line_item(129,"原约定",tr("周三")+"   "+task.time+"     /     "+tr(task.place))
	_line_item(183,"交代",tr("只读编号，不用修。用没联网的旧读头。" if story.run.get("service_first",false) else "先读出编号就行。不用修。"))
	_panel(feed,Rect2(12,259,741,148),"182f3b",0)
	_label(feed,Rect2(36,268,662,37),16,"91d6bf").text = tr("处理记录" if met else "下一步")
	task_note = _label(feed,Rect2(36,301,686,91),19,"f1e7d9")
	task_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if met:task_note.text = story.serial_note()
	elif deferred and story.paced():task_note.text = tr("收店后回想这次见面，也可以在街区按 J。")
	elif deferred:task_note.text = tr("在街区按 J 回看周三的约见。")
	else:task_note.text = tr("开店前去南边的食堂赴约。早到可以在门口等。")

func _line_item(y: int, key: String, value: String) -> void:
	_label(feed,Rect2(24,y,160,48),17,"87b3bf").text = tr(key)
	_label(feed,Rect2(197,y,553,48),19,"f3ebdf").text = value

func _ledger() -> void:
	_page_title(tr("食堂账本"),tr("第 %d 天") % GameState.day_number+"    /    "+tr("当前资金")+"   $"+str(GameState.money))
	var rows := [["营业收入",GameState.daily_income],["其中小费",GameState.daily_tips],["采购支出",GameState.daily_cost],["今日净额",GameState.daily_income-GameState.daily_cost],["上菜份数",GameState.completed_order_count]]
	for i in rows.size():
		var y := 77+45*i
		var color := "a7e7ce" if i==3 else "e9e7da"
		_label(feed,Rect2(15,y,183,40),18,color).text = tr(rows[i][0])
		var amount := _label(feed,Rect2(201,y,135,40),20,color)
		amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		amount.text = ("" if i==4 else "$")+str(rows[i][1])
		if i==2:_panel(feed,Rect2(16,y+42,320,1),"46606c",0)
	var ledger: Dictionary = story.run.ledger
	if ledger.get("jiang","") in ["tab","cash_next","paid"]:
		var entry := tr("面一份，江。")+"    "+tr("已付款" if ledger.jiang=="paid" else "未收款")
		if ledger.has("due"):entry += "   $"+str(ledger.due)
		var note := _label(feed,Rect2(15,323,325,83),17,"ffcc8c")
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.text = entry
	_panel(feed,Rect2(364,77,1,332),"324858",0)
	_label(feed,Rect2(395,74,332,38),17,"87caba").text = tr("现有食材")
	messages = _scroll(Rect2(390,123,380,272))
	var stock := VBoxContainer.new()
	messages.add_child(stock)
	for key in GameState.inventory:
		if not GameState.catalog.ingredients.has(key):continue
		var row := Control.new()
		row.custom_minimum_size = Vector2(348,35)
		stock.add_child(row)
		var icon := TextureRect.new()
		icon.texture = GameState.catalog.icon(key)
		icon.position = Vector2(6,4)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.size = Vector2(26,26)
		row.add_child(icon)
		_label(row,Rect2(46,0,224,33),17,"e2e5db").text = tr(GameState.catalog.ingredients[key].name)
		var qty := _label(row,Rect2(276,0,63,33),17,"93d5c5" if GameState.inventory[key]>0 else "eba57b")
		qty.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		qty.text = "× "+str(GameState.inventory[key])

func _profile() -> void:
	_page_title(tr("人物档案"),story.run.name+"    /    "+tr("佐伯食堂"))
	var facts := {"lin":368,"jiang":272,"tao":60}
	var entries := story.contacts()
	var i := 0
	for id in entries:
		var y := 74+85*i
		_face(feed,entries[id].role,20,y+8,id)
		_label(feed,Rect2(88,y,140,68),18,"ffd198").text = tr(entries[id].name)
		var note := _label(feed,Rect2(234,y,515,68),17,"d6e4e4")
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.text = tr("周二")+"    /    "+tr("佐伯食堂")
		if story.run.get("service_first",false):
			var quote: Array = story.edition.handover[-1] if id=="saeki" else transcripts.get(facts.get(id,-1),[])
			if quote.size()>=3:note.text = quote[2] if GameState.language=="en" else quote[1]
		i += 1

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
