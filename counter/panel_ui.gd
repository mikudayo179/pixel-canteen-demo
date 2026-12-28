extends Control

func _panel(parent: Control, rect: Rect2, color: String, border := 2) -> Panel:
	var node := Panel.new()
	node.position = rect.position
	node.size = rect.size
	node.add_theme_stylebox_override("panel", _style(color,"506775",mini(1,border)))
	parent.add_child(node)
	return node

func _label(parent: Control, rect: Rect2, font_size: int, color: String) -> Label:
	var field := Label.new()
	field.position = rect.position
	field.size = rect.size
	field.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	field.add_theme_color_override("font_color",Color(color))
	field.add_theme_font_size_override("font_size",font_size)
	parent.add_child(field)
	return field

func _style(fill: String, edge: String, border: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(fill)
	style.border_color = Color(edge)
	style.set_border_width_all(border)
	return style

func _button(parent: Control, rect: Rect2, caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size",17)
	_skin(button)
	button.position = rect.position
	button.size = rect.size
	parent.add_child(button)
	return button

# Common matte controls. Selection remains legible without relying on colour.
func _skin(button: Button, quiet := false) -> void:
	for state: String in ["normal","hover","pressed","disabled","focus"]:
		var pair: Array = {
			"normal":["1e3140f5","425865","f4e9d5"],
			"hover":["354955","e4af70","fff4dc"],
			"pressed":["152533","86cabc","a6ebdc"],
			"disabled":["192531","30414d","8c9ca6"],
			"focus":["00000000","ffcf88","ffe0a7"]}[state]
		var flat := _style(pair[0],pair[1],2 if state=="focus" else 1)
		flat.set_corner_radius_all(3)
		if quiet and state=="normal":
			flat = _style("00000000","00000000",0)
		button.add_theme_stylebox_override(state,flat)
		button.add_theme_color_override("font_color" if state=="normal" else "font_"+state+"_color",Color("b6c8cc" if quiet and state=="normal" else pair[2]))

func _quiet(parent: Control, rect: Rect2, caption: String, tip := "") -> Button:
	var b := _button(parent,rect,caption)
	_skin(b,true)
	b.add_theme_font_size_override("font_size",15)
	b.tooltip_text = tip
	return b

func _option(button: Button, index: int, caption: String) -> void:
	button.text = "%d    %s" % [index+1,caption]
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size",19)
	for state in ["normal","hover","pressed","focus"]:
		var box := button.get_theme_stylebox(state) as StyleBoxFlat
		box.content_margin_left = 18
		box.content_margin_right = 18
		box.border_width_left = 4 if state=="hover" else 2
