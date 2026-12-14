extends GridContainer

# Day and night share the same gains and display them each time a menu opens.
func _ready() -> void:
	name = "Volume"
	columns = 3
	add_theme_constant_override("h_separation", 14)
	add_theme_constant_override("v_separation", 12)
	for kind in ["music", "effects"]:
		var label := Label.new()
		label.text = tr("音乐") if kind == "music" else tr("音效")
		label.add_theme_color_override("font_color", Color("#ffe5ae"))
		add_child(label)
		var slider := HSlider.new()
		slider.name = kind
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.custom_minimum_size = Vector2(160, 28)
		slider.max_value = 100
		add_child(slider)
		var amount := Label.new()
		amount.custom_minimum_size.x = 48
		add_child(amount)
		slider.value_changed.connect(_adjust.bind(kind, amount))
	visibility_changed.connect(_sync)
	_sync()

func _sync() -> void:
	if not is_visible_in_tree():
		return
	for kind in ["music", "effects"]:
		var slider := get_node(kind) as HSlider
		slider.value = roundf(GameState.sound.get(kind) * 100.0)
		_adjust(slider.value, kind, get_child(slider.get_index() + 1))

func _adjust(value: float, kind: String, amount: Label) -> void:
	GameState.sound.set_volume(kind, value * 0.01)
	amount.text = "%d%%" % int(value)
