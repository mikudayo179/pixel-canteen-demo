extends Control

signal dialogue_finished
@onready var reader := preload("res://counter/reader.gd").new()
var speaker_label: Label
var body_label: Label
var next_button: Button
var dialogue_lines: Array[Dictionary] = []
var current_line := 0
var is_playing := false

func _ready() -> void:
	add_child(reader)
	speaker_label = reader.byline
	body_label = reader.words
	next_button = reader.next
	reader.advance.connect(_advance_dialogue)
	hide()

func play(lines: Array[Dictionary]) -> void:
	dialogue_lines = lines
	current_line = 0
	is_playing = true
	if dialogue_lines.is_empty():
		_finish_dialogue()
		return
	show()
	_render_line()

func _render_line() -> void:
	var row := dialogue_lines[current_line]
	var name_text := str(row.get("speaker",""))
	if name_text in ["旁白","系统","场景描述","Narration","Narrator"]:name_text = ""
	reader.pitch = float(row.get("pitch",1.0))
	reader.tone = int(row.get("tone",0))
	reader.line(name_text, str(row.get("text","")), row.get("kind","line"))

func _advance_dialogue() -> void:
	if not is_playing or next_button.disabled:return
	current_line += 1
	if current_line >= dialogue_lines.size():_finish_dialogue()
	else:_render_line()

func _finish_dialogue() -> void:
	if not is_playing:return
	is_playing = false
	hide()
	dialogue_finished.emit()
