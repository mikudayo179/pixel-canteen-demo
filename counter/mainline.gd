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
# Display only. Conditional filtering, staging and saves all use the original text.
static var english: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/story/mainline_en.json"))

func _local(original: String) -> String:
	if GameState.language!="en":return original
	return english.get(flow.state.id,{}).get(original,original)

var preview := false
var closing := false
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
		flow.open(story.run.mainline,story.run.flags,story.run.has("mail"))
		if (closing or story.paced()) and not GameState.has_seen_story_event("serial_met"):
			GameState.mark_story_event_seen("serial_met")
			story.run.erase("skipped_meeting")
			_save.call_deferred()
	_setup_stage()
	_build_ui()
	_show_scene()

func _setup_stage() -> void:
	$Stage/ChapterCast.screen_moved.connect($Stage/View.office.move_screen)
	var cast: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/story/counter.json")).cast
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

@onready var reading := preload("res://counter/reader.gd").new()
var slate: Panel
var arrival: Tween
var last_place := ""
var last_id := ""
var badge: Panel

func _build_ui() -> void:
	ui.add_child(reading)
	reading.advance.connect(_forward)
	words = reading.words
	speaker = reading.byline
	forward = reading.next
	previous = ui._quiet(reading.band,Rect2(24,111,72,34),tr("‹  回看"),tr("上一句或退回上一步   ←"))
	previous.pressed.connect(_previous)
	# Only place and finished state are audience-facing. Internal chapter and
	# scene titles stay in the book for continuity checks and editor tools.
	slate = ui._panel(reading,Rect2(36,19,316,38),"0e1b2aeb",0)
	slate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui._panel(slate,Rect2(0,0,3,38),"77c9b9",0).mouse_filter = Control.MOUSE_FILTER_IGNORE
	place = ui._label(slate,Rect2(17,0,300,38),17,"c4e8dc")
	street = ui._button(reading,Rect2(914,16,92,32),tr("回街区"))
	street.visible = not preview and not closing
	street.tooltip_text = tr("回到第 %d 天  %s，保留故事进度") % [GameState.day_number,GameState.time_text()]
	street.pressed.connect(_street)
	title = ui._button(reading,Rect2(1014,16,108,32),tr("退出试演") if preview else tr("存档退出"))
	title.tooltip_text = title.text+"   Esc"
	title.pressed.connect(_title)
	for b in [title,street]:
		b.add_theme_font_size_override("font_size",15)
		b.add_theme_stylebox_override("normal",ui._style("101b29ce","49606b",1))
	if preview:
		var sample: Panel = ui._panel(reading,Rect2(918,16,96,32),"101b29dc",0)
		ui._label(sample,Rect2(13,0,80,32),15,"eac687").text = tr("试演免存")
	hint = ui._label(reading.band,Rect2(102,110,544,35),15,"a9ced0")
	badge = ui._panel(reading,Rect2(56,430,284,38),"101b2af5",0)
	progress = ui._label(badge,Rect2(22,0,260,38),18,"ffce8e")
	for i in 3:
		var b: Button = ui._button(reading,Rect2(),"")
		b.pressed.connect(_select.bind(i))
		buttons.append(b)
	work = ui._panel(reading,Rect2(808,92,296,202),"101e2df5")
	instruction = ui._label(work,Rect2(15,6,265,40),18,"93ddce")
	for i in 3:
		var object: Button = ui._button(work,Rect2(15,49+48*i,266,41),"")
		object.pressed.connect(_inspect.bind(i))
		objects.append(object)
	error = ui._label(ui,Rect2(35,69,770,35),20,"fff1cf")
	error.add_theme_constant_override("outline_size",7)
	error.add_theme_color_override("font_outline_color",Color("40181c"))

func _stamp() -> void:
	var id: String = flow.state.id
	# A few storage labels describe outcomes or props for the director.
	# Only a neutral place/time is needed by the reader.
	if place.text==flow.page.place:
		place.text = SHORT_PLACES.get(id,place.text)
	place.text = _local(place.text)
	if place.text==last_place and id==last_id:return
	var camera := id==last_id
	var incoming := last_id.is_empty()
	last_id = id
	last_place = place.text
	if arrival:arrival.kill()
	slate.hide()
	if not camera and not incoming and not id in TIME_CUTS:return
	# Camera labels still carry operational distinctions (outside vs inside).
	slate.size.x = place.get_theme_font("font").get_string_size(place.text,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+36
	place.size.x = slate.size.x-34
	slate.modulate.a = 1
	slate.show()
	arrival = create_tween()
	arrival.tween_interval(2.5)
	arrival.tween_property(slate,"modulate:a",0,0.45)
	arrival.tween_callback(slate.hide)

const SHORT_PLACES := {
	"home":"通话后　·　住所","partner":"当天傍晚　·　佐伯食堂",
	"report":"当年　·　公司","ribs":"隔天　·　佐伯食堂",
	"tape":"现在　·　住所","sign":"次周　·　公司",
	"flat":"当年　·　旧港","page":"现在　·　食堂门口",
	"talk":"月底　·　佐伯食堂","close":"佐伯食堂"
}

const TIME_CUTS := [
	"noodles","reader","outside","boxes","eleven","home","dream","seven","partner","report",
	"six","reply","father","lend","football","uniform","ribs","projector","together","record",
	"fish","tape","sign","dumpling","delivery","roof","flat","mei","shoes","ladder","page",
	"qiu","noodle","cart","sunday","refuse","sit","kitchen","meal","agent","depot","expand",
	"thursday","cinema","bridge","after_a","after_b","talk","after_c","shoe","sell","rent","close"
]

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
	place.text = _arrival_label(flow.state.id)
	if closing and flow.state.id=="boxes":
		place.text = "晚饭时　·　佐伯食堂"
	elif closing and flow.state.id in ["noodles","wrist"]:
		place.text = "回想周三上午　·　佐伯食堂"
	elif flow.state.id=="noodles" and not preview and GameState.day_number==int(story.tuesday.quest.day):
		var arrival: int = story.run.get("arrival",GameState.minute)
		place.text = _local("到店  %02d:%02d　·　佐伯食堂") % [arrival / 60,arrival % 60]
	var shot: String = page.shot
	if flow.state.id == "reader" and flow.matches("consult_owner"):
		shot = "awning"
	# Keep a single bed from the plate through the shared meal, on both branches.
	var reunion: bool = flow.state.id in ["dumpling","wait","name","ten"]
	GameState.sound.change_theme(_scene_music(shot),0.4 if reunion else 1.0,0.45 if shot=="home" else 1.0)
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
	progress.text = ""
	hint.text = ""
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
	work.visible = flow.inspecting()
	if work.visible:
		_show_objects()
	elif _interlude():
		if closing:
			captions.append(tr("关灯回家　·　下次收店接着讲"))
		else:
			var onward := _local(flow.page.break_after)
			if not preview:
				onward = tr("先看") + "  ·  " + onward
			captions = [onward,tr("回街区备货　·　%s　·　保留进度") % GameState.time_text()]
	elif flow.at_last_line() and flow.page.has("end"):
		var ending: String = flow.page.end
		progress.text = tr("本段暂歇") if ending=="暂歇" else tr("终   /   ") + ending
		captions = [tr("回到周日，重新谈"),tr("回主菜单") if preview else tr("返回经营存档　·　第 %d 天") % GameState.day_number]
		if closing:
			if ending=="暂歇":
				captions[1] = tr("关灯回家，下回从周日重谈")
			else:
				captions = [tr("关灯回家")]
	elif flow.at_last_line() and not flow.actions.is_empty():
		for action in flow.actions:
			captions.append(_local(action.text))
	previous.visible = (captions.is_empty() or _interlude()) and (flow.state.line > 0 or not flow.state.seen.is_empty())
	forward.visible = captions.is_empty()
	forward.text = "▼"
	hint.visible = work.visible
	badge.visible = not progress.text.is_empty()
	for i in 3:
		var b := buttons[i]
		b.visible = i < captions.size()
		if b.visible:
			ui._option(b,i,captions[i])
			b.position = Vector2(56 if flow.state.id in ["father_msg","cargo","short"] else 614,468-(captions.size()-i)*56)
			b.size = Vector2(482,49)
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
	_stamp()
	var category := "item" if detail else ("thought" if who.is_empty() and flow.state.line in flow.thoughts else "line")
	var location := place.text if flow.state.id in TIME_CUTS else ""
	if detail:
		who = _local(who)
		text = _local(text)
	else:
		var line := _local(flow.lines[flow.state.line])
		who = line.get_slice("|",0) if line.contains("|") else ""
		text = line.get_slice("|",1) if not who.is_empty() else line
	reading.line(who,text,category,location,work.visible or not captions.is_empty())
	if detail:speaker.add_theme_color_override("font_color",Color("9addcc"))
	else:speaker.add_theme_color_override("font_color",Color("ffce88"))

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
	# Keep the cart and the two passengers by the rear door clear of the panel.
	work.position = Vector2(836,91) if page.shot=="roof" or flow.state.id=="heads" else Vector2(808,92)
	var index := flow.pending_item()
	var packing: bool = page.get("packing",false)
	item_order.assign([1,2,0] if packing else [0,1])
	work.size.y = 59+48*item_order.size()
	instruction.text = tr("第 %d 盒   /   %s") % [index+1,page.items[index]["for"]] if packing else tr("查看物件")
	for i in objects.size():
		var b := objects[i]
		b.visible = i < item_order.size()
		if not b.visible:
			continue
		var id := item_order[i]
		b.text = "%d   %s" % [i+1,_local(page.items[id].name)]
		b.disabled = id in flow.state.seen or (not packing and not page.get("free_order",false) and index!=id)
		b.modulate = Color("837e84") if b.disabled else Color.WHITE
	hint.text = tr("按客人口味装盒   ·   ▼ 重听要求") if packing else tr("点选物件或按数字键查看")

func _inspect(slot: int) -> void:
	if leaving or not work.visible or slot >= item_order.size() or objects[slot].disabled:
		return
	if not flow.inspect(item_order[slot]):
		reading.line("","高个的要脆的，魏师傅那份浇汁，老搭档要了个空碟。","thought","",true)
		return
	_render()
	_save()

func _save() -> bool:
	if preview:
		return true
	if story.notebook.mail.enabled():
		if flow.state.id in ["call","own"] and flow.at_last_line() and flow.with_mail:
			story.run.mail.mei = true
		if flow.state.id in ["confide","father","father_msg","invite","safe"]:story.run.mail.son = true
		if flow.state.id=="sunday":story.notebook.mail.negotiation()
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
	reading.set_auto(false)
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
			reading.line("","高个的要脆的，魏师傅那份浇汁，老搭档要了个空碟，叫我多舀一点汁。","thought","",true)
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
	else:
		var chosen := _local(flow.actions[index].text)
		if not flow.next(index):return
		GameState.remember_line("",chosen,"choice")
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
	if leaving or reading.modal!=null or reading.concealed:return
	var viewport := get_viewport()
	if event.is_action_pressed("ui_cancel"):
		_title()
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_right"):
		reading.step()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_UP,KEY_DOWN] and buttons[0].visible:
		var options := buttons.filter(func(item):return item.visible)
		var current := options.find(viewport.gui_get_focus_owner())
		current = 0 if current<0 else wrapi(current+(1 if event.keycode==KEY_DOWN else -1),0,options.size())
		options[current].grab_focus()
	elif event.is_action_pressed("ui_left"):
		_previous()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_1,KEY_2,KEY_3]:
		if work.visible:
			_inspect(event.keycode - KEY_1)
		else:
			_select(event.keycode - KEY_1)
	elif event is InputEventMouseButton and event.is_action_pressed("point_move"):
		reading.step()
	else:
		return
	viewport.set_input_as_handled()
