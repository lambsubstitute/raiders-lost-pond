@tool
extends PopochiuHotspot
## Beth's kettle hole.


func _on_click() -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	await C.player.say("My kettle hole. At the end of the Ice Age a huge block of glacier ice got buried here.")
	await C.player.say("When it melted, the ground slumped and filled with water. Twelve thousand years later: one pond.")


func _on_right_click() -> void:
	await C.player.face_clicked()
	await C.player.say("Cold, clear and full of Ice Age secrets.")


func _on_item_used(item: PopochiuInventoryItem) -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	match item.script_name:
		"Bucket":
			await C.player.say("One bucket of kettle-hole water, coming up. Brr! It's icy.")
			Sound.play("splash")
			I.Bucket.remove()
			I.BucketOfWater.add()
			Globals.autosave()
		"BucketOfWater":
			await C.player.say("It's full already.")
		"Pebble":
			await C.player.say("If I throw it in, it'll just hop out again. And it's my only sample.")
		"HandLens":
			await C.player.say("Water fleas doing the backstroke. Normal pond life, at least.")
		"Apple":
			await C.Bertie.say("Don't feed the pond my apple!")
		_:
			await C.player.say("I'd rather not get that wet.")
