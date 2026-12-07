@tool
extends GameRoom
## The museum's Back Lab. Dr Gneiss's old desk gives away who is behind the hopping rocks; his
## Neutrino Sniffer runs on quartz; the labels on the two clear crystals were swapped by the
## hopping, so Beth tells quartz from calcite by double refraction; the Sniffer on the globe
## points to Iceland. Hotspot and prop scripts call on_click / on_look / on_use here.
##
## Note the props are named after their (wrong) labels: TrayQuartz says "quartz?" but is really
## calcite (Iceland spar); TraySpar says "calcite?" but is really quartz.

const Data := preload('room_back_lab_state.gd')
const FROM_HALL := Vector2(182, 609)  # art/renders/back_lab.json spots.beth
const LOOKS := {
	"HallDoor": ["The door back to the Grand Hall."],
	"Desk": ["Dr Gneiss's old desk, still covered in dust."],
	"Microscope": ["A petrological microscope. There's a thin section on it: rock sliced so thin that light shines through.",
		"Under polarised light the crystals glow like stained glass. Every geologist's favourite view.",
		"B:It looks like a kaleidoscope! A ROCK-aleidoscope."],
	"RockSaw": ["A diamond-bladed rock saw. Diamond is the only thing hard enough to cut through anything.",
		"B:Diamond, hardness ten. I was listening, Mum."],
	"Seismograph": ["The seismograph. It's scribbling like mad. Every hopping rock in the city is a tiny earthquake.",
		"B:It's drawing better than me.",
		"Dr Lehmann read squiggles like these and worked out the Earth has a solid ball of iron in the middle."],
	"Globe": ["A big old globe. Rather dusty round the North Atlantic."],
	"Sniffer": [],
	"TrayQuartz": ["Two clear crystals on a tray. This one's labelled 'quartz?'."],
	"TraySpar": ["Two clear crystals on a tray. This one's labelled 'calcite?'."],
}

var state: Data = load("res://game/rooms/back_lab/room_back_lab.tres")


func _on_room_entered() -> void:
	if Engine.is_editor_hint():
		return
	C.player.stop_walking()
	if Globals.entry == "hall":
		C.player.position = FROM_HALL
		C.player.face_right()
	Globals.entry = ""
	_sync_props()


func _on_restore_from_savegame() -> void:
	_sync_props()
	await _resume_story()


func _on_room_transition_finished() -> void:
	if Engine.is_editor_hint():
		return
	await _resume_story()


func _resume_story() -> void:
	if Globals.museum_done:
		R.goto_room("Glacier")  # saved just after the call: on to Iceland
	elif not Globals.lab_visited:
		G.block()
		await C.Bertie.say("It smells like old rocks in here.")
		await C.player.say("Best smell in the world.")
		Globals.lab_visited = true
		Globals.autosave()
		G.unblock()
	else:
		Globals.autosave()


func _sync_props() -> void:
	var taken := Globals.sniffer_powered and I.is_item_in_inventory("Sniffer") or Globals.museum_done
	$Props/Sniffer.visible = not taken
	$Props/Sniffer.clickable = not taken
	$Props/Sniffer/Sprite2D.frame = 1 if Globals.sniffer_powered else 0
	$Props/TraySpar.visible = not Globals.quartz_point_taken
	$Props/TraySpar.clickable = not Globals.quartz_point_taken


func on_click(what: String) -> void:
	match what:
		"HallDoor":
			await C.player.walk_to_clicked()
			Globals.entry = "lab"
			R.goto_room("GrandHall")
		"Desk":
			await C.player.walk_to_clicked()
			await C.player.face_clicked()
			await read_desk()
		"Sniffer":
			await C.player.walk_to_clicked()
			await C.player.face_clicked()
			await click_sniffer()
		"TrayQuartz":
			await C.player.walk_to_clicked()
			await C.player.face_clicked()
			await look_spar()
		"TraySpar":
			await C.player.walk_to_clicked()
			await C.player.face_clicked()
			await take_quartz()
		_:
			await walk_and_say(LOOKS.get(what, ["Hmm."]))


func on_look(what: String) -> void:
	await C.player.face_clicked()
	await say_lines((LOOKS.get(what, []) + ["A strange gadget."]).slice(0, 1))


func read_desk() -> void:
	if Globals.gneiss_known:
		await say_lines(["Dr Gneiss's desk. The photo, the letter, and a lot of dust.",
			"B:He went from gneiss to NASTY."])
		return
	G.block()
	await C.player.say("A staff photo. 'Mineral Department, 1999.' And there, scowling at the end: 'Dr I. Gneiss'.")
	await C.player.say("And a letter. 'Dear Dr Gneiss, following the incident in which you zapped the gift shop with a home-made neutrino gun...'")
	await C.player.say("'...your services are no longer required. P.S. Please return the mugs.'")
	await C.player.say("A home-made neutrino gun. Dr Igneous Gneiss. HE'S behind the hopping rocks!")
	await C.Bertie.say("He went from gneiss to NASTY.")
	await C.player.say("...Good one, Bertie.")
	Globals.gneiss_known = true
	Globals.autosave()
	G.unblock()


func click_sniffer() -> void:
	if Globals.sniffer_powered:
		await C.player.say("It's still beeping, and pointing north-west. Coming with us.")
		$Props/Sniffer.visible = false
		$Props/Sniffer.clickable = false
		I.Sniffer.add()
		Globals.autosave()
		return
	await C.player.say("A box with a dish on top. A label: 'NEUTRINO SNIFFER. Property of Dr I. Gneiss.'")
	await C.player.say("It's dead. There's an empty socket, and a sticky note:")
	await C.player.say("'Runs on QUARTZ. Do not use the cheap stuff. - I.G.'")
	await C.player.say("Of course. Squeeze quartz and it makes a tiny voltage. It's how a quartz watch keeps time.")
	Globals.sniffer_seen = true
	Globals.autosave()


# Labelled "quartz?", but the writing shows up double through it: calcite. Iceland spar.
func look_spar() -> void:
	await C.player.say("Labelled 'quartz?'. Let me hold it over the label and look through it...")
	await C.player.say("The writing's DOUBLE! Two of every letter.")
	await C.player.say("That's double refraction. Only calcite does that so strongly. This is calcite: Iceland spar!")
	await C.player.say("The labels got swapped when everything hopped. Vikings may have used Iceland spar to find the sun on cloudy days.")
	if not Globals.spar_seen:
		await C.player.say("There's a donor card underneath. 'Iceland spar. Donated by Dr I. Gneiss, Reykjavik.'")
		await C.Bertie.say("He gave a rock to a museum and then zapped it? That's a bit rich.")
	Globals.spar_seen = true
	Globals.autosave()


# Labelled "calcite?", but one clean image through it: quartz.
func take_quartz() -> void:
	await C.player.say("Labelled 'calcite?'. Through it, the label looks... normal. Just one image.")
	await C.player.say("Calcite would make it double. So this is the quartz, whatever the label says.")
	$Props/TraySpar.visible = false
	$Props/TraySpar.clickable = false
	I.QuartzPoint.add()
	Globals.quartz_point_taken = true
	Globals.autosave()


func on_use(item: String, what: String) -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	if what == "Sniffer" and item == "QuartzPoint":
		await power_sniffer()
	elif what == "Sniffer" and item in Museum.IDENTIFIES:
		await C.player.say("I'm not sure what this is yet. The note says quartz, nothing else.")
	elif what == "Globe" and item == "Sniffer":
		await to_iceland()
	elif item == "HandLens" and what == "TrayQuartz":
		await look_spar()
	elif item == "HandLens" and what == "TraySpar":
		await take_quartz()
	elif what == "Sniffer":
		await C.player.say("The note says quartz. Only quartz.")
	else:
		await C.player.say("I don't think that helps.")


func power_sniffer() -> void:
	G.block()
	I.QuartzPoint.remove()
	await C.player.say("Quartz in the socket...")
	$Props/Sniffer/Sprite2D.frame = 1
	Globals.sniffer_powered = true
	await system_text("Whirr... BEEP. BEEP. BEEP.")
	await C.player.say("It's working! And the dish keeps turning to point north-west.")
	await C.Bertie.say("It's like a sniffer dog. A sniffer DIG. Because rocks. ...I'm still working on that one.")
	Globals.autosave()
	G.unblock()


func to_iceland() -> void:
	G.block()
	await C.player.say("Right, Sniffer. Show me where the beam comes from.")
	await C.player.say("North-west... past Scotland... out over the Atlantic...")
	await system_text("BEEEEEEP!")
	await C.player.say("ICELAND! Where the Iceland spar came from. Dr Gneiss has gone home.")
	await C.player.say("A whole island of volcanoes and glaciers. The perfect lair for a geologist gone bad.")
	await system_text("Bring-bring! Bring-bring!")
	await C.player.say("Dr Beth speaking.")
	await system_text("PRIME PRESIDENT: Dr Beth! Any news?")
	await C.player.say("It's Dr Igneous Gneiss, sir. He's firing neutrinos at us from Iceland. And I can track the beam.")
	await system_text("PRIME PRESIDENT: Then you need ANOTHER helicopter! It's on its way.")
	await C.Bertie.say("I love helicopters. They're un-BE-LEAF-ably fast.")
	await C.player.say("That's a tree pun, Bertie.")
	await C.Bertie.say("I'm branching out.")
	Globals.museum_done = true
	Globals.autosave()
	await system_text("One long, chilly helicopter ride later: Iceland.")
	G.unblock()
	R.goto_room("Glacier")
