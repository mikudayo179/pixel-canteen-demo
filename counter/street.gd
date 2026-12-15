extends "res://daytime.gd"

# A one-night preview has its own in-memory run. V3 saves stay on disk.
func _ready() -> void:
	GameState.saving_enabled = false
	GameState.start_new_game()
	GameState.last_save_error = OK
	super()
	$Map/Scenery.hide()
	$Map/CollectionPlots/PlotALabel.text = tr("种植架")
	$Map/CollectionPlots/PlotBLabel.text = tr("养殖池")
	$Map/Merchant/MerchantLabel.text = tr("市场街")
	$Map/CanteenEntrance/EntranceLabel.text = tr("夜班食堂")
	$HUD/HeaderBand.color = Color("#15202e")
	$HUD/FooterBand.color = Color("#15202e")
	for label in $Map.get_children():
		if label is Label:
			label.text = tr("菌房") if label.position.x < 500 else tr("旧货棚")
	status_label.text = tr("从南门进店。今晚的食材和菜单会带进去，试玩不覆盖存档。")

func _change_scene(path: String) -> void:
	if path != "res://nighttime.tscn":
		super(path)
		return
	_transitioning = true
	player.controls_enabled = false
	var curtain := ColorRect.new()
	curtain.color = Color("#141627")
	curtain.size = Vector2(1152, 648)
	curtain.modulate.a = 0
	$HUD.add_child(curtain)
	var tween := create_tween()
	tween.tween_property(curtain, "modulate:a", 1.0, 0.35)
	await tween.finished
	curtain.queue_free()
	super("res://counter/room.tscn")
