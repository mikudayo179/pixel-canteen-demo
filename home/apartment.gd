extends "res://home/home.gd"

const PHOTO := Rect2(45,44,47,44)
var story := GameState.story
var morning := GameState.stage=="daytime"
var outside: Button
var tabs := {}
var heading: Label
var page: Label
var report_nodes := []
const Device = preload("res://home/device.gd")
var device: Device

func _ready() -> void:
	super()
	for i in 3:
		links[["bed","radio","pc"][i]].position.x = [103,403,867][i]
	links.photo = _button(self,Rect2(268,548,122,39),tr("旧照片"))
	links.photo.pressed.connect(_photo)
	move_child(choice,-1)
	room.station = story.radio
	if room.station:
		GameState.sound.change_theme("home")
	if morning:
		var strip := get_node("Header")
		var title := tr("第 %d 天") % GameState.day_number + "    /    " + GameState.time_text()
		strip.get_child(0).text = title + "    /    " + tr("住所") + "      $%d" % GameState.money
		outside = _button(strip,Rect2(680,5,214,35),tr("前往街区"))
		outside.pressed.connect(_leave_home)
		links.bed.disabled = true
	elif _new_message():
		links.pc.text = "• " + (tr("新消息") if story.run.is_empty() else tr("对话记录"))
		links.pc.modulate = Color("81ffcb")
	_update_hint()

func _new_message() -> bool:
	if not story.run.is_empty():
		for id in story.contacts():
			if id not in story.mail_read:return true
		return false
	return GameState.has_seen_story_event("archive_unlocked") and "record" not in story.mail_read

func _leave_home() -> void:
	if not (terminal.visible or choice.visible or leaving) and _save():
		leaving = GameState.visit_apartment(false)==OK

func _update_hint() -> void:
	super()
	if GameState.last_save_error != OK:
		return
	if not story.run.is_empty():
		hint.text = story.objective()+"    /    "+tr("点击右上角前往街区。") if morning else tr("电脑可查看对话记录与委托。点击床睡到明天。")
		return
	if _new_message():
		hint.text = tr("电脑收到一封新消息。打开收件箱，查看旧资料。")
	elif GameState.has_seen_story_event("chapter_complete") and not morning:
		hint.text = tr("第一章完。可保存退出，也可继续日常营业。")
	elif morning:
		hint.text = story.objective() + "   /   " + tr("点击右上角前往街区。")
	elif GameState.day_number==1:
		hint.text = tr("床头挂着一张旧照片。电脑可查看委托与账本。点击床睡到明天。")

func _process(delta: float) -> void:
	super(delta)
	if terminal.visible:return
	if PHOTO.has_point(get_local_mouse_position()/3) or links.photo.is_hovered() or (choice.visible and choice.title.text==tr("旧照片")):
		room.focus = "photo"
		links.photo.modulate = Color.WHITE
	if _new_message():
		links.pc.modulate = Color("81ffcb")

func _unhandled_input(event: InputEvent) -> void:
	if not (terminal.visible or choice.visible or leaving):
		if event is InputEventMouseButton and event.is_action_pressed("point_move") and PHOTO.has_point(event.position/3):
			_photo()
			return
		if morning and event.is_action_pressed("ui_cancel"):
			choice.present(tr("住所"),tr("今天还可以在街区活动。"),{"title":tr("返回主菜单")})
			return
	super(event)

func _photo() -> void:
	if not (terminal.visible or choice.visible or leaving):
		target = "photo"
		moving = false
		cook.move_to(124)

func _arrive() -> void:
	if moving or leaving:
		return
	match target:
		"photo":
			cook.visual.activity = "photo"
			cook.look = -1
			GameState.mark_story_event_seen("old_photo")
			choice.present(tr("旧照片"),tr("老店主站在两个孩子中间。左边那个是小时候的我。相纸右下角已经磨白了。"))
		"radio":
			cook.visual.activity = "inspect"
			cook.look = -1
			story.radio = not story.radio
			room.station = story.radio
			GameState.sound.change_theme("home" if story.radio else "")
			choice.present(tr("旧收音机"),tr("拧过一阵杂音，慢拍的曲子从窗边传来。") if story.radio else tr("音乐停了。"))
		"bed":
			if morning:
				choice.present(tr("床"),tr("今天还可以在街区活动。"))
			elif story.run.is_empty() and _new_message():
				choice.present(tr("新消息"),tr("电脑还有一条未读记录。可以稍后查看。"),
					{"sleep":tr("睡觉"),"check":tr("看电脑")})
			else:
				super()
				return
		"pc":
			cook.visual.activity = "pc"
			cook.look = 1
			terminal.show()
			_show_page("inbox")
			GameState.chime("open")
		_:
			return
	target = ""
	_save()

func _answer(id: String) -> void:
	if id=="check":
		_approach("pc")
	else:
		super(id)

func _build_terminal() -> void:
	if not story.run.is_empty():
		device = preload("res://home/device.gd").new()
		add_child(device)
		terminal = device.build()
		tabs = device.tabs
		device.closed.connect(_close_terminal)
		device.read_changed.connect(_read_note)
		terminal.visibility_changed.connect(_terminal_visibility)
		return
	super()
	terminal.position = Vector2(48,83)
	terminal.size = Vector2(633,430)
	terminal.get_child(0).text = tr("私人终端")
	terminal.get_child(1).position.x = 560
	for node in terminal.get_children().slice(2):
		report_nodes.append(node)
		node.position.y += 55
	var names := {"inbox":tr("消息"),"quest":tr("委托"),"news":tr("街区新闻"),"stock":tr("账本"),"record":tr("旧资料")}
	for id: String in names:
		var button := _button(terminal,Rect2(25+117*tabs.size(),68,112,37),names[id])
		button.pressed.connect(_show_page.bind(id))
		tabs[id] = button
	heading = _label(terminal,Rect2(30,128,573,54),21,"ffce84")
	page = _label(terminal,Rect2(30,191,573,215),18,"d1e7e0")
	page.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	page.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_theme_constant_override("line_spacing",6)

func _terminal_visibility() -> void:
	var on := terminal.visible
	for node in links.values():node.visible = not on
	$Header.visible = not on
	hint.visible = not on
	if on:
		device.close.grab_focus()
	elif is_visible_in_tree():
		links.pc.focus_mode = Control.FOCUS_ALL
		links.pc.grab_focus()
		_update_hint()

func _read_note() -> void:
	links.pc.text = tr("电脑") if not _new_message() else "• " + tr("对话记录")
	_save()

func _show_page(id: String) -> void:
	if device!=null:
		device.show_page(id)
		return
	for key: String in tabs:
		tabs[key].modulate = Color.WHITE if key==id else Color("ae9c97")
	for node in report_nodes:
		node.visible = id=="stock"
	heading.visible = id!="stock"
	page.visible = id!="stock"
	var unlocked := GameState.has_seen_story_event("archive_unlocked")
	match id:
		"inbox":
			if unlocked:
				heading.text = tr("新消息   /   旧同事") if "access" not in story.mail_read else tr("旧同事")
				page.text = tr("链接发你了。打开「旧资料」，看看你那边还能读到什么。")
				story.read_mail("access")
			else:
				heading.text = tr("老店主")
				page.text = tr("钥匙收好。要补货就去街区北边，市场在楼梯下面。账本我也放在这台电脑里了。")
				story.read_mail("keys")
		"quest":
			heading.text = tr(story.book.quest.name)
			page.text = story.objective() + "\n\n" + tr("义体医生   /   信任 %d") % story.trust
			if story.rewarded:
				page.text += "\n" + tr("委托报酬已到账   +$%d") % int(story.book.quest.cash)
			if story.accepted_day>0:
				page.text += "\n" + tr("接下委托    第 %d 天") % story.accepted_day
			if story.delivered_day>0:
				page.text += "\n" + tr("诊所签收    第 %d 天") % story.delivered_day
		"news":
			heading.text = tr("下层通告   /   中层换乘站")
			page.text = tr("旧街区换乘站暂停通行。地下市场照常营业，请从北侧楼梯进出。")
		"stock":
			mail.text = tr("第 %d 天") % GameState.day_number + "    /    " + tr("上菜 %d 份     收入 $%d     其中小费 $%d") % [GameState.completed_order_count,GameState.daily_income,GameState.daily_tips]
			receipt.text = tr("进货 $%d     营业净额 $%d") % [GameState.daily_cost,GameState.daily_income-GameState.daily_cost]
		"record":
			if unlocked:
				heading.text = tr("《异常身份事件——调查记录》")
				page.text = tr("只读    /    仅能访问标题。") + "\n\n" + tr("第一章完。可保存退出，也可继续日常营业。")
				story.read_mail("record")
				GameState.mark_story_event_seen("chapter_complete")
				links.pc.text = tr("电脑")
			else:
				heading.text = tr("旧资料")
				page.text = tr("目录已锁定。")
	tabs.record.text = ("• " if _new_message() else "") + tr("旧资料")
	_save()

func _save() -> bool:
	GameState.home_x = cook.position.x
	var saved := GameState.save_checkpoint(GameState.stage)==OK
	_update_hint()
	if device!=null and terminal.visible:device.refresh_status()
	return saved
