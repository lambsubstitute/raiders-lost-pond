class_name Ambient
extends Node2D
## Gentle looping motion drawn over a room's still background: pond ripples, volcano smoke,
## fumarole steam, a scribbling seismograph needle and a blinking target on Gneiss's map.
## Drawn in code, so it needs no art and follows the pixel positions in art/renders/<room>.json.
## Sits just above the background (z -10) and below props and characters.

## Effects per room script_name. Positions are in background pixels.
const ROOMS := {
	"KettlePond": [{"fx": "ripples", "at": Vector2(500, 362), "r": Vector2(230, 30)}],
	"PondFinale": [{"fx": "ripples", "at": Vector2(500, 362), "r": Vector2(230, 30)}],
	"Glacier": [{"fx": "smoke", "at": Vector2(362, 200), "rise": 110.0, "size": 16.0,
			"color": Color(0.72, 0.71, 0.74, 0.85)}],
	"IceCave": [{"fx": "smoke", "at": Vector2(1095, 250), "rise": 120.0, "size": 22.0,
			"color": Color(0.96, 0.98, 1.0, 0.8)},
		{"fx": "smoke", "at": Vector2(1080, 560), "rise": 70.0, "size": 10.0,
			"color": Color(0.96, 0.98, 1.0, 0.7)}],
	"BackLab": [{"fx": "needle", "at": Vector2(965, 319), "tip": Vector2(949, 345)}],  # back_lab.json spots.seis_pivot and seis_tip
	"Lair": [{"fx": "blink", "at": Vector2(698, 326)},
		{"fx": "trail", "from": Vector2(566, 268), "to": Vector2(692, 322)}],
}

var effects: Array = []
var t := 0.0


static func add_to(room: Node) -> void:
	var fx: Array = ROOMS.get(room.get("script_name"), [])
	if fx.is_empty():
		return
	var a := Ambient.new()
	a.name = "Ambient"
	a.effects = fx
	a.z_index = -9
	room.add_child(a)


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	for e: Dictionary in effects:
		call("_" + e.fx, e)


## Rings that spread and fade at a few spots on the water, each on its own cycle.
func _ripples(e: Dictionary) -> void:
	for k in 4:
		var period := 3.2 + 0.7 * k
		var phase := fmod(t + k * 1.3, period) / period
		var cycle := floori((t + k * 1.3) / period)
		var h := _hash(k * 31 + cycle)
		var c: Vector2 = e.at + Vector2((h - 0.5) * 1.6 * e.r.x, (_hash(cycle * 7 + k) - 0.5) * 1.2 * e.r.y)
		var a := (1.0 - phase) * 0.55
		for ring in 2:
			var s := phase * (34.0 - ring * 12.0) + 4.0
			_ellipse(c, Vector2(s, s * 0.32), Color(0.85, 0.94, 1.0, a), 2.0)


## Soft puffs that rise, drift right, grow and fade.
func _smoke(e: Dictionary) -> void:
	for k in 5:
		var period := 4.0
		var phase := fmod(t / period + k / 5.0, 1.0)
		var p: Vector2 = e.at + Vector2(phase * 30.0 + sin(t * 0.8 + k) * 6.0, -phase * e.rise)
		var col: Color = e.color
		col.a *= sin(phase * PI)
		draw_circle(p, e.size * (0.6 + phase), col)


## The seismograph pen, scratching up and down.
func _needle(e: Dictionary) -> void:
	var wobble := sin(t * 11.0) * 5.0 + sin(t * 4.3) * 3.0
	var tip: Vector2 = e.tip + Vector2(0, wobble)
	draw_line(e.at, tip, Color(0.15, 0.15, 0.2), 4.0)
	draw_line(e.at, tip, Color(0.88, 0.22, 0.2), 2.5)
	draw_circle(tip, 2.5, Color(0.15, 0.15, 0.2))


## The target on the map pulses.
func _blink(e: Dictionary) -> void:
	var phase := fmod(t, 1.2) / 1.2
	draw_arc(e.at, 4.0 + phase * 14.0, 0, TAU, 24, Color(1.0, 0.3, 0.25, 1.0 - phase), 2.0)
	if phase < 0.5:
		draw_circle(e.at, 4.0, Color(1.0, 0.35, 0.3))


## A bright dot runs along the dotted route, over and over.
func _trail(e: Dictionary) -> void:
	var phase := fmod(t, 2.5) / 2.5
	var p: Vector2 = e.from.lerp(e.to, phase)
	p.y -= sin(phase * PI) * 12.0
	draw_circle(p, 5.0, Color(1.0, 1.0, 0.6, 1.0 - phase * 0.5))


func _ellipse(c: Vector2, r: Vector2, col: Color, width: float) -> void:
	var pts := PackedVector2Array()
	for i in 25:
		var a := TAU * i / 24.0
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	draw_polyline(pts, col, width, true)


func _hash(n: int) -> float:
	return fposmod(sin(n * 12.9898) * 43758.5453, 1.0)
