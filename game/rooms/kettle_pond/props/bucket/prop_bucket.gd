@tool
extends PopochiuProp
## An old bucket somebody left in the reeds.


func _on_click() -> void:
	await take()


func take() -> void:
	if Globals.bucket_found:
		return
	await C.player.walk_to(Vector2(position.x + 30, position.y + 53))
	await C.player.face_left()
	await C.player.say("An old bucket! Some litterbug left it. Finders keepers, for science.")
	visible = false
	clickable = false
	Globals.bucket_found = true
	I.Bucket.add()
	Globals.autosave()


func _on_right_click() -> void:
	await C.player.face_clicked()
	await C.player.say("A tin bucket, half hidden in the reeds.")


func _on_item_used(_item: PopochiuInventoryItem) -> void:
	await C.player.say("I'll just pick it up.")
