extends "res://tests/counter_story.gd"

const Stage = preload("res://counter/mainline.tscn")
const Dining = preload("res://assets/maps/diner/dining.gd")
var stage
var room_view: Dining
var cast
var crew
var prop

# Export the actual bar components without changing the operating room.
class BarLayer extends "res://assets/maps/diner/interior.gd":
	var part := ""
	func _city() -> void:
		if part=="Door":super._city()
	func _lamp(x: int,y: int) -> void:
		if part=="Lights":super._lamp(x,y)
	func _draw() -> void:
		rng.seed = 105
		match part:
			"Door":_city()
			"Lights":
				for x in [103,165,225,277]:_lamp(x,43 if x in [165,225] else 51)
			_:super._draw()

class TableLayer extends "res://assets/maps/diner/night_table.gd":
	var projector := false
	func _draw() -> void:
		if projector:
			_board(4,111,37)
			_pitch(75,41)
		else:
			_board(44,121,182)
			for x in [77,127,141,191]:_noodles(x,122)

func _open(id: String, line := 0, flags := {}, seen := []) -> void:
	stage.flow.open({"id":id,"flags":flags.duplicate(),"line":line,"seen":seen.duplicate()}, {})
	stage._show_scene()

func _run() -> void:
	get_tree().current_scene = null
	GameState.saving_enabled = false
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
	stage = Stage.instantiate()
	get_tree().root.add_child(stage)
	get_tree().current_scene = stage
	room_view = stage.get_node("Stage/Dining")
	cast = stage.get_node("Stage/StoryCast")
	crew = stage.get_node("Stage/ChapterCast")
	prop = stage.get_node("Stage/Prop")
	if not _capture_dir.is_empty():
		await _plates()
	if not await _support() or not await _aisle():return
	if not await _service():return
	if not await _dishes():return
	if not await _window():return
	print("DINING_PASS ",_assertions," checks")
	_exit(0)

func _plates() -> void:
	stage.ui.hide()
	_open("sunday",0)
	cast.hide()
	stage.bar.get_node("Cook").hide()
	room_view.get_node("Meals").hide()
	await _capture("01-composition")
	stage.ui.show()
	cast.show()
	_open("sunday",2)
	await _frames(12)
	await _capture("02-overlay")
	stage.ui.hide()
	cast.hide()
	crew.hide()
	for row in [["water",0,"03-sink"],["uniform",0,"04-coat"],["boxes",5,"05-inner"],["wait",99,"06-shutter"],["noodles",0,"07-original"]]:
		_open(row[0],row[1],{"lent":true})
		for actor in stage.map_actors.values():actor.hide()
		for key in ["Cook","Owner","Lin"]:stage.bar.get_node(key).hide()
		if row[0]=="boxes":
			cast.show()
			for actor in cast.actors.values():actor.hide()
		else:cast.hide()
		prop.hide()
		await _capture(row[2])
	stage.entrance.food = false
	stage.entrance.page = "uniform"
	stage.entrance.camera = "front"
	stage.entrance.night = true
	stage.entrance.refresh()
	stage.bar.hide()
	await _capture("08-street")
	stage.ui.show()
	cast.show()
	crew.show()
	stage.bar.get_node("Cook").show()
	prop.show()
	var port := SubViewport.new()
	port.size = Vector2i(384,216)
	port.transparent_bg = true
	port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(port)
	var art := Dining.new()
	port.add_child(art)
	art.show()
	DirAccess.make_dir_recursive_absolute(_capture_dir.path_join("layers"))
	for key in art.FIXTURES+art.ITEMS:art.get_node(key).hide()
	var back := BarLayer.new()
	port.add_child(back)
	for key in ["Bar","Door","Lights"]:
		back.part = key
		await _save_layer(port,back,key)
	var top := preload("res://assets/maps/diner/countertop.gd").new()
	port.add_child(top)
	await _save_layer(port,top,"Counter")
	var table := TableLayer.new()
	port.add_child(table)
	await _save_layer(port,table,"Inner")
	table.projector = true
	await _save_layer(port,table,"Projector")
	art.page = "water"
	art.shutter = 70
	art.meals = "soup"
	art.seeds = 2
	art.packed = 2
	art.plate = "basin"
	art._spill_time = 0.37 # Include both the stream and the first splash in the layer export.
	for key in art.FIXTURES+art.ITEMS:
		await _save_layer(port,art.get_node(key),key)
	port.queue_free()

func _save_layer(port, part, key: String) -> void:
	part.show()
	part.queue_redraw()
	await RenderingServer.frame_post_draw
	var frame: Image = port.get_texture().get_image()
	_check(frame.get_used_rect().has_area() and frame.save_png(_capture_dir.path_join("layers/"+key+".png"))==OK,"layer "+key)
	part.hide()

func _aisle() -> bool:
	_open("partner",7)
	stage._show_scene(true)
	var mate = cast.actors.wei_partner
	if not await _until(func():return mate.position.x>=crew.actors.wei.position.x,"reach occupied stool"):return false
	if not _check(mate.position.y>=108,"partner walks in front of Wei"):return false
	stage.ui.hide()
	await _capture("37-passing")
	if not await _until(func():return not mate._walking,"reach middle stool"):return false
	if not _check(mate.position==Vector2(192,88) and mate.track.name=="sit_right","sit on original seat"):return false
	stage.ui.show()
	await _capture("38-sitting")
	_open("partner",7)
	if not _check(not cast.actors.wei_partner._walking and cast.actors.wei_partner.position==Vector2(192,88),"rewind stays seated"):return false
	_open("stop")
	stage._show_scene(true)
	var runner = cast.actors.meal_runner
	if not await _until(func():return runner.position.x<=134,"reach end stool"):return false
	if not _check(runner.position.y>=104 and runner.visible,"runner and cases clear stool"):return false
	stage.ui.hide()
	await _capture("39-cases")
	stage.ui.show()
	_open("stop")
	return _check(not cast.actors.meal_runner.visible,"rewind does not replay exit")

func _support() -> bool:
	var bar = stage.bar.get_node("Counter")
	for row in [["no_wash",2,"minato"],["qiu",1,"qiu"],["ribs",0,"wei_partner"],
			["dumpling",1,"open_collar"],["name",3,"minato"],["payment",7,"meal_runner"],
			["uniform",0,"reader_clerk"],["uniform",1,"fan_box"],["talk",1,"courier"]]:
		_open(row[0],row[1],{"lent":true})
		var guest = cast.actors[row[2]]
		var view: Dictionary = guest.track.view
		var sole := int(guest.position.y)+int(view.foot[1])-int(view.origin[1])
		if not _check(sole>=160 and sole<=174,"boots on the aisle floor "+row[0]+str(row[1])):return false
		if row[0]=="no_wash":
			for x in bar.seats:
				if not _check(absf(guest.position.x-x)>16,"standing clear of the stool"):return false
			await _capture("35-standing")
			stage.ui.hide()
			await _capture("36-floor")
			stage.ui.show()
			stage._previous()
			if not _check(cast.actors.minato.position==guest.position,"same place after rewind"):return false
	_open("eleven")
	for guest in crew.actors.values():
		if not _check(int(guest.position.x) in bar.seats,"crew seats follow the gap"):return false
	_open("dumpling",3)
	for actor in cast.actors.values():
		if not _check(int(actor.position.x) in bar.seats,"shared plate has both stools"):return false
	_open("boxes",0)
	if not _check(room_view.side_chairs.size()==6,"two apprentices and four fans have seats"):return false
	_open("boxes",3)
	if not _check(room_view.side_chairs.size()==4,"standing apprentices free their seats"):return false
	_open("uniform",2,{"lent":true})
	if not _check(room_view.side_chairs.size()==1 and room_view.get_node("WindowTable").is_visible_in_tree()
		and room_view.get_node("Stools").is_visible_in_tree(),"late guest has a seat, overturned stools stay on the table"):return false
	_open("after_b",2)
	if not _check(room_view.get_node("Water").position.y==room_view.get_node("WindowTable").position.y
		and cast.actors.advance_guest.position.y+54==room_view.get_node("Seats").position.y+110,"window table, water and guest stay together"):return false
	_open("rent")
	var vendor = cast.actors.frozen_vendor
	if not _check(vendor.position.y+vendor.track.view.foot[1]-vendor.track.view.origin[1]==147,"door measurement reaches the sill"):return false
	_open("no_wash",2)
	return _check(bar.seats==bar.SEATS and room_view.side_chairs.is_empty()
		and room_view.get_node("Seats").position.y==0,"restore ordinary bar without special furniture")

func _service() -> bool:
	_open("reader",99,{"read":true},[0])
	if not _check(stage.bar.visible and stage.bar.get_node("Cook").is_visible_in_tree() and stage.bar.get_node("Lin").visible and stage.work.visible and prop.inspected==1,"offline at counter"):return false
	await _capture("09-lin")
	_open("tickets")
	if not _check(stage.bar.visible and stage.bar.get_node("Owner").visible,"owner in guest aisle"):return false
	await _capture("10-owner")
	_open("eleven")
	if not _check(crew.actors.size()==3 and crew.actors.wei.standing,"middle stool remains free while Wei stands"):return false
	await _capture("11-gap")
	_open("eleven",3)
	if not _check(crew.actors.size()==3 and crew.actors.wei.position.x==192,"Wei in the middle"):return false
	await _capture("12-crew")
	for order in [[0,1],[1,0]]:
		_open("boxes",99)
		if not _check(stage.bar.visible and stage.bar.position.x==0 and cast.actors.size()==5 and stage.work.visible,"inner table in same bar"):return false
		stage._inspect(order[0])
		if not _check(stage.flow.state.seen==[order[0]] and (prop.kind=="reel")==(order[0]==1),"only selected item"):return false
		await _capture("13-box" if order[0]==0 else "14-projector")
		stage._inspect(order[1])
		if not _check(prop.kind=="reel" and not stage.work.visible,"both ready"):return false
		stage._previous()
		if not _check(stage.flow.state.seen==[order[0]],"undo second"):return false
	_open("lend",99)
	stage._select(0)
	if not _check(room_view.get_node("Uniform").visible and not room_view.get_node("Stools").visible,"borrowed table"):return false
	await _capture("15-blue")
	stage._forward()
	if not _check(not room_view.get_node("Uniform").visible and room_view.get_node("Stools").visible,"after inspection"):return false
	await _capture("16-turned")
	_open("lend",99)
	stage._select(1)
	if not _check(stage.bar.visible and cast.actors.size()==4 and not room_view.get_node("Uniform").visible and not room_view.get_node("Stools").visible,"four at dinner"):return false
	await _capture("17-four")
	_open("ribs",99)
	stage._inspect(0)
	if not _check(room_view.packed==0 and stage.flow.state.seen.is_empty() and prop.kind=="","wrong dish"):return false
	for i in 3:
		stage._inspect([2,0,1][i])
		if not _check(room_view.packed==i+1,"correct order "+str(i)):return false
		await _capture("18-pack-"+str(i+1))
	stage._previous()
	if not _check(room_view.packed==2,"unpack last box"):return false
	_open("dumpling",0)
	if not _check(prop.kind=="","no premature dumplings"):return false
	_open("dumpling",3)
	if not _check(prop.rotation<0,"tilting dish"):return false
	await _capture("19-tilt")
	stage._forward()
	if not _check(prop.rotation==0,"level again"):return false
	for choice in [0,1]:
		_open("dumpling",99)
		stage._select(choice)
		while not stage.flow.at_last_line():stage._forward()
		if not _check(room_view.get_node("Shoes").visible==(choice==0) and room_view.shutter==[70,107][choice],"shoes and shutter"):return false
		await _capture("20-wait" if choice==0 else "21-down")
	return true

func _dishes() -> bool:
	for flags in [{"private":true},{"private":true,"movie":true,"lent":true}]:
		_open("wash",0,flags)
		if not _check(not room_view.visible and prop.kind=="","wait before washing"):return false
		_open("wash",99,flags)
		if not _check(room_view.camera=="sink" and room_view.plate=="held" and prop.kind=="","one held plate"):return false
		await _frames(17)
		await _capture("22-rinse")
		stage._select(1)
		stage._forward()
		if not _check(room_view.plate=="rack" and cast.actors.minato.event!="carry","upside down, hands empty"):return false
		await _capture("23-rack")
		stage._previous()
		if not _check(room_view.plate=="basin","restore before racking"):return false
		_open("sunday",0,flags)
		if not _check(room_view.camera=="window" and room_view.plate=="rack","next day still on rack"):return false
		await _capture("24-next")
		_open("wash",99,flags)
		stage._select(0)
		if not _check(stage.flow.matches("truth") and room_view.camera=="sink","confession"):return false
		await _capture("25-water")
		_open("plate",3,stage.flow.state.flags)
		await _frames(20)
		if not _check(room_view.plate=="shared" and not room_view.get_node("Dish").visible and not stage.map_actors.Cook.is_processing(),"one dish held between both hands"):return false
		await _capture("26-hands")
		stage._forward()
		stage._forward()
		if not _check(room_view.plate=="tilt" and room_view.get_node("Spill").visible,"water on shoes"):return false
		await _frames(12)
		if not _check(not room_view.get_node("Dish").visible and cast.actors.minato.plate_tilt>0.9 and cast.actors.minato.track.name=="carry_right","one tilted plate, fingers stay on rim"):return false
		await _capture("27-spill")
		stage._forward()
		if not _check(room_view.plate=="take","take home after truth"):return false
		stage._previous()
		if not _check(room_view.plate=="tilt" and room_view._spill_time>=0.62 and not room_view.is_processing(),"rewind restores spill without a second pour"):return false
		stage._forward()
		_open("return_plate",0,stage.flow.state.flags)
		if not _check(room_view.plate=="held" and not room_view.get_node("Dish").visible,"returned once"):return false
		await _capture("28-return")
		_open("sunday",0,stage.flow.state.flags)
		if not _check(room_view.camera=="sink" and room_view.plate=="basin","returned to water"):return false
		stage._forward()
		stage._forward()
		if not _check(room_view.camera=="window" and room_view.plate=="","table after washing"):return false
	return true

func _window() -> bool:
	_open("sunday",0)
	if not _check(stage.bar.visible and stage.bar.position.x==Dining.PAN and stage.bar.get_node("Cook").visible,"same bar seen from the window"):return false
	if not _check(room_view.seeds==0 and room_view.meals=="soup","two soups"):return false
	stage._forward()
	if not _check(cast.actors.qiu.event=="split" and room_view.seeds==0,"seeds in hand"):return false
	stage._forward()
	if not _check(room_view.seeds==2,"two piles"):return false
	_open("sunday",4)
	if not _check(cast.actors.qiu.event=="gather" and room_view.seeds==0,"gather by hand"):return false
	stage._forward()
	if not _check(room_view.seeds==1,"one pile"):return false
	await _capture("29-gather")
	_open("hour",99)
	if not _check(room_view.seeds==1 and stage.buttons[0].visible,"decision at nine minutes"):return false
	await _capture("30-hour")
	for row in [["after_a",99,"31-waiting"],["talk",0,"32-menu"],["shoe",1,"33-buckle"],["close",99,"34-last"]]:
		_open(row[0],row[1])
		if not _check(room_view.camera=="window" and room_view.get_node("Board").visible==(row[0]!="close"),"ending "+row[0]):return false
		await _frames(15)
		await _capture(row[2])
	stage._forward()
	return _check(stage.entrance.camera=="seat" and not room_view.visible,"return to 02")
