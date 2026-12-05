extends SimpleClickCommands
## Friendlier fallbacks: Beth says something instead of a system message.


func fallback() -> void:
	super()


func click_clickable() -> void:
	if I.active:
		await C.player.say("That won't help there.")
	else:
		await C.player.say("Nothing to do there.")


func right_click_clickable() -> void:
	await C.player.say("Nothing special.")


func click_inventory_item() -> void:
	super()


func right_click_inventory_item() -> void:
	await C.player.say("Just what it looks like.")
