class_name CannonCharge
extends Node2D
## The finale's countdown you can see: a glow at the cannon's muzzle that grows and throbs faster
## as it charges, and a charge meter on the grass under the mountain. Gneiss calls out 10, 30, 60,
## 90 and 100 percent after each of Beth's steps; set_charge() fills the meter to match. It only
## follows the story: nothing fires before Beth is ready.

const MUZZLE := Vector2(601, 113)  # pond_finale.png, the cannon's glowing end
const METER := Rect2(606, 206, 228, 34)  # on the grass between the mountain's feet and the pond
const FONT := preload("res://game/gui/fonts/minecraftia-regular.ttf")

var charge := 0.0  # what the meter shows, 0 to 100
var target := 0.0
var t := 0.0
var _tween: Tween


func _ready() -> void:
	z_index = -8  # over the background and its ripples, under the people


## Fill the meter to `percent`, with a rising whine.
func set_charge(percent: float, animate := true) -> void:
	target = percent
	if _tween:
		_tween.kill()
	if not animate:
		charge = percent
		return
	Sound.play("charge")
	_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "charge", percent, 1.0)


func _process(delta: float) -> void:
	t += delta * (1.0 + charge / 25.0)  # throbs faster as it fills
	queue_redraw()


func colour() -> Color:
	var k := charge / 100.0
	if k < 0.5:
		return Color(0.4, 0.95, 1.0).lerp(Color(1.0, 0.85, 0.3), k * 2.0)
	return Color(1.0, 0.85, 0.3).lerp(Color(1.0, 0.3, 0.2), (k - 0.5) * 2.0)


func _draw() -> void:
	if charge <= 0.0:
		return
	var k := charge / 100.0
	var pulse := 0.5 + 0.5 * sin(t * 4.0)
	# the glow at the muzzle: soft rings, bigger and brighter as it charges
	var r := 16.0 + 44.0 * k + 6.0 * pulse
	var halo := Color(0.7, 1.0, 1.0).lerp(colour(), 0.6 * k)  # cyan, warming up as it charges
	for i in 5:
		var f := 1.0 - i / 5.0
		draw_circle(MUZZLE, r * (0.35 + 0.65 * f), Color(halo, (0.12 + 0.18 * k) * (1.0 - f * 0.5)))
	draw_circle(MUZZLE, 10.0 + 8.0 * k * pulse, Color(1, 1, 1, 0.5 + 0.4 * k))
	# the meter
	var box := METER
	draw_rect(box.grow(3), Color(0.12, 0.1, 0.12, 0.85))
	draw_rect(box, Color(0.25, 0.22, 0.26))
	var fill := Rect2(box.position, Vector2(box.size.x * k, box.size.y))
	var col := colour()
	if k > 0.85:
		col = col.lerp(Color.WHITE, 0.35 * pulse)
	draw_rect(fill, col)
	for i in range(1, 10):  # ticks every ten percent
		var x := box.position.x + box.size.x * i / 10.0
		draw_line(Vector2(x, box.end.y - 8), Vector2(x, box.end.y), Color(0, 0, 0, 0.45), 2.0)
	var label := "CANNON %d%%" % roundi(charge)
	var size := 16
	var w := FONT.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var at := Vector2(box.get_center().x - w / 2.0, box.position.y + 26)
	for o: Vector2 in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2)]:
		draw_string(FONT, at + o, label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0.1, 0.08, 0.1))
	draw_string(FONT, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color.WHITE)
