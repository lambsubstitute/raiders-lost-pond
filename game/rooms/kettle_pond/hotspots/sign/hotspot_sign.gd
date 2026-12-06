@tool
extends PopochiuHotspot
## The reserve sign.


func _on_click() -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	await C.player.say("'Kettle Hole Nature Reserve.' Someone's added in pen: 'and Dr Beth's favourite place'.")
	await C.Bertie.say("Wasn't me.")
	await C.player.say("I wrote the interpretation panel underneath. Best job in the world: telling people what the ground is saying.")


func _on_right_click() -> void:
	await C.player.face_clicked()
	await C.player.say("A green reserve sign.")


func _on_item_used(_item: PopochiuInventoryItem) -> void:
	await C.player.say("Best leave the sign alone.")
