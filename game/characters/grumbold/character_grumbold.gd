@tool
extends CartoonActor
## Grumbold Flintwhistle, Keeper of the Cave: a knee-high gnome, four hundred and twelve years
## old. The Glacier room runs his rock-knowledge battle.

const Data := preload('character_grumbold_state.gd')

var state: Data = load("res://game/characters/grumbold/character_grumbold.tres")


func _on_room_set() -> void:
	face_left()


func _on_click() -> void:
	var room = R.current
	await room.talk_grumbold()


func _on_right_click() -> void:
	await C.player.face_clicked()
	await C.player.say("A gnome. About knee high, with a beard tucked into his belt and a very serious hat.")


func _on_item_used(item: PopochiuInventoryItem) -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	match item.script_name:
		"Apple":
			await say("An apple? I am a gnome, madam, not a pony. ...Oh, go on then.")
			await say("*crunch* Hmph. Adequate.")
		"Sniffer":
			await say("Put that humming thing away. It gives me a headache in my beard.")
		"IceAxe":
			await say("Returned already? Keep it until you're done, Big Folk. CLEAN, mind.")
		_:
			await say("I have no use for Big Folk trinkets.")
