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
## The message to the family at the very end.
const ENDING := "THE END\n\nMerry Christmas, Beth, Paul and Bertie!\n\nLove from Jen and Beef x"
const PRESIDENT_IN := Vector2(200, 532)
const CREDITS := """RAIDERS OF THE LOST POND


Starring

DR BETH ANDREWS
as herself

BERTIE
chief rock-punner

THE PRIME PRESIDENT OF EARTH

THE AIDE

DR INGE LEHMANN
seismologist, who found the Earth's inner core

GRUMBOLD FLINTWHISTLE
guardian of the ice cave, aged 412

DR IGNEOUS GNEISS
now managing the museum gift shop

and introducing
ROCKY
the pebble


Filmed on location in Herefordshire, Iceland
and inside a walking mountain

No rocks were harmed in the making of this game.
A few were mildly inconvenienced."""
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
var confetti_layer: CanvasLayer  # for the tests
var cannon: CannonCharge  # the glow at the muzzle and the charge meter
const HILL_BG := preload("res://game/rooms/pond_finale/props/bg_pond_finale_hill.png")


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
	if cannon == null:
		cannon = CannonCharge.new()
		cannon.name = "CannonCharge"
		add_child(cannon)
	cannon.set_charge(charge_level(), false)
	cannon.visible = not Globals.antidote_fired
	$Props/CoreTable/Sprite2D.frame = 2 if Globals.clay_taken else (1 if Globals.core_taken else 0)
	C.Gneiss.face_left()
	C.President.visible = Globals.antidote_fired  # he flies in at the very end
	if Globals.antidote_fired:
		$Background.texture = HILL_BG


## The cannon's charge, as Gneiss last called it out.
func charge_level() -> float:
	if Globals.clay_taken:
		return 90.0
	if Globals.varves_read:
		return 60.0
	if Globals.core_taken:
		return 30.0
	return 10.0 if Globals.finale_intro else 0.0


func _resume_story() -> void:
	if Globals.antidote_fired:
		await show_end_card(ENDING)
	elif not Globals.finale_intro:
		await arrival()
	else:
		Globals.autosave()


func arrival() -> void:
	G.block()
	await C.Bertie.say("We're back at the pond! And there's a MOUNTAIN in the field.")
	await C.Gneiss.say("Dr Beth! How kind of you to join me. Front row seats!")
	cannon.set_charge(10)
	await C.Gneiss.say("My cannon is charging. Ten percent! When it hits one hundred, your precious pond goes KABOOM.")
	await C.Gneiss.say("No pond, no clay. No clay, no antidote. And every rock on Earth answers to ME!")
	await C.player.say("This pond is a protected Ice Age site, Dr Gneiss. Nobody blasts it on my watch.")
	await C.Gneiss.say("Protected? By WHOM?")
	await C.player.say("By me. It's my job.")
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
	cannon.set_charge(30)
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
		var i := await choose(LAYERS, "Which layer is the Ice Age clay?")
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
				cannon.set_charge(60)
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
	cannon.set_charge(90)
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
	cannon.set_charge(100)
	await C.Gneiss.say("One hundred percent! FIRE!")
	await C.Bertie.say("HOWZAT!")
	await system_text("THWOCK! The ball of clay sails up and drops straight down the cannon barrel...")
	await _flash()
	cannon.visible = false  # fired: the glow and the meter go with the flash
	await system_text("KA-BWOOOOOM!")
	await C.Gneiss.say("Why is my beam... BLUE?")
	await C.player.say("Your neutrinos just went through twelve thousand years of calm, untouched Ice Age clay.")
	await C.player.say("They've calmed down too. Every rock they touch is going to sit still.")
	await system_text("All over the world, rocks stop hopping. The Mohs display stays put. Grumbold's glacier goes quiet.")
	await system_text("RUMBLE... CREAK... The walking mountain sits down. And stays down.")
	await _sit_down()
	await C.Gneiss.say("My mountain! It's just a... a HILL.")
	await C.Bertie.say("It's a very nice hill. A GNEISS hill.")
	await C.player.say("Bertie, that's actually quite good. Herefordshire's newest hill. I'll have to write it an interpretation panel.")
	await C.Bertie.say("'Gneiss Hill. Rock type: SULKY.'")
	await C.player.say("Oh! Bertie, look. Our pebble from this morning. It's stopped fizzing.")
	await C.Bertie.say("Can I keep him? I'll call him Rocky.")
	await C.player.say("You can keep him.")
	await system_text("WHUP-WHUP-WHUP... A helicopter lands in the field.")
	C.President.visible = true
	C.President.position = Vector2(20, 532)
	await C.President.walk_to(PRESIDENT_IN)
	await C.President.face_right()
	await C.President.say("Dr Beth! The rocks have stopped hopping, all over the world! You've saved us!")
	await C.player.say("Just a bit of geology, Mr Prime President.")
	await C.President.say("Somebody get me a MEDAL, STAT!")
	await C.President.say("...Oh. I brought one.")
	_confetti()
	await system_text("The Prime President pins a gold medal on Dr Beth: GEOLOGIST OF THE YEAR.")
	await C.Bertie.say("Real gold? Can I scratch-test it?")
	await C.player.say("Gold is only two and a half on the Mohs scale, Bertie. Your fingernail would scratch it. So, no.")
	await C.President.say("And what shall we do with Dr Gneiss?")
	await C.player.say("The museum gift shop needs a new manager. He knows an awful lot about mugs.")
	await C.Gneiss.say("...Do I get a badge?")
	await C.player.say("And someone needs to fly Grumbold's ice axe back to Iceland. Clean.")
	await C.Bertie.say("In a helicopter? Can I go WITH it?")
	await C.Bertie.say("Mum? Is it lunchtime yet?")
	await C.player.say("Yes, Bertie. It's lunchtime.")
	if I.is_item_in_inventory("IceAxe"):
		I.IceAxe.remove()
	Globals.antidote_fired = true
	Globals.autosave()
	await roll_credits(CREDITS)
	await show_end_card(ENDING)
	G.unblock()


## The mountain sits down: the ground shakes, dust hides it, and when the dust clears it's a hill.
func _sit_down() -> void:
	var bg: Sprite2D = $Background
	var shake := create_tween()
	for k in 10:
		shake.tween_property(bg, "position", Vector2(randf_range(-6, 6), randf_range(-4, 4)), 0.06)
	shake.tween_property(bg, "position", Vector2.ZERO, 0.06)
	var dust := CPUParticles2D.new()
	dust.position = Vector2(720, 190)  # the mountain's feet, behind the pond
	dust.z_index = -9
	dust.amount = 60
	dust.lifetime = 1.6
	dust.one_shot = true
	dust.explosiveness = 0.85
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = Vector2(220, 20)
	dust.direction = Vector2.UP
	dust.spread = 70.0
	dust.initial_velocity_min = 30.0
	dust.initial_velocity_max = 90.0
	dust.gravity = Vector2(0, 20)
	dust.scale_amount_min = 14.0
	dust.scale_amount_max = 30.0
	dust.color = Color(0.72, 0.68, 0.62, 0.9)
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0))
	dust.color_ramp = fade
	add_child(dust)
	dust.emitting = true
	await shake.finished
	await get_tree().create_timer(0.35).timeout
	bg.texture = HILL_BG
	Sound.play("creak_thud")
	await get_tree().create_timer(1.4).timeout
	dust.queue_free()


## Confetti tumbling down over the whole scene, for the medal.
func _confetti() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 8
	add_child(layer)
	var c := CPUParticles2D.new()
	c.position = Vector2(640, -20)
	c.amount = 160
	c.lifetime = 5.0
	c.one_shot = true
	c.explosiveness = 0.5
	c.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	c.emission_rect_extents = Vector2(660, 10)
	c.direction = Vector2.DOWN
	c.spread = 25.0
	c.initial_velocity_min = 60.0
	c.initial_velocity_max = 160.0
	c.gravity = Vector2(0, 60)
	c.angular_velocity_min = -360.0
	c.angular_velocity_max = 360.0
	c.angle_min = 0.0
	c.angle_max = 360.0
	c.scale_amount_min = 7.0
	c.scale_amount_max = 12.0
	var colours := Gradient.new()
	colours.offsets = PackedFloat32Array([0.0, 0.2, 0.4, 0.6, 0.8, 1.0])
	colours.colors = PackedColorArray([Color("e63946"), Color("f4a261"), Color("ffd166"), Color("06d6a0"),
			Color("118ab2"), Color("b56ee8")])
	c.color_initial_ramp = colours
	layer.add_child(c)
	c.emitting = true
	confetti_layer = layer
	get_tree().create_timer(6.0).timeout.connect(layer.queue_free)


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
