extends "res://tests/counter_story.gd"

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://title_%d_%d.cfg" % [OS.get_process_id(),Time.get_ticks_usec()]
	GameState.checkpoint_path = _checkpoint_path
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			_capture_dir = arg.trim_prefix("--capture=")
	get_tree().change_scene_to_file("res://main_menu.tscn")
	await get_tree().scene_changed
	await _frames(6)
	var menu := get_tree().current_scene as Menu
	await _capture("title")
	var wordmark := menu.get_node("Logo/Wordmark") as TextureRect
	if not _check(wordmark.texture.resource_path == "res://assets/brand/title_zh.svg" and get_window().title.begins_with("层间食堂 · The Diner Between Floors"), "Chinese title and window"): return
	if not _check(menu.get_node("Logo/Diner").texture.resource_path == ProjectSettings.get_setting("application/config/icon"), "shared diner emblem"): return
	if not _check(not menu.get_node("Logo").get_global_rect().intersects(menu.content.get_global_rect()), "logo clears menu controls"): return
	if not _check(menu.new_game_button.has_focus() and menu.continue_button.disabled,"new game focus"): return
	_key(KEY_DOWN)
	await _frames(3)
	if not _check(menu.preview.has_focus(),"keyboard skips disabled continue"): return
	_key(KEY_UP)
	await _frames(3)
	menu._switch_language()
	await _frames(4)
	await _capture("english")
	if not _check(wordmark.texture.resource_path == "res://assets/brand/title_en.svg" and get_window().title.begins_with("The Diner Between Floors"), "English title and window"): return
	await _press(menu.content.get_node("SettingsButton"))
	await _capture("settings-en")
	await _press(menu.settings.get_node("Reading"))
	await _capture("type-en")
	if not _check(menu.reading.visible and menu.reading.sliders.speed.has_focus(),"reading settings on title"):return
	menu.reading.sliders.effects.value = 65
	_key(KEY_ESCAPE)
	await _frames(4)
	if not _check(int(menu.get_node("Settings/Volume/effects").value)==65,"reading volume syncs settings"):return
	if not _check(not menu.reading.visible and menu.settings.get_node("Reading").has_focus(),"return to settings"):return
	_key(KEY_ESCAPE)
	await _frames(5)
	if not _check(menu.content.get_node("SettingsButton").has_focus(),"Esc restores settings focus"): return
	menu._switch_language()
	await _press(menu.content.get_node("SettingsButton"))
	await _capture("settings")
	if not _check(wordmark.texture.resource_path == "res://assets/brand/title_zh.svg" and get_window().title.begins_with("层间食堂"), "restore Chinese title"): return
	if not _check(menu.settings.get_node("Volume").get_child_count()==6 and not menu.settings.has_node("MusicCredit"),"only volume controls, no music credit"):return
	await _press(menu.settings.get_node("Done"))
	if not _check(GameState.sound.theme=="title","settings keep title music"):return
	await _press(menu.new_game_button)
	await _frames(22)
	if not await _resume_page(1): return
	await _press(get_tree().current_scene.forward)
	_key(KEY_ESCAPE)
	await _frames(6)
	menu = get_tree().current_scene as Menu
	await _capture("journal")
	if not _check("序章 2" in menu.status_label.text and menu.continue_button.has_focus(),"page two and continue focus"): return
	menu._switch_language()
	await _frames(4)
	await _capture("journal-en")
	if not _check("Prologue 2" in menu.status_label.text,"English journal preview"): return
	var saved := FileAccess.get_file_as_bytes(_checkpoint_path)
	await _press(menu.new_game_button)
	await _capture("confirm")
	if not _check(menu.new_game_confirm.visible,"protect existing save"): return
	if not _check(menu.new_game_confirm.get_cancel_button().has_focus(), "cancel focused by default"): return
	menu.new_game_confirm.get_cancel_button().pressed.emit()
	await _frames(5)
	if not _check(not menu.new_game_confirm.visible and saved == FileAccess.get_file_as_bytes(_checkpoint_path),"cancel preserves save"): return
	await _press(menu.continue_button)
	await _frames(22)
	if not _check(get_tree().current_scene.scene_file_path == "res://counter/prologue.tscn" and GameState.story.run.page == 1,"resume page two"): return
	await _press(get_tree().current_scene.forward)
	if not await _resume_page(3): return
	for page in range(4,GameState.story.edition.prologue.size()+1):
		await _press(get_tree().current_scene.forward)
		if not await _resume_page(page): return
	await _press(get_tree().current_scene.forward)
	await _frames(22)
	get_tree().change_scene_to_file("res://main_menu.tscn")
	await get_tree().scene_changed
	await _frames(6)
	menu = get_tree().current_scene as Menu
	if not _check("Diner entrance" in menu.status_label.text,"completed journal at door"): return
	GameState.start_chapter()
	GameState.saving_enabled = true
	GameState.save_checkpoint("daytime")
	menu._refresh_save_state()
	if not _check("Diner entrance" in menu.status_label.text,"legacy chapter has no journal"): return
	await _press(menu.continue_button)
	if not _check(get_tree().current_scene.scene_file_path == "res://counter/door.tscn","legacy door loads"): return
	print("TITLE_MENU_PASS ",_assertions)
	_exit(0)

func _resume_page(page: int) -> bool:
	_key(KEY_ESCAPE)
	await _frames(6)
	var menu := get_tree().current_scene as Menu
	for i in 2:
		if not _check(menu.status_label.text.ends_with(tr("序章 %d") % page), "page %d / %s" % [page,GameState.language]): return false
		menu._switch_language()
		await _frames(3)
	await _press(menu.continue_button)
	await _frames(22)
	return _check(get_tree().current_scene.scene_file_path == "res://counter/prologue.tscn" and GameState.story.run.page == page - 1,"load journal page %d" % page)
