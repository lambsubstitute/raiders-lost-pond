extends Node
## When clickables overlap, the smallest one under the cursor gets the click.
##
## Popochiu orders overlapping clickables by their index in their own parent, so a hotspot
## (the lab desk, the bench) beat any prop sitting on it (the Neutrino Sniffer, the crystal
## tray), which was then nearly impossible to click. Things sit on top of bigger things, so the
## smaller interaction area wins.

## Sorting once a frame wasn't enough: a quick tap enters both clickables and clicks in the same
## physics pass, so the desk took the click before the sort (the gneiss paperweight in the lair).
## Each clickable now sorts the stack straight after Popochiu adds it, before the click arrives.
func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
	if node is PopochiuClickable:
		# connect after Popochiu's own handler, which it connects in _ready
		node.ready.connect(func(): node.mouse_entered.connect(_sort), CONNECT_ONE_SHOT)


## Popochiu adds an overlapping clickable to the bottom of its hover stack without telling anyone,
## so the stack is also checked every frame (it rarely holds more than two).
func _process(_delta: float) -> void:
	_sort()


func _sort() -> void:
	var queue: Array = E._hovered_queue
	if queue.size() < 2:
		return
	var before: Object = E.hovered
	queue.assign(queue.filter(func(n): return is_instance_valid(n)))
	queue.sort_custom(func(a, b): return area(a) > area(b))
	if E.hovered != before and E.hovered != null:
		G.mouse_entered_clickable.emit(E.hovered)


## On-screen area of a clickable's interaction polygon (its bounding box is close enough).
static func area(c: Node) -> float:
	var poly = c.get("interaction_polygon")
	if not poly is PackedVector2Array or poly.size() < 3:
		return INF
	var r := Rect2(poly[0], Vector2.ZERO)
	for p: Vector2 in poly:
		r = r.expand(p)
	var s: Vector2 = c.global_scale if c is Node2D else Vector2.ONE
	return r.size.x * s.x * r.size.y * s.y
