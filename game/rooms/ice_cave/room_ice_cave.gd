@tool
extends GameRoom
## Inside Grumbold's ice cave. Chip Dr Gneiss's diary page out of the ash layers with the ice
## axe; it gives away the password to his steel door: his favourite eruption, the one that
## grounded Europe's planes in 2010. The keypad is a one-click menu (choose()). Open the door
## and the mountain stands up: the end of the Iceland level.

const Data := preload('room_ice_cave_state.gd')
const FROM_GLACIER := Vector2(197, 600)  # art/renders/ice_cave.json spots.beth
const LOOKS := {
	"CaveExit": ["The way back out to the glacier."],
	"AshLayers": ["Black bands of volcanic ash in the ice. Every band is an eruption, snowed over and squashed into ice.",
		"Count them and you can date the ice. Tephrochronology. Lovely word.", "B:Teffro-what-ology?"],
	"Fumarole": ["A fumarole: volcanic steam coming up through the ice. That yellow crust is sulphur.",
		"B:It smells like eggs. BAD eggs. ...It's quite warm though."],
	"Icicles": ["Icicles. Best not to stand right underneath."],
	"FrozenPage": ["There's a page frozen in the ice. I can't get it out with my fingers."],
	"SteelDoor": ["A steel door with a big red G on it. Subtle."],
}
const ERUPTIONS := ["Laki", "Katla", "Hekla", "Eyjafjallajökull", "Step back"]
const NOT_IT := {
	0: "Laki, 1783. A huge crack in the ground that poured out lava for eight months. Big, but there were no planes to stop.",
	1: "Katla. It sleeps under the Mýrdalsjökull glacier. Not the one that grounded the planes.",
	2: "Hekla. In the Middle Ages people called it the gateway to the underworld. Wrong door.",
}

var state: Data = load("res://game/rooms/ice_cave/room_ice_cave.tres")


func _on_room_entered() -> void:
	if Engine.is_editor_hint():
		return
	C.player.stop_walking()
	if Globals.entry == "glacier":
		C.player.position = FROM_GLACIER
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


func _sync_props() -> void:
	$Props/FrozenPage.visible = not Globals.page_taken
	$Props/FrozenPage.clickable = not Globals.page_taken
	$Props/SteelDoor/Sprite2D.frame = 1 if Globals.door_open else 0


func _resume_story() -> void:
	if Globals.iceland_done:
		R.goto_room("Lair")  # saved just as the mountain stood up: on to the lair
	elif not Globals.cave_seen:
		G.block()
		await C.Bertie.say("Whoa. It's all BLUE.")
		await C.player.say("Old glacier ice. It's squeezed so hard the air bubbles are pushed out. Then it soaks up red light and looks blue.")
		await C.player.say("And the Sniffer says the beam is behind... that steel door.")
		Globals.cave_seen = true
		Globals.autosave()
		G.unblock()
	else:
		Globals.autosave()


func on_click(what: String) -> void:
	match what:
		"CaveExit":
			await C.player.walk_to_clicked()
			Globals.entry = "cave"
			R.goto_room("Glacier")
		"SteelDoor":
			await C.player.walk_to_clicked()
			await C.player.face_clicked()
			await keypad()
		"AshLayers":
			var lines: Array = LOOKS.AshLayers.duplicate()
			if not Globals.page_taken:
				lines.append("And something's frozen in there. Paper?")
			await walk_and_say(lines)
		_:
			await walk_and_say(LOOKS.get(what, ["Hmm."]))


func on_look(what: String) -> void:
	await C.player.face_clicked()
	await say_lines((LOOKS.get(what, []) + ["Hmm."]).slice(0, 1))


func on_use(item: String, what: String) -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	match [item, what]:
		["IceAxe", "FrozenPage"]:
			await chip_page()
		["RockHammer", "FrozenPage"]:
			await C.player.say("Too blunt. I'd smash the page to confetti.")
		["Penknife", "FrozenPage"]:
			await C.player.say("Too small. I'd be here till spring.")
		["IceAxe", "SteelDoor"]:
			await C.player.say("Steel. The axe would just bounce off. And Grumbold would never forgive me.")
		["Sniffer", "SteelDoor"]:
			await C.player.say("BEEP-BEEP-BEEP. The beam is right behind this door.")
		["DiaryPage", "SteelDoor"]:
			await keypad()
		["IceAxe", "Icicles"]:
			await C.player.say("And have them all land on my head? No thank you.")
		["Apple", "Fumarole"], ["Coin", "Fumarole"]:
			await C.Bertie.say("Don't cook it, Mum! Fresh food is BEST food.")
		_:
			await C.player.say("I don't think that helps.")


func chip_page() -> void:
	Sound.play("clink")
	await C.player.say("Careful... chip, chip... chip...")
	$Props/FrozenPage.visible = false
	$Props/FrozenPage.clickable = false
	I.DiaryPage.add()
	Globals.page_taken = true
	await C.player.say("Got it! A page from a diary. Dr Gneiss's diary.")
	await Museum.describe("DiaryPage")
	await C.Bertie.say("He can't spell his own password? And he's the evil genius?")
	Globals.autosave()


func keypad() -> void:
	if Globals.door_open:
		Globals.entry = "cave"
		R.goto_room("Lair")
		return
	G.block()
	if not Globals.gneiss_heard:
		await system_text("DR GNEISS (over a crackly intercom): Who's there? ...A GEOLOGIST? Ha!")
		await system_text("DR GNEISS: You'll never guess my password, Dr Beth. Nobody can even SPELL it! Mwa-ha-ha!")
		await C.Bertie.say("He sounds nice.")
		await C.player.say("It's pronounced 'nice', Bertie. He isn't.")
		Globals.gneiss_heard = true
		Globals.autosave()
	await C.player.say("A keypad with names of Icelandic volcanoes on it.")
	while true:
		var i := await choose(ERUPTIONS, "The password is Dr Gneiss's favourite eruption: the one that stopped every plane in Europe.")
		if i == ERUPTIONS.size() - 1:
			break
		await C.player.say(ERUPTIONS[i] + "...")
		if i in NOT_IT:
			await system_text("BZZT!")
			await C.player.say(NOT_IT[i])
			continue
		await system_text("CLICK!")
		await C.player.say("Eyjafjallajökull. In 2010 its ash cloud grounded the planes all over Europe for a week.")
		await C.player.say("AY-ya-fyat-la-YO-kutl.")
		await C.Bertie.say("Eye-a-fiddle-a-yoghurt?")
		await C.player.say("Close enough.")
		$Props/SteelDoor/Sprite2D.frame = 1
		if I.is_item_in_inventory("DiaryPage"):
			I.DiaryPage.remove()
		Globals.door_open = true
		Globals.autosave()
		await system_text("DR GNEISS: WHAT?! Nobody can say that!")
		await C.player.say("I'm a geologist, Dr Gneiss. We practise.")
		await finale()
		break
	G.unblock()


func finale() -> void:
	G.block()
	await system_text("RUMBLE... RUMBLE... RUMBLE...")
	await C.Bertie.say("Mum? Why is the floor wobbling?")
	await system_text("DR GNEISS: You're too late! My walking mountain is AWAKE!")
	await C.player.say("The whole mountain is... standing up?!")
	await C.Bertie.say("This is going to be EPIC. Epic-entre. Like an earthquake. ...I'll keep working on it.")
	Globals.iceland_done = true
	Globals.autosave()
	await system_text("Beth and Bertie dive through the door, into the heart of the walking mountain...")
	G.unblock()
	R.goto_room("Lair")
