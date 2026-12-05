@tool
extends CartoonActor
## Bertie, Beth's 10-year-old son. Clicking him is the hint button: each click on the same
## step goes from a nudge to the full answer. Snacks on fresh food and can't stop making rock puns.

const Data := preload('character_bertie_state.gd')

var state: Data = load("res://game/characters/bertie/character_bertie.tres")

## Hints per step, gentlest first. The last one always says exactly what to do.
const HINTS := {
	"look": [
		"Mum! That pebble by the path just MOVED.",
		"Click on the hopping pebble, Mum. Go on.",
	],
	"bucket": [
		"It's too fast. Maybe something could calm it down?",
		"Rocks don't like the cold, do they? The pond's freezing.",
		"There's an old bucket in the reeds. Click the reeds, Mum.",
	],
	"fill": [
		"A bucket's no good empty.",
		"Fill it up from the pond! Click the bucket in your bag, then click the pond.",
	],
	"cool": [
		"Splash it! Splash the pebble!",
		"Click the bucket of water, then click the hopping pebble.",
	],
	"bag": [
		"It's stopped hopping. Quick, grab it!",
		"Click the pebble to pick it up, Mum.",
	],
	"streak": [
		"What's that little white tile in your satchel for?",
		"The streak test! Click the pebble, then click the streak plate.",
	],
	"done": ["Can I come in the helicopter? Can I? CAN I?"],
}

## Bertie's rock puns, told in order. Beth groans at some of them.
const PUNS := [
	"Why was the sedimentary rock so cheap? It was on SHALE!",
	"What's a rock's favourite music? Rock and ROLL! Get it? ROLL!",
	"Mum, I lava good pun.",
	"Did you hear about the rock that fell over? It was a FELDSPAR!",
	"Don't take me for granite, Mum.",
	"What do you call a stone that never goes to school? A SKIPPING stone!",
	"My jokes are like sedimentary rock. They build up over time.",
	"Igneous is bliss.",
	"I'm not making a mountain out of a molehill. Just a pun out of a pebble.",
	"What did the volcano say to the other volcano? I lava you!",
	"Why don't rocks ever get lost? They always follow the BEDROCK!",
	"This is quartz the best day ever.",
	"I'd tell you a joke about a boulder, but it's a bit heavy.",
	"I'm going to sleep like a rock tonight. A big, snoring boulder.",
]
const GROANS := [
	"Bertie...",
	"That's terrible. ...I'm keeping it.",
	"Ten out of ten for puns. Two out of ten for geology.",
	"I'm going to pretend I didn't hear that.",
]


func _on_room_set() -> void:
	face_right()


func _on_click() -> void:
	await give_hint()


func _on_right_click() -> void:
	await C.player.face_clicked()
	await C.player.say("Bertie. Ten years old, knows every rock on the beach, eats nothing but fresh fruit.")


func give_hint() -> void:
	var step: String = Globals.current_step()
	if Globals.hint_step != step:
		Globals.hint_step = step
		Globals.hint_level = 0
	var lines: Array = HINTS.get(step, HINTS.done)
	await C.player.face_clicked()
	if Globals.hint_level >= lines.size():
		# already told Mum everything for this step: a pun first, then the answer again
		await pun()
	await say(lines[min(Globals.hint_level, lines.size() - 1)])
	Globals.hint_level += 1


## Tells the next rock pun. Every other one gets a groan from Beth.
func pun() -> void:
	var i: int = Globals.pun_index % PUNS.size()
	Globals.pun_index += 1
	await say(PUNS[i])
	if i % 2 == 1:
		await C.player.say(GROANS[(i / 2) % GROANS.size()])


func _on_item_used(item: PopochiuInventoryItem) -> void:
	await C.player.face_clicked()
	match item.script_name:
		"Apple":
			await say("Thanks, Mum! *crunch*  Fresh food is brain food.")
			await C.player.say("Save some for later. We might be out all day.")
			await say("I've got three more in my backpack.")
		"Pebble":
			await say("Ew, it's wriggling! You keep it. It's got a rocky personality.")
		"RockHammer":
			await C.player.say("Not a toy, Bertie. Well. Not a toy for you.")
		"HandLens":
			await say("My eyeball looks HUGE. Cool. Gneiss.")
			await C.player.say("It's pronounced 'nice', love. ...Oh. I see what you did.")
		_:
			await say("What am I supposed to do with that, Mum?")
