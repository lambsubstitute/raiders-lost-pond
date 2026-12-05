extends PopochiuInventoryItem

const Data := preload('inventory_item_streak_plate_state.gd')

var state: Data = load("res://game/inventory_items/streak_plate/inventory_item_streak_plate.tres")


func _on_click() -> void:
	set_active()  # pick it up as the cursor; then click what to use it on


func _on_right_click() -> void:
	await C.player.say("A tile of unglazed porcelain. Scrape a mineral on it and the colour of the powder tells you what it is.")


func _on_item_used(item: PopochiuInventoryItem) -> void:
	if item == I.Pebble:
		await R.current.streak_test()
		return
	await C.player.say("Those two don't go together.")
