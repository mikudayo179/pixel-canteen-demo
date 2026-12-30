extends "res://counter/panel_ui.gd"

# Each prop has a hit area and a separate standing position on the floor.
const PROPS := {
	"bed":{"area":Rect2(13,103,106,56),"stop":105.0,"title":"床"},
	"radio":{"area":Rect2(120,96,46,64),"stop":177.0,"title":"旧收音机"},
	"pc":{"area":Rect2(269,75,100,86),"stop":258.0,"title":"电脑"}
}
@onready var room: Node2D = $Room
const Cook = preload("res://counter/person.gd")
const Choice = preload("res://counter/choice.gd")
@onready var cook: Cook = $Room/Cook
@onready var choice: Choice = $Choice
var terminal: Panel
var mail: Label
var receipt: Label
var hint: Label
var links := {}
var target := ""
var moving := false
var leaving := false

func _ready() -> void:
	GameState.sound.change_theme("")
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/story/counter.json"))
	cook.standing = true
	cook.setup("cook",data.cast.cook,Vector2(GameState.home_x,90),false,"home")
	cook.reached.connect(_arrive)
	choice.answered.connect(_answer)
	room.station = GameState.has_seen_story_event("tuned_radio")
	var strip := _panel(self,Rect2(0,0,1152,46),"141524f5",0)
	var title := tr("第 %d 天") % GameState.day_number + "    /    " + GameState.time_text()
	_label(strip,Rect2(24,0,765,46),18,"ffe4b0").text = title + "    /    " + tr("深夜住所") + "       $%d" % GameState.money
	strip.name = "Header"
	var leave := _button(strip,Rect2(905,5,230,35),tr("保存并返回主菜单"))
	leave.name = "Exit"
	leave.pressed.connect(_exit_home)
	hint = _label(self,Rect2(110,598,932,42),17,"f8d7ad")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for id: String in PROPS:
		var x: float = PROPS[id].area.get_center().x*3
		var button := _button(self,Rect2(x-76,548,152,39),tr(PROPS[id].title))
		button.pressed.connect(_approach.bind(id))
		links[id] = button
	_build_terminal()
	move_child(choice,-1)
	_update_hint()

func _build_terminal() -> void:
	terminal = _panel(self,Rect2(64,105,562,365),"11202df9")
	terminal.add_theme_stylebox_override("panel",_style("10202dfb","66cbbf",3))
	_label(terminal,Rect2(28,15,380,41),22,"7ce4cc").text = tr("私人终端   /   收件箱")
	var close := _button(terminal,Rect2(489,15,48,36),"×")
	close.pressed.connect(_close_terminal)
	mail = _label(terminal,Rect2(28,66,510,86),18,"f8dfad")
	mail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	receipt = _label(terminal,Rect2(28,153,514,64),17,"b4dbdb")
	var index := 0
	for key: String in GameState.inventory:
		var cell := Rect2(28+173*(index%3),230+33*(index/3),172,33)
		_label(terminal,cell,16,"b4dbdb").text = tr(GameState.catalog.ingredients[key].name) + " ×%d" % GameState.inventory[key]
		index += 1
	terminal.hide()

func _update_hint() -> void:
	hint.text = tr("点击物件，或用 A / D 走近，按 E 查看。睡觉后进入明天。")
	if GameState.last_save_error != OK:
		hint.text = tr("暂时无法存档，请检查磁盘。")

func _near() -> String:
	for id: String in PROPS:
		if absf(cook.position.x - PROPS[id].stop) <= 23:
			return id
	return ""

func _process(delta: float) -> void:
	if leaving or choice.visible or terminal.visible:
		return
	var axis := Input.get_axis("move_left","move_right") + Input.get_axis("ui_left","ui_right")
	if axis != 0:
		target = ""
		moving = true
		cook.move_to(clampf(cook.position.x + signf(axis)*delta*150,88,280))
	elif moving:
		moving = false
		cook.move_to(cook.position.x)
	var point := get_local_mouse_position()/3
	room.focus = _near()
	for id: String in PROPS:
		if PROPS[id].area.has_point(point) or links[id].is_hovered():
			room.focus = id
			break
	for id: String in links:
		links[id].modulate = Color.WHITE if room.focus == id else Color("c4bab4")

func _unhandled_input(event: InputEvent) -> void:
	if leaving or choice.visible:
		return
	if terminal.visible:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("interact"):
			_close_terminal()
		return
	if event is InputEventMouseButton and event.is_action_pressed("point_move"):
		for id: String in PROPS:
			if PROPS[id].area.has_point(event.position/3):
				_approach(id)
				return
	elif event.is_action_pressed("interact") and _near() != "":
		_approach(_near())
	elif event.is_action_pressed("ui_cancel"):
		target = ""
		moving = false
		cook.move_to(cook.position.x)
		choice.present(tr("深夜住所"),tr("今日营业结束"),{"title":tr("返回主菜单")})

func _approach(id: String) -> void:
	if terminal.visible or choice.visible or leaving:
		return
	target = id
	moving = false
	cook.move_to(PROPS[id].stop)

func _arrive() -> void:
	if moving or leaving:
		return
	var id := target
	target = ""
	match id:
		"bed":
			cook.look = -1
			choice.present(tr("床"),tr("睡到明天早上？") + "    /    " + tr("第 %d 天") % (GameState.day_number+1),
				{"later":tr("再待一会儿"),"sleep":tr("睡觉")})
		"radio":
			cook.visual.activity = "inspect"
			cook.look = -1
			GameState.mark_story_event_seen("tuned_radio")
			room.station = true
			choice.present(tr("旧收音机"),tr("旋钮卡在两个频道之间。指示灯还亮着。"))
		"pc":
			cook.visual.activity = "pc"
			cook.look = 1
			var note: Dictionary = GameState.world.inbox[0]
			mail.text = tr(note.title) + "    /    " + tr("第 %d 天") % GameState.day_number + "\n" + tr(note.body)
			receipt.text = tr("上菜 %d 份     收入 $%d     其中小费 $%d") % [
				GameState.completed_order_count,GameState.daily_income,GameState.daily_tips]
			receipt.text += "\n" + tr("进货 $%d     营业净额 $%d") % [GameState.daily_cost,GameState.daily_income-GameState.daily_cost]
			terminal.show()
			GameState.mark_story_event_seen("home_mail_%d" % GameState.day_number)
			GameState.chime("open")
	_save()

func _close_terminal() -> void:
	terminal.hide()
	cook.visual.activity = ""
	cook.look = 0

func _answer(id: String) -> void:
	cook.visual.activity = ""
	cook.look = 0
	if id == "title":
		_exit_home()
	elif id == "sleep" and not leaving and _save():
		leaving = true
		var result := GameState.sleep_until_morning()
		if result != OK:
			GameState.load_checkpoint()
			leaving = false
			hint.text = error_string(result)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready() and not leaving:
		_save()

func _save() -> bool:
	GameState.home_x = cook.position.x
	var saved := GameState.save_checkpoint("home") == OK
	_update_hint()
	return saved

func _exit_home() -> void:
	if not leaving and _save():
		leaving = true
		get_tree().change_scene_to_file("res://main_menu.tscn")
