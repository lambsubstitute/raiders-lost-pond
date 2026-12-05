extends "res://tests/test_base.gd"
## Carry on: an autosave from the middle of the pond puzzle loads back into a working room.


func run() -> void:
	Globals.intro_seen = true
	R.goto_room("KettlePond")
	await until(func(): return R.current and R.current.script_name == "KettlePond" and R.current.is_current, 20.0)
	await wait(1.0)
	Globals.bucket_found = true
	I.Bucket.add()
	await wait(0.5)
	E.save_game(Globals.SAVE_SLOT, "test")
	await wait(0.5)
	Globals.bucket_found = false
	R.goto_room("Title")
	await until(func(): return R.current and R.current.script_name == "Title", 20.0)
	R.current.start_game(true)  # the Carry on button, pressed while the title is still fading in
	check(await until(func(): return R.current and R.current.script_name == "KettlePond" and R.current.is_current, 20.0),
		"Carry on returns to the kettle pond and the room takes clicks")
	check(Globals.bucket_found, "puzzle progress comes back")
	check(I.is_item_in_inventory("Bucket"), "inventory comes back")
	check(not R.current.get_node("Props/Bucket").visible, "props match the saved progress")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save_%d.json" % Globals.SAVE_SLOT))
