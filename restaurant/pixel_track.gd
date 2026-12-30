extends RefCounted

# An exported clip is a list of atlas cells. Time drives gestures, distance drives steps.
static var atlas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/characters/luwen/atlas.json"))
var view: Dictionary
# Optional compact artwork keeps the base clip, timing and frame cursor.
var frame_offsets := {}
var name := ""
var clip: Dictionary
var index := 0
var elapsed := 0.0
var period := 0.0
var cell: int:
	get: return int(clip.cells[index])

func _init(which: String, source: Dictionary = atlas) -> void:
	view = source[which]

func select(event: String, restart := false) -> void:
	var next: String = view.events[event]
	if name == next and not restart:
		return
	name = next
	clip = view.clips[name]
	# Begin a stride close to the standing silhouette instead of starting at full extension.
	index = int(clip.get("entry",0))
	elapsed = 0.0
	period = 0.0
	for ms in clip.ms:
		period += float(ms)

# True only when a non-looping clip has reached its end.
func advance(delta: float, pixels := 0.0) -> bool:
	elapsed += pixels * period / float(clip.stride) if clip.has("stride") else delta * 1000.0
	if elapsed >= period and clip.loop:
		elapsed = fmod(elapsed,period)
	while elapsed >= float(clip.ms[index]):
		elapsed -= float(clip.ms[index])
		if index + 1 == clip.cells.size():
			if not clip.loop:
				return true
			index = 0
		else:
			index += 1
	return false

func region() -> Rect2:
	var size := Vector2(view.cell[0],view.cell[1])
	var columns := int(view.columns)
	var at := cell
	if not frame_offsets.is_empty():
		columns = 16
		at = int(frame_offsets[name])+index
	return Rect2(Vector2(at % columns, floori(float(at)/columns))*size, size)
