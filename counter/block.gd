extends "res://counter/street.gd"

const SITES := {
	"repair":[Rect2(135,350,360,160), Vector2(315,494), "废弃维修站"],
	"clinic":[Rect2(648,350,360,160), Vector2(828,494), "地下诊所"],
	"home":[Rect2(161,84,225,48), Vector2(274,122), "住所"],
	"transit":[Rect2(766,84,225,48), Vector2(878,122), "中层换乘站"]
}
# Full and harvested racks share a footprint. Keep a walkable row at y=296
# between the left rack and the neighbor, even with the player hull inflated.
const RACKS := [Rect2(144,160,348,122),Rect2(656,160,348,122)]
const STAIR_SIGN := Rect2(504,78,144,30)
const DOOR := Rect2(488,486,176,82)
var markers := {}
var story_button: Button
var story := GameState.story

func _draw_weather() -> void:
	if story.run.is_empty():
		return
	var haze := CanvasModulate.new()
	haze.color = Color("ced2e3") if story.weather()=="overcast" else Color("fffee8")
	$Map.add_child(haze)

func _ready() -> void:
	# Build physical walls before the existing walk grid reads the collision shapes.
	# Keep the north passage continuous between the wall sign and the top step.
	var stairs := RectangleShape2D.new()
	stairs.size = Vector2(104,72)
	$Map/Merchant/CollisionShape2D.shape = stairs
	$Map/Merchant/CollisionShape2D.position.y = -5
	$Map/Merchant/MerchantLabel.position.y = STAIR_SIGN.position.y+2-merchant.position.y
	var fixtures := StaticBody2D.new()
	$Map.add_child(fixtures)
	var areas := RACKS + [DOOR,Rect2(96,80,960,30),
		Rect2(NEIGHBOR_POSITION-Vector2(13,16),Vector2(26,32))]
	for key in ["repair","clinic"]:
		var site: Rect2 = SITES[key][0]
		# The shop steps and the pavement in front of the diner meet at y=472.
		areas.append(site.grow_individual(-5,-4,-5,-50))
	for area: Rect2 in areas:
		var collider := CollisionShape2D.new()
		var bounds := RectangleShape2D.new()
		bounds.size = area.size
		collider.position = area.get_center()
		collider.shape = bounds
		fixtures.add_child(collider)
	# The interaction anchors still identify the ingredients in old saves.
	# Both aisles (y=144 and y=296) must reach the trays centered at y=228.
	collect_distance = 88
	return_distance = 68
	super()
	_draw_weather()
	if story.mainline_available():
		var quick := $HUD/QuickBar
		story_button = quick.get_node("BagButton").duplicate(0)
		story_button.name = "Mainline"
		story_button.text = tr("J · 周三之约") if story.run.get("skipped_meeting",false) and not story.run.has("mainline") else tr("J · 主线故事")
		story_button.visible = not market.visible
		quick.add_child(story_button)
		quick.move_child(story_button,0)
		story_button.pressed.connect(_follow_story)
	$Map/CollectionPlots/PlotBLabel.text = tr("生鲜货箱")
	$Map/Block.build(self)
	for key: String in SITES:
		var marker := Marker2D.new()
		marker.position = SITES[key][1]
		$Map.add_child(marker)
		markers[key] = marker
		var area: Rect2 = SITES[key][0]
		var sign := Label.new()
		sign.position = area.position + Vector2(0,6)
		sign.size = Vector2(area.size.x,30)
		sign.add_theme_font_size_override("font_size",18)
		if key in ["home","transit"]:
			sign.position = Vector2(area.position.x-9,76)
			sign.size.x = 98
			sign.add_theme_font_size_override("font_size",16)
		sign.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sign.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sign.add_theme_constant_override("outline_size",5)
		sign.add_theme_color_override("font_outline_color",Color("171829"))
		sign.add_theme_color_override("font_color",Color("85ffe5" if key=="clinic" else "ffda9b"))
		sign.text = tr(SITES[key][2])
		$Map.add_child(sign)

func _show_map(id: String, restoring := false) -> void:
	super(id,restoring)
	if story_button:
		story_button.visible = not market.visible
	if id=="street":
		if story.visit_pending():
			$Map/CanteenEntrance/EntranceLabel.text = tr("见林澄")
			status_label.text = story.objective()
		else:
			var objective := story.objective()
			status_label.text = tr("北边采购，南边开店。") if objective==tr("备好食材，回食堂营业。") else objective

	# Returning with a purchase need not replace the appointment objective.
	if GameState.requests.get(ERRAND)=="in_progress":
		if id=="street" and GameState.inventory.get("rice",0)>0:
			status_label.text = tr("米带回来了，交给街坊吧。") + "    /    " + story.objective()
		elif id=="underground" and GameState.inventory.get("rice",0)==0:
			status_label.text = tr("顺路带米") + "    /    " + status_label.text

func _populate_collection_spots() -> void:
	var produce := ["greens","chili","mushroom","fish","egg","pork"]
	for i in produce.size():
		var key: String = produce[i]
		var x := (206 if i<3 else 718) + 112*(i%3)
		_add_collection_spot(key,GameState.catalog.ingredients[key],Vector2(x,228))

func _follow_story() -> void:
	if _transitioning or market.visible or choice.visible or letter.visible or prep_panel.visible or not story.mainline_available():
		return
	player.cancel_walk()
	if _save():
		_transitioning = story.toggle_mainline(true) == OK
		if not _transitioning:
			status_label.text = tr("无法进入食堂，请重试。")

# The north passage has a wall side and a tray side. Keep the same
# target for the hint and E, including after harvesting the last tray.
func _near_site(key: String) -> bool:
	if not _is_near(markers[key],52):return false
	if key in ["home","transit"] and player.position.y>144:
		return _find_nearest_spot()==null
	return true

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_J:
		_follow_story()
		return
	if not (_transitioning or market.visible or choice.visible or letter.visible or prep_panel.visible) and event.is_action_pressed("interact"):
		for key: String in markers:
			if _near_site(key):
				_visit(key)
				return
	super(event)

func _route_click(point: Vector2) -> void:
	if not market.visible:
		# The two lit lanterns project beyond the central door. The area
		# between them and the two shop steps remains walkable.
		if Rect2(477,504,24,45).has_point(point) or Rect2(648,504,24,45).has_point(point):
			player.walk_to(canteen_entrance.position,canteen_entrance,return_distance)
			return
		if STAIR_SIGN.has_point(point):
			player.walk_to(merchant.position,merchant,MERCHANT_DISTANCE)
			return
		for key: String in SITES:
			if SITES[key][0].has_point(point):
				player.walk_to(markers[key].position,markers[key],44)
				return
	super(point)

func _on_arrival(target: Node2D) -> void:
	if target in markers.values() and _is_near(target,52):
		_visit(markers.find_key(target))
	else:
		super(target)

func _process(delta: float) -> void:
	super(delta)
	if market.visible:
		market.get_node("Captions").at_exit = _is_near(exit_gate,56)

func _hint_position() -> Vector2:
	if market.visible and _is_near(exit_gate,56):
		# Keep the action on the mat, clear of the head at both ends of the steps.
		return Vector2(_usual_hint.x+exit_gate.position.x,360)-player.position
	# Keep the door, seal and name visible even on approach from the west.
	if not market.visible:
		if player.position.y<170 and _is_near(merchant,MERCHANT_DISTANCE):
			return Vector2(_usual_hint.x,22)
		for key in ["home","transit"]:
			if _near_site(key):
				var x := 404 if key=="home" else 980
				return Vector2(_usual_hint.x+x,76)-player.position
		if player.position.y<160 and _find_nearest_spot():
			return Vector2(_usual_hint.x,22)
	return super()

func _get_interaction_hint() -> String:
	if not market.visible and _is_near(merchant,MERCHANT_DISTANCE):
		return "[E] " + tr("地下市场")
	if not market.visible and story.visit_pending() and _is_near(canteen_entrance,return_distance):
		return tr("[E] 赴约  ·  林澄  %s") % story.tuesday.quest.time
	if not market.visible:
		for key: String in markers:
			if _near_site(key):
				return "[E] " + tr(SITES[key][2])
	return super()

func _visit(key: String) -> void:
	if _transitioning or prep_panel.visible or choice.visible or market.visible:
		return
	player.cancel_walk()
	player.controls_enabled = false
	player.set_interaction_hint("")
	var title := tr(SITES[key][2])
	var legacy_hint: String = "  " + story.objective() if story.run.is_empty() else ""
	match key:
		"home":
			choice.present(title,tr("回去看看电脑？白天仍然可以出门。"),{"home":tr("回住所")})
		"transit":
			choice.present(title,tr("检修中。换乘闸机暂时关闭。"))
		"repair":
			if story.quest=="in_progress":
				choice.present(title,tr("有台旧设备的供电仓还完好。搜索需要 30 分钟。"),{"search":tr("搜索设备")})
			else:
				choice.present(title,tr("卷帘门下堆着拆过的旧机箱。") + legacy_hint)
		"clinic":
			if story.quest=="carrying":
				choice.present(title,tr("值班台可以代收这个备用供电模块。"),{"deliver":tr("交付零件")})
			else:
				choice.present(title,tr("手术灯亮着。请在门外等候。") + legacy_hint)

func _answer(id: String) -> void:
	choice.position.y = 0
	if id=="evening":
		player.controls_enabled = true
		story.run.skipped_meeting = true
		_change_scene("res://restaurant/shifts/nighttime.tscn")
		return
	if id=="wait_for_lin":
		_meet_lin()
		return
	if id not in ["search","deliver","home"]:
		super(id)
		return
	player.controls_enabled = true
	if id=="home":
		if _save():
			_transitioning = GameState.visit_apartment(true)==OK
		return
	if id=="search" and story.search():
		GameState.spend_minutes(30)
		GameState.chime("pick")
	elif id=="deliver" and story.deliver():
		GameState.spend_minutes(10)
		GameState.chime("happy")
	status_label.text = story.objective()
	_refresh_hud()
	_save()

# Running out of ingredients should not lock the conversation at closing time.
func _enter_canteen() -> void:
	if _transitioning or choice.visible:
		return
	if story.visit_pending():
		player.cancel_walk()
		player.controls_enabled = false
		player.set_interaction_hint("")
		if story.paced():
			_refresh_hud()
			var when: String = tr("见林澄") + " " + story.tuesday.quest.time if GameState.minute<story.visit_minute() else tr("进去见她")
			choice.present(tr("林澄约了十点五十"),tr("先开店的话，收店时再回想上午的事。") + "\nEsc · " + tr("继续备货"),
				{"wait_for_lin":when,"evening":tr("先开店")})
		elif GameState.minute < story.visit_minute():
			choice.present(tr("《序列号》  ·  林澄"),tr("离约定时间还有 %d 分钟。等到她来，还是先去备货？") % (story.visit_minute()-GameState.minute),
				{"wait_for_lin":tr("等到 %s") % story.tuesday.quest.time,"":tr("继续备货")})
		else:
			_meet_lin()
		# Let the player keep sight of the doorstep while deciding.
		if choice.visible:choice.position.y = -238
		return
	GameState.chime("open")
	_change_scene("res://restaurant/shifts/nighttime.tscn")

func _meet_lin() -> void:
	if _transitioning or not story.visit_pending():
		player.controls_enabled = true
		return
	# Time advances through actions, so an exact minute match would lose this event.
	# Arrival opens the choice before the walking autosave can see the stop.
	# Both meeting paths save next, so include the actual doorstep there.
	GameState.player_position = player.position
	var before := GameState.minute
	GameState.minute = maxi(before,story.visit_minute())
	if story.paced():
		# Go directly to the conversation. The old memory room remains a replay.
		GameState.mark_story_event_seen("serial_met")
		story.run.arrival = GameState.minute
		if story.toggle_mainline(true)==OK:
			_transitioning = true
			return
		GameState.minute = before
		story.run.erase("arrival")
		GameState.seen_story_events.erase("serial_met")
		player.controls_enabled = true
		_save()
		return
	GameState.mark_story_event_seen("serial_entered")
	_transitioning = true
	if _save() and GameState.enter_stage()==OK:
		return
	GameState.minute = before
	GameState.seen_story_events.erase("serial_entered")
	_transitioning = false
	player.controls_enabled = true
	status_label.text = tr("无法进入食堂，请重试。")
