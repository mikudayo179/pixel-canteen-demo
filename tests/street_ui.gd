extends "res://tests/street_people.gd"

const Block = preload("res://counter/block.gd")
const Header = preload("res://counter/street_header.gd")

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://street_ui_%d_%d.cfg" % [OS.get_process_id(),Time.get_ticks_usec()]
	GameState.checkpoint_path = _checkpoint_path
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg == "--en": GameState.set_language("en")
		if arg.begins_with("--capture="): _capture_dir = arg.trim_prefix("--capture=")
	await _open_day()
	await _capture("street")
	var header := day.inventory_label as Header
	if not _check(header.text == tr("街区") and header.capacity == day.max_stamina,"street header"): return
	for key: String in ["home","transit","clinic","repair"]:
		var area: Rect2 = Block.SITES[key][0]
		var title := tr(Block.SITES[key][2])
		await _go(day.player,area.get_center())
		if not _check(day.choice.visible and day.choice.title.text == title, "click " + key): return
		if not _check(not day.status_label.visible and not day.get_node("HUD/QuickBar").visible, "clear footer under " + key): return
		await _capture(key)
		_key(KEY_ESCAPE)
		await _frames(4)
		_key(KEY_E)
		await _frames(4)
		if not _check(day.choice.visible and day.choice.title.text == title, "E " + key): return
		_key(KEY_ESCAPE)
		await _frames(4)

	if not _check(day.status_label.visible and day.get_node("HUD/QuickBar").visible, "restore footer"): return
	await _go(day.player,Vector2(318,228))
	if not _check(header.stamina == day.stamina and day.stamina < day.max_stamina and header.clock.text.ends_with(GameState.time_text()),"harvest updates energy and clock"): return
	await _capture("harvest")
	for key in [KEY_B,KEY_R,KEY_M,KEY_ESCAPE]:
		_key(key)
		await _frames(6)
		var panel := day.prep_panel
		if not _check(panel.visible and panel._menu_strip.visible == (key == KEY_M), "pinned dishes only on menu"): return
		await _capture(panel.panel_kind)
		if key == KEY_M:
			var slots := panel._menu_strip
			await _press(panel._action_buttons.egg_rice)
			if not _check(not slots.get_child(3).disabled and GameState.active_menu.size()==4,"four slots filled"): return
			await _press(panel._action_buttons.veg_rice)
			if not _check(GameState.active_menu.size()==4 and "veg_rice" not in GameState.active_menu,"upper limit"): return
			for i in 3:
				await _press(slots.get_child(0))
			await _press(slots.get_child(0))
			if not _check(GameState.active_menu == ["egg_rice"] and header.menu.text.ends_with("1/4"),"remove from strip and keep final dish"): return
		_key(KEY_ESCAPE)
		await _frames(6)
	await _go(day.player,day.merchant.position)
	await _frames(22)
	if not _check(header.text == tr("地下市场"), "market name"): return
	var width := header.get_theme_font("font").get_string_size(header.text,HORIZONTAL_ALIGNMENT_LEFT,-1,header.get_theme_font_size("font_size")).x
	if not _check(76 + width < 308, "market name fits before clock"): return
	await _capture("market")
	await _go(day.player,day.vendor.position)
	await _capture("shop")
	await _press(day.prep_panel._action_buttons.rice)
	if not _check(header.wallet.text == "$%d" % GameState.money, "purchase updates balance"): return
	_key(KEY_ESCAPE)
	await _frames(6)
	day = await _reload_at_title() as Street
	if not _check(day.market.visible and GameState.active_menu == ["egg_rice"], "menu saved across reload"): return
	print("STREET_UI_PASS ",_assertions, " ", GameState.language)
	_exit(0)
