extends "res://counter/panel_ui.gd"

# Shared bottom strip. It catches clicks while open without covering the actors.
signal answered(id: String)
var required := false
var title: Label
var text: Label
var buttons := {}

func _ready() -> void:
	hide()
	size = Vector2(1152,648)
	var panel := _panel(self,Rect2(60,516,1032,120),"191928fc")
	title = _label(panel,Rect2(24,9,820,33),20,"ffc97f")
	text = _label(panel,Rect2(24,41,647,69),17,"f7e7d3")
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var close := _button(panel,Rect2(970,12,44,35),"×")
	close.pressed.connect(finish.bind(""))

func present(heading: String, body: String, options: Dictionary = {}) -> void:
	for button: Button in buttons.values():
		button.hide()
		button.queue_free()
	buttons.clear()
	var panel := get_child(0) as Panel
	var wide := options.size()==3
	panel.position.y = 487 if wide else 516
	panel.size.y = 150 if wide else 120
	title.visible = not wide
	text.visible = not wide
	panel.get_child(2).visible = not required
	title.text = heading
	text.text = body
	text.size.x = 936 if options.is_empty() else 647
	for id: String in options:
		var x := 1014 - 160 * (options.size() - buttons.size())
		var button := _button(get_child(0),Rect2(x,58,154,44),options[id])
		if wide:
			button.position = Vector2(16,8+buttons.size()*46)
			button.size = Vector2(1000,42)
		button.pressed.connect(finish.bind(id))
		buttons[id] = button
	show()
	GameState.chime("open")

func finish(id := "") -> void:
	if required and id.is_empty():
		return
	hide()
	answered.emit(id)

func _input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("interact")):
		get_viewport().set_input_as_handled()
		finish()
