extends "res://tests/test_base.gd"
## A small thing sitting on a big thing gets the click, whichever the cursor reached first:
## the Neutrino Sniffer on Gneiss's old desk used to lose to the desk.


func run() -> void:
	Globals.intro_seen = true
	R.goto_room("BackLab")
	await until(func(): return R.current and R.current.script_name == "BackLab", 20.0)
	await wait(1.5)
	var desk: PopochiuClickable = R.current.get_node("Hotspots/Desk")
	var sniffer: PopochiuClickable = R.current.get_node("Props/Sniffer")
	check(sniffer.visible, "the Sniffer is on the desk")
	desk._on_mouse_entered()
	sniffer._on_mouse_entered()
	await wait(0.1)
	check(E.hovered == sniffer, "desk first, then the Sniffer: the Sniffer gets the click")
	sniffer._on_mouse_exited()
	desk._on_mouse_exited()
	sniffer._on_mouse_entered()
	desk._on_mouse_entered()
	await wait(0.1)
	check(E.hovered == sniffer, "Sniffer first, then the desk: still the Sniffer")
	sniffer._on_mouse_exited()
	await wait(0.1)
	check(E.hovered == desk, "off the Sniffer, the desk is clickable again")
	desk._on_mouse_exited()
