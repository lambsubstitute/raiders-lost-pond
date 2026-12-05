extends "res://tests/test_base.gd"
## Click areas and walk points line up with the room: every hotspot and prop is on screen and
## every walk point is on the floor, so Beth can always reach what she's asked to use.


func run() -> void:
	R.goto_room("KettlePond")
	await until(func(): return R.current and R.current.script_name == "KettlePond", 20.0)
	await wait(1.0)
	var room: PopochiuRoom = R.current
	var floor_poly: PackedVector2Array = room.get_node("WalkableAreas/Floor").interaction_polygon[0]
	var screen := Rect2(0, 0, 1280, 720)
	for h in room.get_node("Hotspots").get_children():
		var r := _bounds(h.interaction_polygon)
		check(screen.encloses(r) and r.get_area() > 2000, "%s click area on screen (%s)" % [h.name, r])
		check(Geometry2D.is_point_in_polygon(h.walk_to_point, floor_poly), "%s walk point on the floor" % h.name)
	for p in room.get_node("Props").get_children():
		var wp: Vector2 = p.position + p.walk_to_point
		check(Geometry2D.is_point_in_polygon(wp, floor_poly), "%s walk point on the floor (%s)" % [p.name, wp])
	check(Geometry2D.is_point_in_polygon(C.player.position, floor_poly), "Beth starts on the floor")
	check(Geometry2D.is_point_in_polygon(C.Bertie.position, floor_poly), "Bertie stands on the floor")
	var shape := C.Bertie.get_node("InteractionPolygon") as CollisionPolygon2D
	check(_bounds(shape.polygon).size.y > 100, "Bertie's whole body is clickable, not just his feet")


func _bounds(poly: PackedVector2Array) -> Rect2:
	var r := Rect2(poly[0], Vector2.ZERO)
	for p in poly:
		r = r.expand(p)
	return r
