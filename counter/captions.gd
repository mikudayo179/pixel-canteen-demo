extends "res://dialogue_box.gd"

signal line_started(row: Dictionary)

func _ready() -> void:
	super()
	# Keep the original voice timing, advance button and focus behaviour.
	$DimBackground.hide()
	var panel := $Panel as PanelContainer
	panel.custom_minimum_size.y = 0
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	panel.grow_horizontal = Control.GROW_DIRECTION_END
	panel.grow_vertical = Control.GROW_DIRECTION_END
	var padding := $Panel/Padding as MarginContainer
	for side in ["top","bottom"]:
		padding.add_theme_constant_override("margin_" + side,8)
	padding.add_theme_constant_override("margin_left",24)
	padding.add_theme_constant_override("margin_right",24)
	var content := $Panel/Padding/Content as VBoxContainer
	content.add_theme_constant_override("separation",1)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation",3)
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation",20)
	content.add_child(row)
	row.add_child(column)
	speaker_label.reparent(column,false)
	body_label.reparent(column,false)
	speaker_label.add_theme_font_size_override("font_size",21)
	body_label.add_theme_font_size_override("font_size",19)
	body_label.custom_minimum_size.y = 55
	var footer := $Panel/Padding/Content/Footer
	footer.reparent(row,false)
	footer.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	step_label.custom_minimum_size.x = 48

func _layout() -> void:
	var panel := $Panel as PanelContainer
	panel.size = Vector2(984,116)
	panel.position = Vector2(84,520)

func _render_line() -> void:
	super()
	# Narration has no speaker row. Keep the advance button in the same place.
	speaker_label.visible = not speaker_label.text.is_empty()
	body_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP if speaker_label.visible else VERTICAL_ALIGNMENT_CENTER
	_layout()
	line_started.emit(dialogue_lines[current_line])
