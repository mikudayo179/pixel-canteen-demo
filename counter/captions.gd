extends "res://restaurant/shared/dialogue_box.gd"

signal line_started(row: Dictionary)

func _render_line() -> void:
	super()
	line_started.emit(dialogue_lines[current_line])
