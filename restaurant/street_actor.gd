extends Node2D

# A fixed, front-facing performance on the same pixel grid as the day player.
const Track = preload("res://restaurant/pixel_track.gd")
var track: Track
var sheet: Texture2D
var origin: Vector2

func _init(id: String, texture: Texture2D) -> void:
	sheet = texture
	var atlas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/characters/%s/atlas.json" % id))
	track = Track.new("street",atlas)
	origin = Vector2(track.view.origin[0],track.view.origin[1])
	play("idle")
	visibility_changed.connect(_reset_pose)

func play(action: String) -> void:
	track.select(action,true)
	queue_redraw()

func rest() -> void:
	play("idle")

func _reset_pose() -> void:
	if not is_visible_in_tree():
		play("idle")

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var previous := track.cell
	if track.advance(delta):
		rest()
	elif track.cell != previous:
		queue_redraw()

func _draw() -> void:
	var frame := track.region()
	draw_texture_rect_region(sheet,Rect2(-origin,frame.size),frame)
