@tool
class_name GameRoom
extends PopochiuRoom
## Base for this game's rooms.
##
## Popochiu drops the selected inventory item when a click lands on the room and no object is
## hovered yet. If the cursor jumps onto an object and clicks in the same frame (a quick trackpad
## tap), hover hasn't registered, so the item was dropped and the object got a plain click
## instead of "use bucket on pond". Here the item is kept when a clickable is under the cursor.
##
## Popochiu's room also ignores G.block(), so a click meant to skip a line of a cutscene that
## landed between two lines made Beth wander off. Blocked means blocked here.


func _unhandled_input(event: InputEvent) -> void:
	if G.is_blocked:
		return
	if I.active and PopochiuUtils.is_click_pressed(event) and _clickable_under_mouse():
		return
	super(event)


func _clickable_under_mouse() -> bool:
	var q := PhysicsPointQueryParameters2D.new()
	q.position = get_global_mouse_position()
	q.collide_with_areas = true
	q.collide_with_bodies = false
	for hit in get_world_2d().direct_space_state.intersect_point(q, 16):
		var n: Object = hit.collider
		if n is PopochiuClickable and n.clickable and n.visible:
			return true
	return false
