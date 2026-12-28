extends RefCounted

# All current maps have static, axis-aligned rectangle collisions. Inflate each
# obstacle by half a player so paths can be followed by the actual physics body.
const STEP := 8
const BOUNDS := Rect2i(13, 11, 119, 60)
var grid := AStarGrid2D.new()
var obstacles: Array[Rect2] = []

func _init(room: Node, half_player: Vector2) -> void:
	grid.region = BOUNDS
	grid.cell_size = Vector2.ONE * STEP
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for collider: CollisionShape2D in room.find_children("*", "CollisionShape2D", true, false):
		var shape := collider.shape as RectangleShape2D
		if not shape or collider.disabled or not collider.get_parent() is StaticBody2D:
			continue
		var extent := shape.size * 0.5 + half_player + Vector2(2, 2)
		obstacles.append(Rect2(collider.global_position - extent, extent * 2))
	for y in range(BOUNDS.position.y, BOUNDS.end.y):
		for x in range(BOUNDS.position.x, BOUNDS.end.x):
			var cell := Vector2i(x, y)
			for rect in obstacles:
				if rect.has_point(grid.get_point_position(cell)):
					grid.set_point_solid(cell)
					break

func _nearest(point: Vector2, origin: Vector2, reach: float) -> Vector2i:
	var center := Vector2i((point / STEP).round())
	var best := Vector2i(-1, -1)
	var score := INF
	var radius := maxi(12, ceili(reach / STEP))
	for y in range(center.y - radius, center.y + radius + 1):
		for x in range(center.x - radius, center.x + radius + 1):
			var cell := Vector2i(x, y)
			if not BOUNDS.has_point(cell) or grid.is_point_solid(cell):
				continue
			var p := grid.get_point_position(cell)
			var distance := point.distance_to(p)
			if reach > 0 and distance > reach - 2.0:
				continue
			# For an interaction approach from our side of the obstacle.
			var cost := distance if reach == 0 else origin.distance_to(p) + distance * 0.32
			if cost < score:
				best = cell
				score = cost
	return best

# Recover only positions physically inside a fixture. The extra two pixels
# used for routing must not snap a legal keyboard stop on every load.
func restore_position(point: Vector2, entry: Vector2) -> Vector2:
	for rect in obstacles:
		if rect.grow(-2.01).has_point(point):
			var cell := _nearest(point, point, 0)
			return grid.get_point_position(cell) if cell.x >= 0 else entry
	return point

func path(origin: Vector2, destination: Vector2, reach: float) -> PackedVector2Array:
	if reach > 0 and origin.distance_to(destination) <= reach:
		return PackedVector2Array([origin])
	var start := _nearest(origin, origin, 0)
	var end := _nearest(destination, origin, reach)
	if start.x < 0 or end.x < 0:
		return PackedVector2Array()
	var points := grid.get_point_path(start, end)
	var route := PackedVector2Array()
	# Skip grid corners when a straight segment has full clearance.
	var anchor := origin
	for index in range(1, points.size()):
		for rect in obstacles:
			var box := AABB(Vector3(rect.position.x, rect.position.y, -1), Vector3(rect.size.x, rect.size.y, 2))
			var point := points[index]
			if box.intersects_segment(Vector3(anchor.x, anchor.y, 0), Vector3(point.x, point.y, 0)) != null:
				anchor = points[index - 1]
				route.append(anchor)
				break
	if not points.is_empty():
		route.append(points[-1])
	return route
