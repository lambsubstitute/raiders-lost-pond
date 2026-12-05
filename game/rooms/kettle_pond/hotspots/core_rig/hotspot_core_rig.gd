@tool
extends PopochiuHotspot
## Beth's coring rig on its pontoon.


func _on_click() -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	await C.player.say("My coring rig. It pulls up long tubes of mud from the bottom of the pond.")
	await C.player.say("The mud settled in stripes, one pair a year: varves. Count them back and you can read the Ice Age like a diary.")


func _on_right_click() -> void:
	await C.player.face_clicked()
	await C.player.say("A tripod, a winch and a lot of very muddy tubes.")


func _on_item_used(item: PopochiuInventoryItem) -> void:
	await C.player.face_clicked()
	match item.script_name:
		"HandLens":
			await C.player.say("Light stripe, dark stripe. Summer, winter. Beautiful varves.")
		"Pebble":
			await C.player.say("It's a rock sample, not a mud sample. Different tube.")
		_:
			await C.player.say("The rig's fine. It's the rocks that have gone weird.")
