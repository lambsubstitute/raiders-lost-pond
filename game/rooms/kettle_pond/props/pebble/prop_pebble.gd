@tool
extends PopochiuProp
## The neutrino-mutated pebble. Fizzes and hops about near the path until icy pond water calms
## it; then Beth can bag it. Frame 0 fizzing, frame 1 calm (tools/sprites.py).

const HOP_RANGE := Rect2(760, 500, 300, 40)  # where it bounces about, on the floor

var _calm := false
var _home := Vector2.ZERO
var _hop_timer := 0.0
var _busy := false


func _ready() -> void:
	super()
	_home = position


func set_calm(value: bool) -> void:
	_calm = value
	$Sprite2D.frame = 1 if value else 0


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _calm or _busy or not visible:
		return
	_hop_timer -= delta
	if _hop_timer <= 0.0:
		_hop_timer = randf_range(1.2, 2.4)
		var target := Vector2(
			clampf(position.x + randf_range(-70, 70), HOP_RANGE.position.x, HOP_RANGE.end.x),
			clampf(position.y + randf_range(-12, 12), HOP_RANGE.position.y, HOP_RANGE.end.y))
		hop_to(target, 50.0)


## Arcing jump with a squash on landing.
func hop_to(target: Vector2, height := 50.0, time := 0.45) -> void:
	var spr: Sprite2D = $Sprite2D
	var start := position
	var tw := create_tween()
	tw.tween_method(func(t: float):
		position = start.lerp(target, t)
		spr.position.y = -sin(t * PI) * height
	, 0.0, 1.0, time)
	tw.tween_property(spr, "scale", Vector2(1.25, 0.75), 0.07)
	tw.tween_property(spr, "scale", Vector2.ONE, 0.12)
	await tw.finished


## A big showy hop on the spot (the intro).
func big_hop() -> void:
	_busy = true
	Sound.play("hop")
	await hop_to(position + Vector2(randf_range(-30, 30), 0), 120.0, 0.7)
	_busy = false


func _on_click() -> void:
	if _calm:
		await _pick_up()
		return
	Globals.pebble_seen = true
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	_busy = true
	# hop to whichever end of its patch is further from Beth
	var left_end := HOP_RANGE.position.x
	var right_end := HOP_RANGE.end.x
	var far_x := right_end if absf(right_end - C.player.position.x) > absf(left_end - C.player.position.x) else left_end
	var away := Vector2(far_x, position.y)
	await hop_to(away, 90.0, 0.6)
	_busy = false
	var lines := [
		"Hold still, you little... hey!",
		"It's too quick! Like trying to catch a frog made of granite.",
		"It won't hold still. I need to calm it down somehow.",
	]
	await C.player.say(lines[randi() % lines.size()])


func _pick_up() -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	G.block()
	await C.player.say("Gotcha. Into the sample bag you go.")
	await C.Bertie.say("Case closed. You're STONE cold busted!")
	G.unblock()
	visible = false
	clickable = false
	Globals.pebble_bagged = true
	I.Pebble.add()
	Globals.autosave()


func _on_right_click() -> void:
	await C.player.face_clicked()
	if _calm:
		await C.player.say("It's shivering, but it's stopped hopping. Pink granite with googly... are those EYES?")
	else:
		await C.player.say("A granite pebble, fizzing with pink sparkles and hopping like popcorn. That's not in any textbook.")


func _on_item_used(item: PopochiuInventoryItem) -> void:
	await C.player.face_clicked()
	match item.script_name:
		"BucketOfWater":
			if _calm:
				await C.player.say("It's calm already. No need to soak it twice.")
				return
			await C.player.walk_to_clicked()
			await C.player.face_clicked()
			G.block()
			await C.player.say("Sorry about this, little rock...")
			_busy = true
			Sound.play("splash")
			var tw := create_tween()
			tw.tween_property(self, "modulate", Color(0.6, 0.8, 1.4), 0.2)
			tw.tween_property(self, "modulate", Color.WHITE, 0.6)
			await tw.finished
			set_calm(true)
			Globals.pebble_calm = true
			I.BucketOfWater.remove()  # the empty bucket stays by the pond
			_busy = false
			await C.player.say("It's stopped! The cold slows it right down. Interesting...")
			await C.Bertie.say("It looks grumpy. Bit of a rocky start to its day.")
			G.unblock()
			Globals.autosave()
		"Bucket":
			await C.player.say("An empty bucket won't calm it down. Something cold might, though.")
		"HandLens":
			await _on_right_click()
		"RockHammer":
			await C.player.say("I'm not whacking a rock that's looking at me. Health and safety.")
		"Apple":
			await C.Bertie.say("Rocks don't eat apples, Mum. Even I know that.")
		"StreakPlate":
			await C.player.say("I'll need it in my hand for a streak test. Bag it first.")
		_:
			await C.player.say("That won't help.")
