extends "res://tests/test_base.gd"
## Music per room with a crossfade, sound words in system texts, the pickup sound, the ending tune.


func room_is(name: String) -> bool:
	return R.current != null and R.current.script_name == name and R.current.is_current


func run() -> void:
	check(AudioServer.get_bus_index("Music") != -1 and AudioServer.get_bus_index("Effects") != -1,
		"Music and Effects buses for the volume sliders")
	for track in Sound.ROOM_MUSIC.values() + ["ending"]:
		var s: AudioStreamWAV = load("res://game/audio/music/%s.wav" % track)
		check(s != null and s.loop_mode == AudioStreamWAV.LOOP_FORWARD, "music %s loops" % track)
	var sounds := ["tick", "pickup", "hop", "splash", "clink", "rumble", "click", "buzz"]
	for pair in Sound.TEXT_SOUNDS:
		sounds.append(pair[1])
	var missing := sounds.filter(func(s): return not ResourceLoader.exists("res://game/audio/sfx/%s.wav" % s))
	check(missing.is_empty(), "every sound exists %s" % [missing])

	check(await until(func(): return R.current != null and Sound.current_music == "theme", 30.0), "the title plays the theme")
	for k in ["intro_seen", "pebble_bagged", "streak_done", "slice_done", "museum_intro", "shutter_up", "museum_done",
			"glacier_intro", "battle_won", "cave_seen"]:
		Globals.set(k, true)
	R.goto_room("IceCave")
	await until(func(): return room_is("IceCave"), 30.0)
	check(await until(func(): return Sound.current_music == "ice", 10.0), "the ice cave plays the Iceland tune")
	await wait(Sound.FADE + 0.5)
	var playing := Sound._music.filter(func(p): return p.playing)
	check(playing.size() == 1 and playing[0].stream.resource_path.ends_with("ice.wav"), "the old tune faded out")

	Sound.from_text("BZZT!")
	check(Sound.last_sound == "buzz", "BZZT buzzes")
	Sound.from_text("Bring-bring! Bring-bring!")
	check(Sound.last_sound == "phone", "the phone rings")
	Sound.from_text("Nothing to hear here.")
	check(Sound.last_sound == "phone", "plain text is quiet")
	I.DiaryPage.add()
	await wait(0.2)
	check(Sound.last_sound == "pickup", "picking something up plays a sound")
	await R.current.show_end_card("THE END")
	check(Sound.current_music == "ending", "the end card plays the ending tune")
