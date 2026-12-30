extends RefCounted

# These are past visits, not room-wide uniforms. sign and agent revisit
# the same office in the present. The old harbour scenes precede the film.
const PAGES := {
	"luwen":["seven","blanket","report","six","reply"],
	"han":["seven","blanket","report"],
	"minato":["flat","shoes","ladder"],
	"mei":["shoes"],
	"saeki":["ladder"],
}
const SHEETS := {
	"luwen":preload("res://assets/characters/luwen/past.png"),
	"han":preload("res://assets/characters/han/past.png"),
	"minato":preload("res://assets/characters/minato/past.png"),
	"mei":preload("res://assets/characters/mei/past.png"),
	"saeki":preload("res://assets/characters/shuichi/past.png"),
}
static var first: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/characters/flashbacks.json"))

static func dress(page: String, id: String, track, regular: Texture2D) -> Texture2D:
	if page in PAGES.get(id,[]):
		track.frame_offsets = first["shuichi" if id=="saeki" else id]
		return SHEETS[id]
	track.frame_offsets = {}
	return regular
