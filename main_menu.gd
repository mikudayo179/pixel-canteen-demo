extends Control

@onready var content: VBoxContainer = $Center/MenuPanel/Padding/Content
@onready var new_game_button: Button = content.get_node("NewGameButton")
@onready var continue_button: Button = content.get_node("ContinueButton")
@onready var status_label: Label = content.get_node("StatusLabel")
@onready var new_game_confirm: ConfirmationDialog = $NewGameConfirm
var revisit: Button
var preview: Button
var naming := VBoxContainer.new()
var field := LineEdit.new()
var accept := Button.new()
var settings := VBoxContainer.new()
var fullscreen := CheckButton.new()

func _ready() -> void:
	$BuildInfo.text = "%s\nDevelopment Build v%s\n%s" % [
		ProjectSettings.get_setting("application/config/name"),
		ProjectSettings.get_setting("application/config/version"),
		ProjectSettings.get_setting("application/config/build_date")]
	GameState.sound.change_theme("")
	GameState.sound.set_weather("clear")
	GameState.saving_enabled = false
	$Language.pressed.connect(_switch_language)
	new_game_button.pressed.connect(_on_new_game_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	revisit = continue_button.duplicate(0)
	revisit.name = "Revisit"
	revisit.disabled = false
	content.add_child(revisit)
	content.move_child(revisit,continue_button.get_index()+1)
	revisit.pressed.connect(_revisit)
	preview = continue_button.duplicate(0)
	preview.name = "StoryPreview"
	preview.add_theme_font_size_override("font_size",18)
	preview.disabled = false
	content.add_child(preview)
	content.move_child(preview,revisit.get_index()+1)
	content.add_theme_constant_override("separation",10)
	preview.pressed.connect(func(): get_tree().change_scene_to_file(GameState.Chapter.Mainline.SCENE))
	new_game_confirm.confirmed.connect(_start_new_game)
	content.get_node("SettingsButton").pressed.connect(_show_settings.bind(true))
	var quit_button := content.get_node("QuitButton") as Button
	# Browsers own their tab. A web build cannot close it.
	quit_button.visible = not OS.has_feature("web")
	quit_button.pressed.connect(func(): get_tree().quit())
	settings.name = "Settings"
	settings.alignment = BoxContainer.ALIGNMENT_CENTER
	settings.add_theme_constant_override("separation", 20)
	settings.hide()
	content.get_parent().add_child(settings)
	settings.add_child(preload("res://restaurant/audio_controls.gd").new())
	fullscreen.text = "全屏显示"
	fullscreen.toggled.connect(_toggle_display)
	settings.add_child(fullscreen)
	var done := Button.new()
	done.name = "Done"
	done.text = "完成"
	done.custom_minimum_size.y = 46
	done.pressed.connect(_show_settings.bind(false))
	settings.add_child(done)
	_show_settings(false)
	naming.alignment = BoxContainer.ALIGNMENT_CENTER
	naming.add_theme_constant_override("separation",18)
	content.get_parent().add_child(naming)
	naming.hide()
	var title := Label.new()
	title.text = tr("店主的名字")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	naming.add_child(title)
	field.max_length = 10
	field.placeholder_text = tr("陆闻")
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.custom_minimum_size.y = 48
	field.text_submitted.connect(func(_s): _confirm_name())
	naming.add_child(field)
	accept.text = tr("翻开日记")
	accept.custom_minimum_size.y = 46
	accept.pressed.connect(_confirm_name)
	naming.add_child(accept)
	var back := Button.new()
	back.text = tr("返回")
	back.pressed.connect(_cancel_name)
	naming.add_child(back)

func _cancel_name() -> void:
	naming.hide()
	_show_settings(false)

func _toggle_display(enabled: bool) -> void:
	get_window().mode = Window.MODE_FULLSCREEN if enabled else Window.MODE_WINDOWED

func _show_settings(showing: bool) -> void:
	if settings.visible and not showing:
		GameState.save_options()
	content.visible = not showing
	settings.visible = showing
	$Language.visible = not showing and OS.get_name() == "Windows"
	if showing:
		fullscreen.set_pressed_no_signal(get_window().mode == Window.MODE_FULLSCREEN)
		settings.get_node("Done").grab_focus()
	else:
		_refresh_save_state()
		if continue_button.disabled:
			new_game_button.grab_focus()
		else:
			continue_button.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if naming.visible and event.is_action_pressed("ui_cancel"):
		_cancel_name()
	elif settings.visible and event.is_action_pressed("ui_cancel"):
		_show_settings(false)

func _switch_language() -> void:
	GameState.set_language("zh" if GameState.language == "en" else "en")
	_refresh_save_state()

func _refresh_save_state() -> void:
	var progress := GameState.read_progress()
	preview.text = tr("主线试演  ·  周三起  ·  不存档")
	continue_button.disabled = progress.is_empty()
	revisit.visible = GameState.story.can_revisit(progress)
	revisit.text = tr("回看  ·  林澄 %s") % GameState.story.tuesday.quest.time
	$Language.text = "中文" if GameState.language == "en" else "English"
	status_label.text = tr("第一章   /   接过钥匙")
	if not progress.is_empty():
		var place := GameState.place_name(progress.get("stage","daytime"), progress.get("map","street"))
		var chapter: Dictionary = progress.get("chapter",{})
		if chapter.get("run",{}).get("mainline_open",false):
			status_label.text = tr("主线故事") + "    /    " + tr("经营暂停于第 %d 天") % progress.day
			return
		elif "serial_entered" in progress.get("seen",[]) and "serial_met" not in progress.seen and progress.stage=="daytime":
			place = tr("佐伯食堂")
		elif chapter.get("morning_home",false):
			place = tr("清晨住所")
		elif not chapter.is_empty() and progress.day==1 and progress.stage=="daytime":
			place = tr("餐馆门口")
		status_label.text = tr("第 %d 天") % progress.day + "    /    " + place

func _on_new_game_pressed() -> void:
	if GameState.has_checkpoint():
		new_game_confirm.popup_centered()
	else:
		_start_new_game()

func _start_new_game() -> void:
	content.hide()
	$Language.hide()
	naming.show()
	field.grab_focus()

func _confirm_name() -> void:
	if not naming.visible or accept.disabled:
		return
	accept.disabled = true
	GameState.start_edition(field.text)
	GameState.saving_enabled = true
	_enter_game()

func _revisit() -> void:
	# No load/restore: a replay must not touch a saved shift or advance its clocks.
	if GameState.story.can_revisit(GameState.read_progress()):
		get_tree().change_scene_to_file(GameState.Chapter.VISIT_SCENE)

func _on_continue_pressed() -> void:
	if GameState.load_checkpoint().is_empty():
		status_label.text = tr("无法读取经营存档。")
		return
	_enter_game()

func _enter_game() -> void:
	var result := GameState.enter_stage()
	if result != OK:
		status_label.text = tr("无法切换场景：%s") % error_string(result)
