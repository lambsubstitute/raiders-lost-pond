extends "res://tests/test_base.gd"
## A save made after the streak test but before the phone call finished: loading it rings the
## phone again and reaches the end card, instead of leaving Beth stuck at the pond.


func run() -> void:
	Globals.intro_seen = true
	Globals.bucket_found = true
	Globals.pebble_calm = true
	Globals.pebble_bagged = true
	Globals.streak_done = true
	R.goto_room("KettlePond")
	await until(func(): return R.current and R.current.script_name == "KettlePond", 20.0)
	check(await until(func(): return Globals.slice_done, 60.0), "the phone call plays and finishes the slice")
	check(not G.is_blocked, "the GUI is unblocked afterwards")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save_%d.json" % Globals.SAVE_SLOT))
