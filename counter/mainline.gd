extends Node2D

# The title preview has its own in-memory cursor. In particular, it must never
# reuse GameState.story from a shift that just returned to the main menu.
const Story = preload("res://restaurant/mainline.gd")
@onready var ui := $HUD
@onready var bar := $Stage/Bar
@onready var home := $Stage/Home
@onready var entrance := $Stage/Entrance
var map_actors := {}
var indoor := false
var story := GameState.story
var flow := Story.new()
var preview := false
var closing := false
var chapter: Label
var heading: Label
var place: Label
var speaker: Label
var words: Label
var progress: Label
var hint: Label
var error: Label
var street: Button
var title: Button
var previous: Button
var forward: Button
var buttons: Array[Button] = []
var leaving := false
var work: Panel
var instruction: Label
var objects: Array[Button] = []
var item_order: Array[int] = []

func _ready() -> void:
	# The R186 adaptation is authored in Chinese. An English shell should not
	# partially translate individual speaker names or one-word replies.
	ui.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	preview = not GameState.saving_enabled
	if preview:
		flow.open({},{"drawer":true})
	else:
		if not story.in_mainline():
			GameState.enter_stage.call_deferred()
			return
		if not story.run.get("mainline") is Dictionary:
			story.run.mainline = {}
		closing = story.closing_story()
		flow.open(story.run.mainline,story.run.flags)
		if (closing or story.paced()) and not GameState.has_seen_story_event("serial_met"):
			GameState.mark_story_event_seen("serial_met")
			story.run.erase("skipped_meeting")
			_save.call_deferred()
	_setup_stage()
	_build_ui()
	_show_scene()

func _setup_stage() -> void:
	$Stage/ChapterCast.screen_moved.connect($Stage/View.office.move_screen)
	var cast: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://restaurant/counter.json")).cast
	cast.violet.id = story.tuesday.quest.contact
	cast.owner.id = "saeki"
	bar.get_node("Cook").setup("cook",cast.cook,Vector2(200,56))
	bar.get_node("Cook").look = -1
	bar.get_node("Lin").setup("violet",cast.violet,Vector2(165,88),true,"visit")
	bar.get_node("Lin").standing = true
	bar.get_node("Lin").look = 1
	# In the guest aisle use the uncropped sprite. The staff view stops at y=109.
	bar.get_node("Owner").setup("owner",cast.owner,Vector2(248,87),true,"portrait")
	bar.get_node("Owner").look = -1
	home.get_node("Resident").setup("cook",cast.cook,Vector2(215,90),false,"home")
	home.get_node("Resident").look = 1

func _build_ui() -> void:
	var top: Panel = ui._panel(ui,Rect2(0,0,1152,62),"151628f9",0)
	ui._panel(top,Rect2(0,60,1152,2),"b37753",0)
	chapter = ui._label(top,Rect2(30,0,228,60),19,"f0b26f")
	heading = ui._label(top,Rect2(262,0,296,60),23,"ffeaca")
	place = ui._label(top,Rect2(540,0,362,60),16,"abdad3")
	place.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	street = ui._button(top,Rect2(918,11,96,38),"回街区")
	street.visible = not preview and not closing
	street.tooltip_text = "继续第 %d 天  %s 的经营，保留当前故事进度" % [GameState.day_number,GameState.time_text()]
	street.pressed.connect(_street)
	title = ui._button(top,Rect2(1021,11,110,38),"退出试演" if preview else "存档退出")
	title.pressed.connect(_title)
	if preview:
		ui._label(top,Rect2(922,0,92,60),16,"edb497").text = "试演免存"

	var text_box: Panel = ui._panel(ui,Rect2(34,406,1084,222),"161626fa")
	text_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui._panel(text_box,Rect2(2,2,6,218),"b87850",0)
	speaker = ui._label(text_box,Rect2(38,12,570,42),23,"ffc887")
	progress = ui._label(text_box,Rect2(800,12,240,42),17,"b6a2a0")
	progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	words = ui._label(text_box,Rect2(38,54,1008,86),23,"fff1da")
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	words.add_theme_constant_override("line_spacing",6)
	previous = ui._button(text_box,Rect2(38,154,104,47),"上一句")
	previous.pressed.connect(_previous)
	hint = ui._label(text_box,Rect2(165,154,655,47),16,"baa9a5")
	forward = ui._button(text_box,Rect2(823,151,218,53),"继续   [E]")
	forward.pressed.connect(_forward)
	for i in 3:
		var b: Button = ui._button(text_box,Rect2(),"")
		b.add_theme_font_size_override("font_size",18)
		b.pressed.connect(_select.bind(i))
		buttons.append(b)
	work = ui._panel(ui,Rect2(836,91,279,202),"161827f7")
	instruction = ui._label(work,Rect2(15,6,249,40),18,"93ddce")
	for i in 3:
		var object: Button = ui._button(work,Rect2(15,49+48*i,249,41),"")
		object.pressed.connect(_inspect.bind(i))
		objects.append(object)
	error = ui._label(ui,Rect2(35,69,770,35),20,"fff1cf")
	error.add_theme_constant_override("outline_size",7)
	error.add_theme_color_override("font_outline_color",Color("40181c"))

func _scene_music(shot: String) -> String:
	if flow.page.has("end") and flow.page.end != "暂歇":
		return "campus"
	match flow.state.id:
		"dream", "seven", "report", "flat", "shoes":
			return "memory"
		"wrist", "reader", "outside", "giveback":
			return "case"
	match shot:
		"office", "depot": return "case"
		"roof": return "roof"
		"home": return "home" if preview or story.radio else ""
		"port", "east", "cinema": return "day"
	return "night"

func _show_scene(advancing := false) -> void:
	var page := flow.page
	var number := int(page.chapter)
	chapter.text = "第%s章   /   %s" % ["一二三四五"[number-1],Story.CHAPTERS[number-1]]
	heading.text = page.title
	place.text = _arrival_label(flow.state.id)
	if closing and flow.state.id=="boxes":
		place.text = "晚饭时　·　佐伯食堂"
	elif closing and flow.state.id in ["noodles","wrist"]:
		place.text = "回想周三上午　·　佐伯食堂"
	elif flow.state.id=="noodles" and not preview and GameState.day_number==int(story.tuesday.quest.day):
		var arrival: int = story.run.get("arrival",GameState.minute)
		place.text = "到店  %02d:%02d　·　佐伯食堂" % [arrival / 60,arrival % 60]
		if arrival>650:heading.text = "等久了"
	var shot: String = page.shot
	if flow.state.id == "reader" and flow.matches("consult_owner"):
		shot = "awning"
	GameState.sound.change_theme(_scene_music(shot))
	indoor = shot in ["lin","owner","bar","day","dark"]
	bar.visible = indoor
	bar.get_node("Counter").daytime_visit = shot in ["day","lin"]
	bar.get_node("Lin").visible = shot == "lin"
	bar.get_node("Owner").visible = shot == "owner"
	bar.get_node("Cook").look = 1 if shot=="owner" else -1
	bar.modulate = Color("d4e0f8") if shot == "dark" else Color.WHITE
	home.visible = shot == "home"
	$Stage/View.visible = not bar.visible and not home.visible
	$Stage/View.show_view(flow.state.id if flow.state.id in ["flat","shoes"] else shot)
	var prop := $Stage/Prop
	prop.position = Vector2(245,111) if bar.visible else Vector2(279,121)
	if shot == "owner":
		prop.position.x = 156
	_render(advancing)

# At a real change of day or a finished exchange, ordinary clicks stop.
# Leaving keeps the exact last line and inspection, so J can resume without
# spending an item or accepting a decision on behalf of the player.
func _interlude() -> bool:
	if closing:return flow.service_pause()
	return not preview and story.paced() and flow.page.has("break_after") and flow.at_last_line() and not flow.inspecting()

# A shared background can contain different rooms. Keep the first frame
# and the preceding hint in agreement without moving the story cursor.
func _arrival_label(id: String) -> String:
	match id:
		"reader":
			if flow.matches("consult_owner"):return "侧门雨棚　·　旧终端"
		"outside":return "食堂侧门　·　檐外"
		"shoes":return "当年　·　旧站北口"
		"thursday":
			if not flow.matches("movie"):return "周四下午　·　佐伯食堂"
	return flow.book[id].place

func _render(advancing := false) -> void:
	var text := flow.lines[flow.state.line]
	var who := text.get_slice("|",0) if text.contains("|") else ""
	var detail: bool = flow.at_last_line() and not flow.state.seen.is_empty()
	if detail:
		var item: Dictionary = flow.page.items[flow.state.seen.back()]
		who = item.name
		text = item.detail
	elif not who.is_empty():
		text = text.get_slice("|",1)
	speaker.text = flow.page.title if who.is_empty() else who
	speaker.add_theme_color_override("font_color",Color("96d8cf" if who.is_empty() or detail else "ffc887"))
	words.text = text
	progress.text = "%02d    /    %02d" % [flow.state.line+1,flow.lines.size()]
	bar.get_node("Cook").speaking = who == "陆闻"
	bar.get_node("Lin").speaking = who == "林澄"
	if flow.state.id=="giveback":
		bar.get_node("Lin").visible = not flow.at_last_line()
		if flow.at_last_line():
			place.text = "周三午后　·　佐伯食堂"
		else:
			place.text = "回想周三上午　·　佐伯食堂" if closing else flow.page.place
	bar.get_node("Owner").speaking = who == "修一"
	home.get_node("Resident").speaking = who == "陆闻"
	var captions: Array[String] = []
	hint.text = "点击画面或按 E 继续　·　Esc 退出试演" if preview else "点击画面或按 E 继续　·　Esc 保存并退出"
	if not preview and not closing and flow.state.id=="noodles" and flow.state.line==0:
		hint.text = "按 E 继续　·　主线期间经营暂停，回街区后从 %s 接着玩" % GameState.time_text()
	work.visible = flow.inspecting()
	if work.visible:
		_show_objects()
	elif _interlude():
		if closing:
			captions.append("关灯回家　·　下次收店接着讲")
		else:
			captions = [flow.page.break_after,"回街区备货　·　%s　·　保留进度" % GameState.time_text()]
	elif flow.at_last_line() and flow.page.has("end"):
		var ending: String = flow.page.end
		progress.text = "本段暂歇" if ending=="暂歇" else "终   /   " + ending
		captions = ["回到周日，重新谈","回主菜单" if preview else "返回经营存档　·　第 %d 天" % GameState.day_number]
		if closing:
			if ending=="暂歇":
				captions[1] = "关灯回家，下回从周日重谈"
			else:
				captions = ["关灯回家"]
	elif flow.at_last_line() and not flow.actions.is_empty():
		for action in flow.actions:
			captions.append(action.text)
	else:
		forward.text = "继续   [E]"
		var target := flow.automatic_target()
		if not target.is_empty():
			var next: Dictionary = flow.book[target]
			if next.shot!=flow.page.shot or target in ["dream","ladder","bridge","after_a","after_b","payment"]:
				forward.text = "下一幕   [E]"
				hint.text = "接下来　" + _arrival_label(target)
	previous.visible = (captions.is_empty() or _interlude()) and (flow.state.line > 0 or not flow.state.seen.is_empty())
	forward.visible = captions.is_empty()
	hint.visible = captions.is_empty()
	for i in 3:
		var b := buttons[i]
		b.visible = i < captions.size()
		if b.visible:
			var margin := 124 if previous.visible else 0
			var span := (1016.0-margin)/captions.size()
			b.position = Vector2(38+margin+span*i,151)
			b.size = Vector2(span-12,53)
			b.text = "%d   %s" % [i+1,captions[i]]
	entrance.present(flow)
	if flow.state.id=="outside":
		place.text = _arrival_label("outside") if entrance.camera=="side" else flow.page.place
	if flow.state.id=="terms":
		place.text = "佐伯食堂　·　吧台" if entrance.camera=="bar" else flow.page.place
	$Stage/Prop.rotation = 0
	bar.visible = indoor and entrance.camera in ["","bar"]
	var upstairs = $Stage/Bar/Upstairs
	upstairs.visible = bar.visible and flow.state.id=="projector" and flow.matches("lent")
	if upstairs.visible:
		upstairs.present(mini(flow.state.line,2),true)
	if entrance.visible:
		entrance.props(flow,$Stage/Prop)
	elif home.visible:
		$Stage/Prop.present("",0)
		home.present(flow,advancing)
	elif flow.page.shot=="office":
		$Stage/Prop.present("",0)
		$Stage/View.office.present(flow)
	elif flow.page.shot=="depot":
		$Stage/Prop.present("",0)
		$Stage/View.depot.present(flow,advancing)
		if flow.state.id=="after_c":
			match $Stage/View.depot.study:
				"pages":place.text = "第七天　·　旧港货栈"
				"results":place.text = "后来　·　旧港货栈"
				_:place.text = flow.page.place
	elif flow.page.shot=="roof":
		$Stage/Prop.present("",0)
		$Stage/View.roof.present(flow)
	else:
		$Stage/Prop.present(flow.page.get("prop",""),flow.state.seen.size() if flow.at_last_line() else 0)
	_stage_map_actors(advancing)
	$Stage/ChapterCast.show_line(flow,$Stage/Prop,detail,advancing)
	$Stage/StoryCast.show_line(flow,$Stage/Prop,detail,advancing)
	$Stage/Dining.present(self,flow,$Stage/StoryCast,$Stage/ChapterCast,$Stage/Prop)
	if flow.state.id=="shoes":
		$Stage/Prop.present("",0)
		$Stage/View.station.present($Stage/StoryCast.direction(flow),advancing,$Stage/StoryCast.actors.get("mei"))
		place.text = "傍晚　·　退鞋口" if $Stage/View.station.dusk else _arrival_label("shoes")
	if flow.state.id in ["flat","ladder"]:
		var row: Dictionary = $Stage/StoryCast.direction(flow)
		var beat: String = row.get("hall","")
		$Stage/Prop.present("",0)
		place.text = flow.page.place
		if flow.state.id=="flat":$Stage/View.flat.present(row,advancing)
		if beat.is_empty():
			$Stage/View.show_view("flat" if flow.state.id=="flat" else "port")
		else:
			$Stage/View.show_view("hall")
			$Stage/View.hall.present(beat,advancing,$Stage/StoryCast.actors.get("minato"))
			if flow.state.id=="flat":place.text = "当年　·　办事厅"
			elif beat in ["alone","scroll","buy"]:place.text = "当晚　·　办事厅"
	if flow.page.shot=="cinema":
		$Stage/Prop.present("",0)
		$Stage/View.cinema.present(flow,advancing,$Stage/StoryCast)
		if flow.state.id=="cinema":
			match $Stage/View.cinema.shot:
				"landing":place.text = "周四　·　影院滑道"
				"dark","lit":place.text = "周四　·　影厅"
				"aisle":place.text = "散场　·　影厅过道"
				_:place.text = flow.page.place
	if flow.page.shot=="east":
		$Stage/Prop.present("",0)
		$Stage/View.east.present(flow,advancing,get_node_or_null("Stage/StoryCast"))

# Use the same identity and speaker state as the bar. Keep the original nodes
# in their seats so a cut back to the interior restores its exact draw order.
func _place(source, before: Node2D, at: Vector2, facing: int, size := 1.0) -> void:
	var actor = map_actors.get(source.name)
	var room := before.get_parent()
	if actor == null:
		actor = preload("res://counter/person.tscn").instantiate()
		var outfit := "home" if source==$Stage/Home/Resident else "side"
		actor.setup(source.role,source.profile,at,source.guest,"portrait" if source.owner_art else outfit)
		actor.standing = true
		map_actors[source.name] = actor
		room.add_child(actor)
	elif actor.get_parent()!=room:
		actor.reparent(room,false)
	if actor.get_index()>before.get_index():
		room.move_child(actor,before.get_index())
	actor.position = at
	actor.pose = actor.Pose.IDLE
	actor.scale = Vector2.ONE*size
	actor.look = facing
	actor.speaking = source.speaking
	actor.set_process(true)
	actor.show()

func _stage_map_actors(advancing := false) -> void:
	# Rebuild from the current camera even on Previous and checkpoint resume.
	for actor in map_actors.values():
		actor.hide()
		actor.set_process(false)
	if bar.visible:return
	var cook = $Stage/Bar/Cook
	var lin = $Stage/Bar/Lin
	if flow.page.shot=="office":
		_place($Stage/Home/Resident,$Stage/View/Office/Desk,Vector2(256,47),-1)
		map_actors.Resident.visual.office_visit(flow.state.id)
		return
	if flow.page.shot=="depot":
		if $Stage/View.depot.wide:
			_place(cook,$Stage/View/Depot/Table,Vector2(215,46),1)
		return
	if flow.page.shot=="roof":
		var cart := $Stage/View/Roof/Cart
		match flow.state.id:
			"roof": _place(cook,cart,Vector2(111,48),-1)
			"expand": _place(cook,cart,Vector2(94,48),1)
			"cargo": _place(cook,cart,Vector2(259,48),1)
			"cart","short","ask","refund","lost": _place(cook,cart,Vector2(324,48),-1)
		return
	var front := $Stage/Entrance/Furniture
	match entrance.camera:
		"side":
			if entrance.page=="reader":
				_place(lin,front,Vector2(132,51),1)
				_place(cook,front,Vector2(204,51),-1)
			elif entrance.page=="outside":
				_place(lin,front,Vector2(274,51),1)
		"front":
			if entrance.angle:
				_place($Stage/Bar/Owner,$Stage/Entrance/Door,Vector2(282,62),-1,2.0/3.0)
			elif entrance.page=="outside":
				_place(lin,front,Vector2(151,50),1)
				_place(cook,front,Vector2(198,50),-1)
			elif entrance.page in entrance.FRONT:
				var x := 147 if entrance.page in ["delivery","own"] else 196
				_place(cook,front,Vector2(x,50),-1 if entrance.page in ["call","terms"] else 1)
		"seat":
			if entrance.second:
				_place(cook,front,Vector2(54,58),1)
				if advancing and entrance.line==5:
					map_actors.Cook.position.x = -20
					map_actors.Cook.move_to(54)

# Entries can be compared in either order. The chip must be level before
# re-reading it. Packing food uses the same saved cursor and no shop stock.
func _show_objects() -> void:
	var page := flow.page
	var index := flow.pending_item()
	var packing: bool = page.get("packing",false)
	item_order.assign([1,2,0] if packing else [0,1])
	work.size.y = 59+48*item_order.size()
	instruction.text = "第 %d 盒   /   %s" % [index+1,page.items[index]["for"]] if packing else "查看   /   " + page.title
	for i in objects.size():
		var b := objects[i]
		b.visible = i < item_order.size()
		if not b.visible:
			continue
		var id := item_order[i]
		b.text = "%d   %s" % [i+1,page.items[id].name]
		b.disabled = id in flow.state.seen or (not packing and not page.get("free_order",false) and index!=id)
		b.modulate = Color("837e84") if b.disabled else Color.WHITE
	if packing:
		hint.text = "按客人的口味装三盒排骨　·　点击右侧或按 1 / 2 / 3"
		forward.text = "再听一遍   [E]"
	else:
		hint.text = "点击右侧或按数字键　·　已查看  %d / %d" % [flow.state.seen.size(),page.items.size()]
		forward.text = page.items[index].name + "   [E]"

func _inspect(slot: int) -> void:
	if leaving or not work.visible or slot >= item_order.size() or objects[slot].disabled:
		return
	if not flow.inspect(item_order[slot]):
		speaker.text = "再想想"
		words.text = "高个的要脆的，魏师傅那份浇汁，老搭档要了个空碟。"
		return
	_render()
	_save()

func _save() -> bool:
	if preview:
		return true
	# Only completed scenes can change the optional remarks at the counter.
	if _interlude():
		story.run.counter_note = flow.page.get("counter_note","")
	elif flow.page.has("end"):
		story.run.erase("counter_note")
	if flow.state.id in ["outside","giveback"] and flow.at_last_line():
		flow.state.serial = "reported" if flow.matches("read") else "returned"
	if flow.at_last_line() and flow.page.has("end") and flow.page.end!="暂歇":
		story.run.cleared_ending = flow.page.end
	if GameState.save_checkpoint(GameState.stage) == OK:
		error.text = ""
		return true
	error.text = tr("暂时无法存档，请检查磁盘。")
	return false

func _previous() -> void:
	if leaving or not previous.visible:
		return
	if flow.at_last_line() and not flow.state.seen.is_empty():
		flow.state.seen.pop_back()
	else:
		flow.state.line -= 1
	_render()

func _forward() -> void:
	if leaving or not forward.visible:
		return
	if flow.inspecting():
		if flow.page.get("packing",false):
			speaker.text = "三份排骨"
			words.text = "高个的要脆的，魏师傅那份浇汁，老搭档要了个空碟，叫我多舀一点汁。"
		else:
			_inspect(item_order.find(flow.pending_item()))
	elif flow.at_last_line():
		if flow.next():
			_show_scene(flow.page.shot=="cinema" or flow.state.id=="ladder")
			_save()
	elif flow.next():
		_render(true)
		if _interlude() or (flow.at_last_line() and flow.page.has("end")):_save()

func _select(index: int) -> void:
	if leaving or not buttons[index].visible:
		return
	var defer_retry: bool = index==1 and flow.page.get("end","")=="暂歇"
	if closing and (_interlude() or defer_retry or (flow.at_last_line() and flow.page.has("end") and flow.page.end!="暂歇")):
		if defer_retry:
			flow.revisit_sunday()
		if _save():
			leaving = GameState.go_home()==OK
			if not leaving:
				error.text = tr("暂时无法存档，请检查磁盘。")
		return
	if _interlude():
		if index==1:
			_street()
			return
		if not flow.next():return
	elif flow.page.has("end"):
		if index == 1:
			if preview:
				_title()
			else:
				_street()
			return
		flow.revisit_sunday()
	elif not flow.next(index):
		return
	# Only a fresh decision starts the handoff. Loading the same page restores its end pose.
	_show_scene(flow.state.id in ["sell","stop"])
	_save()

func _street() -> void:
	if leaving or preview or closing:
		return
	leaving = story.toggle_mainline(false) == OK
	if not leaving:
		error.text = tr("暂时无法存档，请检查磁盘。")

func _title() -> void:
	if not leaving and _save():
		leaving = get_tree().change_scene_to_file("res://main_menu.tscn") == OK

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready() and not leaving:
		_save()

func _unhandled_input(event: InputEvent) -> void:
	if leaving:
		return
	var viewport := get_viewport()
	if event.is_action_pressed("ui_cancel"):
		_title()
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_right"):
		_forward()
	elif event.is_action_pressed("ui_left"):
		_previous()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_1,KEY_2,KEY_3]:
		if work.visible:
			_inspect(event.keycode - KEY_1)
		else:
			_select(event.keycode - KEY_1)
	elif event is InputEventMouseButton and event.is_action_pressed("point_move"):
		_forward()
	else:
		return
	viewport.set_input_as_handled()
