extends Node
## Shared test helpers. A test extends this, overrides run(), and calls check().
## Dialogue and system text are clicked through automatically, so cutscenes play out headless.

var failures := 0
var checks := 0


func _ready() -> void:
	AudioServer.set_bus_mute(0, true)  # silent test runs; the players still play, so sound checks work
	await get_tree().create_timer(1.0).timeout
	await run()
	print("[result] %d checks, %d failed" % [checks, failures])
	get_tree().quit(1 if failures else 0)


func run() -> void:
	pass


func _process(_delta: float) -> void:
	# Click through dialogue lines and system-text boxes as soon as they wait for input.
	for n in get_tree().root.find_children("*", "PopochiuDialogText", true, false):
		if n.modulate.a > 0.0 and n._is_waiting_input:
			n.disappear()
	# System texts stay up a few frames, as for a player reading them: closing one in the frame it
	# opened hid a bug where the game stayed blocked after the lair's "CLUNK!".
	for n in get_tree().root.find_children("SystemText*", "", true, false):
		if n is CanvasItem and n.visible and n.has_method("close"):
			var frames: int = n.get_meta("rlp_frames_up", 0) + 1
			n.set_meta("rlp_frames_up", frames)
			if frames > 5:
				n.set_meta("rlp_frames_up", 0)
				n.close()
		elif n is CanvasItem:
			n.set_meta("rlp_frames_up", 0)


func check(cond: bool, what: String) -> void:
	checks += 1
	if cond:
		print("[pass] ", what)
	else:
		failures += 1
		print("[fail] ", what)


func wait(t: float) -> void:
	await get_tree().create_timer(t).timeout


## Waits until cond() is true or the timeout runs out. Returns whether it came true.
func until(cond: Callable, timeout := 30.0) -> bool:
	var t := 0.0
	while not cond.call() and t < timeout:
		await get_tree().create_timer(0.1).timeout
		t += 0.1
	return cond.call()


## A left click on a room object, the way the GUI delivers it.
func click(node: Node) -> void:
	E.clicked = node
	await node._on_click()


## Use an inventory item on a room object or another item.
func use(item: PopochiuInventoryItem, target: Node) -> void:
	E.clicked = target if not target is PopochiuInventoryItem else null
	await target._on_item_used(item)


## Saves a screenshot to $RLP_SHOTS/<name>.png when that is set (run windowed, not headless).
func shot(name: String) -> void:
	var dir := OS.get_environment("RLP_SHOTS")
	if dir == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join(name + ".png"))


## Waits for a choice menu (GameRoom.choose) and picks the option containing `text`.
## With real_click, it presses the button with a real mouse click, as a player would.
func pick(text: String, real_click := false) -> bool:
	var find := func():
		var m: Node = get_tree().root.find_child("ChoiceMenu", true, false)
		return m if m and not m.is_queued_for_deletion() else null
	await until(func(): return find.call() != null, 60.0)
	var menu: Node = find.call()
	if not menu:
		print("[info] no choice menu for ", text)
		return false
	await get_tree().process_frame
	for b in menu.find_children("*", "Button", true, false):
		if text in b.text:
			if real_click:
				var at: Vector2 = b.get_global_rect().get_center()
				var mv := InputEventMouseMotion.new()
				mv.position = at
				mv.global_position = at
				get_viewport().push_input(mv, true)
				await get_tree().process_frame
				for pressed in [true, false]:
					var ev := InputEventMouseButton.new()
					ev.button_index = MOUSE_BUTTON_LEFT
					ev.pressed = pressed
					ev.position = at
					ev.global_position = at
					get_viewport().push_input(ev, true)  # viewport coordinates, whatever the window size
					await get_tree().process_frame
			else:
				b.pressed.emit()
			await get_tree().process_frame
			return true
	print("[info] no option ", text)
	return false
