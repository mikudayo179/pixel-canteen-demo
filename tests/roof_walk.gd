extends Node2D

# A one-lane scale and occlusion study. No street exit, save or story input.
const Roof = preload("res://assets/maps/story/roof.gd")
const Person = preload("res://counter/person.tscn")
const Flow = preload("res://restaurant/mainline.gd")
const LEFT := 25
const RIGHT := 341
var roof := Roof.new()
var actor := Person.instantiate()
var flow := Flow.new()
var hint := Label.new()
var step := 0
var direction := 0

func _ready() -> void:
	GameState.saving_enabled = false
	roof.scale = Vector2(3,3)
	add_child(roof)
	actor.setup("cook",{"id":"player"},Vector2(36,48))
	actor.standing = true
	actor.look = 1
	roof.add_child(actor)
	roof.move_child(actor,roof.get_node("Ledge").get_index())
	hint.position = Vector2(0,592)
	hint.size = Vector2(1152,39)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color",Color("ffe2b8"))
	hint.add_theme_color_override("font_outline_color",Color("161324"))
	hint.add_theme_constant_override("outline_size",6)
	hint.add_theme_font_size_override("font_size",17)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint)
	_show_step(0)

func _show_step(which: int) -> void:
	step = which
	if step==5:
		# Leave the walking lane completely clear in the night study.
		roof.show_platform(Roof.Light.NIGHT,false)
	else:
		var id: String = ["roof","expand","expand","expand","cargo"][step]
		var line: int = [1,0,1,2,3][step]
		flow.open({"id":id,"line":line,"flags":{}},{})
		roof.present(flow)
	var prompt: String = ["再看叫号","试盒","装车","出票","发车","回到白天"][step]
	hint.text = "← → 或点击移动　　1 候位　 2 空格　 3 空台　　E %s　　H 隐藏提示　　Esc 退出" % prompt

func _process(_delta: float) -> void:
	var held := int(Input.is_action_pressed("ui_right"))-int(Input.is_action_pressed("ui_left"))
	if direction!=held:
		direction = held
		actor.move_to(actor.position.x if direction==0 else RIGHT if direction>0 else LEFT)
	if step==4 and not roof.rolling and not roof.get_node("Cart").visible:
		_show_step(5)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		actor.move_to(clampi(roundi(event.position.x/3.0),LEFT,RIGHT))
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1: _show_step(0)
			KEY_2: _show_step(1)
			KEY_3: _show_step(5)
			KEY_H: hint.visible = not hint.visible
			KEY_ESCAPE: get_tree().quit()
			KEY_E:
				if step==4:
					roof.depart()
				else:
					_show_step(0 if step in [0,5] else step+1)
