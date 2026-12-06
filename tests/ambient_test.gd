extends "res://tests/test_base.gd"
## Every room with ambient motion gets its overlay, between the background and the props, and it
## keeps moving.


func run() -> void:
	Globals.intro_seen = true
	for room: String in ["KettlePond", "Glacier", "IceCave", "BackLab", "Lair", "PondFinale"]:
		R.goto_room(room)
		await until(func(): return R.current and R.current.script_name == room, 20.0)
		await wait(1.5)
		var a: Ambient = R.current.get_node_or_null("Ambient")
		check(a != null and not a.effects.is_empty(), "%s has its ambient motion" % room)
		if a == null:
			continue
		check(a.z_index > R.current.get_node("Background").z_index and a.z_index < 0,
				"%s's ambient layer sits over the background, under the props" % room)
		var t0 := a.t
		await wait(0.5)
		check(a.t > t0, "%s's ambient motion is running" % room)
		await shot("ambient_" + room.to_snake_case())
	R.goto_room("GrandHall")
	await until(func(): return R.current and R.current.script_name == "GrandHall", 20.0)
	await wait(1.0)
	check(R.current.get_node_or_null("Ambient") == null, "rooms without effects get no overlay")
