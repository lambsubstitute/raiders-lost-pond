extends "res://tests/test_base.gd"
## Plays the lair: Gneiss's entrance, the map, the Rock Cycle Lock and the lever, on to the finale at the pond.


func room_is(name: String) -> bool:
	return R.current != null and R.current.script_name == name and R.current.is_current


func run() -> void:
	for k in ["intro_seen", "pebble_bagged", "streak_done", "slice_done", "museum_intro", "shutter_up", "museum_done",
			"glacier_intro", "battle_won", "cave_seen", "page_taken", "gneiss_heard", "door_open"]:
		Globals.set(k, true)
	R.goto_room("IceCave")
	await until(func(): return room_is("IceCave"), 30.0)
	await wait(1.0)
	G.block()
	await R.current.finale()
	check(Globals.iceland_done, "the Iceland level ends")
	check(await until(func(): return room_is("Lair"), 30.0), "into the walking mountain")
	check(await until(func(): return Globals.lair_intro and not G.is_blocked, 90.0), "Gneiss gloats and leaves")
	check(not C.Gneiss.visible, "Gneiss has gone to polish his cannon")
	var lair: Node = R.current
	await shot("lair")
	check(Globals.current_step() == "map", "first step: the map")

	await click(lair.get_node("Hotspots/MapScreen"))
	check(Globals.map_seen, "the map shows he's marching on Beth's pond")
	check(Globals.current_step() == "rocks", "next: the rocks")
	await click(lair.get_node("Props/Lever"))
	check(not Globals.mountain_stopped, "the lever is locked")

	for r in ["Basalt", "Sandstone", "GneissRock"]:
		await click(lair.get_node("Props/" + r))
		check(I.is_item_in_inventory(r) and not lair.get_node("Props/" + r).visible, "picked up the %s" % r)
	check(Globals.current_step() == "lock", "next: the lock")

	lair.on_use("Basalt", "LockPanel")
	check(await pick("The layers socket", true), "a socket menu, clicked for real")
	await until(func(): return not G.is_blocked and lair.get_tree().root.find_child("ChoiceMenu", true, false) == null, 30.0)
	await wait(0.5)
	check(Globals.lock_mask == 0 and I.is_item_in_inventory("Basalt"), "basalt isn't sedimentary")
	for pair in [["Basalt", "The volcano socket"], ["Sandstone", "The layers socket"], ["GneissRock", "The squeeze socket"]]:
		lair.on_use(pair[0], "LockPanel")
		check(await pick(pair[1]), "%s into %s" % pair)
		await until(func(): return not I.is_item_in_inventory(pair[0]), 30.0)
		await wait(0.5)
	check(await until(func(): return Globals.lock_mask == 7, 30.0), "the Rock Cycle Lock is full")
	check(lair.get_node("Props/LockPanel/Sprite2D").frame == 7, "the lock shows all three")
	await until(func(): return not G.is_blocked, 30.0)
	await wait(1.0)
	check(Globals.current_step() == "lever", "next: the lever")
	await click(C.Bertie)
	check(Globals.hint_level == 1, "Bertie hints in the lair")

	await click(lair.get_node("Props/Lever"))
	check(Globals.mountain_stopped, "the lever stops the mountain beside the pond")
	check(await until(func(): return room_is("PondFinale"), 30.0), "down to the pond for the finale")
	check(await until(func(): return Globals.finale_intro and not G.is_blocked, 90.0), "Gneiss's cannon starts charging")
	check(C.Gneiss.visible, "Gneiss is at the pond")
	check(Globals.current_step() == "core", "first finale step: core the pond")
