extends Control

const Guest = preload("res://restaurant/guests/dining_guest.gd")
const CARD := Vector2(254, 49)
var tickets: Array[Dictionary] = []

# Rebuild on order changes, plate transfers and clock ticks. Cards only hold
# display data, never an independent copy of order state or inventory.
func refresh(guests: Array, dishes: Array) -> void:
	tickets.clear()
	var available := dishes.duplicate()
	for flexible in [false, true]:
		for guest: Guest in guests:
			if guest.phase not in [Guest.Phase.WAITING, Guest.Phase.ORDERED]:
				continue
			var order := guest.order
			if flexible != (order.requested_tag != ""):
				continue
			var name_text := tr("等候接单")
			var hint := ""
			var stage := ""
			var icon: Texture2D
			if guest.phase == Guest.Phase.ORDERED:
				name_text = tr(order.requested_tag) if flexible else order.recipe_name
				hint = order.preference_hint()
				if not flexible:
					icon = GameState.catalog.icon(order.recipe_id)
				# A plate can satisfy only one visible ticket. Prefer the tray, then the pass.
				for index in available.size():
					var dish: Dictionary = available[index]
					if order.matches(dish.meal, GameState.active_menu):
						stage = dish.stage
						available.remove_at(index)
						break
				if stage == "" and not flexible:
					var station: String = GameState.catalog.recipes[order.recipe_id].station
					stage = tr(GameState.Catalog.STATION_NAMES[station])
			tickets.append({"seat": guest.seat_index, "name": name_text, "hint": hint,
					"seconds": ceili(guest.patience_left), "urgent": guest.patience_ratio() < 0.3,
					"icon": icon, "stage": stage})
	tickets.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.seat < b.seat)
	queue_redraw()

func _origin(index: int) -> Vector2:
	return Vector2(6 + index % 2 * 260, 6 + floori(index / 2.0) * 54)

func seat_at(point: Vector2) -> int:
	for i in tickets.size():
		if Rect2(_origin(i), CARD).has_point(point - global_position):
			return tickets[i].seat
	return -1

func _draw() -> void:
	var font := get_theme_default_font()
	if tickets.is_empty():
		draw_string(font, Vector2(0, 49), tr("尚无订单"), HORIZONTAL_ALIGNMENT_CENTER, size.x, 21, Color("#ffda95"))
		draw_string(font, Vector2(0, 78), tr("一桌一单  ·  点击餐桌接单"), HORIZONTAL_ALIGNMENT_CENTER, size.x, 16, Color("#d8bea0"))
	for index in tickets.size():
		var ticket := tickets[index]
		var at := _origin(index)
		var ready: bool = ticket.stage in [tr("托盘"), tr("待取")]
		var accent := Color("#a6e3ad") if ready else Color("#ffc172")
		var timer := Color("#ff9781") if ticket.urgent else Color("#e6cca2")
		draw_rect(Rect2(at, CARD), Color("#354137") if ready else Color("#503439"))
		draw_rect(Rect2(at, Vector2(4, CARD.y)), timer if ticket.urgent else accent)
		draw_string(font, at + Vector2(10, 21), "#%d" % (ticket.seat + 1), HORIZONTAL_ALIGNMENT_LEFT, 28, 16, accent)
		if ticket.icon:
			draw_texture_rect(ticket.icon, Rect2(at + Vector2(11, 24), Vector2(22, 22)), false)
		draw_string(font, at + Vector2(42, 21), ticket.name, HORIZONTAL_ALIGNMENT_LEFT, 158, 16, Color("#fff0d4"))
		draw_string(font, at + Vector2(197, 21), "%ds" % ticket.seconds, HORIZONTAL_ALIGNMENT_RIGHT, 48, 15, timer)
		draw_string(font, at + Vector2(42, 41), ticket.hint, HORIZONTAL_ALIGNMENT_LEFT, 140, 13, Color("#eecfae"))
		draw_string(font, at + Vector2(178, 41), ticket.stage, HORIZONTAL_ALIGNMENT_RIGHT, 67, 14, accent)
