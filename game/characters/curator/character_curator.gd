@tool
extends CartoonActor
## The Curator of the Grand Museum of Geology: Inge Lehmann (1888-1993), the Danish seismologist who
## found the Earth's solid inner core in 1936. She kept her earthquake record cards in oatmeal boxes, so
## she carries one. The node and script_name stay "Curator"; the name on screen is hers.

const Data := preload('character_curator_state.gd')

var state: Data = load("res://game/characters/curator/character_curator.tres")


func _on_room_set() -> void:
	face_right()


func _on_click() -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	if not Globals.shutter_up:
		await say("Gypsum, fluorite and quartz. Put all three back in the display and the shutter will lift.")
		await say("I'm a seismologist, dear, not a mineralogist. I listen to earthquakes. Scratching rocks is your department.")
	elif not Globals.gneiss_known:
		await say("The lab's through there. Nobody's been in since Dr Gneiss left. Odd fellow.")
	else:
		await say("Igneous Gneiss! Sacked for zapping the gift shop. The mugs have never been the same.")


func _on_right_click() -> void:
	await C.player.face_clicked()
	await C.player.say("Inge Lehmann. She found the Earth's solid inner core, from earthquake records she kept on cards in oatmeal boxes.")
	await C.Bertie.say("She's still got one! I hope it's not her lunch.")


func _on_item_used(item: PopochiuInventoryItem) -> void:
	await C.player.face_clicked()
	match item.script_name:
		"CrystalMilky", "CrystalPurple", "CrystalClear":
			await say("Don't ask me which is which. Test it, then it goes in the display.")
		"Gypsum", "Fluorite", "Quartz":
			await say("Lovely! It goes back in the display case, dear.")
		"Coin":
			await say("Keep it, dear. Science first, bananas later.")
		"Penknife":
			await say("Keep it as long as you need it.")
		"Sniffer":
			await say("A neutrino detector? I only ever needed a seismograph and some oatmeal boxes.")
		_:
			await say("Not for me, thank you.")
