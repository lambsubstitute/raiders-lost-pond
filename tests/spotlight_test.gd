extends "res://tests/test_base.gd"
## The gold star in the top bar (or Space) makes everything clickable in the room glow.


func run() -> void:
	Globals.intro_seen = true
	R.goto_room("BackLab")
	await until(func(): return R.current and R.current.script_name == "BackLab", 20.0)
	await wait(1.5)
	await until(func(): return not G.is_blocked, 60.0)
	var btn: Control = Spotlight.button
	check(btn != null and btn.is_visible_in_tree(), "the star button is in the top bar")
	if btn == null:
		return
	var settings: Control = btn.get_parent().get_node("SettingsBtn")
	check(btn.get_global_rect().end.x <= settings.get_global_rect().position.x + 1,
			"it sits just left of the settings button")
	check(btn.size.x >= 80 and btn.size.y >= 80, "it's big enough to hit")

	btn.pressed.emit()
	await wait(0.4)
	check(is_instance_valid(Spotlight.overlay), "clicking it lights things up")
	check("Sniffer" in Spotlight.last_spots and "Desk" in Spotlight.last_spots,
			"the Sniffer and the desk both glow")
	check("Bertie" in Spotlight.last_spots, "Bertie glows too (he gives hints)")
	check(not C.player.script_name in Spotlight.last_spots, "Beth doesn't glow")
	check(Sound.last_sound == "sparkle", "with a sparkle sound")
	await shot("spotlight_lab")
	await until(func(): return not is_instance_valid(Spotlight.overlay), 6.0)
	check(not is_instance_valid(Spotlight.overlay), "the glow fades away by itself")

	var key := InputEventKey.new()
	key.keycode = KEY_SPACE
	key.pressed = true
	Input.parse_input_event(key)
	await wait(0.3)
	check(is_instance_valid(Spotlight.overlay), "Space does the same")
	await until(func(): return not is_instance_valid(Spotlight.overlay), 6.0)

	G.block()
	Spotlight.show_clickables()
	await wait(0.2)
	check(not is_instance_valid(Spotlight.overlay), "nothing glows during a cutscene")
	G.unblock()

	R.goto_room("Lair")
	await until(func(): return R.current and R.current.script_name == "Lair", 20.0)
	await wait(1.5)
	await until(func(): return not G.is_blocked, 60.0)
	Spotlight.show_clickables()
	await wait(0.4)
	check(Spotlight.last_spots.size() >= 3, "the lair's rocks and things glow (%d)" % Spotlight.last_spots.size())
	await shot("spotlight_lair")
