extends PopochiuInventoryItem

const Data := preload('inventory_item_apple_state.gd')

var state: Data = load("res://game/inventory_items/apple/inventory_item_apple.tres")


func _on_click() -> void:
	set_active()  # pick it up as the cursor; then click what to use it on


func _on_right_click() -> void:
	await C.player.say("One of Bertie's apples. Fresh food: his favourite.")


func _on_item_used(item: PopochiuInventoryItem) -> void:
	if item == I.HandLens:
		await C.player.say("Still an apple. A very big apple.")
		return
	await C.player.say("Those two don't go together.")
