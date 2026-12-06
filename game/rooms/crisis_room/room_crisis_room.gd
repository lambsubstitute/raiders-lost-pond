@tool
extends GameRoom
## Cold open: the Prime President of Earth needs a geologist, stat. A cutscene with no player;
## it ends by cutting to Beth's kettle pond.

const Data := preload('room_crisis_room_state.gd')
const MAP_RECT := Rect2(367, 77, 546, 304)  # art/renders/crisis_room.json, WorldMap

var state: Data = load("res://game/rooms/crisis_room/room_crisis_room.tres")
var _alarm: ColorRect


func _on_room_entered() -> void:
	if Engine.is_editor_hint():
		return
	C.President.face_left()
	C.Aide.face_right()
	_alarm = ColorRect.new()
	_alarm.color = Color(1, 0.15, 0.1, 0.3)
	_alarm.modulate.a = 0.0
	_alarm.z_index = 5
	_alarm.position = MAP_RECT.position
	_alarm.size = MAP_RECT.size
	_alarm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_alarm)
	var tw := create_tween().set_loops()
	tw.tween_property(_alarm, "modulate:a", 1.0, 0.5)
	tw.tween_property(_alarm, "modulate:a", 0.0, 0.5)


func _on_room_transition_finished() -> void:
	if Engine.is_editor_hint():
		return
	await play_cold_open()


func play_cold_open() -> void:
	await E.wait(0.6)
	await C.Aide.say("Mr Prime President! Rocks are hopping in forty-seven countries!")
	await C.President.say("Hopping?")
	await C.Aide.say("Boulders rolling uphill. Pebbles doing the conga. A mountain in Peru has gone for a walk.")
	await C.President.say("Who could do such a thing?")
	await C.Aide.say("The scientists say something about... neutrinos?")
	await C.President.face_right()
	await C.President.say("Neutrinos. Of course. ...What's a neutrino?")
	await C.Aide.say("Nobody's sure, sir. But it's definitely a rock problem.")
	await C.President.face_left()
	await C.President.say("Then get me a geologist, STAT!")
	await C.Aide.say("Which geologist, sir?")
	await C.President.say("The best one there is! Someone who knows rocks, ice AND mud!")
	await C.Aide.say("There's only one, sir. Dr Beth Andrews, of the Earth Heritage Trust.")
	await C.Aide.say("She knows every Ice Age pond in Herefordshire. And every boulder in Birmingham.")
	await C.President.say("Ponds?! ...Perfect. Find her.")
	await E.wait(0.4)
	await system_text("Meanwhile, at an Ice Age pond in Herefordshire...")
	R.goto_room("KettlePond")
