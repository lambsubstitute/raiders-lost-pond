extends PopochiuInventoryItem
## Museum item. Scratch tests and descriptions live in game/museum.gd.

const Data := preload('inventory_item_fluorite_state.gd')

var state: Data = load("res://game/inventory_items/fluorite/inventory_item_fluorite.tres")


func _on_click() -> void:
	set_active()  # pick it up as the cursor; then click what to use it on


func _on_right_click() -> void:
	await Museum.describe(script_name)


func _on_item_used(item: PopochiuInventoryItem) -> void:
	await Museum.combine(script_name, item.script_name)
