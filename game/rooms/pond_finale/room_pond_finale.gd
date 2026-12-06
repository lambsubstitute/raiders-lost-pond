@tool
extends GameRoom
## The finale, back at Beth's kettle pond. Dr Gneiss's walking mountain sits in the field, its
## cannon charging to blast the pond's Ice Age clay (the antidote). Core the pond, read the
## varves with the hand lens to find the Ice Age layer (choose()), cut the clay out with the
## penknife, and give it to Bertie, who bowls it into the cannon. The beam goes through the clay,
## calms down, and calms every rock on Earth. Then the ending card.
## Hotspot and prop scripts call on_click / on_look / on_use here; Bertie calls bowl().

const Data := preload('room_pond_finale_state.gd')
const BETH_START := Vector2(451, 540)  # art/renders/pond_finale.json spots.beth
## The family's message to Beth goes in here.
const ENDING := "THE END\n\nMerry Christmas, Dr Beth!\n\nLove from all of us x"
const LAYERS := ["The black band near the top", "The pale band in the middle", "The grey clay at the very bottom",
	"Let me think"]
const LOOKS := {
	"Pond": ["My kettle pond. A block of glacier ice sat here at the end of the Ice Age, and melted into a hole.",
		"Twelve thousand years of mud since then. One varve a year."],
	"Reeds": ["The reeds. Bertie's been hiding in there pretending to be a heron."],
	"Erratic": ["The big boulder. The ice carried it here from miles away. It's not hopping. Good boulder."],
	"CoreRig": ["My coring rig, on its little pontoon."],
	"Sign": ["'Kettle Hole Nature Reserve.' It doesn't say 'No mountains', but it's implied."],
	"Mountain": ["Dr Gneiss's walking mountain, parked in the field. Its cannon is pointing right at my pond.",
		"B:It's got FEET, Mum. A mountain with FEET."],
	"CoreTable": ["My logging table."],
}

var state: Data = load("res://game/rooms/pond_finale/room_pond_finale.tres")


func _on_room_entered() -> void:
	if Engine.is_editor_hint():
		return
	C.player.stop_walking()
	if not Globals.finale_intro:
		C.player.position = BETH_START
	C.player.face_right()
	_sync_props()


func _on_restore_from_savegame() -> void:
	_sync_props()
	await _resume_story()


func _on_room_transition_finished() -> void:
	if Engine.is_editor_hint():
		return
	await _resume_story()


func _sync_props() -> void:
	$Props/CoreTable/Sprite2D.frame = 2 if Globals.clay_taken else (1 if Globals.core_taken else 0)
	C.Gneiss.face_left()


func _resume_story() -> void:
	if Globals.antidote_fired:
		await show_end_card(ENDING)
	elif not Globals.finale_intro:
		await arrival()
	else:
		Globals.autosave()


func arrival() -> void:
	G.block()
	await C.Bertie.say("We're home! And there's a MOUNTAIN in the field.")
	await C.Gneiss.say("Dr Beth! How kind of you to join me. Front row seats!")
	await C.Gneiss.say("My cannon is charging. Ten percent! When it hits one hundred, your precious pond goes KABOOM.")
	await C.Gneiss.say("No pond, no clay. No clay, no antidote. And every rock on Earth answers to ME!")
	await C.player.say("Bertie, we need the very bottom of that pond. Fast.")
	await C.Bertie.say("How deep is the bottom?")
	await C.player.say("Six metres of mud, one varve a year. The Ice Age clay is right at the bottom.")
	Globals.finale_intro = true
	Globals.autosave()
	G.unblock()


func on_click(what: String) -> void:
	match what:
		"CoreRig":
			await C.player.walk_to_clicked()
			await C.player.face_clicked()
			await take_core()
		"CoreTable":
			await walk_and_say(LOOKS.CoreTable + [_table_line()])
		"Mountain":
			await walk_and_say(LOOKS.Mountain + (["It's too high for me to reach. But I know someone with a very good throwing arm..."]
				if Globals.clay_taken else []))
		_:
			await walk_and_say(LOOKS.get(what, ["Hmm."]))


func on_look(what: String) -> void:
	await C.player.face_clicked()
	await say_lines((LOOKS.get(what, []) + ["Hmm."]).slice(0, 1))


func _table_line() -> String:
	if not Globals.core_taken:
		return "Empty, for now."
	if not Globals.varves_read:
		return "Thousands of thin stripes, about a millimetre each. I need a closer look."
	if not Globals.clay_taken:
		return "The grey clay at the bottom end. I need to cut it out. Something sharp."
	return "Twelve thousand years of pond, minus one very important lump."


func take_core() -> void:
	if Globals.core_taken:
		await C.player.say("The rig's done its job. The core's on the table.")
		return
	G.block()
	await C.player.say("Extension rods on. All the way down, past sample forty-two... right to the bottom.")
	await system_text("CLANK... CLANK... SCHLOOOOOP!")
	await C.player.say("Got it! Six metres of pond history in one tube.")
	$Props/CoreTable/Sprite2D.frame = 1
	await C.Bertie.say("It looks like a giant stripy sausage.")
	await C.Gneiss.say("Thirty percent! Ooh, a sausage. How frightening.")
	Globals.core_taken = true
	Globals.autosave()
	G.unblock()


func on_use(item: String, what: String) -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	match [item, what]:
		["HandLens", "CoreTable"]:
			await read_core()
		["Penknife", "CoreTable"]:
			await cut_clay()
		["RockHammer", "CoreTable"]:
			await C.player.say("A hammer on soft mud? Splat. Something sharp would be neater.")
		["IceAxe", "CoreTable"]:
			await C.player.say("Grumbold said to return it clean. Not covered in Ice Age clay.")
		["IceAgeClay", "Mountain"]:
			await C.player.say("The barrel's way too high for me. But I know someone with a very good throwing arm...")
		["IceAgeClay", "Pond"]:
			await C.player.say("Put it back? After all that? No chance.")
		["Sniffer", "Mountain"]:
			await C.player.say("BEEEEEEEEP. Yes, thank you, I know where the cannon is.")
		["HandLens", "Mountain"]:
			await C.player.say("Through the lens: one very big, very cross mountain.")
		["Apple", "Erratic"]:
			await C.Bertie.say("The boulder doesn't eat apples, Mum. I've tried.")
		_:
			await C.player.say("I don't think that helps.")


func read_core() -> void:
	if not Globals.core_taken:
		await C.player.say("There's nothing on the table to look at yet.")
		return
	if Globals.varves_read:
		await C.player.say("Varves all the way down, then the grey Ice Age clay at the bottom.")
		return
	G.block()
	await C.player.say("Light layer, dark layer. Light, dark. Summer silt, winter mud. Each pair is one year: a varve.")
	await C.Bertie.say("So we count them, like tree rings! One, two, three, four, five...")
	await C.player.say("There are twelve thousand of them, Bertie. We'll read the clues instead. Where's the Ice Age layer?")
	while true:
		var i := await choose(LAYERS)
		match i:
			0:
				await C.player.say("The black band is volcanic ash, sixteen varves down. Sixteen years ago: 2010.")
				await C.player.say("Eyjafjallajökull! Its ash cloud reached all the way to my pond.")
				await C.Bertie.say("Eye-a-fiddle-a-yoghurt! It follows us EVERYWHERE.")
				await C.player.say("Far too young, though. Deeper.")
			1:
				await C.player.say("A pale, chalky band. A dry spell, when the pond nearly dried up, thousands of years ago.")
				await C.player.say("Old, but not old enough. Deeper.")
			2:
				await C.player.say("Right at the bottom, the stripes stop. Just smooth grey clay, laid down in icy meltwater.")
				await C.player.say("That's from the very end of the Ice Age, when the ice block melted and made this pond.")
				await C.player.say("Twelve thousand years old, sealed under all that mud. No neutrino beam has ever touched it.")
				await C.Bertie.say("It's older than GRANDAD.")
				await C.Gneiss.say("Sixty percent! Do hurry up, I'm getting bored.")
				Globals.varves_read = true
				Globals.autosave()
				break
			_:
				break
	G.unblock()


func cut_clay() -> void:
	if not Globals.core_taken:
		await C.player.say("Cut what? I haven't taken the core yet.")
		return
	if not Globals.varves_read:
		await C.player.say("Cut where? I need to find the right layer first. A closer look would help.")
		return
	if Globals.clay_taken:
		await C.player.say("I've got the clay. That's all of it.")
		return
	G.block()
	await C.player.say("Slice... slice... Careful...")
	$Props/CoreTable/Sprite2D.frame = 2
	I.IceAgeClay.add()
	Globals.clay_taken = true
	await Museum.describe("IceAgeClay")
	await C.Gneiss.say("Ninety percent! Say goodbye to your pond, Dr Beth!")
	await C.player.say("I need to get this into that cannon. But the barrel is way up high...")
	Globals.autosave()
	G.unblock()


## Bertie bowls the clay into the cannon. Called from Bertie when the clay is used on him.
func bowl() -> void:
	G.block()
	await C.player.say("Bertie. The cannon barrel. Can you hit it from here?")
	await C.Bertie.say("Mum. I'm the best bowler in Year Six.")
	I.IceAgeClay.remove()
	await C.Gneiss.say("One hundred percent! FIRE!")
	await C.Bertie.say("HOWZAT!")
	await system_text("THWOCK! The ball of clay sails up and drops straight down the cannon barrel...")
	await _flash()
	await system_text("KA-BWOOOOOM!")
	await C.Gneiss.say("Why is my beam... BLUE?")
	await C.player.say("Your neutrinos just went through twelve thousand years of calm, untouched Ice Age clay.")
	await C.player.say("They've calmed down too. Every rock they touch is going to sit still.")
	await system_text("All over the world, rocks stop hopping. The Mohs display stays put. Grumbold's glacier goes quiet.")
	await system_text("RUMBLE... CREAK... The walking mountain sits down. And stays down.")
	await C.Gneiss.say("My mountain! It's just a... a HILL.")
	await C.Bertie.say("It's a very nice hill. A GNEISS hill.")
	await C.player.say("Bertie, that's actually quite good.")
	await system_text("Bring-bring! Bring-bring!")
	await system_text("PRIME PRESIDENT: Dr Beth! The rocks have stopped! You've saved the world!")
	await C.player.say("Just a bit of geology, sir. Could someone come and collect Dr Gneiss? And his hill.")
	await C.Bertie.say("Mum? Is it lunchtime yet?")
	await C.player.say("Yes, Bertie. It's lunchtime.")
	Globals.antidote_fired = true
	Globals.autosave()
	await show_end_card(ENDING)
	G.unblock()


## A blue-white flash over the room: the cannon fires.
func _flash() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 9
	add_child(layer)
	var r := ColorRect.new()
	r.color = Color(0.75, 0.9, 1.0, 0.0)
	r.size = Vector2(1280, 720)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(r)
	var tw := create_tween()
	tw.tween_property(r, "color:a", 0.9, 0.15)
	tw.tween_property(r, "color:a", 0.0, 0.9)
	await tw.finished
	layer.queue_free()
