extends Control

@onready var content: VBoxContainer = $Center/MenuPanel/Padding/Content
@onready var new_game_button: Button = content.get_node("NewGameButton")
@onready var continue_button: Button = content.get_node("ContinueButton")
@onready var status_label: Label = content.get_node("StatusLabel")
@onready var new_game_confirm: ConfirmationDialog = $NewGameConfirm
var settings := VBoxContainer.new()
var fullscreen := CheckButton.new()

func _ready() -> void:
	GameState.sound.change_theme("")
	GameState.saving_enabled = false
	$Language.pressed.connect(_switch_language)
	new_game_button.pressed.connect(_on_new_game_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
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
	if settings.visible and event.is_action_pressed("ui_cancel"):
		_show_settings(false)

func _switch_language() -> void:
	GameState.set_language("zh" if GameState.language == "en" else "en")
	_refresh_save_state()

func _refresh_save_state() -> void:
	var progress := GameState.read_progress()
	continue_button.disabled = progress.is_empty()
	$Language.text = "中文" if GameState.language == "en" else "English"
	status_label.text = tr("第一章   /   接过钥匙")
	if not progress.is_empty():
		var place := GameState.place_name(progress.get("stage","daytime"), progress.get("map","street"))
		var chapter: Dictionary = progress.get("chapter",{})
		if chapter.get("morning_home",false):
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
	GameState.start_chapter()
	GameState.saving_enabled = true
	_enter_game()

func _on_continue_pressed() -> void:
	if GameState.load_checkpoint().is_empty():
		status_label.text = tr("无法读取经营存档。")
		return
	_enter_game()

func _enter_game() -> void:
	var result := GameState.enter_stage()
	if result != OK:
		status_label.text = tr("无法切换场景：%s") % error_string(result)
