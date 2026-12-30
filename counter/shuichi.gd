extends RefCounted

# Only the scene moves the actor. The artwork follows its position, choices
# and existing save cursor. saeki.json belongs to the story, not the atlas.
const Track = preload("res://restaurant/pixel_track.gd")
const Expressions = preload("res://restaurant/expressions.gd")
const ID := "saeki"
const SHEET = preload("res://assets/characters/shuichi/side.png")
const BACK = preload("res://assets/characters/shuichi/side-back.png")
const FRONT = preload("res://assets/characters/shuichi/side-front.png")
const LEDGER = preload("res://assets/characters/shuichi/ledger.png")
const CLOTH = preload("res://assets/characters/shuichi/cloth.png")
const SPLIT := ["page_right","close_right","pail_left","open_right","still_right","place_right",
	"bring_right","wipe_right","return_left","tuck_right","dishes_right","serve_right"]
const TASKS := ["settle","page","chin","glance","rise","pail","open","still","place","wipe","tuck","dishes","close"]
static var atlas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/characters/shuichi/atlas.json"))
var track := Track.new("side",atlas)
var _offset := -Vector2(track.view.origin[0],track.view.origin[1])
var _portrait := false
var portrait_sheet := SHEET
var seated := false
var ledger_open := false
var _cloth := "belt"
var _task := ""
var _expression := ""
var _direction := "right"
var _restart := false
var _restoring := false
var _serving := false
var _at := Vector2(94,58)

func _init(context: String) -> void:
	_portrait = context=="portrait"
	track.select("idle_left" if _portrait else "idle_right")

func _remember(action: String) -> void:
	match action:
		"settle":
			seated = true
			ledger_open = true
		"rise","pail":
			seated = false
		"open","still","wipe":
			_cloth = "hand"
		"place":
			_cloth = "counter"
		"tuck":
			_cloth = "belt"
		"close":
			ledger_open = false

func restore(rows: Array, cursor: int, selected: Callable) -> void:
	var last_task := ""
	for i in range(mini(cursor,rows.size())):
		var row: Dictionary = rows[i]
		if row.has("gestures") and selected.call(row):
			var event := Expressions.cue(row,"gestures",ID)
			if event in TASKS:
				_remember(event)
				last_task = event
	if _cloth=="hand":
		_task = last_task
		track.select(_task)
		track.advance(track.period/1000.0)
	_restoring = cursor<rows.size() and rows[cursor].has("text")

# The creak and the pause happen during stage delays before their captions.
func stage(event: String) -> void:
	_serving = event=="water"
	if event=="water" or event=="end":
		_task = ""
		seated = false
	if event in ["open","still","wipe"]:
		_start(event)

func _start(event: String) -> void:
	_remember(event)
	_task = event
	_restart = true

func caption(row: Dictionary, speaking: bool, look: int) -> void:
	var action := Expressions.cue(row,"gestures",ID)
	_direction = "left" if (look<0 or action=="door") and action!="bar" else "right"
	_expression = Expressions.resolve(row,ID,speaking,track.view,_direction)
	if _expression!="" and seated:
		_expression = "book_"+_expression
	if action in TASKS:
		if _task!=action:
			_start(action)
		if _restoring:
			track.select(action,true)
			track.advance(track.period/1000.0)
			_restart = false
	elif _expression!="":
		_restart = true
	_restoring = false

func end_caption() -> void:
	_expression = ""
	_restart = false
	# Until the cloth is folded again it stays in the same pair of hands.
	if _task not in ["open","still","wipe"]:
		_task = ""

func _walk(actor, delta: float, dx: float) -> void:
	if is_zero_approx(dx):return
	var gait := "walk_left" if dx<0 else "walk_right"
	if _serving and dx>0 and actor.position.x>=121 and actor.position.x<=194:
		gait = "serve"
	elif _task=="wipe":
		gait = "bring"
	elif _task=="tuck":
		gait = "return"
	elif _task=="place":
		# Two short steps behind the counter, grip still locked at the creak.
		track.select("still")
		track.advance(delta)
		return
	var phase := track.index
	var elapsed := track.elapsed
	var same_stride: bool = track.clip.has("stride") and track.clip.dir==("left" if dx<0 else "right")
	track.select(gait)
	if same_stride:
		track.index = phase
		track.elapsed = elapsed
	track.advance(delta,absf(dx))

func update(actor,delta: float,dx: float,walking: bool,turned := false) -> void:
	if _portrait:
		if walking:
			_walk(actor,delta,dx)
		elif track.clip.has("stride"):
			track.select("idle_left" if track.clip.dir=="left" else "idle_right")
		else:
			track.advance(delta)
		return
	_at = actor.position.round()
	if walking:
		_walk(actor,delta,dx)
		return
	var event := _task if _task!="" else _expression
	if event.is_empty() and turned and not ledger_open and not actor.speaking and actor.look==0:
		event = "away"
	if event.is_empty():
		var direction := "left" if actor.look<0 else "right"
		var idle := "read" if seated else "idle"
		var talk := "book_speak" if seated else "speak"
		event = (talk if actor.speaking else idle)+"_"+direction
	track.select(event,_restart)
	_restart = false
	var finished := track.advance(delta)
	if finished and _task!="" and _task not in ["open","still","wipe"]:
		_task = ""

func cloth_on_bar() -> bool:
	if track.name=="place_right":return not track.clip.held[track.index]
	if _task=="place":return false
	return _cloth=="counter"

func book_on_bar() -> bool:
	return ledger_open and track.name not in ["page_right","close_right"]

# Handle position during the lift. A negative y hides the pail below the
# worktop. Once released the same old bucket stays at the umbrella hook.
func pail_top() -> Vector2:
	if _task=="pail":
		if track.name!="pail_left" or track.index<5:return Vector2(0,-1)
		if track.index<16:
			var grip: Array = track.clip.grip[track.index]
			return _at+Vector2(grip[0],grip[1]+19)
	return Vector2(77,153)

func draw_body(actor: Node2D) -> void:
	var rect := track.region()
	# The staff floor ends behind the bar. At the doorway the left boot
	# would otherwise show in the narrow gap between the wood and the wall.
	if not _portrait:rect.size.y = 109-_at.y-_offset.y
	var split := track.name in SPLIT or _cloth!="belt"
	actor.draw_texture_rect_region(BACK if split else portrait_sheet,Rect2(_offset,rect.size),rect)

func draw_work(props: Node2D) -> void:
	if book_on_bar():props.draw_texture(LEDGER,Vector2(90,106))
	if cloth_on_bar():props.draw_texture(CLOTH,Vector2(93,112))
	if track.name in SPLIT:
		var rect := track.region()
		props.draw_texture_rect_region(FRONT,Rect2(_at+_offset,rect.size),rect)
