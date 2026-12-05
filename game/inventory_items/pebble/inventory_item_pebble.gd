extends PopochiuInventoryItem

const Data := preload('inventory_item_pebble_state.gd')

var state: Data = load("res://game/inventory_items/pebble/inventory_item_pebble.tres")


func _on_click() -> void:
	set_active()  # pick it up as the cursor; then click what to use it on


func _on_right_click() -> void:
	await C.player.say("My neutrino pebble, safe in a sample bag. It's still shivering.")


func _on_item_used(item: PopochiuInventoryItem) -> void:
	if item == I.StreakPlate:
		await R.current.streak_test()
		return
	if item == I.HandLens:
		await C.player.say("Pink feldspar, glassy quartz... and every crystal fizzing with tiny rainbow sparkles.")
		return
	await C.player.say("Those two don't go together.")
