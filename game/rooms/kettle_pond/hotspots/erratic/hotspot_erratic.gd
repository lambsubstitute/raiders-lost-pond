@tool
extends PopochiuHotspot
## A glacial erratic: a boulder the ice sheet carried here from miles away.


func _on_click() -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	await C.player.say("A glacial erratic. The ice carried this boulder here from miles away, then melted and left it behind.")
	await C.player.say("Like a giant who forgot their luggage.")
	await C.player.say("Birmingham's full of them too. I've spent years recording those.")
	if Globals.pebble_seen and not Globals.pebble_calm:
		await C.player.say("At least THIS one isn't hopping. Yet.")


func _on_right_click() -> void:
	await C.player.face_clicked()
	await C.player.say("A huge grey boulder with yellow lichen. It's not from round here.")


func _on_item_used(item: PopochiuInventoryItem) -> void:
	await C.player.face_clicked()
	match item.script_name:
		"RockHammer":
			await C.player.say("I'm not chipping bits off a protected boulder. The reserve warden would have my hat.")
		"HandLens":
			await C.player.say("Big pink feldspar crystals. Granite, from the hills up north.")
		_:
			await C.player.say("The boulder doesn't need that.")
