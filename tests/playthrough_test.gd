extends "res://tests/test_base.gd"
## Plays the first slice: title, cold open, kettle pond puzzle chain, phone call, museum arrival.


func run() -> void:
	check(R.current.script_name == "Title", "game starts on the title screen")
	R.current.start_game(false)
	check(await until(func(): return R.current and R.current.script_name == "KettlePond", 120.0),
		"cold open plays and cuts to the kettle pond")
	check(await until(func(): return Globals.intro_seen, 60.0), "pond intro plays")
	for it in ["RockHammer", "HandLens", "StreakPlate", "Apple"]:
		check(I.is_item_in_inventory(it), "Beth starts with the %s" % it)

	var pond: Node = R.current
	check(Globals.current_step() == "look", "first step: look at the pebble")
	await click(C.Bertie)
	check(Globals.hint_level == 1, "clicking Bertie gives a hint")

	await click(pond.get_node("Props/Pebble"))
	check(Globals.pebble_seen and Globals.current_step() == "bucket", "pebble hops away; next, find the bucket")
	await use(I.RockHammer, pond.get_node("Props/Pebble"))
	check(not Globals.pebble_calm, "the hammer doesn't calm the pebble")

	await click(pond.get_node("Hotspots/Reeds"))
	check(Globals.bucket_found and I.is_item_in_inventory("Bucket"), "clicking the reeds finds the bucket")
	check(not pond.get_node("Props/Bucket").visible, "bucket prop is gone from the reeds")

	await use(I.Bucket, pond.get_node("Hotspots/Pond"))
	check(I.is_item_in_inventory("BucketOfWater") and not I.is_item_in_inventory("Bucket"),
		"bucket filled at the pond")
	check(Globals.current_step() == "cool", "next: cool the pebble")

	await use(I.BucketOfWater, pond.get_node("Props/Pebble"))
	check(Globals.pebble_calm, "icy water calms the pebble")
	check(not I.is_item_in_inventory("Bucket") and not I.is_item_in_inventory("BucketOfWater"), "the empty bucket is left by the pond")

	await click(pond.get_node("Props/Pebble"))
	check(Globals.pebble_bagged and I.is_item_in_inventory("Pebble"), "calm pebble picked up")
	check(not pond.get_node("Props/Pebble").visible, "pebble prop hidden once bagged")

	await use(I.Pebble, I.StreakPlate)
	check(Globals.streak_done, "streak test done")
	check(Globals.slice_done, "the President phones; slice complete")
	check(await until(func(): return Globals.museum_intro, 90.0), "the helicopter drops Beth at the museum")
	check(not G.is_blocked, "the GUI is not left blocked after the cutscenes")
