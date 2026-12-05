@tool
extends CartoonActor
## Dr Igneous Gneiss ("it's pronounced NICE"): sacked from the museum, now firing neutrinos at
## the world from his walking mountain. The Lair room script runs his scenes.

const Data := preload('character_gneiss_state.gd')

var state: Data = load("res://game/characters/gneiss/character_gneiss.tres")


func _on_room_set() -> void:
	face_left()


func _on_click() -> void:
	await C.player.face_clicked()
	await say("Mwa-ha-ha. ...Sorry, did you want something? I'm terribly busy being evil.")


func _on_right_click() -> void:
	await C.player.face_clicked()
	await C.player.say("Dr Igneous Gneiss. Wild hair, goggles and a lab coat that's never been washed.")


func _on_item_used(_item: PopochiuInventoryItem) -> void:
	await C.player.face_clicked()
	await say("Bribery? From a GEOLOGIST? I'm almost flattered.")
