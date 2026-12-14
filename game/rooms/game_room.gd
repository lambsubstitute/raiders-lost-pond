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


const InventoryBar := preload("res://game/gui/templates/simple_click/components/simple_click_bar/simple_click_bar.gd")


func _notification(what: int) -> void:
	if what == NOTIFICATION_READY and not Engine.is_editor_hint():
		Ambient.add_to(self)


func _unhandled_input(event: InputEvent) -> void:
	if G.is_blocked:
		return
	if I.active and PopochiuUtils.is_click_pressed(event) and _clickable_under_mouse(event):
		return
	super(event)


## Uses the click's own position, not the system mouse: they can differ (input pushed by the
## tests, and perhaps touch screens).
func _clickable_under_mouse(event: InputEvent) -> bool:
	var q := PhysicsPointQueryParameters2D.new()
	q.position = get_canvas_transform().affine_inverse() * (event as InputEventMouse).position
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
	Sound.music("ending")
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


## Credits that scroll up the screen over a dark background, then clear away.
func roll_credits(text: String) -> void:
	var layer := CanvasLayer.new()
	layer.name = "Credits"
	layer.layer = 11
	add_child(layer)
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.05, 0.06, 0.0)
	bg.size = Vector2(1280, 720)
	layer.add_child(bg)
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.custom_minimum_size = Vector2(1280, 0)
	lbl.add_theme_font_size_override("font_size", 30)
	lbl.add_theme_color_override("font_color", Color("ffe9a8"))
	layer.add_child(lbl)
	lbl.reset_size()
	lbl.position = Vector2(0, 740)
	var h := lbl.get_combined_minimum_size().y
	var tw := create_tween()
	tw.tween_property(bg, "color:a", 0.92, 1.0)
	tw.tween_property(lbl, "position:y", -h - 20, (h + 760) / 70.0)
	await tw.finished
	layer.queue_free()


signal _chosen(index: int)


## A menu of big buttons near the bottom of the screen; one click picks. Returns the index.
## The prompt (the question being answered) shows in a box above the buttons, so it stays on
## screen while Beth decides. It sits above the GUI's block layer, so it works while G.block()
## is on.
func choose(options: Array, prompt := "") -> int:
	var layer := CanvasLayer.new()
	layer.name = "ChoiceMenu"
	layer.layer = 20
	add_child(layer)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.size = Vector2(1040, 0)
	box.position = Vector2(120, 704 - options.size() * 60)
	layer.add_child(box)
	if prompt != "":
		var panel := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("1d1a1c", 0.88)
		sb.set_corner_radius_all(14)
		sb.set_content_margin_all(14)
		panel.add_theme_stylebox_override("panel", sb)
		var q := Label.new()
		q.name = "Prompt"
		q.text = prompt
		q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		q.custom_minimum_size = Vector2(1012, 0)
		q.add_theme_font_size_override("font_size", 24)
		q.add_theme_color_override("font_color", Color("ffe9a8"))
		panel.add_child(q)
		layer.add_child(panel)
		panel.reset_size()
		panel.position = Vector2(120, box.position.y - panel.get_combined_minimum_size().y - 10)
	for i in options.size():
		var b := Button.new()
		b.text = "  " + str(options[i])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(1040, 52)
		b.add_theme_font_size_override("font_size", 26)
		b.add_theme_color_override("font_color", Color("1d1a1c"))
		b.add_theme_color_override("font_hover_color", Color("1d1a1c"))
		b.add_theme_color_override("font_pressed_color", Color("1d1a1c"))
		for s in ["normal", "hover", "pressed", "focus"]:
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color("ffe9a8") if s == "hover" else Color.WHITE
			sb.border_color = Color("c98a1e")
			sb.set_border_width_all(4)
			sb.set_corner_radius_all(14)
			b.add_theme_stylebox_override(s, sb)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.pressed.connect(func(): Sound.play("tick"); _chosen.emit(i))
		box.add_child(b)
	# G.block() shows the hourglass cursor; these buttons are clickable, so show the pointer
	Cursor.show_cursor("normal", true)
	var picked: int = await _chosen
	layer.queue_free()
	return picked


## G.show_system_text, but a cutscene stays blocked: Popochiu unblocks the GUI when a system
## text closes, so a click in the middle of a cutscene could walk Beth off.
## The inventory bar also blocks the GUI while an item slides in or out. That isn't a cutscene,
## so wait for it first: re-blocking after it left the game stuck (the third rock in the lair).
func system_text(msg: String) -> void:
	while InventoryBar.animating > 0:
		await get_tree().process_frame
	var was_blocked := G.is_blocked
	Sound.from_text(msg)
	await G.show_system_text(msg)
	if was_blocked:
		G.block()
