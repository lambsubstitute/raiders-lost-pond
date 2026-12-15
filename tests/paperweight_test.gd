extends "res://tests/test_base.gd"
## The gneiss paperweight sits on Gneiss's desk. A quick click on it (the cursor arrives and clicks
## in the same frame) used to go to the desk: hover_test covers the slow way. Headless, the
## viewport forgets the hover between frames, so a cursor resting on the desk can't be tested here.


func room_is(name: String) -> bool:
	return R.current != null and R.current.script_name == name and R.current.is_current


func move(at: Vector2) -> void:
	Input.warp_mouse(at)
	var mv := InputEventMouseMotion.new()
	mv.position = at
	mv.global_position = at
	get_viewport().push_input(mv, true)


## Moves onto the spot and presses in the same frame, like a quick trackpad tap.
func quick_click(at: Vector2) -> void:
	move(at)
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
		await get_tree().physics_frame
		await get_tree().process_frame


func enter_lair() -> void:
	Globals.gneiss_rock_taken = false
	if I.is_item_in_inventory("GneissRock"):
		await I.get_item_instance("GneissRock").remove()
	R.goto_room("Lair")
	await until(func(): return room_is("Lair") and not G.is_blocked, 60.0)
	await wait(1.0)


func centre_of(c: PopochiuClickable) -> Vector2:
	var sum := Vector2.ZERO
	for p in c.interaction_polygon:
		sum += p
	return get_viewport().get_canvas_transform() * c.to_global(sum / c.interaction_polygon.size())


func run() -> void:
	for k in ["intro_seen", "pebble_bagged", "streak_done", "slice_done", "museum_intro", "shutter_up", "museum_done",
			"glacier_intro", "battle_won", "cave_seen", "page_taken", "gneiss_heard", "door_open", "iceland_done",
			"lair_intro", "map_seen", "basalt_taken", "sandstone_taken"]:
		Globals.set(k, true)

	await enter_lair()
	var rock: PopochiuClickable = R.current.get_node("Props/GneissRock")
	check(rock.visible and rock.clickable, "the paperweight is on the desk")
	move(Vector2(300, 640))  # resting on the floor, away from the desk
	await wait(0.3)
	# the tap enters the desk and the paperweight in the same physics pass as the click
	await quick_click(centre_of(rock))
	check(await until(func(): return Globals.gneiss_rock_taken, 20.0), "a quick click on the paperweight picks it up")
