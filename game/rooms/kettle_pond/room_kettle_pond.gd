@tool
extends GameRoom
## Beth's kettle pond: the tutorial. Catch the hopping pebble, streak-test it, take the call.

const Data := preload('room_kettle_pond_state.gd')
const BETH_START := Vector2(451, 540)  # art/renders/kettle_pond.json spots.beth

var state: Data = load("res://game/rooms/kettle_pond/room_kettle_pond.tres")


func _on_room_entered() -> void:
	if Engine.is_editor_hint():
		return
	C.player.stop_walking()
	if not Globals.intro_seen:
		C.player.position = BETH_START
	C.player.face_right()
	_sync_props()


# A loaded save gets this instead of _on_room_transition_finished.
func _on_restore_from_savegame() -> void:
	_sync_props()
	await _resume_story()


func _sync_props() -> void:
	$Props/Bucket.visible = not Globals.bucket_found
	$Props/Bucket.clickable = not Globals.bucket_found
	$Props/Pebble.visible = not Globals.pebble_bagged
	$Props/Pebble.clickable = not Globals.pebble_bagged
	$Props/Pebble.set_calm(Globals.pebble_calm)


func _on_room_transition_finished() -> void:
	if Engine.is_editor_hint():
		return
	await _resume_story()


## Picks the story up from wherever Globals say it is.
func _resume_story() -> void:
	if Globals.slice_done:
		await show_end_card()
	elif Globals.streak_done:
		# saved after the streak test but before the call finished: ring again
		G.block()
		await phone_call()
	elif not Globals.intro_seen:
		await play_intro()


func play_intro() -> void:
	G.block()
	for it in ["RockHammer", "HandLens", "StreakPlate", "Apple"]:
		if not I.is_item_in_inventory(it):
			I.get_item_instance(it).add(1)
	await C.player.say("Core sample number forty-two. Lovely Ice Age mud.")
	await C.Bertie.say("Mum, is it lunchtime yet?")
	await C.player.say("It's half past nine, Bertie.")
	await C.Bertie.say("Second breakfast, then.")
	await $Props/Pebble.big_hop()
	await C.Bertie.say("MUM! That pebble just HOPPED.")
	await C.player.say("Pebbles don't hop, love. Basic geology.")
	await C.Bertie.say("Maybe it's into rock and roll.")
	await $Props/Pebble.big_hop()
	await C.player.face_right()
	await C.player.say("...That pebble just hopped.")
	await C.Bertie.say("Told you. Don't take me for granite.")
	await G.show_system_text("Click on things to look at them and use them. Stuck? Click Bertie for a hint.")
	G.unblock()
	Globals.intro_seen = true
	Globals.autosave()


## The pebble and the streak plate, either way round. Ends the slice.
func streak_test() -> void:
	if not Globals.pebble_bagged:
		await C.player.say("I need a sample first. One that holds still.")
		return
	if Globals.streak_done:
		await C.player.say("Rainbow glitter again. Still impossible.")
		return
	G.block()
	await C.player.say("Streak test. Scrape the rock across unglazed porcelain and look at the colour of its powder.")
	await C.player.say("Granite shouldn't leave much of a streak at all. It's too hard. So...")
	await E.wait(0.5)
	await C.player.say("RAINBOW GLITTER?! No mineral on Earth has a rainbow streak!")
	await C.player.say("Something has changed this rock right down to its crystals. Something tiny. Something everywhere...")
	await C.player.say("Neutrinos!")
	await C.Bertie.say("What's a neutrino?")
	await C.player.say("Tiny particles that zoom straight through everything. Billions are going through you right now.")
	await C.Bertie.say("Gross. Neutrinos zooming through me AND a living pebble? I'm basically a ROCK STAR.")
	await C.player.say("...That's actually quite good, Bertie.")
	Globals.streak_done = true
	Globals.autosave()
	await phone_call()


func phone_call() -> void:
	await E.wait(0.4)
	await G.show_system_text("Bring-bring! Bring-bring!")
	await C.player.say("Hello? Dr Beth speaking.")
	await G.show_system_text("PRIME PRESIDENT: Dr Beth? This is the Prime President of Earth. Rocks are hopping in forty-seven countries!")
	await C.player.say("Forty-eight, sir. One of them's in my satchel.")
	await G.show_system_text("PRIME PRESIDENT: Then you're our geologist! A helicopter is on its way.")
	await C.Bertie.say("A HELICOPTER?! This is going to be ROCK-ET science!")
	await C.player.say("Bertie, pack the apples. We're going rock hunting.")
	Globals.slice_done = true
	Globals.autosave()
	await show_end_card()
	G.unblock()


func show_end_card() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.05, 0.06, 0.0)
	bg.size = Vector2(1280, 720)
	layer.add_child(bg)
	var lbl := Label.new()
	lbl.text = "TO BE CONTINUED...\n\nNext: the Geology Museum, an Icelandic ice cave\nand the dastardly Dr Igneous Gneiss."
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.size = Vector2(1280, 720)
	lbl.add_theme_font_size_override("font_size", 36)
	lbl.add_theme_color_override("font_color", Color("ffd65a"))
	lbl.modulate.a = 0.0
	layer.add_child(lbl)
	var tw := create_tween()
	tw.tween_property(bg, "color:a", 0.92, 1.2)
	tw.tween_property(lbl, "modulate:a", 1.0, 0.8)
	await tw.finished
