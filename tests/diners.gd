extends "res://tests/counter_story.gd"

const Regular = preload("res://counter/daily.gd")
const Art = preload("res://counter/diner.gd")
const Counter = preload("res://assets/maps/diner/countertop.gd")
var daily: Regular
var _folder := ""
var _row := -1
var _subjects := {}
var _seen := {}
var _last := {}
var _count := {}
var _visited := {}
var _record := {}
var _starts := {}
var _keys := {}
var _pose_counts := {}
var _tracking := false

func _run() -> void:
	get_tree().current_scene = null
	_checkpoint_path = "user://diners_%d.cfg" % Time.get_ticks_usec()
	GameState.checkpoint_path = _checkpoint_path
	GameState.start_edition()
	GameState.mark_story_event_seen("prologue")
	GameState.mark_story_event_seen("tuesday_end")
	GameState.set_language("zh")
	for arg in OS.get_cmdline_user_args():
		if arg=="--en":GameState.set_language("en")
		if arg.begins_with("--capture="):_capture_dir = arg.trim_prefix("--capture=")
		if arg.begins_with("--steps="):_folder = arg.trim_prefix("--steps=")
	if not _folder.is_empty():
		DirAccess.make_dir_recursive_absolute(_folder)
		RenderingServer.frame_post_draw.connect(_record_frame)
	if not _check_models() or not _returning_guests():return
	for n in 4:
		await _open(n)
		if not await _service():return
	if not await _extras() or not await _crossing():return
	print("DINERS_PASS ",_assertions," checks ",_visited," visits ",_count)
	_exit(0)

func _check_models() -> bool:
	var actor := Room.ActorScene.instantiate() as Room.Person
	actor.setup("mint",{"id":"unknown","appearance":"mint","name":"蓝外套"},Vector2.ZERO,true)
	var ok := actor.diner_art==null
	actor.free()
	if not _check(ok,"unknown guest keeps fallback"):return false
	for id in Art.SHEETS:
		for seat in Counter.SEATS:
			for hz in [30,60,120]:
				if not _motion(id,seat,hz):return false
	return true

# Cover the actual Person update path even for seats not in a current roster.
func _motion(id: String, seat: int, hz: int) -> bool:
	var actor := Room.ActorScene.instantiate() as Room.Person
	actor.setup("amber",{"id":id},Vector2(28,86),true)
	actor.at_counter = true
	var art := actor.diner_art
	var track := art.track
	var positions := []
	var visible := {}
	var aligned := true
	actor.move_to(seat)
	for tick in hz*6:
		actor._process(1.0/hz)
		if positions.is_empty() or positions.back()!=track.name:positions.append(track.name)
		if track.name=="walk_right":
			if absf(actor.position.x-134)<8 and seat>134:
				aligned = aligned and actor.aisle_depth>=18 and actor.z_index>0
			var drawn := actor.position.x+art._draw_x
			aligned = aligned and drawn<=seat and absf(art._draw_x)<3.3
			var phase := (drawn-28)*16.0/58.0+14.0
			var error := fposmod(phase-track.index,16.0)
			aligned = aligned and (error<1.001 or error>15.999)
		else:
			aligned = aligned and actor.aisle_depth==0 and is_equal_approx(actor.position.x,float(seat)) and actor.position.y+art._draw_y==88
		if track.name=="wait_right":break
	var expected := ["walk_right","sit_right"]
	if id=="regular_brown":expected.append("brim_right")
	expected.append_array(["wait_right","rise_right","walk_left"])
	actor.leaving = true
	actor.move_to(18)
	var previous := float(seat)
	for tick in hz*4:
		actor._process(1.0/hz)
		var x := actor.position.x+art._draw_x
		if track.name!=positions.back():positions.append(track.name)
		if track.name=="rise_right":aligned = aligned and actor.aisle_depth==0 and is_equal_approx(x,float(seat))
		if track.name=="walk_left":visible[track.cell] = true
		aligned = aligned and x<=previous+0.001 and previous-x<=140.0/hz
		previous = x
		if actor.position.x==18:break
	actor.free()
	return _check(aligned and positions==expected and is_equal_approx(previous,18.0) and visible.size()>=12,"motion %s x%d %d Hz"%[id,seat,hz])

# Service rotations put Lin and Jiang in different slots from the first night.
func _returning_guests() -> bool:
	for row in [["lin","amber",88],["jiang","violet",90],["tao","mint",88]]:
		var guest := Room.ActorScene.instantiate() as Room.Person
		guest.setup(row[1],{"id":row[0]},Vector2(28,86),true)
		guest.at_counter = true
		guest.move_to(192)
		for i in 111:guest._process(1.0/30)
		var art = guest.lin_art if guest.lin_art else (guest.jiang_art if guest.jiang_art else guest.tao_art)
		var good := guest.position==Vector2(192,row[2]) and guest.aisle_depth==0
		guest.rise_from_stool()
		guest.leaving = true
		guest.move_to(18)
		for i in 8:guest._process(1.0/30)
		good = good and art.track.name.begins_with("rise") and guest.position.x==192 and guest.aisle_depth==0
		for i in 100:guest._process(1.0/30)
		good = good and guest.position.x==18 and guest.aisle_depth==0
		guest.free()
		if not _check(good,"returning guest gets up before moving "+row[0]):return false
	for id in ["meal_runner","fan_box"]:
		var guest := Room.ActorScene.instantiate() as Room.Person
		guest.setup("mint",{"id":id},Vector2(250,88),true)
		guest._process(0.03)
		guest.standing = true
		guest._process(0.03)
		var rose := guest.diner_art.track.name=="rise_right"
		for i in 20:guest._process(0.03)
		guest.leaving = true
		guest.move_to(18)
		guest._process(0.03)
		var left := guest.diner_art.track.name=="walk_left"
		guest.free()
		if not _check(rose and left,"no second rise after pickup "+id):return false
	return true

func _crossing() -> bool:
	await _open(0)
	if not await _until(func():return daily.seated==3,"all stools occupied"):return false
	await _frames(42)
	var guest := daily.cast.mint
	daily.hud.hide()
	daily._exit_guest("mint")
	for key in ["amber","violet"]:
		var seated := daily.cast[key]
		if not await _until(func():return guest.position.x+guest.diner_art._draw_x<=seated.position.x,"passes "+key):return false
		if not _check(guest.z_index>seated.z_index and guest.aisle_depth>=26 and seated.aisle_depth==0,"near side of occupied stool "+key):return false
		await _capture("cross-"+key)
	return await _until(func():return not is_instance_valid(_subjects.mint),"clears doorway")

func _open(n: int, mode := "") -> void:
	_tracking = false
	_row = n
	_subjects.clear()
	_seen.clear()
	_last.clear()
	_pose_counts.clear()
	_starts.clear()
	_record.clear()
	_keys.clear()
	# Row 2 has a Friday guest in week one. Exercise the ordinary
	# three-person roster on the next matching rotation, four days later.
	GameState.day_number = 2+n+(4 if n==2 else 0)
	GameState.reset_day()
	GameState.minute = 1140
	GameState.stage = "night"
	for id in GameState.catalog.ingredients:GameState.inventory[id] = 0 if mode=="empty" else 16
	GameState.active_menu.assign(["scallion"] if mode=="noodles" else ["noodle_soup","scallion","pan_tofu","grilled_fish"])
	get_tree().change_scene_to_file("res://counter/daily.tscn")
	await get_tree().scene_changed
	daily = get_tree().current_scene
	room = daily
	_tracking = true

func _process(_delta: float) -> void:
	if not _tracking or not is_instance_valid(daily):return
	for key in daily.shift.people:
		if daily.cast.has(key) and daily.cast[key].diner_art and not _subjects.has(key):
			var guest := daily.cast[key]
			var id: String = guest.profile.id
			_subjects[key] = guest
			_keys[key] = id
			_seen[key] = {}
			_pose_counts[key] = {}
			_starts[key] = [0,0]
			var signals: Array = _starts[key]
			guest.seated.connect(func():signals[0]+=1)
			guest.reached.connect(func():signals[1]+=1)
			if not _visited.has(id):_record[key] = id
		if not _subjects.has(key) or not is_instance_valid(_subjects[key]):continue
		var art: Art = _subjects[key].diner_art
		var clip := art.track.name
		if clip!=_last.get(key,""):
			_pose_counts[key][clip] = _pose_counts[key].get(clip,0)+1
		_last[key] = clip
		_seen[key][clip] = true

func _record_frame() -> void:
	if not _tracking or not is_instance_valid(daily):return
	var picture: Image
	for key in _record:
		var actor = _subjects[key]
		if not is_instance_valid(actor):continue
		var track = actor.diner_art.track
		var event: String = track.name.get_slice("_",0)
		var seat: int = daily.bar.seats[daily.shift.people.find(key)]
		var on_screen := roundi(actor.position.x+actor.diner_art._draw_x)
		if event=="walk" and abs(on_screen-seat)>68:continue
		var section := event
		if event in ["walk","rise"]:section = "exit" if actor.leaving else "in"
		elif event in ["brim","sit"]:section = "sit"
		elif event in ["warm","eat"]:section = "meal"
		elif event in ["calm","happy"]:section = "rated"
		if not section in ["in","sit","wait","speak","meal","rated","exit","glance"]:continue
		var name: String = _record[key]+"-"+section
		var number: int = _count.get(name,0)
		if number>=int({"wait":60,"speak":36,"rated":58}.get(section,170)):continue
		if not picture:picture = get_viewport().get_texture().get_image()
		var focus := mini(seat,on_screen+18)
		var rect := Rect2i(3*(focus-48),219,240,306)
		if picture.get_region(rect).save_png(_folder.path_join("%s-%03d.png" % [name,number]))!=OK:push_error(name)
		_count[name] = number+1

func _service() -> bool:
	if not await _until(func():return daily.seated==3,"all seats filled"):return false
	await _frames(73)
	var expected: Array = GameState.story.edition.rosters[_row]
	var keys := []
	if not _check(daily.cast.cook.visual!=null and daily.cast.owner.owner_art!=null and GameState.daily_arrivals==3,"staff and arrivals"):return false
	for i in 3:
		var key: String = daily.shift.people[i]
		var id: String = GameState.story.edition.guests[int(expected[i])].id
		var actor := daily.cast[key]
		if not _check(_keys.get(key)==id and actor.diner_art._sheet==Art.SHEETS[id] and actor.diner_art.track.name=="wait_right" and actor.lin_art==null and actor.tao_art==null and actor.jiang_art==null,"roster %d seat %s %s"%[_row,key,id]):return false
		if not _check(_pose_counts[key].get("brim_right",0)==int(id=="regular_brown"),"cap once after arrival"):return false
		keys.append(key)
	await _capture("roster%d"%_row)
	for key in keys:
		daily._focus(key)
		daily._talk()
		await _frames(12)
		if not _check(daily.captions.visible and daily.cast[key].diner_art.track.name=="speak_right","talk "+key):return false
		for other in keys:
			if other==key:continue
			var listener := daily.cast[other]
			var towards := "listen_right" if daily.cast[key].position.x>listener.position.x else "watch_right"
			if not _check(listener.diner_art.track.name==towards,"turn toward speaker "+other):return false
		await _capture(_keys[key]+"-talk")
		await _frames(16)
		await _read()
		if not _check(not daily.captions.visible and daily.heard.has(key),"conversation ended"):return false
	for key in keys:
		if not await _plate(key):return false
		var actor := daily.cast[key]
		var art := actor.diner_art
		var id: String = _keys[key]
		if not _check(actor.delivery.transferring(actor.get_instance_id()) and art.track.name=="wait_right","transferring "+id):return false
		await _frames(13)
		var event := "warm_right" if art.track.view.events.has("warm") and actor.dish.ends_with("_soup") else "eat_right"
		if not _check(art.track.name==event and not actor.delivery.transferring(actor.get_instance_id()),"meal "+id+" "+actor.dish):return false
		await _frames(28 if event=="eat_right" else 58)
		await _capture(id+"-meal")
		if not await _until(func():return daily.runtime.meal[key]<0.08,"final mouthful "+id):return false
		if not _check(art.track.name==event and art.track.index==art.track.clip.cells.size()-1 and art.bowl_position()==Art.BOWL,"hands lowered before plate clears "+id):return false
		if not await _until(func():return daily.states[key]=="rated","rated "+id):return false
		await _frames(20)
		var response := "happy_right" if daily.shift.ratings[key]>=4 else "calm_right"
		if not _check(art.track.name==response and actor.dish=="" and actor.smiling==(response=="happy_right"),id+" "+response):return false
		await _capture(id+"-rated")
		if not await _until(func():return daily.states[key]=="gone","seat released"):return false
		await _frames(6)
		await _capture(id+"-rise")
		if not await _until(func():return not is_instance_valid(_subjects[key]),"departure "+id):return false
		for clip in ["walk_right","sit_right","wait_right","speak_right",event,response,"rise_right","walk_left"]:
			if not _check(_seen[key].has(clip),id+" "+clip):return false
		if not _check(_starts[key]==[1,1] and _pose_counts[key].get("sit_right")==1 and _pose_counts[key].get("rise_right")==1,"seated and reached once"):return false
		_visited[id] = int(_visited.get(id,0))+1
		print("VISIT_PASS ",_row," ",key," ",id," ",event," ",response)
	_tracking = false
	return _check(daily.shift.payments.size()==keys.size() and GameState.completed_order_count==keys.size() and GameState.daily_failed_orders==0,"one settlement per guest")

func _plate(key: String) -> bool:
	daily._focus(key)
	daily._act()
	var tool := daily.shift.tool_for(key)
	var dish: String = daily.shift.orders[key].recipe_id
	daily.shift.preferred = key
	var error := daily.shift.start(tool,dish,"")
	if not _check(error.is_empty(),key+" cook "+dish+" "+error):return false
	if not await _until(func():return not daily.bar.jobs[tool].ready_meal.is_empty(),"ready"):return false
	if not _check(daily.shift.collect(tool) and daily.shift.carrying==key,"pickup"):return false
	daily._focus(key)
	daily._act()
	return await _until(func():return daily.states[key]=="eating","served "+key)

func _resume() -> bool:
	_tracking = false
	if not _check(daily._save() and FileAccess.file_exists(_checkpoint_path),"save occupied restaurant"):return false
	if not _check(GameState.load_checkpoint()=="night","reload service"):return false
	GameState.enter_stage()
	await get_tree().scene_changed
	daily = get_tree().current_scene
	room = daily
	await _frames(3)
	return _check(GameState.daily_arrivals==3 and daily.seated==3 and daily.cast.mint.diner_art.track.name=="wait_right","same seats, no cap replay")

func _extras() -> bool:
	await _open(0,"empty")
	await _frames(1410)
	for key in daily.shift.people:
		if not _check(daily.states.get(key)=="gone" and not is_instance_valid(_subjects[key]) and _seen[key].has("rise_right") and _seen[key].has("walk_left") and _starts[key]==[1,1],"empty menu exit "+key):return false
		for clip in ["warm_right","eat_right","calm_right","happy_right"]:
			if not _check(not _seen[key].has(clip),"no spurious "+clip):return false
	if not _check(daily.shift.payments.is_empty() and GameState.daily_failed_orders==0 and GameState.completed_order_count==0,"empty menu has no financial effect"):return false

	await _open(0)
	await _frames(3000)
	if not _check(_keys.amber=="guest_red" and daily.states.amber=="gone" and _seen.amber.has("glance_right") and _seen.amber.has("rise_right") and _seen.amber.has("walk_left") and not is_instance_valid(_subjects.amber),"red looks at door and eventually leaves"):return false
	if not _check(GameState.daily_failed_orders==1 and daily.shift.payments.is_empty() and _starts.amber==[1,1] and not _seen.amber.has("eat_right") and not _seen.amber.has("happy_right") and not _seen.amber.has("calm_right"),"one timeout, no rating"):return false

	await _open(3,"noodles")
	if not await _until(func():return daily.seated==3,"non-soup visit"):return false
	# Advance just this ticket to exercise an actual low rating without a timeout.
	daily.shift.orders.mint.advance_wait(0.8*daily.data.cast.mint.patience)
	if not await _plate("mint"):return false
	await _frames(51)
	if not _check(_keys.mint=="regular_blue" and daily.cast.mint.dish=="scallion" and daily.cast.mint.diner_art.track.name=="eat_right" and not _seen.mint.has("warm_right"),"blue eats non-soup with utensils"):return false
	await _capture("blue-noodles")
	if not await _until(func():return daily.states.mint=="rated","non-soup rated"):return false
	await _frames(3)
	if not _check(daily.shift.ratings.mint<4 and daily.cast.mint.diner_art.track.name=="calm_right" and not daily.cast.mint.smiling,"late dish gets a restrained reaction"):return false
	await _capture("blue-calm")

	GameState.saving_enabled = true
	await _open(1)
	if not await _until(func():return daily.seated==3,"returning guests seated"):return false
	await _frames(76)
	if not await _plate("amber"):return false
	await _frames(69)
	var inv := GameState.inventory.duplicate(true)
	var left: float = daily.runtime.meal.amber
	var art := daily.cast.amber.diner_art
	var phase := art.track.index
	get_tree().paused = true
	await _frames(7)
	get_tree().paused = false
	if not _check(phase>0 and daily.runtime.meal.amber==left and art.track.index==phase,"pausing freezes soup and timer"):return false
	daily._focus("violet")
	daily._talk()
	await _frames(20)
	if not _check(daily.captions.visible and art.track.index==phase and daily.runtime.meal.amber==left,"other conversation holds soup"):return false
	if not _check(art._aside!=null and art._aside.index!=phase,"bystander finishes sip while clock stays frozen"):return false
	await _read()
	if not await _resume():return false
	art = daily.cast.amber.diner_art
	if not _check(daily.states.amber=="eating" and daily.cast.amber.dish=="noodle_soup" and art.track.name=="warm_right" and abs(art.track.index-phase)<=1 and daily.runtime.meal.amber<=left,"restored bowl and sip phase"):return false
	if not _check(GameState.inventory==inv and daily.shift.payments.is_empty() and GameState.completed_order_count==0,"no duplicate consumption or premature payment"):return false
	await _capture("continue-soup")
	if not await _until(func():return daily.states.amber=="rated","rating after reload"):return false
	await _frames(23)
	var paid := GameState.money
	var index := art.track.index
	if not await _resume():return false
	art = daily.cast.amber.diner_art
	if not _check(daily.states.amber=="rated" and daily.cast.amber.dish.is_empty() and art.track.name=="happy_right" and abs(art.track.index-index)<=1,"rating restored without dish"):return false
	await _capture("continue-rating")
	if not await _until(func():return daily.states.amber=="gone","restored departure"):return false
	return _check(daily.shift.payments.size()==1 and GameState.completed_order_count==1 and GameState.money==paid and GameState.daily_arrivals==3,"arrival and payment counted once")
