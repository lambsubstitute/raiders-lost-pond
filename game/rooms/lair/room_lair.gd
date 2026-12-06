@tool
extends GameRoom
## The control room inside Dr Gneiss's walking mountain. He gloats and leaves; his map shows
## the mountain marching on Beth's own pond, the one place with neutrino-proof Ice Age clay (the
## antidote). His controls are behind the Rock Cycle Lock: put an igneous, a sedimentary and a
## metamorphic rock in the right sockets (choose()), then pull the lever to stop the mountain.
## Hotspot and prop scripts call on_click / on_look / on_use here.

const Data := preload('room_lair_state.gd')
const BETH_START := Vector2(353, 512)  # art/renders/lair.json spots.beth
const ROCKS := {  # prop/item -> [Globals flag, lock bit, the right socket, where it was]
	"Basalt": ["basalt_taken", 1, 0, "A lump of dark rock that's broken off the columns."],
	"Sandstone": ["sandstone_taken", 2, 1, "He's using a lump of sandstone as a doorstop."],
	"GneissRock": ["gneiss_rock_taken", 4, 2, "His paperweight. A gneiss. Of course it is."],
}
const ROCK_NAMES := {"Basalt": "basalt", "Sandstone": "sandstone", "GneissRock": "gneiss"}
const SOCKETS := ["The volcano socket", "The layers socket", "The squeeze socket", "Not yet"]
const WRONG_SOCKET := {
	"Basalt": "No. Basalt came out of a volcano as lava and cooled fast. That makes it igneous: the volcano socket.",
	"Sandstone": "No. Sandstone is sand laid down in layers and glued together. Sedimentary: the layers socket.",
	"GneissRock": "No. A gneiss was squeezed and cooked deep underground. Metamorphic: the squeeze socket.",
}
const RIGHT_SOCKET := {
	"Basalt": "Basalt: igneous. Born in a volcano.",
	"Sandstone": "Sandstone: sedimentary. Laid down in layers.",
	"GneissRock": "Gneiss: metamorphic. Squeezed until it changed.",
}
const LOOKS := {
	"Hatch": ["The hatch back to the ice cave. Not going anywhere till I've stopped this mountain."],
	"Columns": ["Basalt columns! Lava cools, shrinks and cracks into six-sided columns, like mud drying in the sun.",
		"B:They look like giant pencils. Rock pencils. For writing ROCK-umentaries."],
	"MapScreen": [],
	"Window": ["The sea, going by below us. We're walking across the Atlantic.",
		"B:Mum, I think I'm going to be SEASICK. Mountain-sick. Rock-sick."],
	"Cannon": ["The neutrino cannon. It's humming. Not a nice hum."],
	"Desk": ["Gneiss's desk. 'Lava Puffs', a 'World's Best Villain' mug and a signed photo of himself.",
		"B:Lava Puffs aren't even FOOD. Where's the fruit?"],
	"LockPanel": ["The Rock Cycle Lock. Three sockets: one with a volcano, one with layers, one with two arrows squeezing."],
	"Lever": ["The steering lever. Set to WALK."],
}

var state: Data = load("res://game/rooms/lair/room_lair.tres")


func _on_room_entered() -> void:
	if Engine.is_editor_hint():
		return
	C.player.stop_walking()
	if not Globals.lair_intro or Globals.entry == "cave":
		C.player.position = BETH_START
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
	for prop: String in ROCKS:
		var n: PopochiuProp = get_node("Props/" + prop)
		n.visible = not Globals.get(ROCKS[prop][0])
		n.clickable = n.visible
	$Props/LockPanel/Sprite2D.frame = Globals.lock_mask
	$Props/Lever/Sprite2D.frame = 1 if Globals.mountain_stopped else 0
	# Gneiss is only here for his entrance (and comes back at the end)
	C.Gneiss.visible = not Globals.lair_intro or Globals.mountain_stopped


func _resume_story() -> void:
	if Globals.mountain_stopped:
		R.goto_room("PondFinale")  # saved just as the mountain stopped: on to the finale
	elif not Globals.lair_intro:
		await arrival()
	else:
		Globals.autosave()


func arrival() -> void:
	G.block()
	C.Gneiss.visible = true
	await C.Gneiss.say("Welcome, Dr Beth! Welcome to my WALKING MOUNTAIN!")
	await C.player.say("Dr Igneous Gneiss, I presume.")
	await C.Gneiss.say("It's pronounced NICE. Sacked by the museum, mocked by the gift shop, and now: master of every rock on Earth!")
	await C.Bertie.say("You zapped the mugs.")
	await C.Gneiss.say("The mugs had it coming.")
	await C.player.say("Your neutrinos have rocks hopping all over the world. Turn it off.")
	await C.Gneiss.say("Never! And there is nothing you can do to stop me. Well. Almost nothing. Nothing you'll ever find.")
	await C.Gneiss.say("Now, if you'll excuse me, my cannon needs polishing. Do make yourselves at home. Touch nothing!")
	await C.Gneiss.walk_to(Vector2(1240, 500))
	C.Gneiss.visible = false
	await C.player.say("'Almost nothing'... What's he hiding?")
	Globals.lair_intro = true
	Globals.autosave()
	G.unblock()


func on_click(what: String) -> void:
	if what in ROCKS:
		await take_rock(what)
		return
	match what:
		"MapScreen":
			await C.player.walk_to_clicked()
			await C.player.face_clicked()
			await read_map()
		"LockPanel":
			await walk_and_say(LOOKS.LockPanel + (["Two in, one to go." if Globals.lock_mask in [3, 5, 6] else
				"Empty, for now."] if Globals.lock_mask != 7 else ["All three in. Unlocked!"]))
		"Lever":
			await C.player.walk_to_clicked()
			await C.player.face_clicked()
			await pull_lever()
		_:
			await walk_and_say(LOOKS.get(what, ["Hmm."]))


func on_look(what: String) -> void:
	await C.player.face_clicked()
	await say_lines((LOOKS.get(what, []) + ["Gneiss's map screen."]).slice(0, 1))


func read_map() -> void:
	if Globals.map_seen:
		await say_lines(["'Operation: Squash.' A dotted line from Iceland, straight to my pond.",
			"B:He's going to SIT on it. With a MOUNTAIN."])
		return
	G.block()
	await C.player.say("'Operation: Squash.' A dotted line from Iceland, across the sea, over Wales, past the Malvern Hills...")
	await C.player.say("...to a little blue dot in Herefordshire. That's MY pond! Why would he march a mountain to my pond?")
	await C.Bertie.say("Maybe he wants to see the boulder. Everyone likes the boulder.")
	await C.player.say("No... The varves! My pond's mud is a perfect record, one layer a year, all the way back to the Ice Age.")
	await C.player.say("At the bottom is Ice Age clay, sealed away for twelve thousand years. Older than his beam. Untouched by it.")
	await C.player.say("If anything can calm the rocks down, that can. That's what he's afraid of. The antidote is in my pond!")
	await C.Bertie.say("And he's going to squash it with a MOUNTAIN.")
	await C.player.say("That pond is a protected Ice Age site. I've spent years looking after it.")
	await C.player.say("Nobody squashes it. Not if I stop this mountain first.")
	Globals.map_seen = true
	Globals.autosave()
	G.unblock()


func take_rock(prop: String) -> void:
	var n: PopochiuProp = get_node("Props/" + prop)
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	await C.player.say(ROCKS[prop][3])
	n.visible = false
	n.clickable = false
	Globals.set(ROCKS[prop][0], true)
	I.get_item_instance(prop).add()
	await Museum.describe(prop)
	if prop == "GneissRock":
		await C.Bertie.say("He keeps a gneiss on his desk? That's a ROCK-trait of himself.")
	Globals.autosave()


func on_use(item: String, what: String) -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	if what == "LockPanel" and item in ROCKS:
		await fill_socket(item)
	elif what == "LockPanel":
		await C.player.say("It wants rocks. Three kinds.")
	elif what in ROCKS:
		await C.player.say("Let me pick it up first.")
	elif item == "IceAxe" and what == "Cannon":
		await C.player.say("Hit a humming neutrino cannon with an axe? Even I know that's a bad idea.")
	elif item == "Sniffer" and what == "Cannon":
		await C.player.say("BEEEEEEEP. Well, we've found the source.")
	elif item == "Apple" and what == "Desk":
		await C.Bertie.say("Leave him an apple, Mum. He needs some fresh food. Being evil is probably a vitamin thing.")
	else:
		await C.player.say("I don't think that helps.")


func fill_socket(rock: String) -> void:
	await C.player.say("Which socket does this go in?")
	var i := await choose(SOCKETS, "Which socket for the %s? Volcano: igneous. Layers: sedimentary. Squeeze: metamorphic." % ROCK_NAMES[rock])
	if i == SOCKETS.size() - 1:
		return
	if i != ROCKS[rock][2]:
		await system_text("BZZT!")
		await C.player.say(WRONG_SOCKET[rock])
		return
	Sound.play("click")
	await C.player.say(RIGHT_SOCKET[rock])
	I.get_item_instance(rock).remove()
	Globals.lock_mask |= ROCKS[rock][1]
	$Props/LockPanel/Sprite2D.frame = Globals.lock_mask
	Globals.autosave()
	if Globals.lock_mask == 7:
		await system_text("CLUNK! The steering lever unlocks.")
		await C.Bertie.say("Igneous, sedimentary, metamorphic. The ROCK CYCLE! I'm basically a geologist now.")


func pull_lever() -> void:
	if Globals.lock_mask != 7:
		await C.player.say("It won't budge. It's locked until the Rock Cycle Lock is full.")
		return
	G.block()
	await C.player.say("WALK... to STOP!")
	$Props/Lever/Sprite2D.frame = 1
	await system_text("CREEEAK... THUD... THUD... ...thud.")
	await C.player.say("It's stopped! Where are we?")
	await C.Bertie.say("Mum, look out the window. There's the boulder! We're right next to our POND!")
	C.Gneiss.visible = true
	C.Gneiss.position = Vector2(1240, 500)
	await C.Gneiss.walk_to(Vector2(900, 506))
	await C.Gneiss.face_left()
	await C.Gneiss.say("WHO STOPPED MY MOUNTAIN?!")
	await C.Gneiss.say("...No matter. We're close enough. I'll blast your precious pond with the cannon from right here!")
	await C.Gneiss.say("Cannon warming up. Ten minutes to full power. Mwa-ha-ha!")
	await C.player.say("Ten minutes. Bertie, run! We need a core of that Ice Age clay before he fires.")
	await C.Bertie.say("To the pond! This is getting SEDIMENTAL.")
	Globals.mountain_stopped = true
	Globals.autosave()
	await system_text("Beth and Bertie slide down the mountain's leg and land in a heap beside the pond...")
	G.unblock()
	R.goto_room("PondFinale")
