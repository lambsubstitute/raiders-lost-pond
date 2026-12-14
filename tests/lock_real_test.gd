extends "res://tests/test_base.gd"
## Fills the Rock Cycle Lock the way a player does: select the rock in the inventory, really click the
## lock panel, then really click the socket. lair_test calls the room script directly instead.


func room_is(name: String) -> bool:
	return R.current != null and R.current.script_name == name and R.current.is_current


func real_click(at: Vector2) -> void:
	Input.warp_mouse(at)
	var mv := InputEventMouseMotion.new()
	mv.position = at
	mv.global_position = at
	get_viewport().push_input(mv, true)
	for i in 3:
		await get_tree().physics_frame
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
		await get_tree().physics_frame
		await get_tree().process_frame


func run() -> void:
	for k in ["intro_seen", "pebble_bagged", "streak_done", "slice_done", "museum_intro", "shutter_up", "museum_done",
			"glacier_intro", "battle_won", "cave_seen", "page_taken", "gneiss_heard", "door_open", "iceland_done",
			"lair_intro", "map_seen", "basalt_taken", "sandstone_taken", "gneiss_rock_taken"]:
		Globals.set(k, true)
	R.goto_room("Lair")
	await until(func(): return room_is("Lair") and not G.is_blocked, 60.0)
	await wait(1.0)
	for r in ["Basalt", "Sandstone", "GneissRock"]:
		I.get_item_instance(r).add()
	await wait(0.5)
	var lair: Node = R.current
	var panel: Node2D = lair.get_node("Props/LockPanel")
	var poly: PackedVector2Array = panel.interaction_polygon
	var centre := Vector2.ZERO
	for p in poly:
		centre += p
	centre = panel.to_global(centre / poly.size())
	var screen: Vector2 = get_viewport().get_canvas_transform() * centre
	print("[info] panel at ", screen)

	for pair in [["Basalt", "The volcano socket"], ["Sandstone", "The layers socket"], ["GneissRock", "The squeeze socket"]]:
		I.get_item_instance(pair[0]).set_active()
		await get_tree().process_frame
		check(I.active != null and I.active.script_name == pair[0], "%s in hand" % pair[0])
		await real_click(screen)
		if pair[0] != "Basalt":
			# an impatient player clicks the floor while Beth talks, and again beside the menu
			await wait(1.5)
			await real_click(Vector2(60, 640))
			await until(func(): return get_tree().root.find_child("ChoiceMenu", true, false) != null, 20.0)
			await real_click(Vector2(60, 640))
		check(await pick(pair[1], true), "%s: socket menu, clicked for real" % pair[0])
		await until(func(): return not I.is_item_in_inventory(pair[0]), 20.0)
		await until(func(): return not G.is_blocked and get_tree().root.find_child("ChoiceMenu", true, false) == null, 30.0)
		await wait(1.0)
		await shot("lock_" + pair[0])
		check(not I.is_item_in_inventory(pair[0]), "%s went in" % pair[0])
	check(Globals.lock_mask == 7, "the lock is full")
	check(await until(func(): return not G.is_blocked, 15.0), "the game isn't stuck once the lock is full")
	await wait(2.0)
	check(I.active == null, "nothing left in hand")
	await shot("lock_full")
	# the lever must still be clickable for real
	var lever: Node2D = lair.get_node("Props/Lever")
	var lp := Vector2.ZERO
	for p in lever.interaction_polygon:
		lp += p
	lp = get_viewport().get_canvas_transform() * lever.to_global(lp / lever.interaction_polygon.size())
	await real_click(lp)
	check(await until(func(): return Globals.mountain_stopped, 30.0), "the lever stops the mountain")
