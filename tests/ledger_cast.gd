extends "res://tests/actor_checks.gd"

const CLERK := "reader_clerk"
const BOOK := "bookkeeper"
const CLAIM := "claimant"
const GUEST := "advance_guest"
const RIDER := "courier"
const IDS := [CLERK,BOOK,CLAIM,GUEST,RIDER]
const WINDOW := Rect2i(0,78,738,330)
const DESK := Rect2i(0,84,1152,318)

func _run() -> void:
	var swap := _begin_cast("ledger_cast")
	if not _check_models() or not _check_faces(IDS) or not _pixels():return
	if not await _start_chapter():return
	var wallet := GameState.money
	var stock := GameState.inventory.duplicate()
	var time := GameState.minute
	for id in IDS:
		for guest in GameState.story.edition.guests:
			if not _check(guest.id!=id,"no new automatic visits "+id):return
	if not await _inspection() or not await _receipts():return
	if not await _advance() or not await _menu():return
	if not _check(GameState.money==wallet and GameState.inventory==stock and GameState.minute==time,"unchanged business"):return
	if not await _serve_cast({BOOK:"旧经手人",GUEST:"来客"},[[BOOK,GUEST]],swap):return
	print("LEDGER_CAST_PASS ",_assertions," checks ",_visited)
	_exit(0)

func _pixels() -> bool:
	for id in IDS:
		var actor := Cast.Actor.new(id)
		var track := actor.track
		var meals: bool = id in [GUEST,BOOK]
		var ok: bool = track.view.events.has("eat")==meals and track.view.events.has("warm")==meals
		if id==CLERK:
			track.select("stow")
			ok = ok and track.clip.release==12 and track.clip.cells.size()==17
		if id==GUEST:
			var tex := actor._sheet.get_image()
			track.select("waterline")
			var mark: Array = Cast.book.layouts.refund_table[GUEST]
			ok = ok and mark[0]+21==57 and mark[1]+34==90 and track.clip.release==28
			for pair in [[4,21,34],[7,26,36],[11,32,36],[18,33,38],[25,34,39]]:
				track.index = pair[0]
				var cell := tex.get_region(track.region())
				ok = ok and cell.get_pixel(40+pair[1],6+pair[2]).to_html(false)=="e0eed7"
			track.index = 29
			var last := tex.get_region(track.region())
			ok = ok and last.get_pixel(74,45).a>0.9 and last.get_pixel(68,38).a==0.0 and last.get_pixel(61,40).to_html(false)=="e0eed7"
		actor.free()
		if not _check(ok,id+" service policy and prop contacts"):return false
	return true

func _inspection() -> bool:
	_open_page("lend",1)
	director._select(0)
	if not _check(director.flow.state.id=="uniform" and cast.actors.keys()==[CLERK] and cast.actors[CLERK].event=="stow","reader replaces empty coat"):return false
	await _record_cast("reader",15,68,WINDOW)
	if not _check(not cast.actors[CLERK].is_processing(),"reader stays pocketed"):return false
	director._forward()
	if not _check(cast.actors.keys()==["fan_box"],"visitor clears before the knock"):return false
	director._previous()
	return _check(cast.actors.keys()==[CLERK],"rewind to borrowed table")

func _receipts() -> bool:
	_open_page("after_c",0)
	var depot = director.get_node("Stage/View/Depot")
	if not _check(cast.actors[BOOK].get_parent()==depot and cast.actors[BOOK].get_index()<depot.get_node("Table").get_index(),"clerk behind the desk"):return false
	await _record_cast("beckon",17,46,Rect2i(330,87,771,315))
	director._forward()
	if not _check(cast.actors[BOOK].event=="reverse" and depot.study=="face","two separate dates"):return false
	await _record_cast("turn",16,48,DESK)
	director._forward()
	if not _check(cast.actors.is_empty() and depot.turn==0.0,"clear inserts before the turn"):return false
	await _frames(31)
	if not _check(depot.turn==1.0 and depot.study=="reverse","two halves meet"):return false
	await _capture("joined")
	director._forward()
	if not _check(cast.actors[BOOK].event=="unframe" and cast.actors[CLAIM].event=="corners","two independent reactions"):return false
	await _record_cast("sign",41,62,DESK)
	director._forward()
	if not _check(cast.actors.keys()==[CLAIM] and cast.actors[CLAIM].event=="refused" and depot.study=="results","one returned claim"):return false
	await _record_cast("return",18,49,Rect2i(474,84,666,318))
	director._forward()
	if not _check(cast.actors[CLAIM].event=="appeal","raises her receipt"):return false
	await _record_cast("claim",25,57,Rect2i(474,84,666,318))
	if not await _reload():return false
	return _check(cast.actors.keys()==[CLAIM] and cast.actors[CLAIM].event=="appeal","restore the same applicant")

func _advance() -> bool:
	_open_page("after_b",0)
	if not _check(cast.actors.is_empty(),"the account book stays off camera"):return false
	director._forward()
	var dining = director.get_node("Stage/Dining")
	if not _check(dining.close_view and cast.actors[GUEST].event=="voucher","advance at window"):return false
	await _record_cast("voucher",29,51,WINDOW)
	director._forward()
	if not _check(cast.actors[GUEST]._sit_first,"seat before asking"):return false
	await _record_cast("interest",33,70,WINDOW)
	if not _check(not cast.actors[GUEST]._sit_first and cast.actors[GUEST].event=="owe","listens from the same chair"):return false
	director._forward()
	await _record_cast("boundary",16,48,WINDOW)
	director._forward()
	if not _check(dining.get_node("Water").visible and cast.actors[GUEST].track.index==0,"fresh dip"):return false
	await _record_cast("water",36,129,Rect2i(0,93,438,306))
	if not _check(cast.actors[GUEST].track.index==29,"final mark held"):return false
	director._forward()
	if not _check(not dining.get_node("Water").visible and cast.actors.has_all(["minato","qiu"]),"new evening"):return false
	director._previous()
	if not _check(cast.actors[GUEST].track.index==29,"no second dip on rewind"):return false
	if not await _reload():return false
	return _check(cast.actors[GUEST].track.index==29,"keep writing on load")

func _menu() -> bool:
	_open_page("talk",0)
	var dining = director.get_node("Stage/Dining")
	if not _check(cast.actors.is_empty() and dining.get_node("Menu").visible,"menu before delivery"):return false
	director._forward()
	if not _check(cast.actors[RIDER].event=="brake" and dining.get_node("Spatulas").visible,"driver and spatulas"):return false
	await _record_cast("brake",13,46,WINDOW)
	director._forward()
	if not _check(cast.actors[RIDER].event=="pans","recognises kitchen"):return false
	await _record_cast("pans",19,62,WINDOW)
	director._forward()
	if not _check(cast.actors.keys()==["open_collar"] and cast.actors.open_collar.event=="sharehalf" and not dining.get_node("Spatulas").visible,"familiar customer, no driver or spatulas"):return false
	await _record_cast("price",47,75,WINDOW)
	director._forward()
	if not _check(not dining.turned and cast.actors.open_collar.event=="tease","asks price"):return false
	director._forward()
	director._forward()
	return _check(dining.turned and cast.actors.open_collar.event=="cover","same person after turn")

func _record_cast(tag: String, at: int, count: int, rect: Rect2i) -> void:
	_step = 0
	_take = tag
	_crop = rect
	for i in count:
		await get_tree().process_frame
		if i+1==at:await _capture(tag)
	_take = ""
