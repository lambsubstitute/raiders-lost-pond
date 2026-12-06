extends Node
## Music and sound effects (all made by tools/audio.py). Autoloaded as Sound.
##
## Each room has a tune, and the music crossfades when the room changes. The end card plays the
## ending tune. Cutscene sound words in system texts ("BZZT!", "RUMBLE...", "Bring-bring!") play
## their sound through from_text(); picking up an item plays "pickup". Music and sounds go to the
## Music and Effects buses, so the settings menu has a slider for each.

const ROOM_MUSIC := {
	"Title": "theme", "CrisisRoom": "crisis", "KettlePond": "pond", "GrandHall": "museum", "BackLab": "museum",
	"Glacier": "ice", "IceCave": "ice", "Lair": "lair", "PondFinale": "finale",
}
## The first match in a system text plays.
const TEXT_SOUNDS := [
	["Bring-bring", "phone"], ["WHUP", "helicopter"], ["helicopter later", "helicopter"], ["helicopter ride later", "helicopter"],
	["Whirr", "whirr"], ["BEEEE", "beep_long"], ["BEEP", "beep"], ["BZZT", "buzz"], ["CLICK!", "click"],
	["CLUNK", "clunk"], ["CLANK", "core"], ["CREEEAK", "creak_thud"], ["RUMBLE", "rumble"],
	["THWOCK", "thwock"], ["KA-BWOO", "boom"], ["intercom", "static"],
]
const MUSIC_DB := -8.0
const FADE := 1.2

var current_music := ""
var last_sound := ""  # for tests
var _music: Array[AudioStreamPlayer] = []
var _sfx: Array[AudioStreamPlayer] = []
var _room := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = _bus("Music")
		p.volume_db = -60.0
		add_child(p)
		_music.append(p)
	for i in 6:
		var p := AudioStreamPlayer.new()
		p.bus = _bus("Effects")
		add_child(p)
		_sfx.append(p)
	I.item_added.connect(func(_item, _character): play("pickup"))


func _process(_delta: float) -> void:
	var room = R.current
	if room == null or room.script_name == _room:
		return
	_room = room.script_name
	if _room in ROOM_MUSIC:
		music(ROOM_MUSIC[_room])


func _bus(bus_name: String) -> String:
	return bus_name if AudioServer.get_bus_index(bus_name) != -1 else "Master"


## Crossfades to a tune from game/audio/music. The files loop (set in their .import).
func music(track: String) -> void:
	if track == current_music:
		return
	current_music = track
	var old := _music[0]
	var new := _music[1]
	_music.reverse()
	new.stream = load("res://game/audio/music/%s.wav" % track)
	new.volume_db = -40.0
	new.play()
	var tw := create_tween().set_parallel()
	tw.tween_property(new, "volume_db", MUSIC_DB, FADE)
	if old.playing:
		tw.tween_property(old, "volume_db", -60.0, FADE)
		tw.chain().tween_callback(old.stop)


## Plays a sound from game/audio/sfx.
func play(sound: String) -> void:
	last_sound = sound
	var p := _sfx[0]
	for s in _sfx:
		if not s.playing:
			p = s
			break
	_sfx.erase(p)
	_sfx.append(p)  # the oldest is reused first when they're all busy
	p.stream = load("res://game/audio/sfx/%s.wav" % sound)
	p.play()


## Plays the sound for the first sound word in a system text, if any.
func from_text(msg: String) -> void:
	for pair in TEXT_SOUNDS:
		if pair[0] in msg:
			play(pair[1])
			return
