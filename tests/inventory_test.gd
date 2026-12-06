extends "res://tests/test_base.gd"
## Selecting an item in the inventory bar and using it on a hotspot, through the same input
## handlers a real click goes through. (Headless Godot doesn't route mouse events to controls,
## so the click event is handed to the item's own GUI input handler.)


func _press(node: Control) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	node._on_gui_input(ev)
	await wait(0.3)


func run() -> void:
	Globals.intro_seen = true
	R.goto_room("KettlePond")
	await until(func(): return R.current and R.current.script_name == "KettlePond", 20.0)
	await wait(1.5)
	I.Bucket.add()
	await wait(0.5)
	var slot: Control = null
	for n in get_tree().root.find_children("*", "PopochiuInventoryItem", true, false):
		if n.script_name == "Bucket" and n.is_visible_in_tree():
			slot = n
	check(slot != null, "the bucket shows in the inventory bar")
	await _press(slot)
	check(I.active == I.Bucket, "clicking the bucket icon picks it up as the cursor")
	var pond: PopochiuClickable = R.current.get_node("Hotspots/Pond")
	E.clicked = pond
	await pond.on_item_used(I.active)
	check(I.is_item_in_inventory("BucketOfWater"), "then clicking the pond fills the bucket")
	check(I.active == null, "the cursor goes back to normal after using an item")

	# a full late-game bag still fits on the bar
	for it in ["RockHammer", "HandLens", "StreakPlate", "Apple", "Pebble", "Coin", "Penknife", "Sniffer",
			"IceAxe", "DiaryPage", "Basalt", "Sandstone", "GneissRock"]:
		I.get_item_instance(it).add()
	await wait(3.0)
	var off := get_tree().root.find_children("*", "PopochiuInventoryItem", true, false).filter(func(n):
		return n.is_visible_in_tree() and (n.get_global_rect().position.x < 0 or n.get_global_rect().end.x > 1200))
	check(off.is_empty(), "all fourteen items fit on the inventory bar %s" % [off.map(func(n): return n.script_name)])
