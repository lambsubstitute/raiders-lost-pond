extends Node
## Shared test helpers. A test extends this, overrides run(), and calls check().
## Dialogue and system text are clicked through automatically, so cutscenes play out headless.

var failures := 0
var checks := 0


func _ready() -> void:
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
	for n in get_tree().root.find_children("SystemText*", "", true, false):
		if n is CanvasItem and n.visible and n.has_method("close"):
			n.close()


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
