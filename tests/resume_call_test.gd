extends "res://tests/test_base.gd"
## A save made after the streak test but before the phone call finished: loading it (Carry on)
## rings the phone again and goes on to the museum, instead of leaving Beth stuck at the pond.


func run() -> void:
	Globals.intro_seen = true
	Globals.bucket_found = true
	Globals.pebble_calm = true
	Globals.pebble_bagged = true
	R.goto_room("KettlePond")
	await until(func(): return R.current and R.current.script_name == "KettlePond" and R.current.is_current, 20.0)
	await wait(1.0)
	Globals.streak_done = true
	E.save_game(Globals.SAVE_SLOT, "test")
	await wait(0.5)
	Globals.streak_done = false
	R.goto_room("Title")
	await until(func(): return R.current and R.current.script_name == "Title", 20.0)
	R.current.start_game(true)
	check(await until(func(): return Globals.slice_done, 90.0), "Carry on rings the phone again and finishes the slice")
	check(await until(func(): return Globals.museum_intro, 90.0), "and goes on to the museum")
	check(not G.is_blocked, "the GUI is unblocked afterwards")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save_%d.json" % Globals.SAVE_SLOT))
