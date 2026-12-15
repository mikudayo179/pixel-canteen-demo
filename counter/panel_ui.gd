extends Control

func _panel(parent: Control, rect: Rect2, color: String, border := 2) -> Panel:
	var node := Panel.new()
	node.position = rect.position
	node.size = rect.size
	node.add_theme_stylebox_override("panel", _style(color,"ab7451",border))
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
	button.add_theme_color_override("font_color",Color("#ffe6b8"))
	button.add_theme_stylebox_override("normal",_style("342634","935637",1))
	button.add_theme_stylebox_override("hover",_style("693933","f6ae62",2))
	button.add_theme_stylebox_override("pressed",_style("734233","f5d186",2))
	button.position = rect.position
	button.size = rect.size
	parent.add_child(button)
	return button
