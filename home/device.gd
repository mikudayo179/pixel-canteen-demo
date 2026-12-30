extends "res://counter/panel_ui.gd"

signal closed
signal read_changed
const Notebook = preload("res://restaurant/notebook.gd")
var story := GameState.story
var notes: Notebook = story.notebook
var shell: Panel
var shade: ColorRect
var tabs := {}
var contacts := {}
var feed: Control
var current := ""
var profiles: Dictionary
var messages: ScrollContainer
var directory_scroll: ScrollContainer
var task_note: Label
var stamp: Label
var close: Button
var page := ""
var entries := {}
var replies := []
var advance: Button
var back: Button
var opened := ""
var offset := 0
var scrolls := {}
var source := ""
var revision := 0
var tab_names := {"new":"待查阅","inbox":"闲聊","profile":"人物档案","quest":"委托资料","stock":"食堂账本"}

func build() -> Panel:
	size = Vector2(1152,648)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	profiles = JSON.parse_string(FileAccess.get_file_as_string("res://assets/story/counter.json")).cast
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
	for key: String in tab_names:
		var button := _button(shell,Rect2(14,94+56*tabs.size(),155,47),"")
		button.focus_mode = FOCUS_ALL
		button.pressed.connect(show_page.bind(key))
		tabs[key] = button
	_label(shell,Rect2(32,464,140,38),15,"8da6b3").text = tr("第 %d 天") % GameState.day_number
	feed = Control.new()
	feed.position = Vector2(204,86)
	feed.size = Vector2(775,428)
	shell.add_child(feed)
	shell.visibility_changed.connect(_visibility)
	shell.hide()
	return shell

func _visibility() -> void:
	shade.visible = shell.visible
	if shell.visible:refresh_status()

func refresh_status() -> void:
	var failed := GameState.last_save_error!=OK
	stamp.add_theme_color_override("font_color",Color("ffb19a" if failed else "8ddac7"))
	stamp.text = tr("暂时无法存档，请检查磁盘。") if failed else tr("仅限本机")+"     /     "+GameState.time_text()
	for key in tabs:
		var active: bool = key==page
		_active(tabs[key],active)
		var count := 0
		for id in notes.unread:
			if key=="new" or key==section(id):count+=1
		tabs[key].text = tr(tab_names[key])+("  • "+str(count) if count else "")

func section(id: String) -> String:
	if id=="quest":return "quest"
	return "profile" if id.begins_with("p.") else "inbox"

func _input(event: InputEvent) -> void:
	if not shell.visible or not event is InputEventKey or not event.pressed:return
	if event.echo and event.keycode not in [KEY_PAGEUP,KEY_PAGEDOWN]:return
	if event.keycode==KEY_ESCAPE:
		closed.emit()
	elif event.keycode==KEY_BACKSPACE and is_instance_valid(back):
		back.pressed.emit()
	elif event.keycode in [KEY_PAGEUP,KEY_PAGEDOWN] and is_instance_valid(messages):
		messages.scroll_vertical += 218 if event.keycode==KEY_PAGEDOWN else -218
	elif event.keycode==KEY_E:
		if is_instance_valid(advance):advance.pressed.emit()
		elif not replies.is_empty():replies[0].grab_focus()
		else:closed.emit()
	elif not replies.is_empty() and event.keycode in [KEY_1,KEY_2,KEY_3]:
		var at: int = int(event.keycode)-int(KEY_1)
		if at<replies.size():replies[at].pressed.emit()
	else:return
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

func _clear(id: String) -> void:
	if is_instance_valid(directory_scroll):scrolls[page] = directory_scroll.scroll_vertical
	directory_scroll = null
	messages = null
	advance = null
	back = null
	opened = ""
	revision += 1
	page = id
	for child in feed.get_children():
		feed.remove_child(child)
		child.queue_free()
	contacts.clear()
	entries.clear()
	replies.clear()
	refresh_status()

func landing(keys: Array, direct := true) -> void:
	source = "new"
	current = ""
	if direct and keys.size()==1:
		_open(keys[0])
	elif not keys.is_empty():
		_updates(keys)
	else:
		show_page("inbox")

func show_page(id: String) -> void:
	if not tabs.has(id):return
	source = id
	if id=="new":
		_updates(notes.unread.duplicate())
	elif id in ["inbox","profile"]:
		_directory(id)
	elif id=="stock":
		_clear(id)
		_ledger()
	else:
		_open("quest")

func _list(rect: Rect2, width: int) -> VBoxContainer:
	var area := _scroll(rect)
	messages = area
	var stack := VBoxContainer.new()
	stack.custom_minimum_size.x = width
	stack.add_theme_constant_override("separation",8)
	area.add_child(stack)
	return stack

func _row(stack: Control, width: int, height: int, action: Callable) -> Button:
	var b := _button(stack,Rect2(),"")
	b.custom_minimum_size = Vector2(width,height)
	b.focus_mode = FOCUS_ALL
	b.pressed.connect(action)
	return b

func _text(parent: Control, x: int, y: int, w: int, h: int, words: String, color := "edebde", font := 18) -> Label:
	var t := _label(parent,Rect2(x,y,w,h),font,color)
	t.text = words
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	return t

func _name(id: String) -> String:
	return tr(notes.people[id].name)

func _caption(key: String) -> String:
	if key=="quest":return tr("序列号")
	if key.begins_with("p."):return _name(key.substr(2))
	return notes.episodes[key].title

func _status(key: String) -> String:
	if notes.done(key):return tr("已读")
	if notes.state.offset.has(key):return tr("续读")
	return "●  "+tr("未读")

func _tile(stack: Control, key: String, width: int) -> void:
	var b := _row(stack,width,74,_open.bind(key))
	entries[key] = b
	var x := 17
	var sub := ""
	var actor := ""
	if key=="quest":sub = tr("委托资料")
	elif key.begins_with("p."):
		actor = key.substr(2)
		sub = notes.people[actor].tag
	else:
		var item: Dictionary = notes.episodes[key]
		actor = item.cast[0]
		sub = " · ".join(item.cast.map(_name))
	if actor!="":
		_avatar(b,actor,11,11)
		x = 78
	_text(b,x,4,width-x-110,36,_caption(key),"ffe1b0",19)
	_text(b,x,37,width-x-82,28,sub,"a7c7cc",15)
	var state := _text(b,width-110,10,90,49,_status(key),"88d9c2" if notes.done(key) else "ffca83",15)
	state.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

func _updates(keys: Array) -> void:
	_clear("new")
	_page_title(tr("这次回家") if keys.size()<notes.unread.size() else tr("待查阅"),tr("仅限本机"))
	var stack := _list(Rect2(10,70,751,354),728)
	directory_scroll = messages
	var ordered := keys.filter(func(k):return section(k)=="inbox")
	ordered.append_array(keys.filter(func(k):return section(k)!="inbox"))
	for id in ordered:
		if notes.versions.has(id) and not notes.done(id):_tile(stack,id,728)
	if entries.is_empty():_text(feed,15,89,710,56,tr("都看过了。以前的小事收在闲聊里。"))
	else:_restore(entries)

func _restore(buttons: Dictionary) -> void:
	var y: int = scrolls.get(page,0)
	var b: Button = buttons.values()[clampi(int(y/82.0),0,buttons.size()-1)]
	b.grab_focus()
	directory_scroll.set_deferred("scroll_vertical",y)

func _directory(id: String) -> void:
	_clear(id)
	if id=="profile":
		_page_title(tr("人物档案"),tr("佐伯食堂"))
		var grid := _list(Rect2(10,69,751,356),728)
		directory_scroll = messages
		for key in notes.people:_tile(grid,"p."+key,728)
		if not entries.is_empty():_restore(entries)
		return
	_page_title(tr("闲聊"),tr("那时的片段  ·  当面"))
	var stack := _list(Rect2(4,70,219,355),197)
	directory_scroll = messages
	for key in notes.people:
		var ids: Array = notes.episodes.keys().filter(func(k):return key in notes.episodes[k].cast)
		if ids.is_empty():continue
		var b := _row(stack,197,74,_choose.bind(key))
		contacts[key] = b
		_avatar(b,key,7,10)
		_text(b,68,5,126,35,_name(key),"eee9d8",17)
		var count: int = ids.filter(func(k):return not notes.done(k)).size()
		_text(b,68,37,126,27,("●  "+str(count)+" "+tr("未读")) if count else tr("已读"),"ffca83" if count else "99bec4",14)
	if contacts.is_empty():
		_text(feed,20,78,722,92,tr("暂时没有闲聊。"))
		return
	if not contacts.has(current):current = contacts.keys()[0]
	_render_titles()
	contacts[current].grab_focus()
	directory_scroll.set_deferred("scroll_vertical",scrolls.get("inbox",0))

func _choose(key: String) -> void:
	current = key
	_render_titles()
	if not entries.is_empty():entries.values()[0].grab_focus()

func _render_titles() -> void:
	if is_instance_valid(messages) and messages!=directory_scroll:
		feed.remove_child(messages)
		messages.queue_free()
	entries.clear()
	for key in contacts:_active(contacts[key],key==current)
	var stack := _list(Rect2(237,70,532,355),508)
	for key in notes.episodes:
		if current in notes.episodes[key].cast:_tile(stack,key,508)

func _open(key: String) -> void:
	_clear(section(key))
	opened = key
	if key=="quest":
		_quest()
	elif page=="profile":
		var id := key.substr(2)
		var bio: Dictionary = notes.people[id]
		_avatar(feed,id,14,2)
		_text(feed,86,3,465,48,_name(id),"ffcf91",23)
		_panel(feed,Rect2(14,68,736,1),"476270",0)
		var stack := _list(Rect2(14,89,740,325),709)
		var note := _text(stack,0,0,709,0,bio.bio,"e1e8e6",20)
		note.custom_minimum_size.x = 709
		note.add_theme_constant_override("line_spacing",5)
	else:
		offset = clampi(notes.state.offset.get(key,0),0,notes.lines(key).size())
		if not notes.done(key) and not notes.state.offset.has(key):_remember()
		_thread()
		return
	_back_button()
	if notes.versions.has(key) and not notes.done(key):_mark()
	back.grab_focus()

func _back_button() -> void:
	back = _quiet(feed,Rect2(602,4,151,40),"‹  "+tr("返回目录"))
	back.focus_mode = FOCUS_ALL
	back.pressed.connect(_return)

func _return() -> void:
	var key := opened
	if source=="new":
		show_page("new" if not notes.unread.is_empty() else "inbox")
	else:show_page(source if source!="quest" else "new")
	if entries.has(key):entries[key].grab_focus()

func _mark() -> void:
	notes.mark(opened)
	notes.sync(story)
	read_changed.emit()

func _thread() -> void:
	var id := opened
	_clear("inbox")
	opened = id
	var item: Dictionary = notes.episodes[id]
	_text(feed,12,0,540,36,item.title,"ffda9e",23)
	_text(feed,12,38,716,30,item.source,"90c9c2",16)
	_back_button()
	var rows := notes.lines(id)
	var limit := mini(rows.size(),offset+3)
	var stack := _list(Rect2(8,79,755,278),728)
	for i in limit:_bubble(stack,rows[i])
	_bottom(revision)
	if limit==rows.size() and not notes.responses(id).is_empty() and notes.answer(id)<0:
		var options := notes.responses(id)
		var width := int(744.0/options.size())
		for i in options.size():
			var b := _button(feed,Rect2(10+i*width,370,width-7,48),str(i+1)+"   "+options[i][0])
			b.focus_mode = FOCUS_ALL
			b.pressed.connect(_answer.bind(i))
			replies.append(b)
		replies[0].grab_focus()
	else:
		var last := limit==rows.size()
		advance = _button(feed,Rect2(534,370,216,47),(tr("读完") if not notes.done(id) else tr("返回目录"))+"   ✓" if last else tr("继续")+"   ›")
		advance.focus_mode = FOCUS_ALL
		advance.pressed.connect(_next.bind(limit,last))
		advance.grab_focus()
		_text(feed,14,369,490,46,tr("仅限本机")+"    ·    "+tr("已读") if notes.done(id) else tr("离开后可续读"),"91b8bd",15)

func _bottom(token: int) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if revision==token and is_instance_valid(messages):messages.scroll_vertical = int(messages.get_v_scroll_bar().max_value)

func _next(limit: int,last: bool) -> void:
	if last:
		if not notes.done(opened):_mark()
		_return()
		return
	offset = limit
	_remember()
	_thread()

func _remember() -> void:
	if notes.done(opened):return
	notes.state.offset[opened] = offset
	read_changed.emit()

func _answer(index: int) -> void:
	if notes.answer(opened)>=0 or notes.done(opened):return
	offset = notes.lines(opened).size()
	notes.state.answers[opened] = index
	_remember()
	_thread()

func _bubble(stack: Control, raw: String) -> void:
	var bits := raw.split("|",true,1)
	var mine := bits.size()==2 and bits[0]=="我"
	var line := Control.new()
	stack.add_child(line)
	var spoken := bits.size()==2
	var label := _text(line,0,0,600,0,"","f5efe1" if spoken else "b1c5ca",18)
	var content := str(bits[-1])
	var font := label.get_theme_font("font")
	var w := clampf(font.get_string_size(content,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+34,84,588)
	var h := maxf(46,font.get_multiline_string_size(content,HORIZONTAL_ALIGNMENT_LEFT,w-30,18).y+19)
	var x := 717-w if mine else (106.0 if spoken else 12.0)
	line.custom_minimum_size.y = h
	if spoken:
		var tile := _panel(line,Rect2(x,0,w,h),"224e50" if mine else "223548",0)
		tile.mouse_filter = MOUSE_FILTER_IGNORE
		line.move_child(tile,0)
		if not mine:_text(line,4,0,98,int(h),bits[0],"ffcf91",16)
	label.position = Vector2(x+14 if spoken else x,0)
	label.size = Vector2(w-28,h)
	label.text = content

func _avatar(parent: Control, key: String, x: int, y: int) -> void:
	var role: String = story.edition.directory.get(key,{}).get("role","mint")
	_face(parent,role,x,y,key)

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
	_page_title("《"+tr(task.name)+"》   ·   "+tr(status))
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

func _face(parent: Control, role: String, x: int, y: int, contact: String = "") -> void:
	var crop := Control.new()
	crop.position = Vector2(x,y)
	crop.size = Vector2(52,52)
	crop.clip_contents = true
	crop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(crop)
	# The floor actor compensates for a world-space seat. This portrait is a
	# standing close-up, with the child's higher head offset kept separate.
	if contact not in ["saeki","tao","lin","jiang","han"]:
		var actor := preload("res://counter/story_actor.gd").new(contact)
		crop.add_child(actor)
		var top: int = {"ahe":18,"apprentice_short":2,"apprentice_tall":-4}.get(contact,-2)
		actor.position = Vector2(24,3-2*top)
		actor.track.select("idle")
		actor.set_process(false)
		actor.scale = Vector2(2,2)
		return
	var face := preload("res://counter/person.tscn").instantiate()
	var profile: Dictionary = profiles.get(role,{}).duplicate()
	profile.id = contact
	face.setup(role,profile,Vector2(26,0),true,"portrait" if profile.get("id") in ["lin","jiang","tao","saeki","han"] else "side")
	face.scale = Vector2(2,2) if role=="cook" or face.lin_art or face.jiang_art or face.tao_art or face.owner_art or face.diner_art else Vector2(1.55,1.55)
	if face.owner_art:
		face.position.x += 9 # Centre his forward-leaning head inside the contact crop.
	if face.tao_art:
		face.position.x -= 3 # Leave room for the receiver behind his left ear.
	if face.lin_art or face.jiang_art:
		face.position.x += 5 # Keep the knot or ponytail in the 52 px crop.
	crop.add_child(face)
