extends "res://restaurant/shifts/daytime.gd"

const NEIGHBOR_POSITION := Vector2(403,327)
const ERRAND := "rice_run"
@onready var choice := preload("res://counter/choice.gd").new()
@onready var neighbor := preload("res://counter/neighbor.gd").new()
var _moved := false

func _ready() -> void:
	super()
	prep_panel.autosave = true
	$Map/Scenery.hide()
	$Map/CollectionPlots/PlotALabel.text = tr("种植架")
	$Map/CollectionPlots/PlotBLabel.text = tr("养殖池")
	$Map/Merchant/MerchantLabel.text = tr("地下市场")
	$Map/Merchant/PricesLabel.text = tr("楼梯")
	$Map/CanteenEntrance/EntranceLabel.text = tr("进店")
	$HUD/HeaderBand.color = Color("#10192b")
	$HUD/FooterBand.color = Color("#10192b")
	for label in $Map.get_children():
		if label is Label:
			label.text = tr("菌房") if label.position.x < 500 else tr("旧货棚")
	neighbor.position = NEIGHBOR_POSITION
	neighbor.z_index = 2
	neighbor.scale = Vector2(2,2)
	get_node(GameState.world.maps[GameState.world.npcs.neighbor.scene].node).add_child(neighbor)
	$HUD.add_child(choice)
	choice.visibility_changed.connect(_sync_footer)
	choice.answered.connect(_answer)
	if GameState.stamina >= 0:
		stamina = mini(GameState.stamina,max_stamina)
	for spot: Node2D in collection_spots.get_children():
		if spot.position in GameState.harvested:
			spot.queue_free()
	_show_map(GameState.current_map, true)
	if GameState.player_position != Vector2.ZERO:
		var entry: Array = GameState.world.maps[GameState.current_map].entry
		player.position = player._navigation.restore_position(GameState.player_position,Vector2(entry[0],entry[1]))
	_save()

func _sync_footer() -> void:
	# The dialogue covers the middle of the footer, leaving both ends exposed.
	status_label.visible = not choice.visible
	$HUD/QuickBar.visible = not choice.visible

func _process(delta: float) -> void:
	if choice.visible:
		return
	super(delta)
	if player.controls_enabled:
		neighbor.watch_player(player.position)
	if _transitioning:
		return
	# Save once when a walk ends, never once per frame.
	if not player.velocity.is_zero_approx():
		_moved = true
	elif _moved:
		_moved = false
		_save()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready() and not _transitioning:
		_save()

func _save() -> bool:
	GameState.stamina = stamina
	GameState.player_position = player.position
	if GameState.save_checkpoint("daytime") != OK:
		status_label.text = tr("暂时无法存档，请检查磁盘。")
		return false
	return true

func _unhandled_input(event: InputEvent) -> void:
	if choice.visible:
		return
	if not (_transitioning or letter.visible or prep_panel.visible) and event.is_action_pressed("interact"):
		if not market.visible and _is_near(neighbor,60):
			_speak()
			return
	super(event)

func _route_click(point: Vector2) -> void:
	if not market.visible and Rect2(neighbor.position-Vector2(30,54),Vector2(60,78)).has_point(point):
		player.walk_to(neighbor.position,neighbor,54)
		return
	super(point)

func _on_arrival(target: Node2D) -> void:
	if target == neighbor and _is_near(neighbor,60):
		_speak()
	else:
		super(target)

func _hint_position() -> Vector2:
	if not market.visible and _is_near(neighbor,60):
		# Keep the label on the path, away from the crops and both faces.
		var side := 1 if player.position.x >= neighbor.position.x else -1
		return Vector2(_usual_hint.x + side * 84,neighbor.position.y - player.position.y - 14)
	return super()

func _get_interaction_hint() -> String:
	if market.visible and _is_near(exit_gate,56):
		return tr("[E] 返回街区")
	if not market.visible and _is_near(neighbor,60):
		return tr("[E] 交谈")
	return super()

func _speak() -> void:
	var request: Dictionary = GameState.world.requests[ERRAND]
	var npc: Dictionary = GameState.world.npcs[request.issuer]
	if not npc.interactable or npc.scene != GameState.current_map:
		return
	player.controls_enabled = false
	player.set_interaction_hint("")
	var state: String = GameState.requests[ERRAND]
	var options := {}
	if state == "unaccepted":
		options = {"refused":tr("拒绝"),"accepted":tr("接受")}
	elif state == "in_progress":
		options = {"completed":tr("交给街坊")}
	var title := tr(npc.name) + "    /    " + tr(request.name) + "    +$%d" % int(request.reward.money)
	neighbor.set_talking(true)
	choice.present(title,tr(GameState.world.dialogue[npc.dialogue][state]),options)

func _answer(id: String) -> void:
	neighbor.set_talking(false)
	player.controls_enabled = true
	if id.is_empty():
		return
	if not GameState.respond(ERRAND,id):
		status_label.text = tr("还缺大米。")
		return
	var request: Dictionary = GameState.world.requests[ERRAND]
	var npc: Dictionary = GameState.world.npcs[request.issuer]
	status_label.text = tr(request.description) if id == "accepted" else tr(GameState.world.dialogue[npc.dialogue][id])
	if id == "completed":
		neighbor.play("receive")
		status_label.text += "   +$%d" % int(request.reward.money)
	neighbor.queue_redraw()
	_refresh_hud()
	_save()

func _switch_market(entering: bool) -> void:
	_show_map("underground" if entering else "street")
	_save()

func _show_map(id: String, restoring := false) -> void:
	var maps: Dictionary = GameState.world.maps
	if id not in GameState.unlocked_maps:
		return
	if not restoring:
		if id not in maps[GameState.current_map].exits:
			return
		GameState.visit(id)
		GameState.spend_minutes(10)
		GameState.transition(GameState.place_name("daytime",id))
		GameState.chime("open")
	if id == "underground":
		GameState.sound.change_theme("underground",1.0,0.12)
	else:
		GameState.sound.change_theme("day")
	for key: String in maps:
		get_node(maps[key].node).visible = key == id
	var spec: Dictionary = maps[id]
	player.collision_mask = int(spec.layer)
	if not restoring or id != "street":
		player.position = Vector2(spec.entry[0],spec.entry[1])
	player.configure_room(get_node(spec.node))
	player.set_interaction_hint("")
	neighbor.queue_redraw()
	status_label.text = tr("向北去市场，向南开店。点击街坊交谈。")
	if id == "underground":
		var seller: Dictionary = GameState.world.npcs.seller
		status_label.text = tr(seller.name) + "    /    " + tr(GameState.world.dialogue[seller.dialogue])
	_refresh_hud()

func _collect(spot: Node2D) -> void:
	var previous := stamina
	super(spot)
	if stamina < previous:
		GameState.harvested.append(spot.position)
		GameState.spend_minutes(15)
		_refresh_hud()
		_save()

func _on_panel_changed(message: String) -> void:
	if prep_panel.visible and prep_panel.panel_kind == "shop":
		GameState.spend_minutes(5)
	super(message)
	_save()

func _open_panel(kind: String) -> void:
	if choice.visible or (kind == "shop" and not GameState.world.npcs.seller.interactable):
		return
	if kind == "pause":
		_save()
	super(kind)

func _on_panel_closed() -> void:
	super()
	GameState.save_options()

func _refresh_hud() -> void:
	$HUD/InventoryLabel.refresh(stamina, max_stamina)

func _change_scene(path: String) -> void:
	if _transitioning:
		return
	if not _save():
		prep_panel.show_notice(status_label.text)
		return
	if path != "res://restaurant/shifts/nighttime.tscn":
		GameState.save_options()
		super(path)
		return
	_transitioning = true
	player.controls_enabled = false
	var curtain := ColorRect.new()
	curtain.color = Color("#141627")
	curtain.size = Vector2(1152,648)
	curtain.modulate.a = 0
	$HUD.add_child(curtain)
	await create_tween().tween_property(curtain,"modulate:a",1.0,0.35).finished
	curtain.queue_free()
	GameState.begin_service()
	var result := GameState.enter_stage()
	if result != OK:
		GameState.load_checkpoint()
		_transitioning = false
		player.controls_enabled = true
		status_label.text = tr("无法切换场景：%s") % error_string(result)
