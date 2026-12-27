extends "res://tests/counter_story.gd"

# Inventory the actual visible cast (including the bar, room and contact
# layers) after filtering the story. Never reuse the previous line as a save.
const StoryActor = preload("res://counter/story_actor.gd")
const Stage = preload("res://counter/mainline.tscn")
# Review a new on-screen identity even if both forward and resume agree.
# Only actual entrances, shot changes and the doorway wave are expected.
const ARRIVALS := {
	"boxes":["saeki"], "partner":["wei_partner"], "uniform":["fan_box"],
	"shoes":["mei"], "last":["Cook"], "heads":["minato_child","luwen_child"],
	"outside":["Cook"], "curtain":["Owner","Cook"], "depot":["Cook","mei"],
	"terms":["mei"], "shoe":["mei"], "sunday":["qiu"],
	# The intervening lines are other rooms, people or days. At the
	# handoff both people are in frame before the runner lifts the meals.
	"after_c":["bookkeeper","claimant"], "after_b":["advance_guest","minato","qiu"],
	"talk":["courier","open_collar"],
	"roof":["open_collar"], "after_a":["meal_runner"], "payment":["meal_runner","time_buyer"],
	"first":["east_fish"], "flat":["port_guide"], "clock":["fish_carrier"],
	"sell":["meal_runner"], "close":["meal_runner"], "six":["guarantee_chief"]
}
var stage
var flow
var cast
var crew
var count := 0

func _run() -> void:
	get_tree().current_scene = null
	GameState.saving_enabled = false
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
	stage = Stage.instantiate()
	get_tree().root.add_child(stage)
	get_tree().current_scene = stage
	flow = stage.flow
	cast = stage.get_node("Stage/StoryCast")
	crew = stage.get_node("Stage/ChapterCast")
	for id in flow.book:
		if not await _page(id):return
	if not await _examples():return
	print("CONTINUITY_PASS ",flow.book.size()," scenes / ",count," lines including variants")
	_exit(0)

func _visible() -> Array:
	var ids := []
	for actor in stage.bar.get_children()+stage.home.get_children():
		if actor.is_visible_in_tree() and actor.has_method("move_to"):
			ids.append({"Resident":"Cook"}.get(str(actor.name),str(actor.name)))
	for key in stage.map_actors:
		if stage.map_actors[key].is_visible_in_tree():ids.append("Cook" if key=="Resident" else str(key))
	for group in [crew,cast]:
		for key in group.actors:
			if group.actors[key].is_visible_in_tree():
				ids.append("link" if key=="han" and crew._portrait.visible else key)
	ids.sort()
	return ids

func _open(id: String, line: int, flags := {}) -> void:
	flow.open({"id":id,"line":line,"flags":flags.duplicate(),"seen":[]},{})
	stage._show_scene()

func _page(id: String) -> bool:
	var terms := []
	for text in flow.book[id].lines:
		if not text.begins_with("?"):continue
		for term in text.get_slice("|",0).substr(1).split(","):
			var key: String = term.trim_prefix("!")
			if key not in terms:terms.append(key)
	if id=="reader":terms.append("consult_owner")
	if id=="uniform":terms.append("lent")
	for mask in 1<<terms.size():
		var flags := {}
		for bit in terms.size():
			if mask & (1<<bit):flags[terms[bit]] = true
		if id=="uniform" and not flags.has("lent"):continue
		_open(id,0,flags)
		var before := _visible()
		for i in flow.lines.size():
			if i>0:stage._forward()
			# Count a planned exit once the person has crossed the door.
			for actor in cast.actors.values():
				if actor is StoryActor and actor._depart:
					if not await _until(func():return not actor.visible,"left camera before comparing resume"):return false
			var current := _visible()
			if current!=before:
				print("CAST ",id," ",i," ",before," -> ",current)
				for person in current:
					if person not in before and person not in ARRIVALS.get(id,[]):
						return _check(false,"unexpected arrival "+id+" "+str(i)+" "+person)
			count += 1
			if flow.state.line!=i or flow.state.id!=id:
				return _check(false,id+" cursor "+str(i))
			if i>0 and stage.previous.visible:
				stage._previous()
				if _visible()!=before:return _check(false,id+" previous "+str(i))
			_open(id,i,flags)
			if current!=_visible():return _check(false,id+" resume "+str(i))
			before = current
		await _frames(1)
	return true

func _examples() -> bool:
	for row in [["report",2,"han"],["agent",1,"han"],["handoff",1,"qiu"],
			["boxes",3,"fan_four"],["football",0,"wei"],["shoes",0,"minato"],["eleven",2,"wei"]]:
		var id: String = row[0]
		_open(id,row[1])
		var before := _visible()
		if id=="handoff" and not _check("meal_runner" in before,"both parties before the handoff"):return false
		await _frames(5)
		await _capture(id+"-before")
		stage._forward()
		var after := _visible()
		if not _check(row[2] in before and before.all(func(person):return person in after),id+" keeps people in view"):return false
		if id=="shoes" and not await _until(func():return not cast.actors.mei._walking,"Mei walks up"):return false
		await _frames(7)
		await _capture(id+"-after")
	_open("boxes",4)
	stage._forward()
	if not _check(cast.actors.saeki.position.x<0,"owner walks in"):return false
	await _frames(12)
	await _capture("pay")
	if not await _until(func():return cast.actors.saeki.position.x==49,"owner stops by the table"):return false
	_open("boxes",5)
	if not _check(cast.actors.saeki.position.x==49,"resume beside the table"):return false
	_open("partner",2)
	stage._forward()
	stage._previous()
	if not _check(not cast.actors.wei_partner._walking and cast.actors.wei_partner.position.x==54,"rewind stops the approach"):return false
	_open("partner",3)
	if not _check(not cast.actors.wei_partner._walking and cast.actors.wei_partner.position.x==192,"resume at the stool"):return false
	_open("last",5)
	if not _check(stage.map_actors.Cook.position.x==54,"resume by the second bowl"):return false
	for id in ["boxes","partner","uniform","eleven","shoe","last"]:
		_open(id,0,{"lent":true})
		for i in mini(6,flow.lines.size()):
			if i>0:stage._forward()
			await _frames(9)
			await _capture(id+"-"+str(i))
			if id=="partner" and i==2:await _frames(25)
			if id=="partner" and i==3:
				await _frames(80)
				await _capture("partner-seated")
			if id=="boxes" and i==5:
				await _frames(25)
				await _capture("pay-arrived")
	return true
