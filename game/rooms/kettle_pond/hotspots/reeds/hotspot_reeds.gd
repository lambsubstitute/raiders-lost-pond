@tool
extends PopochiuHotspot
## Reedmace at the pond edge. The old bucket is tucked in here.


func _on_click() -> void:
	if not Globals.bucket_found:
		await R.current.get_node("Props/Bucket").take()
		return
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	await C.player.say("Reedmace. Typha latifolia, if you're being posh. Bertie calls them sausages on sticks.")


func _on_right_click() -> void:
	await C.player.face_clicked()
	if Globals.bucket_found:
		await C.player.say("Tall reeds with brown, sausagey tops.")
	else:
		await C.player.say("Tall reeds. Is that a bucket hiding in there?")


func _on_item_used(_item: PopochiuInventoryItem) -> void:
	await C.player.say("The reeds are fine as they are.")
