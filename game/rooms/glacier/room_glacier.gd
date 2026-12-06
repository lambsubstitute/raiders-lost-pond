@tool
extends GameRoom
## An Icelandic glacier snout. The Sniffer points at the ice cave, and Grumbold Flintwhistle
## won't let anyone in who doesn't know their rocks: the rock-knowledge battle. Five questions,
## one click per answer (choose()); a wrong answer comes back at the end, so Beth can't lose.
## Winning gets the ice axe and the way into the cave.

const Data := preload('room_glacier_state.gd')
const BETH_START := Vector2(324, 619)  # art/renders/glacier.json spots.beth
const FROM_CAVE := Vector2(822, 575)
const GRUMBOLD_ASIDE := Vector2(665, 536)  # spots.grumbold_aside: out of the cave mouth
const LOOKS := {
	"Esker": ["An esker! A ridge of gravel laid down by a river that ran in a tunnel under the glacier.",
		"When the ice melted, the river's gravel was left standing.", "B:It looks like a big gravel snake."],
	"Erratic": ["A glacial erratic. A boulder the ice carried here from somewhere else and dropped.",
		"B:Just like the one by our pond! Hello, boulder."],
	"River": ["Meltwater, milky with rock flour: rock ground to powder under the glacier.",
		"B:Rock flour? Can you make cakes with it? ROCK cakes?"],
	"Helicopter": ["Our helicopter. The pilot's having a flask of tea.", "B:Can we fly home the long way?"],
	"Volcano": ["A volcano, steaming away. Iceland sits on the Mid-Atlantic Ridge, where two plates pull apart.",
		"B:Is it going to erupt?", "Not today, Bertie. Probably."],
	"CaveMouth": ["An ice cave. The Sniffer's beeping its head off at it."],
}
const QUESTIONS := [
	{
		"q": "First, a mere pebble of a question. Which is the hardest mineral of all, on the scale of Herr Mohs?",
		"a": ["Diamond.", "Granite.", "Gran's Christmas cake."],
		"right": 0,
		"wrong": {1: "Granite? GRANITE? Granite is a ROCK, madam: a jumble of minerals, not a mineral itself.",
			2: "I have not met your gran's Christmas cake, madam. But I doubt it beats diamond."},
		"ok": "Hmph. Diamond. Ten on the scale. Everyone knows that one. I was being kind.",
		"beth": "",
		"hint": "You put the museum minerals back in order, Mum! What was number ten?",
	},
	{
		"q": "Second. A great boulder, carried off by the ice and dumped far from home among rocks that are not its kin. What is it called?",
		"a": ["A moraine.", "A glacial erratic.", "A boulder on its holidays."],
		"right": 1,
		"wrong": {0: "A moraine is a whole HEAP of rubble the ice leaves behind, not one lonely wanderer.",
			2: "Holidays! Boulders do not take holidays, madam. They take MILLENNIA."},
		"ok": "...Correct. An erratic. Though I note you took your time.",
		"beth": "There's one by my pond. I say hello to it every morning. And Birmingham is full of them: I've been recording them for years.",
		"hint": "Like the big boulder by our pond, Mum. The one you say hello to.",
	},
	{
		"q": "Third. Under a glacier, a river runs in a tunnel of ice. When the ice melts, its gravel is left as a long, winding ridge. Name it!",
		"a": ["A gravel snake.", "A drumlin.", "An esker."],
		"right": 2,
		"wrong": {0: "A gravel snake. Ha! I shall tell the other gnomes. They will laugh for a century.",
			1: "A drumlin is a smooth hill shaped like an upside-down spoon. Not a ridge. Not winding. Not an esker."},
		"ok": "Grr. An esker. There is one right behind you, so that was rather a gift.",
		"beth": "",
		"hint": "There's a long wiggly gravel ridge just over there, Mum. What did you call it?",
	},
	{
		"q": "Fourth! A block of ice lies buried in gravel as the glacier melts back. Years later it melts, the ground slumps and water fills the hole. What is it?",
		"a": ["A kettle hole.", "A tarn.", "A teapot."],
		"right": 0,
		"wrong": {1: "A tarn sits in a hollow scooped out by the ice, high on a mountain. Not melted out of a buried block.",
			2: "A teapot. You are thinking of tea, madam. The Big Folk are always thinking of tea."},
		"ok": "Correct. A kettle hole. ...Why are you smiling like that?",
		"beth": "I could talk about kettle holes all day. And I do.",
		"hint": "Mum. MUM. It's the thing you study. Our pond!",
	},
	{
		"q": "Last, and hardest. In a cold lake by the ice, mud settles a little every year. How many layers make one varve?",
		"a": ["One.", "Forty-two.", "Two: a light summer layer and a dark winter one."],
		"right": 2,
		"wrong": {0: "One? A varve is a PAIR, madam. Summer and winter. Count the pairs and you count the years.",
			1: "Forty-two is the answer to something, I am told. Not this."},
		"ok": "...Two. Summer silt and winter clay: one varve, one year. Count them back and you can count all the way to the Ice Age.",
		"beth": "Which is exactly what I do for a living.",
		"hint": "Light in summer, dark in winter, you told me. How many is that?",
	},
]
const SMUG := ["Ah. The Big Folk forget their schist.", "Wrong! I shall carve it on my wall of Big Folk wrongness.",
	"Tsk. And they call themselves a geologist."]
const CHEERS := ["Don't let him take you for granite, Mum!", "Chin up, Mum. You'll CRUSH the next one.",
	"That question was a bit SHALE-low anyway."]
const BERTIE_HELP := "Bertie, help!"

var state: Data = load("res://game/rooms/glacier/room_glacier.tres")


func _on_room_entered() -> void:
	if Engine.is_editor_hint():
		return
	C.player.stop_walking()
	if Globals.entry == "cave":
		C.player.position = FROM_CAVE
		C.player.face_left()
	elif not Globals.glacier_intro:
		C.player.position = BETH_START
		C.player.face_right()
	Globals.entry = ""
	_sync()


func _on_restore_from_savegame() -> void:
	_sync()
	await _resume_story()


func _on_room_transition_finished() -> void:
	if Engine.is_editor_hint():
		return
	await _resume_story()


func _sync() -> void:
	if Globals.battle_won:
		C.Grumbold.position = GRUMBOLD_ASIDE


func _resume_story() -> void:
	if not Globals.glacier_intro:
		await arrival()
	else:
		Globals.autosave()


func arrival() -> void:
	G.block()
	await C.Bertie.say("It's FREEZING. Why is it called Iceland if it's... oh. Because of the ice.")
	await C.player.say("Land of fire and ice. Glaciers on top, volcanoes underneath.")
	await system_text("BEEP! BEEP! BEEP!")
	await C.player.say("The Sniffer's going wild. The beam's coming from... that ice cave.")
	await C.Bertie.say("There's a tiny man by the cave. With a VERY big hat.")
	Globals.glacier_intro = true
	Globals.autosave()
	G.unblock()


func on_click(what: String) -> void:
	if what == "CaveMouth":
		if not Globals.battle_won:
			await talk_grumbold()
			return
		await C.player.walk_to_clicked()
		Globals.entry = "glacier"
		R.goto_room("IceCave")
	else:
		await walk_and_say(LOOKS.get(what, ["Hmm."]))


func on_look(what: String) -> void:
	await C.player.face_clicked()
	await say_lines((LOOKS.get(what, []) + ["Hmm."]).slice(0, 1))


func on_use(item: String, what: String) -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	if item == "Sniffer":
		await C.player.say("It points at the ice cave every time. BEEP. BEEP. BEEP.")
	elif item == "HandLens" and what == "River":
		await C.player.say("Rock flour: tiny grains of rock, ground fine as dust by the ice. That's why the water's milky.")
	elif item == "RockHammer" and what in ["Erratic", "Esker"]:
		await C.player.say("A quick sample for later... no. Save the world first, rocks after.")
	else:
		await C.player.say("I don't think that helps.")


func talk_grumbold() -> void:
	await C.player.walk_to(Vector2(C.Grumbold.position.x - 90, C.Grumbold.position.y + 20))
	await C.player.face_right()
	if Globals.battle_won:
		await C.Grumbold.say("You again. The cave is that way, Big Folk. Mind my axe.")
		return
	await battle()


func battle() -> void:
	G.block()
	await C.Grumbold.say("HALT!")
	await C.player.say("...Hello?")
	await C.Grumbold.say("Down here, Big Folk.")
	await C.player.say("Oh! Sorry.")
	await C.Grumbold.say("I am Grumbold Flintwhistle, Keeper of the Cave, Warden of the Cold Stone, and four hundred and twelve years old come Thursday.")
	await C.Grumbold.say("No Big Folk pass who do not know their rocks. Many have tried. One thought basalt was a kind of seasoning.")
	await C.Bertie.say("My mum's a geologist. She knows ALL the rocks.")
	await C.Grumbold.say("We shall see. Five questions. Get one wrong and it will come back to haunt you.")
	await C.player.say("Bring it on.")
	var queue := [0, 1, 2, 3, 4]
	var wrong := 0
	while not queue.is_empty():
		var q: int = queue.pop_front()
		if not await ask(QUESTIONS[q], wrong):
			wrong += 1
			queue.push_back(q)
			if queue.size() > 1:
				await C.Grumbold.say("We shall come back to that one.")
	await win()


## One question. Returns true for the right answer. "Bertie, help!" gets a hint and asks again.
func ask(q: Dictionary, wrong_so_far: int) -> bool:
	await C.Grumbold.say(q.q)
	var options: Array = q.a + [BERTIE_HELP]
	while true:
		var i := await choose(options, q.q)
		if i == options.size() - 1:
			await C.Bertie.say(q.hint)
			continue
		await C.player.say(q.a[i])
		if i == q.right:
			Sound.play("click")
			await C.Grumbold.say(q.ok)
			if q.beth != "":
				await C.player.say(q.beth)
			return true
		Sound.play("buzz")
		await C.Grumbold.say(SMUG[wrong_so_far % SMUG.size()])
		await C.Grumbold.say(q.wrong[i])
		await C.Bertie.say(CHEERS[wrong_so_far % CHEERS.size()])
		return false
	return false


func win() -> void:
	await C.Grumbold.say("Five out of five. Well. Well, well, WELL. It appears the Big Folk know their schist after all.")
	await C.Grumbold.say("Grumbold Flintwhistle keeps his word. You may pass.")
	await C.Grumbold.say("And take this. An ice axe. On LOAN. To be returned clean, and not used on anything I am fond of.")
	I.IceAxe.add()
	await C.player.say("Thank you, Grumbold. Have you seen a man called Dr Gneiss?")
	await C.Grumbold.say("The humming man. Came last spring with a machine that makes the rocks dance. Bad for the rocks. Terrible for the gnomes.")
	await C.Grumbold.say("He has put a door in my cave. Deep in, past the wall of ash.")
	await C.Bertie.say("Do you want to come with us?")
	await C.Grumbold.say("Certainly not. I am four hundred and twelve years old, young man. I have a nap at eleven.")
	await C.Grumbold.walk_to(GRUMBOLD_ASIDE)
	await C.Grumbold.face_right()
	Globals.battle_won = true
	Globals.autosave()
	G.unblock()
