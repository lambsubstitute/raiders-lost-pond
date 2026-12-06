extends Node
## The sparkle button: a star in the top bar, left of the settings button. Click it (or press
## Space) and everything in the room that can be clicked glows for a few seconds, with a sparkle
## in the middle of each. For players who can't spot the Sniffer on the desk.
## Autoloaded as Spotlight.

const SHOW_FOR := 2.8
const GOLD := Color(1.0, 0.86, 0.3)

var button: Control = null
var overlay: Node2D = null
var last_spots: Array[String] = []  # script_names of what glowed last time, for tests


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


## The GUI comes in after the autoloads, so the button goes in once the bar is there.
func _process(_delta: float) -> void:
	if button != null:
		set_process(false)
		return
	for n in get_tree().get_nodes_in_group("popochiu_gui_component"):
		var settings = n.get("settings_btn")
		if settings is Control:
			button = SpotButton.new()
			button.pressed.connect(show_clickables)
			settings.add_sibling(button)
			settings.get_parent().move_child(button, settings.get_index())
			return


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		show_clickables()
		get_viewport().set_input_as_handled()


## Everything that can be clicked in the room now, apart from Beth herself.
func clickables() -> Array:
	var room: Node = R.current
	if room == null:
		return []
	var out := []
	for n in room.get_props() + room.get_hotspots() + room.get_characters():
		if not is_instance_valid(n) or n == C.player or not n.clickable or not n.is_visible_in_tree():
			continue
		if n.interaction_polygon.size() >= 3 and n.has_node("InteractionPolygon"):
			out.append(n)
	return out


func show_clickables() -> void:
	if G.is_blocked or R.current == null:
		return
	if is_instance_valid(overlay):
		overlay.get_parent().queue_free()
	var shapes := []
	last_spots.clear()
	for n in clickables():
		var xf: Transform2D = n.get_node("InteractionPolygon").get_global_transform_with_canvas()
		var pts := PackedVector2Array()
		for p: Vector2 in n.interaction_polygon:
			pts.append(xf * p)
		shapes.append(pts)
		last_spots.append(n.script_name)
	var layer := CanvasLayer.new()
	layer.layer = 7
	overlay = Glow.new()
	overlay.shapes = shapes
	layer.add_child(overlay)
	R.current.add_child(layer)
	Sound.play("sparkle")


## Draws the outlines and sparkles, fading in and out, then frees its layer.
class Glow extends Node2D:
	var shapes := []
	var t := 0.0

	func _process(delta: float) -> void:
		t += delta
		if t >= SHOW_FOR:
			get_parent().queue_free()
		queue_redraw()

	func _draw() -> void:
		var fade := clampf(t / 0.25, 0.0, 1.0) * clampf((SHOW_FOR - t) / 0.6, 0.0, 1.0)
		var pulse := 0.75 + 0.25 * sin(t * 9.0)
		for i in shapes.size():
			var pts: PackedVector2Array = shapes[i]
			var loop := pts.duplicate()
			loop.append(pts[0])
			draw_polyline(loop, Color(0.2, 0.12, 0.0, 0.5 * fade), 7.0, true)
			draw_polyline(loop, Color(GOLD, fade * pulse), 3.5, true)
			var box := Rect2(pts[0], Vector2.ZERO)
			for p in pts:
				box = box.expand(p)
			Spotlight.star(self, box.get_center(), 14.0 + 5.0 * sin(t * 6.0 + i), t * 1.5 + i,
					Color(1, 1, 0.85, fade))


## A four-pointed sparkle star with a dark rim, so it shows on snow and on grass.
static func star(ci: CanvasItem, at: Vector2, r: float, turn: float, col: Color) -> void:
	for pass_ in 2:
		var rr := r + (3.0 if pass_ == 0 else 0.0)
		var pts := PackedVector2Array()
		for k in 8:
			var a := turn + k * TAU / 8.0
			pts.append(at + Vector2.from_angle(a) * (rr if k % 2 == 0 else rr * 0.32))
		var c := Color(0.25, 0.15, 0.0, col.a * 0.6) if pass_ == 0 else col
		ci.draw_colored_polygon(pts, c)
	ci.draw_circle(at, r * 0.18, Color(GOLD, col.a))


## The button in the top bar: a big gold sparkle that twinkles when the mouse is on it.
class SpotButton extends BaseButton:
	var t := 0.0

	func _init() -> void:
		name = "SpotBtn"
		custom_minimum_size = Vector2(90, 0)
		tooltip_text = "Show me what I can click (Space)"
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		focus_mode = Control.FOCUS_NONE

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		var c := size / 2.0
		var hover := is_hovered()
		var r := 30.0 + (4.0 if hover else 0.0) + sin(t * 3.0) * 2.0
		Spotlight.star(self, c, r, PI / 8.0 + (t * 2.0 if hover else 0.0), Color(1.0, 0.9, 0.45))
		Spotlight.star(self, c + Vector2(24, -22), 9.0 + sin(t * 4.0 + 1.0) * 2.0, t, Color(1, 1, 0.9))
		Spotlight.star(self, c + Vector2(-25, 20), 7.0 + sin(t * 5.0 + 2.0) * 2.0, -t, Color(1, 1, 0.9))
