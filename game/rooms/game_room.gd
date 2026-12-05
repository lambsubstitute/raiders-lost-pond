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


## Lines for a look at something: plain lines are Beth's, "B:" lines are Bertie's.
func say_lines(lines: Array) -> void:
	for line: String in lines:
		if line.begins_with("B:"):
			await C.Bertie.say(line.substr(2))
		else:
			await C.player.say(line)


## Walk to whatever was clicked, face it, and say the lines.
func walk_and_say(lines: Array) -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	await say_lines(lines)


## A "to be continued" card over the room, at the end of a level.
func show_end_card(text: String) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.05, 0.06, 0.0)
	bg.size = Vector2(1280, 720)
	layer.add_child(bg)
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.size = Vector2(1280, 720)
	lbl.add_theme_font_size_override("font_size", 36)
	lbl.add_theme_color_override("font_color", Color("ffd65a"))
	lbl.modulate.a = 0.0
	layer.add_child(lbl)
	var tw := create_tween()
	tw.tween_property(bg, "color:a", 0.92, 1.2)
	tw.tween_property(lbl, "modulate:a", 1.0, 0.8)
	await tw.finished
