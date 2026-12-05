@tool
extends PopochiuHotspot
## Museum hotspot. The room script decides what happens (on_click / on_look / on_use).


func _on_click() -> void:
	var room = R.current
	await room.on_click(script_name)


func _on_right_click() -> void:
	var room = R.current
	await room.on_look(script_name)


func _on_item_used(item: PopochiuInventoryItem) -> void:
	var room = R.current
	await room.on_use(item.script_name, script_name)
