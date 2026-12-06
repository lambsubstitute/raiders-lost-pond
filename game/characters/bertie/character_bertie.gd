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
	"crystals": [
		"The Curator said three crystals hopped off. They must be in here somewhere.",
		"I saw something shiny by the big purple rock. And the gift shop pencils are wobbling.",
		"Look by the geode, in the gift shop's pencil pot, and in the big plant pot!",
	],
	"test": [
		"Mum, you always say test, don't guess.",
		"Try scratching them with my coin. Or the Curator's penknife.",
		"Click my coin, then click a crystal in your bag. If the coin can't scratch it, try the penknife.",
	],
	"case": [
		"Now you know what they are, they go back in the display case.",
		"The case has numbers on it. Two, four and seven are empty.",
		"Click a tested crystal in your bag, then click the glass display case.",
	],
	"go_lab": ["The shutter's up! What's in the lab?", "Click the lab door, Mum."],
	"lab": ["That desk is SO dusty. Whose was it?", "Click the dusty desk."],
	"sniffer": ["What's that funny gadget on the desk?", "Click the gadget on the desk."],
	"spar": [
		"The note said it runs on quartz. Is there any quartz in here?",
		"There are two clear crystals on the black bench. But everything's been hopping. The labels might be wrong.",
		"Click each crystal on the tray to look at its label through it. Calcite makes writing look double.",
	],
	"power": ["Put the quartz in the gadget!", "Click the quartz in your bag, then click the gadget on the desk."],
	"take": ["It's beeping! Take it with you, Mum.", "Click the Sniffer to pick it up."],
	"globe": [
		"It keeps pointing the same way. Where does that go?",
		"We need a map. Or something round with all the countries on it...",
		"Click the Sniffer in your bag, then click the big globe.",
	],
	"gnome": [
		"The Sniffer's pointing at that ice cave.",
		"That little man is guarding it. Talk to him, Mum!",
		"Click the gnome by the ice cave.",
	],
	"enter_cave": ["He's let us past! Into the cave!", "Click the ice cave, Mum."],
	"page": [
		"What's that square thing frozen in the stripy ice?",
		"It's stuck fast. Something sharp would chip it out. Grumbold lent you something sharp...",
		"Click the ice axe, then click the thing frozen in the ice.",
	],
	"password": [
		"That door needs a password.",
		"Gneiss's page said: the eruption that stopped all the planes. You know the one, Mum!",
		"Click the steel door and pick Eyjafjallajökull. However you say it.",
	],
	"map": [
		"What's on that big green screen, Mum?",
		"Click the map screen. There's a dotted line on it!",
	],
	"rocks": [
		"That panel by the lever has three empty holes. Rock-shaped holes.",
		"There are rocks all over this place. By the columns, by the hatch, on his desk...",
		"Pick up the dark rock by the columns, the doorstop by the hatch and the stripy paperweight on his desk.",
	],
	"lock": [
		"Put the rocks in the lock! Volcano, layers, squashy arrows...",
		"Igneous is from volcanoes, sedimentary is layers, metamorphic is squashed. You TAUGHT me that.",
		"Click a rock in your bag, then click the lock panel, and pick the socket that matches.",
	],
	"lever": ["The lock's open! Pull the lever!", "Click the lever on the console, Mum. STOP the mountain!"],
	"core": [
		"We need the mud from the very bottom of the pond. What do you usually use, Mum?",
		"Click your coring rig on the pontoon!",
	],
	"read": [
		"The core's on the table. The stripes are SO thin...",
		"Look at the core through your hand lens, Mum.",
		"Click the hand lens in your bag, then click the core on the table. Then pick the grey clay at the very bottom.",
	],
	"cut": [
		"We need that grey clay out of the tube. Have you got something sharp?",
		"Use the Curator's penknife on the core on the table!",
	],
	"bowl": [
		"The cannon's way up high. Someone with a really good throwing arm could get the clay in...",
		"I'm the best bowler in Year Six, Mum. Just saying.",
		"Click the clay in your bag, then click ME.",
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
			await C.player.say("It's pronounced 'nice', Bertie. ...Oh. I see what you did.")
		"Coin":
			await say("My banana money! Keep it, Mum. Science needs it more than I do.")
		"Penknife":
			await say("Can I have a penknife?")
			await C.player.say("When you're forty.")
		"CrystalMilky", "CrystalPurple", "CrystalClear", "Gypsum", "Fluorite", "Quartz", "QuartzPoint":
			await say("Shiny! Is it a diamond? ...It's not a diamond, is it.")
		"Basalt", "Sandstone", "GneissRock":
			await say("A rock! My favourite thing. After bananas. And apples. And you, Mum.")
		"IceAxe":
			await say("Grumbold said not to use it on anything he's fond of. He's not fond of ME.")
		"DiaryPage":
			await say("'Nobody can spell it.' I can't spell anything, Mum. I'm basically a supervillain.")
		"IceAgeClay":
			if R.current.has_method("bowl"):
				await R.current.bowl()
			else:
				await say("Squishy. Can I make a pot?")
		"Sniffer":
			await say("It's sniffing me! Do I smell of neutrinos? I smell of BANANAS.")
		_:
			await say("What am I supposed to do with that, Mum?")
