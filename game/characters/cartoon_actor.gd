@tool
class_name CartoonActor
extends PopochiuCharacter
## Sprite-sheet character drawn by tools/sprites.py: 10 frames in one row (0 idle, 1-8 walk,
## 9 talk), facing right. Popochiu flips the sprite to face left.

const WALK_FRAMES := 8
const TALK_FRAME := WALK_FRAMES + 1
const SHEET_FRAMES := WALK_FRAMES + 2
const TALK_FPS := 6.0
## Walking pace in px/s per px of figure height.
const SPEED_PER_HEIGHT := 1.3
## One full walk cycle moves the feet this far, as a fraction of figure height (the leg swing in
## tools/sprites.py), so the frame rate keeps feet planted instead of skating.
const STRIDE_PER_HEIGHT := 0.55

var _anim_t := 0.0
var _was_moving := false
var _height := 200.0


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	var spr: Sprite2D = get_node_or_null("Sprite2D")
	if spr and spr.texture:
		_height = spr.texture.get_height() / 1.12
	var hw := _height * 0.2
	interaction_polygon = PackedVector2Array([
		Vector2(-hw, -_height), Vector2(hw, -_height), Vector2(hw, 0), Vector2(-hw, 0)])
	# Popochiu doesn't copy interaction_polygon onto a character's collision shape at runtime
	# (Popochiu issue #158), so set the shape itself or only a 20 px square at the feet is clickable.
	var shape := get_node_or_null("InteractionPolygon") as CollisionPolygon2D
	if shape:
		shape.polygon = interaction_polygon
		shape.position = Vector2.ZERO
	dialog_pos = Vector2(0, -_height - 10)
	walk_speed = _height * SPEED_PER_HEIGHT


func walk_fps() -> float:
	return walk_speed / (STRIDE_PER_HEIGHT * _height) * WALK_FRAMES


# Animation runs in _physics_process: PopochiuCharacter turns _process off in _ready().
func _physics_process(delta: float) -> void:
	super(delta)
	if Engine.is_editor_hint():
		return
	_anim_t += delta
	var spr: Sprite2D = get_node_or_null("Sprite2D")
	if not spr or spr.hframes < SHEET_FRAMES:
		return
	if is_moving and not _was_moving:
		_anim_t = 0.0
	_was_moving = is_moving
	if is_moving:
		spr.frame = 1 + int(_anim_t * walk_fps()) % WALK_FRAMES
	elif is_talking:
		spr.frame = TALK_FRAME if int(_anim_t * TALK_FPS) % 2 == 0 else 0
	else:
		spr.frame = 0


# Frames are driven above, so silence Popochiu's AnimationPlayer lookups.
func play_animation(_animation_label: String, _animation_fallback := "") -> void:
	pass
