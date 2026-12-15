extends Control

@onready var new_game_button: Button = $Center/MenuPanel/Padding/Content/NewGameButton
@onready var continue_button: Button = $Center/MenuPanel/Padding/Content/ContinueButton
@onready var status_label: Label = $Center/MenuPanel/Padding/Content/StatusLabel
@onready var new_game_confirm: ConfirmationDialog = $NewGameConfirm

func _ready() -> void:
	GameState.sound.change_theme("")
	_refresh_save_state()
	$Language.visible = not OS.has_feature("web") and OS.get_name() == "Windows"
	$Language.pressed.connect(_switch_language)
	new_game_button.pressed.connect(_on_new_game_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	$Center/MenuPanel/Padding/Content/CounterButton.pressed.connect(_try_counter)
	new_game_confirm.confirmed.connect(_start_new_game)
	if continue_button.disabled:
		new_game_button.grab_focus()
	else:
		continue_button.grab_focus()

func _try_counter() -> void:
	var result := get_tree().change_scene_to_file("res://counter/street.tscn")
	if result != OK:
		_show_error(error_string(result))

func _switch_language() -> void:
	GameState.set_language("zh" if GameState.language == "en" else "en")
	_refresh_save_state()

func _refresh_save_state() -> void:
	var has_save: bool = GameState.has_checkpoint()
	continue_button.disabled = not has_save
	continue_button.visible = has_save
	$Language.text = "中文" if GameState.language == "en" else "English"
	status_label.text = tr("从上一个白天开始，继续经营。") if has_save else tr("白天备货，夜晚开店。先从第一天开始。")

func _on_new_game_pressed() -> void:
	if GameState.has_checkpoint():
		new_game_confirm.popup_centered()
	else:
		_start_new_game()

func _start_new_game() -> void:
	_set_buttons_disabled(true)
	var result := get_tree().change_scene_to_file("res://daytime.tscn")
	if result != OK:
		_show_error(tr("无法打开白天场景：") + error_string(result))
		return
	GameState.start_new_game()
	GameState.saving_enabled = true
	var save_result: Error = GameState.save_checkpoint("daytime")
	if save_result != OK:
		push_error(tr("初始存档保存失败：") + error_string(save_result))

func _on_continue_pressed() -> void:
	_set_buttons_disabled(true)
	if GameState.load_checkpoint().is_empty():
		_show_error(tr("无法读取经营存档。"))
		return
	var result := get_tree().change_scene_to_file("res://daytime.tscn")
	if result != OK:
		_show_error(tr("无法载入白天场景：") + error_string(result))

func _show_error(message: String) -> void:
	_set_buttons_disabled(false)
	_refresh_save_state()
	status_label.text = message
	new_game_button.grab_focus()

func _set_buttons_disabled(disabled: bool) -> void:
	new_game_button.disabled = disabled
	continue_button.disabled = disabled
