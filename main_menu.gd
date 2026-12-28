extends Control

@onready var content: VBoxContainer = $Content
@onready var new_game_button: Button = $Content/NewGameButton
@onready var continue_button: Button = $Content/ContinueButton
@onready var status_label: Label = $Content/ContinueButton/Detail
@onready var revisit: Button = $Content/Revisit
@onready var preview: Button = $Content/StoryPreview
@onready var new_game_confirm: ConfirmationDialog = $NewGameConfirm
@onready var settings: VBoxContainer = $Settings
@onready var fullscreen: CheckButton = $Settings/Fullscreen

@onready var reading := preload("res://counter/reader.gd").new()

func _ready() -> void:
	reading.standalone = true
	add_child(reading)
	reading.hit.hide()
	reading.band.hide()
	reading.hide()
	reading.visibility_changed.connect(_reading_closed)
	$Settings/Reading.pressed.connect(func():
		reading.show()
		reading.open_options())
	$BuildInfo.text = "Development Build v%s   /   %s" % [
		ProjectSettings.get_setting("application/config/version"),
		ProjectSettings.get_setting("application/config/build_date")]
	GameState.sound.change_theme("title")
	GameState.sound.set_weather("clear")
	GameState.saving_enabled = false
	GameState.transcript.clear()
	$Language.pressed.connect(_switch_language)
	new_game_button.pressed.connect(_on_new_game_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	revisit.pressed.connect(_revisit)
	preview.pressed.connect(func(): get_tree().change_scene_to_file(GameState.Chapter.Mainline.SCENE))
	new_game_confirm.confirmed.connect(_start_new_game)
	new_game_confirm.visibility_changed.connect(func(): $Dim.visible = new_game_confirm.visible)
	new_game_confirm.get_label().horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	new_game_confirm.get_label().vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	for button in [new_game_confirm.get_cancel_button(),new_game_confirm.get_ok_button()]:
		button.custom_minimum_size = Vector2(140,42)
	$Content/SettingsButton.pressed.connect(_show_settings.bind(true))
	# Browsers own their tab. A web build cannot close it.
	$Content/QuitButton.visible = not OS.has_feature("web")
	$Content/QuitButton.pressed.connect(GameState.quit_game)
	fullscreen.toggled.connect(_toggle_display)
	$Settings/Done.pressed.connect(_show_settings.bind(false))
	_show_settings(false)

func _toggle_display(enabled: bool) -> void:
	get_window().mode = Window.MODE_FULLSCREEN if enabled else Window.MODE_WINDOWED

func _show_settings(showing: bool) -> void:
	var was_open := settings.visible
	if was_open and not showing:
		GameState.save_options()
	content.visible = not showing
	settings.visible = showing
	$Language.visible = not showing
	if showing:
		fullscreen.set_pressed_no_signal(get_window().mode == Window.MODE_FULLSCREEN)
		settings.get_node("Done").grab_focus()
	else:
		_refresh_save_state()
		if was_open:
			$Content/SettingsButton.grab_focus()
		elif continue_button.disabled:
			new_game_button.grab_focus()
		else:
			continue_button.grab_focus()

func _reading_closed() -> void:
	if settings.is_visible_in_tree() and not reading.visible:
		$Settings/Volume._sync()
		$Settings/Reading.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if reading.visible:return
	if settings.visible and event.is_action_pressed("ui_cancel"):
		_show_settings(false)

func _switch_language() -> void:
	GameState.set_language("zh" if GameState.language == "en" else "en")
	_refresh_save_state()

func _refresh_save_state() -> void:
	var progress := GameState.read_progress()
	continue_button.disabled = progress.is_empty()
	continue_button.focus_mode = FOCUS_NONE if progress.is_empty() else FOCUS_ALL
	content.move_child(continue_button, 1 if progress.is_empty() else 0)
	$Content/NewGameButton/Detail.visible = progress.is_empty()
	revisit.visible = GameState.story.can_revisit(progress)
	$Content/Revisit/Detail.text = tr("林澄 %s") % GameState.story.tuesday.quest.time
	$Language.text = "中文" if GameState.language == "en" else "English"
	status_label.text = "" if progress.is_empty() else _save_caption(progress)

func _save_caption(progress: Dictionary) -> String:
	var place := GameState.place_name(progress.get("stage","daytime"), progress.get("map","street"))
	var chapter: Dictionary = progress.get("chapter",{})
	var run: Dictionary = chapter.get("run",{})
	var seen: Array = progress.get("seen",[])
	if chapter.get("morning_home",false):
		place = tr("清晨住所")
	elif run.get("mainline_open",false):
		place = tr("主线故事")
	elif "serial_entered" in seen and "serial_met" not in seen and progress.stage == "daytime":
		place = tr("佐伯食堂")
	elif not chapter.is_empty() and progress.day == 1 and progress.stage == "daytime":
		# Legacy chapters have no prologue, even when the prologue flag is absent.
		if not run.is_empty() and "prologue" not in seen:
			place = tr("序章 %d") % (run.page + 1)
		else:
			place = tr("餐馆门口")
	var day := tr("第 %d 天") % progress.day
	var caption := day + "  /  " + place
	var font := status_label.get_theme_font("font")
	if font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, status_label.get_theme_font_size("font_size")).x > 155:
		return day + "\n" + place
	return caption

func _on_new_game_pressed() -> void:
	if GameState.has_checkpoint():
		new_game_confirm.popup_centered()
		new_game_confirm.get_cancel_button().grab_focus()
	else:
		_start_new_game()

func _start_new_game() -> void:
	if new_game_button.disabled:
		return
	new_game_button.disabled = true
	GameState.start_edition()
	GameState.saving_enabled = true
	_enter_game()

func _revisit() -> void:
	# No load/restore: a replay must not touch a saved shift or advance its clocks.
	if GameState.story.can_revisit(GameState.read_progress()):
		get_tree().change_scene_to_file(GameState.Chapter.VISIT_SCENE)

func _on_continue_pressed() -> void:
	if GameState.load_checkpoint().is_empty():
		$Error.text = tr("无法读取经营存档。")
		$Error.show()
		return
	_enter_game()

func _enter_game() -> void:
	var result := GameState.enter_stage()
	if result != OK:
		new_game_button.disabled = false
		$Error.text = tr("无法切换场景：%s") % error_string(result)
		$Error.show()
