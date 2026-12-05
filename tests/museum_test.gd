extends "res://tests/test_base.gd"
## Plays the museum level from the end of the pond's phone call to the flight to Iceland.


func room_is(name: String) -> bool:
	return R.current != null and R.current.script_name == name and R.current.is_current


func run() -> void:
	for k in ["intro_seen", "pebble_seen", "bucket_found", "pebble_calm", "pebble_bagged", "streak_done"]:
		Globals.set(k, true)
	R.goto_room("KettlePond")
	await until(func(): return room_is("KettlePond"), 20.0)
	await wait(0.5)
	G.block()
	await R.current.phone_call()
	check(await until(func(): return room_is("GrandHall"), 30.0), "the phone call ends with a trip to the museum")
	check(await until(func(): return Globals.museum_intro, 90.0), "the Curator explains the shutter")
	check(I.is_item_in_inventory("Coin") and I.is_item_in_inventory("Penknife"), "Beth gets the coin and the penknife")
	check(not G.is_blocked, "the arrival cutscene unblocks the GUI")
	var hall: Node = R.current
	await wait(1.0)
	await shot("hall_start")
	check(Globals.current_step() == "crystals", "first museum step: find the crystals")

	await click(hall.get_node("Hotspots/LabDoor"))
	check(room_is("GrandHall"), "the lab door is shut while the shutter is down")
	await use(I.Coin, hall.get_node("Props/MohsCase"))
	check(Globals.mohs_mask == 0, "a coin doesn't go in the display")

	for p in ["CrystalMilky", "CrystalPurple", "CrystalClear"]:
		await click(hall.get_node("Props/" + p))
		check(I.is_item_in_inventory(p) and not hall.get_node("Props/" + p).visible, "picked up the %s" % p)
	check(Globals.current_step() == "test", "next: test them")
	C.player.say("Fingernail first...")
	await wait(0.6)
	await shot("hall_speech")

	await use(I.CrystalPurple, hall.get_node("Props/MohsCase"))
	check(Globals.mohs_mask == 0, "an untested crystal is refused")

	await use(I.Coin, I.CrystalMilky)
	check(I.is_item_in_inventory("Gypsum") and not I.is_item_in_inventory("CrystalMilky"), "a fingernail scratches it: gypsum")
	await use(I.Coin, I.CrystalPurple)
	check(I.is_item_in_inventory("CrystalPurple"), "the coin can't scratch the purple one: not settled yet")
	await use(I.Penknife, I.CrystalPurple)
	check(I.is_item_in_inventory("Fluorite"), "steel scratches it: fluorite")
	await use(I.CrystalClear, I.Penknife)
	check(I.is_item_in_inventory("Quartz"), "nothing scratches the clear one: quartz (used either way round)")
	check(Globals.current_step() == "case", "next: put them back")

	for m in ["Gypsum", "Fluorite", "Quartz"]:
		await use(I.get_item_instance(m), hall.get_node("Props/MohsCase"))
	check(Globals.mohs_mask == 7, "all three are back in the display")
	check(hall.get_node("Props/MohsCase/Sprite2D").frame == 7, "the display shows them")
	check(Globals.shutter_up and not hall.get_node("Props/Shutter").visible, "the shutter lifts")
	check(Globals.current_step() == "go_lab", "next: the lab")
	await shot("hall_open")

	await click(hall.get_node("Hotspots/LabDoor"))
	check(await until(func(): return room_is("BackLab"), 20.0), "through the lab door")
	check(await until(func(): return Globals.lab_visited, 20.0), "into the lab")
	var lab: Node = R.current
	await shot("lab")
	await click(lab.get_node("Hotspots/Desk"))
	check(Globals.gneiss_known, "the desk gives Gneiss away")
	await click(lab.get_node("Props/Sniffer"))
	check(Globals.sniffer_seen and not I.is_item_in_inventory("Sniffer"), "the Sniffer is dead and runs on quartz")
	check(Globals.current_step() == "spar", "next: find the quartz")
	await click(lab.get_node("Props/TrayQuartz"))
	check(Globals.spar_seen and not Globals.quartz_point_taken, "the 'quartz?' one shows double: Iceland spar")
	await click(lab.get_node("Props/TraySpar"))
	check(I.is_item_in_inventory("QuartzPoint"), "the 'calcite?' one is the real quartz")
	await use(I.QuartzPoint, lab.get_node("Props/Sniffer"))
	check(Globals.sniffer_powered and lab.get_node("Props/Sniffer/Sprite2D").frame == 1, "quartz powers the Sniffer")
	await click(lab.get_node("Props/Sniffer"))
	check(I.is_item_in_inventory("Sniffer"), "Beth takes the Sniffer")
	check(Globals.current_step() == "globe", "next: the globe")
	await click(C.Bertie)
	check(Globals.hint_level == 1, "Bertie hints in the lab too")

	await click(lab.get_node("Hotspots/HallDoor"))
	check(await until(func(): return room_is("GrandHall"), 20.0), "back to the hall and...")
	await wait(0.5)
	check(C.player.position.x > 900, "Beth comes out by the lab door")
	await click(R.current.get_node("Hotspots/LabDoor"))
	check(await until(func(): return room_is("BackLab"), 20.0), "...back to the lab")
	await wait(0.5)
	await use(I.Sniffer, R.current.get_node("Hotspots/Globe"))
	check(Globals.museum_done, "the Sniffer points to Iceland: museum done")
	check(await until(func(): return room_is("Glacier"), 30.0), "and a helicopter flies them to Iceland")
	check(await until(func(): return Globals.glacier_intro, 60.0), "where they land")
	check(not G.is_blocked, "the GUI is not left blocked")
