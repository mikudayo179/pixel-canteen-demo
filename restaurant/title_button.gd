extends Button

# The same focus indicator follows the mouse, keyboard and controller.
const ICONS := preload("res://assets/title/actions.svg")
@export_enum("Journal", "Continue", "Replay", "Film", "Settings", "Exit", "Globe", "Back") var glyph := 0
@onready var detail := get_node_or_null("Detail") as Label

func _ready() -> void:
	var texture := AtlasTexture.new()
	texture.atlas = ICONS
	texture.region = Rect2(24 * glyph, 0, 24, 24)
	icon = texture
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	focus_entered.connect(_refresh)
	focus_exited.connect(_refresh)
	_refresh()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and not event.relative.is_zero_approx() and not disabled:
		grab_focus()

func _refresh() -> void:
	var active := has_focus()
	var ink := Color("321d26") if active else Color("f9ebd5")
	var accent := ink if active else Color("ffb36c")
	for state in ["normal", "hover"]:
		add_theme_stylebox_override(state, get_theme_stylebox("lit" if active else "idle"))
	add_theme_color_override("icon_normal_color", accent)
	for state in ["color", "hover_color", "focus_color", "pressed_color"]:
		add_theme_color_override("font_" + state, ink)
		if state != "color":
			add_theme_color_override("icon_" + state, accent)
	if detail:
		detail.add_theme_color_override("font_color", Color("623527") if active else Color("a8bdd2"))
