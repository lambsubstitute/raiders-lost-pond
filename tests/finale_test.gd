extends "res://tests/test_base.gd"
## Plays the finale: core the pond, read the varves, cut the clay, Bertie bowls it, the end.


func room_is(name: String) -> bool:
	return R.current != null and R.current.script_name == name and R.current.is_current


func run() -> void:
	for k in ["intro_seen", "pebble_bagged", "streak_done", "slice_done", "museum_intro", "shutter_up", "museum_done",
			"glacier_intro", "battle_won", "cave_seen", "page_taken", "gneiss_heard", "door_open", "iceland_done",
			"lair_intro", "map_seen", "mountain_stopped"]:
		Globals.set(k, true)
	for it in ["HandLens", "Penknife", "RockHammer"]:
		I.get_item_instance(it).add()
	R.goto_room("PondFinale")
	check(await until(func(): return room_is("PondFinale"), 30.0), "back at the pond")
	check(await until(func(): return Globals.finale_intro and not G.is_blocked, 90.0), "Gneiss starts his cannon")
	var room: Node = R.current
	var cannon: CannonCharge = room.cannon
	check(cannon != null and cannon.visible and cannon.target == 10.0, "the cannon's charge meter shows 10 percent")
	await shot("finale")
	check(Globals.current_step() == "core", "first step: core the pond")

	room.on_use("Penknife", "CoreTable")
	await until(func(): return not G.is_blocked, 30.0)
	await wait(2.0)
	check(not Globals.clay_taken, "nothing to cut before coring")
	await click(room.get_node("Hotspots/CoreRig"))
	check(Globals.core_taken, "cored the pond")
	check(cannon.target == 30.0, "the meter climbs to 30 percent")
	check(room.get_node("Props/CoreTable/Sprite2D").frame == 1, "the core is on the table")
	check(Globals.current_step() == "read", "next: read the core")
	await click(C.Bertie)
	check(Globals.hint_level == 1, "Bertie hints in the finale")

	room.on_use("HandLens", "CoreTable")
	await until(func(): return room.find_child("ChoiceMenu", true, false) != null, 60.0)
	var prompt: Node = room.find_child("Prompt", true, false)
	check(prompt != null and "Ice Age clay" in prompt.text, "the question stays on screen above the answers")
	check(await pick("The black band near the top", true), "a layer menu, clicked for real")
	check(await pick("The grey clay at the very bottom"), "the ash is too young; the bottom clay is the one")
	await until(func(): return Globals.varves_read and not G.is_blocked, 60.0)
	check(Globals.varves_read, "found the Ice Age clay")
	check(cannon.target == 60.0, "the meter climbs to 60 percent")
	check(Globals.current_step() == "cut", "next: cut the clay")

	await use(I.get_item_instance("Penknife"), room.get_node("Props/CoreTable"))
	await until(func(): return Globals.clay_taken and not G.is_blocked, 60.0)
	check(I.is_item_in_inventory("IceAgeClay"), "cut out the Ice Age clay")
	check(room.get_node("Props/CoreTable/Sprite2D").frame == 2, "the core has a gap where the clay was")
	check(Globals.current_step() == "bowl", "next: get it into the cannon")
	await wait(1.2)
	check(cannon.charge == 90.0 and cannon.colour().r > cannon.colour().b, "90 percent, glowing hot")
	await shot("finale_core")

	var bg: Sprite2D = room.get_node("Background")
	var mountain := bg.texture
	use(I.get_item_instance("IceAgeClay"), C.Bertie)
	check(await until(func(): return bg.texture == room.HILL_BG, 90.0), "the mountain sits down into a hill")
	check(bg.texture != mountain, "the background really changes")
	check(not cannon.visible, "the cannon fired: its glow and meter are gone")
	await wait(1.5)
	await shot("finale_hill")
	check(await until(func(): return room.confetti_layer != null, 90.0), "confetti for the medal")
	await wait(1.5)
	await shot("finale_confetti")
	check(await until(func(): return Globals.antidote_fired and not G.is_blocked, 120.0), "Bertie bowls it in")
	check(not I.is_item_in_inventory("IceAgeClay"), "the clay went into the cannon")
	check(C.President.visible, "the President flies in with a medal")
	check(Globals.current_step() == "done", "the game is done")
	var card := func(): return not room.find_children("*", "Label", true, false).filter(
			func(l): return "THE END" in l.text).is_empty()
	check(await until(card, 60.0), "the ending card shows")
	await shot("finale_end")
