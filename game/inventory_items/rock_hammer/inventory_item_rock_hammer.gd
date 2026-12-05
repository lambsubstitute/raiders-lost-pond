extends PopochiuInventoryItem

const Data := preload('inventory_item_rock_hammer_state.gd')

var state: Data = load("res://game/inventory_items/rock_hammer/inventory_item_rock_hammer.tres")


func _on_click() -> void:
	set_active()  # pick it up as the cursor; then click what to use it on


func _on_right_click() -> void:
	await C.player.say("My trusty rock hammer. Never leave home without it.")


func _on_item_used(item: PopochiuInventoryItem) -> void:
	await C.player.say("Those two don't go together.")
