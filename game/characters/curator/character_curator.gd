@tool
extends CartoonActor
## The Curator of the Grand Museum of Geology. A cameo slot: name and look still to choose.

const Data := preload('character_curator_state.gd')

var state: Data = load("res://game/characters/curator/character_curator.tres")


func _on_room_set() -> void:
	face_right()


func _on_click() -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	if not Globals.shutter_up:
		await say("Gypsum, fluorite and quartz. Put all three back in the display and the shutter will lift.")
		await say("I'm a curator, not a geologist, dear. I just dust things.")
	elif not Globals.gneiss_known:
		await say("The lab's through there. Nobody's been in since Dr Gneiss left. Odd fellow.")
	else:
		await say("Igneous Gneiss! Sacked for zapping the gift shop. The mugs have never been the same.")


func _on_right_click() -> void:
	await C.player.face_clicked()
	await C.player.say("The Curator. Tweed, a pencil in the bun, and nerves of jelly.")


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
		_:
			await say("Not for me, thank you.")
