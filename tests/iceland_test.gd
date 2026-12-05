extends "res://tests/test_base.gd"
## Plays the Iceland level: landing, Grumbold's rock-knowledge battle, the ice cave, the diary
## page and the eruption password, to the end card.


func room_is(name: String) -> bool:
	return R.current != null and R.current.script_name == name and R.current.is_current


func run() -> void:
	for k in ["intro_seen", "pebble_bagged", "streak_done", "slice_done", "museum_intro", "shutter_up",
			"lab_visited", "gneiss_known", "sniffer_seen", "quartz_point_taken", "sniffer_powered", "museum_done"]:
		Globals.set(k, true)
	I.Sniffer.add()
	R.goto_room("Glacier")
	check(await until(func(): return room_is("Glacier"), 30.0), "lands on the glacier")
	check(await until(func(): return Globals.glacier_intro and not G.is_blocked, 60.0), "landing cutscene plays")
	var glacier: Node = R.current
	await shot("glacier")
	check(Globals.current_step() == "gnome", "first step: the gnome")

	glacier.on_click("CaveMouth")  # Grumbold steps in: the battle runs while we answer
	check(await pick("Granite", true), "question 1 answered with a real mouse click while the GUI is blocked")
	await until(func(): return get_tree().root.find_child("ChoiceMenu", true, false) != null, 60.0)
	await wait(0.3)
	await shot("battle")
	check(await pick("A glacial erratic"), "question 2 shows")
	check(await pick("Bertie, help!"), "Bertie can help mid-battle")
	check(await pick("An esker"), "question 3 asked again after Bertie's hint")
	check(await pick("A kettle hole"), "question 4")
	check(await pick("Two: a light summer"), "question 5: varves")
	check(await pick("Diamond"), "the question Beth got wrong comes back")
	check(await until(func(): return Globals.battle_won, 60.0), "Beth wins the battle")
	check(I.is_item_in_inventory("IceAxe"), "Grumbold lends her the ice axe")
	check(await until(func(): return not G.is_blocked, 20.0), "the battle unblocks the GUI")
	check(C.Grumbold.position.x < 700, "Grumbold steps out of the cave mouth")
	check(Globals.current_step() == "enter_cave", "next: the cave")

	await click(glacier.get_node("Hotspots/CaveMouth"))
	check(await until(func(): return room_is("IceCave"), 20.0), "into the ice cave")
	check(await until(func(): return Globals.cave_seen and not G.is_blocked, 30.0), "the cave is blue")
	var cave: Node = R.current
	await shot("ice_cave")
	await use(I.RockHammer, cave.get_node("Props/FrozenPage"))
	check(not Globals.page_taken, "the hammer is too blunt for the page")
	await use(I.IceAxe, cave.get_node("Props/FrozenPage"))
	check(Globals.page_taken and I.is_item_in_inventory("DiaryPage"), "the ice axe chips out the diary page")
	check(not cave.get_node("Props/FrozenPage").visible, "page gone from the ice")
	check(Globals.current_step() == "password", "next: the password")

	cave.on_click("SteelDoor")
	check(await pick("Hekla"), "keypad menu shows")
	check(await pick("Step back"), "Beth can step back from the keypad")
	check(await until(func(): return not G.is_blocked, 20.0) and not Globals.door_open, "the door stays shut")
	cave.on_click("SteelDoor")
	check(await pick("Eyjafjallaj"), "Eyjafjallajökull")
	check(await until(func(): return Globals.iceland_done, 60.0), "the door opens and the mountain stands up")
	check(cave.get_node("Props/SteelDoor/Sprite2D").frame == 1, "door shows open")
	check(await until(func(): return not G.is_blocked, 60.0), "the GUI is not left blocked")
	var card := cave.find_children("*", "Label", true, false).filter(func(l): return "TO BE CONTINUED" in l.text)
	check(not card.is_empty(), "the end card is up by the time the GUI unblocks (the cutscene stayed blocked)")
	await shot("iceland_end")
