extends PopochiuInventoryItem

const Data := preload('inventory_item_hand_lens_state.gd')

var state: Data = load("res://game/inventory_items/hand_lens/inventory_item_hand_lens.tres")


func _on_click() -> void:
	set_active()  # pick it up as the cursor; then click what to use it on


func _on_right_click() -> void:
	await C.player.say("A 10x hand lens, for squinting at crystals.")


func _on_item_used(item: PopochiuInventoryItem) -> void:
	if item == I.Pebble:
		await C.player.say("Pink feldspar, glassy quartz... and every crystal fizzing with tiny rainbow sparkles.")
		return
	await C.player.say("Those two don't go together.")
