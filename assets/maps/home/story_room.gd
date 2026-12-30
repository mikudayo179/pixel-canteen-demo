extends "res://assets/maps/home/interior.gd"

# Only the mainline Home uses this room. The playable apartment still owns
# its clock, terminal, mailbox and movement. No transcript is copied here.
const Layer = preload("res://assets/maps/home/story_layer.gd")
const LAYERS := ["Night","Traffic","Terminal","Display","Recorder","Glass","Meter","FarPalm","NearPalm","Alarm"]
const STOP := 0.57
const PULSES := [0.64,0.94]
const CONTACT := Vector2i(94,107)
var page := ""
var line := 0
var elapsed := 0.0
var pulse_count := 0
var traffic := ""
var display := ""
var recording := ""
var meter := 0
var pressing := false
var waking := false
var lamp := 0.0

func _ready() -> void:
	for id in LAYERS:
		var part := Layer.new()
		part.name = id
		add_child(part)
		if id in ["FarPalm","NearPalm"]:part.position = CONTACT
	if has_node("Resident"):move_child($Resident,$NearPalm.get_index())
	visibility_changed.connect(_sync)
	_sync()

func _sync() -> void:
	set_process(is_visible_in_tree())

# The street clock can still be showing Wednesday morning during a memory.
func _morning() -> bool:
	return false

func _has_photo() -> bool:
	# Main menu rehearsal has no active shift but uses the same old photo.
	return true

func _monitor() -> void:
	pass

func _monitor_light() -> void:
	pass

func present(flow, advancing: bool) -> void:
	set_shot(flow.state.id,flow.state.line,flow.state.seen.size(),advancing)
	var actor = $Resident
	var dreaming := page=="dream"
	actor.position = Vector2(116,79) if dreaming else Vector2(215,90)
	actor.look = -1 if dreaming else 1
	actor.modulate = Color("bebcd1") if dreaming and not waking else Color.WHITE
	actor.set_process(not pressing)
	actor.visual.activity = ""
	if pressing:
		# The middle home inspection frame has the palm at (-22,+28).
		actor.visual.track.select("inspect",true)
		actor.visual.track.advance(0.60)
		actor.queue_redraw()
		return
	if page=="hole" or (page=="home" and line==3) or (page=="tape" and line==1):
		actor.visual.activity = "pc"
	actor.visual.update(0,actor.position,0,false,actor.look,actor.speaking)

func set_shot(id: String, cursor: int, seen: int, advancing := false) -> void:
	page = id
	line = cursor
	# Previous and checkpoint restore show the settled state without replaying sounds.
	elapsed = 0.0 if advancing else 2.0
	pulse_count = 0 if advancing else PULSES.size()
	var dreaming := id=="dream"
	var late := id in ["record","tape"]
	traffic = ""
	display = ""
	recording = ""
	meter = 0
	waking = dreaming and line==3
	pressing = dreaming and line>=2
	self_modulate = Color("65658a") if dreaming else (Color("8b8aaa") if late else Color("a9a1b5"))
	match id:
		"home":display = "dim" if line>=4 else "reply"
		"hole":display = ["reason","returned","aligned"][clampi(seen,0,2)]
		"dream":meter = 1 if line==0 else 2
		"record":
			display = "letter"
			if line==2:
				recording = "start"
				traffic = "stop"
		"tape":
			display = "reply" if line==3 else "letter"
			recording = ["first","clear","second","local"][line]
			if line==1:traffic = "pass"
	$Traffic.visible = traffic!=""
	$Display.visible = display!=""
	$Recorder.visible = recording!=""
	$Glass.visible = dreaming
	$Meter.visible = dreaming
	$NearPalm.visible = pressing
	$FarPalm.visible = pressing
	$Alarm.visible = waking
	_update_layers()
	for id_name in LAYERS:get_node(id_name).queue_redraw()

func _process(delta: float) -> void:
	super(delta)
	elapsed += delta
	if traffic=="stop" and pulse_count<PULSES.size() and elapsed>=PULSES[pulse_count]:
		GameState.sound.blip(1.28,1)
		pulse_count += 1
	_update_layers()

func _update_layers() -> void:
	lamp = 0.0
	if $Traffic.visible:
		for moment in PULSES:
			if traffic=="stop" and elapsed>=moment and elapsed<moment+0.14:lamp = 1.0
		$Traffic.queue_redraw()
	if $Recorder.visible and recording!="local":$Recorder.queue_redraw()
	if page!="dream":return
	if line==1:
		meter = 1 if elapsed<0.42 else 2
		$Meter.queue_redraw()
	if pressing:
		var gap := 0 if waking else roundi(5.0*maxf(0.0,1.0-elapsed/0.32))
		$FarPalm.position.x = CONTACT.x-gap
	var opacity := 1.0-smoothstep(0.10,0.82,elapsed) if waking else 1.0
	for layer in [$Glass,$Meter,$FarPalm,$NearPalm]:
		layer.modulate.a = opacity
	if waking:
		self_modulate = Color("b4979b").lerp(Color("65658a"),opacity)
		$Alarm.queue_redraw()
