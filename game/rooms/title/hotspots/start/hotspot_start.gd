@tool
extends PopochiuHotspot
## The whole title screen: a click anywhere starts (or carries on), like the big button.


func _on_click() -> void:
	R.current.start_game(E.has_save())


func _on_right_click() -> void:
	_on_click()
