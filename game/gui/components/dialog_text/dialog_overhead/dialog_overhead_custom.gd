extends "dialog_overhead.gd"
## Speech in a white comic bubble: dark text, a tail pointing at whoever is talking, and a border
## in the speaker's colour (their text_color, darkened), so you can tell who is speaking.
## Outlined text straight on the scenery was hard to read.

const INK := Color("1d1a1c")
const PAD := Vector2(20, 12)  # space between the text and the bubble's edge
const TAIL := 22.0  # how far the tail reaches below the bubble
const TAIL_HALF := 14.0  # half the width of the tail where it meets the bubble
const BORDER := 4.0

var _style := StyleBoxFlat.new()
var _speaker_pos := Vector2.ZERO


func _ready() -> void:
	super()
	wrap_width = 520.0
	_style.bg_color = Color.WHITE
	_style.set_corner_radius_all(18)
	_style.set_border_width_all(int(BORDER))
	_style.shadow_color = Color(0, 0, 0, 0.28)
	_style.shadow_size = 6
	_style.shadow_offset = Vector2(0, 3)
	rich_text_label.add_theme_constant_override(&"outline_size", 0)
	continue_icon.self_modulate = INK


# Same as PopochiuDialogText._show_dialogue, but the text is always dark ink and the speaker's
# colour goes on the bubble border instead.
func _show_dialogue(chr: PopochiuCharacter, msg := "") -> void:
	if not visible: return
	_style.border_color = chr.text_color.darkened(0.35)
	play_text({
		text = msg,
		color = INK,
		position = PopochiuUtils.get_screen_coords_for(chr, chr.get_actual_dialog_pos()).floor() / (
			PopochiuUtils.e.scale if PopochiuUtils.e.settings.scale_gui else Vector2.ONE
		),
	})
	PopochiuUtils.g.dialog_line_started.emit()
	set_process_input(true)
	text_show_started.emit()


func _modify_size(msg: String, target_position: Vector2) -> void:
	await super(msg, target_position)
	_speaker_pos = target_position
	# lift the text so the bubble and its tail sit above the speaker's head, not on it
	var lbl := rich_text_label
	lbl.position.y -= PAD.y + TAIL
	lbl.position.y = maxf(lbl.position.y, PAD.y + 4.0)
	lbl.position.x = clampf(lbl.position.x, PAD.x + 4.0,
		_x_limit - PAD.x - 4.0 - lbl.size.x - continue_icon_size.x)
	queue_redraw()


func _set_default_size() -> void:
	super()
	queue_redraw()


func _bubble_rect() -> Rect2:
	var lbl := rich_text_label
	return Rect2(lbl.position - PAD, lbl.size + PAD * 2.0 + Vector2(continue_icon_size.x, 0))


# This Control draws before its children, so the bubble ends up behind the text.
func _draw() -> void:
	if rich_text_label.text.is_empty():
		return
	var r := _bubble_rect()
	var has_tail := _speaker_pos.y > r.end.y
	var base_x := clampf(_speaker_pos.x, r.position.x + 28.0, r.end.x - 28.0)
	var tip := Vector2(clampf(_speaker_pos.x, base_x - 30.0, base_x + 30.0), r.end.y + TAIL)
	if has_tail:
		var out := PackedVector2Array([
			Vector2(base_x - TAIL_HALF - BORDER, r.end.y - BORDER),
			Vector2(base_x + TAIL_HALF + BORDER, r.end.y - BORDER),
			tip + Vector2(0, BORDER * 1.6)])
		draw_colored_polygon(out, _style.border_color)
	draw_style_box(_style, r)
	if has_tail:
		var inner := PackedVector2Array([
			Vector2(base_x - TAIL_HALF, r.end.y - BORDER - 1.0),
			Vector2(base_x + TAIL_HALF, r.end.y - BORDER - 1.0),
			tip])
		draw_colored_polygon(inner, Color.WHITE)
