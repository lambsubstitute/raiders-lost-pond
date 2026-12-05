extends PopochiuInventoryItem

const Data := preload('inventory_item_bucket_of_water_state.gd')

var state: Data = load("res://game/inventory_items/bucket_of_water/inventory_item_bucket_of_water.tres")


func _on_click() -> void:
	set_active()  # pick it up as the cursor; then click what to use it on


func _on_right_click() -> void:
	await C.player.say("A bucket of icy kettle-hole water.")


func _on_item_used(item: PopochiuInventoryItem) -> void:
	await C.player.say("Those two don't go together.")
