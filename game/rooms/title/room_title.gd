@tool
extends GameRoom
## Title screen. One big button: Start, or Carry on when there's an autosave (plus a small
## Start again).

const Data := preload('room_title_state.gd')

var state: Data = load("res://game/rooms/title/room_title.tres")
var _layer: CanvasLayer


func _on_room_entered() -> void:
	if Engine.is_editor_hint():
		return
	_build_buttons()


func _on_room_exited() -> void:
	if is_instance_valid(_layer):
		_layer.queue_free()


func _build_buttons() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 5
	add_child(_layer)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	box.position = Vector2(440, 440)
	box.size = Vector2(400, 160)
	_layer.add_child(box)
	if E.has_save():
		box.add_child(_button("Carry on", start_game.bind(true), 40))
		box.add_child(_button("Start again", start_game.bind(false), 24))
	else:
		box.add_child(_button("Start", start_game.bind(false), 44))


func _button(label: String, cb: Callable, font_size: int) -> Button:
	var b := Button.new()
	b.text = label
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", Color("fff5e1"))
	b.add_theme_color_override("font_hover_color", Color("ffd65a"))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.11, 0.08, 0.09, 0.85)
	sb.border_color = Color("ffc43c")
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(14)
	sb.content_margin_top = 6
	sb.content_margin_bottom = 8
	for s in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(s, sb)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.pressed.connect(cb)
	return b


## carry_on: load the autosave. Otherwise a fresh game from the cold open.
func start_game(carry_on := false) -> void:
	# The buttons show before the title has finished fading in, and Popochiu ignores room changes
	# until it has: wait, or an early click does nothing.
	while not E.in_room:
		await get_tree().process_frame
	if carry_on and E.has_save():
		E.load_game(Globals.SAVE_SLOT)
	else:
		R.goto_room("CrisisRoom")
