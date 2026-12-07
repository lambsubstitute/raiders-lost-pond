@tool
extends GameRoom
## The Grand Hall of the Grand Museum of Geology. Three crystals from the Mohs hardness display
## have hopped off; find them, scratch-test them (game/museum.gd), put them back, and the
## security shutter over the lab door lifts. Hotspot and prop scripts call on_click / on_look /
## on_use here.

const Data := preload('room_grand_hall_state.gd')
const BETH_START := Vector2(558, 668)  # art/renders/grand_hall.json spots.beth
const FROM_LAB := Vector2(1066, 636)  # just in front of the lab door
const CRYSTALS := {  # prop -> [Globals flag, where it was hiding]
	"CrystalMilky": ["milky_taken", "A milky crystal, hiding behind the geode."],
	"CrystalPurple": ["purple_taken", "A purple crystal, in with the gift-shop pencils."],
	"CrystalClear": ["clear_taken", "A clear crystal, buried in the plant pot."],
}
const SLOTS := {"Gypsum": [1, "two"], "Fluorite": [2, "four"], "Quartz": [4, "seven"]}
const LOOKS := {
	"Reception": ["The reception desk. A brass bell. *ding*", "B:Nobody's coming, Mum. They're all hiding."],
	"GiftShop": ["The gift shop. Fossil rubbers, 'Rock On!' mugs and a pot of very jumpy pencils.",
		"B:Can I have a mug? It says ROCK ON. That's basically my motto."],
	"Geode": ["A giant amethyst geode. A hollow rock with quartz crystals grown inside. A pinch of iron makes them purple.",
		"It's humming. Like a fridge.", "B:Is it a geode or a GEO-DON'T?"],
	"Meteorite": ["An iron meteorite, spinning in its case. It's older than the Earth.",
		"B:Rocks from SPACE. This museum ROCKS."],
	"Cafe": ["The museum café. Closed: the rock cakes made a run for it.",
		"B:They left the bananas, though. Fresh fruit never runs away. That's why it's the best."],
	"PlantPot": ["A big rubber plant. Its pot is shaking a little."],
	"Ichthyosaur": ["An ichthyosaur. A sea reptile from the Jurassic, a hundred and ninety million years old.",
		"Fossils are rock too, so the neutrinos have got it as well. It's doing the wiggle.",
		"B:Look at it go! That's what I call FOSSIL-ISING the dance floor."],
	"MohsCase": [],
	"Shutter": ["A steel security shutter, right over the lab door. 'LOCKED'.",
		"Dr Lehmann said it lifts when the Mohs display is complete."],
	"LabDoor": [],
}

var state: Data = load("res://game/rooms/grand_hall/room_grand_hall.tres")
var _wiggle: Tween


func _on_room_entered() -> void:
	if Engine.is_editor_hint():
		return
	C.player.stop_walking()
	if Globals.entry == "lab":
		C.player.position = FROM_LAB
		C.player.face_left()
	elif not Globals.museum_intro:
		C.player.position = BETH_START
		C.player.face_left()
	Globals.entry = ""
	_sync_props()
	_start_wiggle()


# A loaded save gets this instead of _on_room_transition_finished.
func _on_restore_from_savegame() -> void:
	_sync_props()
	await _resume_story()


func _on_room_transition_finished() -> void:
	if Engine.is_editor_hint():
		return
	await _resume_story()


func _resume_story() -> void:
	if not Globals.museum_intro:
		await arrival()
	else:
		Globals.autosave()


func _sync_props() -> void:
	for prop: String in CRYSTALS:
		var n: PopochiuProp = get_node("Props/" + prop)
		n.visible = not Globals.get(CRYSTALS[prop][0])
		n.clickable = n.visible
	$Props/MohsCase/Sprite2D.frame = Globals.mohs_mask
	$Props/Shutter.visible = not Globals.shutter_up
	$Props/Shutter.clickable = not Globals.shutter_up


# The ichthyosaur skeleton wiggles: two frames, swapped twice a second.
func _start_wiggle() -> void:
	if _wiggle:
		_wiggle.kill()
	var spr: Sprite2D = $Props/Ichthyosaur/Sprite2D
	_wiggle = create_tween().set_loops()
	_wiggle.tween_interval(0.5)
	_wiggle.tween_callback(func(): spr.frame = 1 - spr.frame)


func arrival() -> void:
	G.block()
	await C.player.say("Hello? Anyone here? The Prime President sent us.")
	await C.Bertie.say("Mum. That dinosaur is DANCING.")
	await C.player.say("It's an ichthyosaur, Bertie. A sea reptile, not a dinosaur. ...But yes. It's dancing.")
	await C.Curator.say("Oh, thank goodness. Are you the geologist?")
	await C.player.say("Dr Beth Andrews, Earth Heritage Trust. And this is Bertie.")
	await C.Bertie.say("Who are YOU?")
	await C.Curator.say("Inge Lehmann. Seismologist, from Copenhagen. I look after this museum.")
	await C.player.say("THE Inge Lehmann? You found the Earth's inner core! From earthquake waves that shouldn't have been there!")
	await C.Curator.say("In 1936. I called the paper 'P prime'. Just that. Two characters long.")
	await C.Bertie.say("Aren't you a bit... historical?")
	await C.Curator.say("The rocks woke up this morning, young man. Why not a seismologist?")
	await C.Curator.say("And Dr Andrews, I came to your 'Stories in Deep Time' talk. Lovely. So many layers.")
	await C.player.say("What happened here?")
	await C.Curator.say("At nine o'clock this morning everything started hopping. The Mohs hardness display burst open...")
	await C.Curator.say("...and the security shutter slammed down over the lab door. It won't lift until all ten minerals are back in the case.")
	await C.Curator.say("Three of them hopped off: the gypsum, the fluorite and the quartz. They're somewhere in this hall.")
	await C.player.say("Have they got labels?")
	await C.Curator.say("The labels are still in the case. The crystals ran off without them.")
	await C.player.say("Then I'll test them. Hardness, not colour. Colour can fool you.")
	await C.Curator.say("You'll want this. My penknife. Good steel.")
	I.Penknife.add()
	await C.player.say("Steel: hardness five and a half. Thank you.")
	await C.Bertie.say("And you can borrow my emergency banana money, Mum. One copper coin.")
	I.Coin.add()
	await C.player.say("Copper: three and a half. And my fingernail's two and a half. That's a proper test kit.")
	await C.Bertie.say("The Mohs the merrier!")
	Globals.museum_intro = true
	Globals.autosave()
	G.unblock()


func on_click(what: String) -> void:
	if what in CRYSTALS:
		await take_crystal(what)
	elif what == "MohsCase":
		await C.player.walk_to_clicked()
		await C.player.face_clicked()
		await look_case()
	elif what == "LabDoor" or what == "Shutter":
		await C.player.walk_to_clicked()
		await C.player.face_clicked()
		if Globals.shutter_up:
			Globals.entry = "hall"
			R.goto_room("BackLab")
		else:
			await say_lines(LOOKS.Shutter)
	elif what == "PlantPot" and not Globals.clear_taken:
		await walk_and_say(LOOKS.PlantPot + ["Something's glinting in the soil."])
	else:
		await walk_and_say(LOOKS.get(what, ["Hmm."]))


func on_look(what: String) -> void:
	await C.player.face_clicked()
	if what == "MohsCase":
		await look_case()
	else:
		await say_lines((LOOKS.get(what, []) + ["Hmm."]).slice(0, 1))


func look_case() -> void:
	await C.player.say("The Mohs hardness display. Ten minerals, softest to hardest: talc, one, up to diamond, ten.")
	await C.player.say("Each one scratches every mineral below it.")
	var missing: Array[String] = []
	for m: String in SLOTS:
		if not Globals.mohs_mask & SLOTS[m][0]:
			missing.append(SLOTS[m][1])
	if missing.is_empty():
		await C.player.say("All ten back where they belong.")
	else:
		await C.player.say("Empty slots: " + ", ".join(missing) + ".")


func take_crystal(prop: String) -> void:
	var n: PopochiuProp = get_node("Props/" + prop)
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	await C.player.say(CRYSTALS[prop][1])
	n.visible = false
	n.clickable = false
	Globals.set(CRYSTALS[prop][0], true)
	I.get_item_instance(prop).add()
	await C.player.say("No label. I'll have to test it.")
	Globals.autosave()


func on_use(item: String, what: String) -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	if what == "MohsCase":
		await use_on_case(item)
	elif what in CRYSTALS:
		await C.player.say("Let me pick it up first.")
	elif item == "HandLens" and what == "Geode":
		await C.player.say("Amethyst points, all pointing inwards. Gorgeous.")
	elif item == "Coin" and what == "Cafe":
		await C.Bertie.say("Mum! That's for bananas AND science. Mostly science today.")
	else:
		await C.player.say("I don't think that helps.")


func use_on_case(item: String) -> void:
	if item in SLOTS:
		await C.player.say("%s, hardness %s. Back in slot %s." % [item, SLOTS[item][1], SLOTS[item][1]])
		I.get_item_instance(item).remove()
		Globals.mohs_mask |= SLOTS[item][0]
		Sound.play("clink")
		$Props/MohsCase/Sprite2D.frame = Globals.mohs_mask
		Globals.autosave()
		if Globals.mohs_mask == 7:
			await open_shutter()
	elif item in Museum.IDENTIFIES:
		await C.player.say("I'd better test it first. Hardness, not colour.")
	else:
		await C.player.say("That doesn't belong in the display.")


func open_shutter() -> void:
	G.block()
	await C.player.say("Talc, gypsum, calcite, fluorite, apatite, orthoclase, quartz, topaz, corundum, diamond. All ten!")
	var shutter: PopochiuProp = $Props/Shutter
	Sound.play("rumble")
	var tw := create_tween()
	tw.tween_property(shutter, "position:y", shutter.position.y - 180.0, 1.6)
	tw.parallel().tween_property(shutter, "modulate:a", 0.0, 1.6)
	await tw.finished
	Globals.shutter_up = true
	shutter.position.y += 180.0
	shutter.modulate.a = 1.0
	_sync_props()
	await C.Curator.say("The shutter! You did it! The lab's through there. Nobody's been in it for years.")
	await C.Bertie.say("This museum ROCKS.")
	if I.is_item_in_inventory("Coin"):
		await C.Bertie.say("Can I have my banana money back now? I can see the café from here.")
		await C.player.say("Here you go. Thank you for funding science.")
		I.Coin.remove()
	Globals.autosave()
	G.unblock()
