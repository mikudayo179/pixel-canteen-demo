extends RefCounted

# Writer-facing labels are per character. Never resolve an arbitrary atlas
# event from a line of dialogue, or let a listener use a speaking clip.
static var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/characters/expressions.json"))

static func cue(row: Dictionary, field: String, actor_id: String) -> String:
	var values = row.get(field)
	if not values is Dictionary:
		return ""
	var label = values.get(actor_id)
	return label.strip_edges() if label is String else ""

static func resolve(row: Dictionary, actor_id: String, speaking: bool, view: Dictionary, direction := "") -> String:
	var label := cue(row,"expressions",actor_id)
	if label.is_empty():return ""
	var group := "speaker" if speaking else "listener"
	var event: String = catalog.get(actor_id,{}).get(group,{}).get(label,"")
	if event.is_empty():return ""
	if not direction.is_empty():event += "_" + direction
	var tag: String = view.events.get(event,"")
	return event if view.clips.has(tag) else ""
