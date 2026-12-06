class_name Museum
## Item logic from the museum level on: describing the items, and the museum's scratch tests.
##
## The three loose crystals from the Grand Hall are identified the way a geologist does it in the
## field: by hardness, not colour. Fingernail 2.5, copper coin 3.5, steel penknife 5.5.
##   milky:  a fingernail scratches it          -> gypsum (2)
##   purple: the coin can't, the steel can      -> fluorite (4)
##   clear:  nothing scratches it, glassy, hex  -> quartz (7)
## Beth uses the coin or the penknife on a crystal (either way round); she always tries her
## fingernail first, so the ladder is said out loud each time.

const IDENTIFIES := {"CrystalMilky": "Gypsum", "CrystalPurple": "Fluorite", "CrystalClear": "Quartz"}
const TOOLS := ["Coin", "Penknife"]

const DESCRIBE := {
	"Coin": ["Bertie's emergency banana money. Copper: hardness about three and a half."],
	"Penknife": ["The Curator's penknife. Steel: hardness about five and a half."],
	"CrystalMilky": ["A milky, pearly crystal. No label. I'll have to test it."],
	"CrystalPurple": ["A purple crystal, sort of cube-shaped. Colour can fool you, though. Test, don't guess."],
	"CrystalClear": ["A clear, glassy crystal. Glass is glassy too. I'll test it."],
	"Gypsum": ["Gypsum. Hardness two: my fingernail scratches it. It goes in slot two of the display."],
	"Fluorite": ["Fluorite. Hardness four: steel scratches it, copper doesn't. Slot four."],
	"Quartz": ["Quartz. Hardness seven: harder than my penknife. Slot seven."],
	"QuartzPoint": ["A clear quartz point from the lab. Squeeze quartz and it makes a tiny voltage."],
	"Sniffer": ["Dr Gneiss's Neutrino Sniffer. Beeping away, pointing at wherever the beam comes from."],
	"IceAxe": ["Grumbold's ice axe. On loan. To be returned clean."],
	"DiaryPage": ["A page from Dr Gneiss's diary.",
		"'Day 300. Password reminder: my favourite eruption. The one that stopped every plane in Europe.'",
		"'Nobody can spell it. Not even me.'"],
	"Basalt": ["Basalt. Dark and fine-grained: lava that cooled fast. Igneous."],
	"Sandstone": ["Sandstone. Sand grains glued together, layer on layer. Sedimentary."],
	"IceAgeClay": ["Ice Age clay. Twelve thousand years old, smooth and grey, and never touched by a neutrino beam.",
		"Squeeze it and it holds its shape. It's sticky. Perfect for throwing."],
	"GneissRock": ["A gneiss. Squeezed and heated deep underground until its minerals lined up in stripes. Metamorphic."],
}


static func describe(item: String) -> void:
	for line in DESCRIBE.get(item, ["Hmm."]):
		await C.player.say(line)


## Using item b on item a (or a on b: same thing).
static func combine(a: String, b: String) -> void:
	var crystal := a if a in IDENTIFIES else (b if b in IDENTIFIES else "")
	var other := b if crystal == a else a
	if crystal != "" and other in TOOLS:
		await scratch(crystal, other)
	elif crystal != "" and other == "HandLens":
		await C.player.say("Through the lens... no help. Lots of minerals look alike. Hardness will tell me.")
	elif crystal != "" and other in IDENTIFIES:
		await C.player.say("Scratch them on each other? Better to use a proper scale: the coin and the penknife.")
	elif (a in ["Gypsum", "Fluorite", "Quartz"] or b in ["Gypsum", "Fluorite", "Quartz"]) and (a in TOOLS or b in TOOLS):
		await C.player.say("Already tested. It goes back in the Mohs display.")
	elif "QuartzPoint" in [a, b] and "HandLens" in [a, b]:
		await C.player.say("One clean image through it. Definitely quartz, not calcite.")
	else:
		await C.player.say("Those two don't go together.")


## The scratch test. Swaps the crystal for the identified mineral when the test settles it.
static func scratch(crystal: String, tool: String) -> void:
	await C.player.say("Fingernail first...")
	match crystal:
		"CrystalMilky":
			await C.player.say("My fingernail scratches it! Softer than two and a half.")
			await C.player.say("Soft, pearly, a bit see-through. Hardness two: it's GYPSUM.")
			await C.Bertie.say("Gypsum? Sounds like a sweet shop. A GYP-SUM-THING shop.")
			await _identify(crystal)
		"CrystalPurple":
			await C.player.say("Nothing. Copper coin...")
			if tool == "Coin":
				await C.player.say("Not a mark. It's harder than three and a half.")
				await C.player.say("I need something harder than copper. Something steel.")
				return
			await C.player.say("Not a mark. Steel penknife...")
			await C.player.say("A scratch! Harder than copper, softer than steel. Hardness four.")
			await C.player.say("Purple, cube-shaped, hardness four: FLUORITE.")
			await C.Bertie.say("Fluorite? Floor-ite? It was on the floor! It's a floor-ite!")
			await _identify(crystal)
		"CrystalClear":
			await C.player.say("Nothing. Copper coin...")
			if tool == "Coin":
				await C.player.say("Nothing. Not even a smudge. This one's tough.")
				return
			await C.player.say("Nothing. Steel penknife...")
			await C.player.say("It slides right off! It's harder than steel. It even scratches my blade.")
			await C.player.say("Glassy, six-sided, harder than steel: QUARTZ. Hardness seven.")
			await C.Bertie.say("Don't be so hard on yourself, quartz.")
			await _identify(crystal)


static func _identify(crystal: String) -> void:
	I.get_item_instance(crystal).remove()
	I.get_item_instance(IDENTIFIES[crystal]).add()
	Globals.autosave()
