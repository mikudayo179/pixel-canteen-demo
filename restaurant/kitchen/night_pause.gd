extends Control

signal escape_pressed
signal resume_requested
signal title_requested

@onready var message_label: Label = $Center/Panel/Padding/Content/Message
@onready var resume_button: Button = $Center/Panel/Padding/Content/Resume
@onready var title_button: Button = $Center/Panel/Padding/Content/Title

var _confirming_title: bool = false

func _ready() -> void:
	var volume := preload("res://restaurant/audio_controls.gd").new()
	var content := resume_button.get_parent()
	content.add_child(volume)
	content.move_child(volume, resume_button.get_index())
	resume_button.pressed.connect(func() -> void: resume_requested.emit())
	title_button.pressed.connect(_request_title)

func _input(event: InputEvent) -> void:
	# 这个面板在场景树暂停期间也能读取 Escape。
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		escape_pressed.emit()

func open_menu() -> void:
	_confirming_title = false
	message_label.text = tr("夜间营业已暂停。")
	title_button.text = tr("返回标题")
	show()
	resume_button.grab_focus()

func close_menu() -> void:
	resume_button.release_focus()
	hide()

func show_error(message: String) -> void:
	_confirming_title = false
	message_label.text = message
	title_button.text = tr("返回标题")

func _request_title() -> void:
	# 让玩家确认主动舍弃这次尚未保存的营业进度。
	if _confirming_title:
		title_requested.emit()
		return

	_confirming_title = true
	message_label.text = tr("返回后可从最近的自动存档继续，本次未结算进度会丢失。")
	title_button.text = tr("确认返回标题")
