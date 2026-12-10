# Raiders of the Lost Pond — Design

A point-and-click comedy adventure made for Beth (a geologist who studies glacial ponds) as a Christmas 2026 present. Beth plays it on a laptop and rarely plays games, so everything bends towards "easy to pick up, impossible to get stuck".

## Pillars

1. **Beth is the hero.** Dr Beth: fedora, satchel, rock hammer. An action geologist in the pulp-adventure style. The game is a genre homage; it copies no specific game's plot, characters, puzzles or art.
2. **The villain's science is nonsense; Beth's is real.** Neutrinos mutating rocks is gloriously silly. Every puzzle she solves uses real geology (Mohs hardness, streak tests, rock layers, eskers, fossils, varves).
3. **Nobody gets stuck.** One click does everything. No death, no dead ends. Bertie gives hints that start as a nudge and end with the answer. Once he has given the answer, he tells a rock pun before giving it again.
4. **Light and very family friendly.** Rock puns welcome.

## Beth's real work (for personal touches)

Beth Andrews is a geoconservation specialist in Herefordshire and Worcestershire (she no longer works for the Earth Heritage Trust, so the game never names it). She records, protects and explains local geological heritage across the West Midlands: interpretation panels, public talks (such as "Stories in Deep Time"), Herefordshire's Ice Age landscapes and Ice Age ponds, the Malvern Hills quarries, and the Birmingham Erratic Boulders Project. The game nods to these: Gneiss is squashing a protected Ice Age pond (her job is protecting it), the erratic lines mention Birmingham's boulders, the mountain marches past the Malverns, the Curator has been to her talk, and at the end she promises an interpretation panel for Herefordshire's newest hill.

## Cast

| Character | Role |
|---|---|
| Dr Beth | Player character. Glacial-pond geologist. White-blonde hair (from a photo). She always calls her son Bertie, never "love" or a pet name. |
| Bertie (10) | Beth's son, always at her side. Clicking him gives a hint for the current step. Snacks on fresh food. Can't stop making rock puns; Beth groans at every other one. Not playable for now. |
| The Prime President of Earth | Pompous world leader. Says "Get me a geologist, stat!" in the cold open. |
| The Aide | The President's nervous assistant. |
| Grumbold Flintwhistle | A gnome, about knee high, who has guarded the ice cave for four hundred years. Pompous, proud and very literal, with a long beard tucked into his belt. Calls humans "Big Folk". Holds the rock-knowledge battle. Written in the dry, wordy, affectionate style of comic fantasy novels, but an original character. |
| Dr Igneous Gneiss ("it's pronounced *nice*") | Villain. Fires a giant neutrino beam that makes rocks come alive. Wants to rule the world from a walking mountain. |

## Story and route

1. **Crisis room (cold open, cutscene).** Rocks are hopping all over the world. The President: "Get me a geologist, stat!" The Aide names Dr Beth, who studies glacial ponds.
2. **Beth's kettle pond (tutorial).** Beth and Bertie are coring pond mud when a pebble starts hopping. She catches it, streak-tests it and finds rainbow glitter: neutrinos! The President phones and sends a helicopter.
3. **The Grand Museum of Geology (built, see below).** Exhibits are coming alive. Beth restores the Mohs hardness display with real scratch tests, gets into the back lab, learns that Dr Gneiss once worked there, and powers his old Neutrino Sniffer with a quartz crystal. It points to Iceland.
4. **Iceland glacier and ice cave (built, see below).** Follow the Neutrino Sniffer to the beam's source under the ice. The gnome Grumbold Flintwhistle blocks the cave and only lets in someone who beats him in a rock-knowledge battle.
5. **Gneiss's walking-mountain lair (built, see below).** Gneiss gloats; his map shows the mountain marching on Beth's own pond, to squash the antidote. Beth fills his Rock Cycle Lock and stops the mountain beside the pond, but his cannon starts charging.
6. **Finale back at the pond (built, see below).** Count back through the varves (real yearly glacial-lake mud layers) to the Ice Age layer, the one stuff neutrinos can't touch. Core it out and fire the antidote.

The first playable slice is stops 1 and 2. It ends on a "To be continued" card.

## Controls

The Popochiu **Simple Click (high res)** template:
- **Left click does everything.** It walks, and on an object it does the sensible thing (look, pick up, talk). Objects keep their right-click "examine" lines as an extra; nothing needs right-click.
- **Using an item:** click an item in the inventory bar, then click what to use it on. No dragging.
- No keyboard needed.

## Kettle pond slice: puzzle chain

| Step | Player does | Result |
|---|---|---|
| 1 | Clicks the hopping pebble | It hops away. Beth can't grab it. |
| 2 | Clicks the reeds | Finds an old bucket. |
| 3 | Uses the bucket on the pond | Bucket of icy kettle-hole water. |
| 4 | Uses the water on the pebble | The pebble calms down ("cold slows the neutrino jitters. Probably."). |
| 5 | Clicks the calm pebble | Takes it as a sample. |
| 6 | Uses the pebble on the streak plate (or the other way round) | Streak test: rainbow glitter. Neutrinos! The phone rings. The President calls, the helicopter comes, and the "To be continued" card shows. |

Flavour objects: the glacial erratic boulder, the coring rig, the nature-reserve sign, the hand lens, the rock hammer, and Bertie's apple.

## Museum: puzzle chain

The helicopter drops Beth and Bertie on the roof of the Grand Museum of Geology (a made-up museum). Inside, the neutrinos have got at the exhibits. Two rooms: the **Grand Hall** and the **Back Lab** behind it. About 12 to 15 minutes. As on the pond, every puzzle is real geology; only the Sniffer is nonsense.

**New cast:** the Curator, who is hiding behind the reception desk. She is Inge Lehmann (1888-1993), the Danish seismologist who found the Earth's solid inner core in 1936 (the user's choice). Her 1936 paper was titled just "P′", and she kept her earthquake record cards in oatmeal boxes, so she carries one. Silver hair, dark blue dress. Bertie asks if she isn't "a bit historical"; she says the rocks woke up this morning, so why not a seismologist. In code she is still `Curator` (node, script_name, `C.Curator`); only the name on screen, her lines and her look changed. She's in the credits by name.

**What Beth learns:** Dr Igneous Gneiss used to work here, until he was sacked for zapping the gift shop with a home-made neutrino gun. He left behind his Neutrino Sniffer, which can track the beam.

| Step | Room | Player does | Result | The real geology |
|---|---|---|---|---|
| 1 | Hall | Talks to the Curator | The Mohs hardness display burst open when the rocks came alive. Its security shutter slammed down over the lab door, and it won't lift until all ten minerals are back. Three are missing. | The Mohs scale: ten minerals from talc (1) to diamond (10). Each scratches the ones below it. |
| 2 | Hall | Picks up three unlabelled crystals lying around the hall (one under the ichthyosaur, one in the gift shop's pencil pot, one in a plant pot) | Three crystals: "milky", "purple" and "clear". Beth: "Without labels I'll have to test them." | Hardness, not colour, is how you tell them apart. |
| 3 | Hall | Gets the test kit: a copper coin from Bertie ("my emergency banana money") and a steel penknife from the Curator | Two new items | Field hardness tools: fingernail 2.5, copper coin 3.5, steel 5.5. |
| 4 | Hall | Scratch tests: using the coin or penknife on a crystal (either way round). Beth always tries her fingernail first, so the whole ladder is said out loud | Milky: a fingernail scratches it, so it's **gypsum (2)**. Purple: a fingernail and coin can't, but steel can: **fluorite (4)**. Clear: nothing scratches it, so it's **quartz (7)**. The crystal turns into the named mineral, with its number on it. | Real values. Fluorite is often purple; quartz beats steel. |
| 5 | Hall | Uses each identified crystal on the Mohs display | Each goes into its numbered slot. With all three back, the shutter rattles up. An untested crystal gets "I'd better test it first". | The ten-step order. |
| 6 | Lab | Looks around: a dusty desk with a 1999 staff photo ("Dr I. Gneiss, Mineral Department") and a sacking letter about the gift shop | Beth works out who is behind it. Bertie: "He went from gneiss to nasty." | |
| 7 | Lab | Clicks the Neutrino Sniffer on the desk | It's dead. A sticky note: "Runs on QUARTZ. Do not use the cheap stuff. - I.G." | Quartz is piezoelectric: squeeze it and it makes a tiny voltage. It's why quartz watches keep time. |
| 8 | Lab | Finds a tray of two clear crystals labelled "quartz?" and "calcite?", the labels swapped by the hopping | Uses the hand lens (or just looks) on each, held over the label text. One shows the writing **double**: that's calcite, the variety called **Iceland spar**. The other is quartz. | Calcite's double refraction is real, and clear calcite really is called Iceland spar. Legend says Vikings used it as a "sunstone" to navigate. |
| 9 | Lab | Uses the quartz on the Sniffer | It whirrs, beeps and points north-west. | |
| 10 | Lab | Uses the Sniffer on the big globe | The Sniffer points to Iceland, where the spar came from (its donor card, found in step 8, reads "Donated by Dr I. Gneiss, Reykjavik"). The President phones: "Another helicopter!" Bertie: "I love helicopters. They're un-BE-LEAF-ably fast." Beth: "That's a tree pun, Bertie." On to Iceland. | |

**Flavour objects:** the ichthyosaur fossil skeleton, wiggling ("fossils are rock too, so they've caught it as well"); a meteorite spinning in its case; a giant amethyst geode humming like a fridge; the gift shop (pencils, a "Rock On!" mug); the museum café, where Bertie can get a banana. In the lab: rock saws, thin sections under a microscope, and a seismograph scribbling wildly.

**Bertie's puns here:** "The Mohs the merrier!", "Don't be so hard on yourself, quartz", "This museum ROCKS", "Is it a geode or a GEO-DON'T?", plus the general pun list when he runs out of hints.

**Hints (Bertie, nudge first, answer last):** "The case has numbers on it." / "Mum, you always say test, don't guess." / "Try scratching them with my coin." / "The purple one went in slot 4!", and so on for each step.

**Why this works for Beth:** she knows all of this for real, so it should feel like showing off, not homework. The Mohs and calcite tests are things a geologist does in their first year, and Iceland spar links the clue to the next level.

**Built** (Dec 2026): both rooms, the Curator (placeholder tweed look), the chain above, hints for every step and `tests/museum_test.gd`. The café is a corner of the hall. The Curator cameo is Inge Lehmann (see New cast).

## Iceland: the rock-knowledge battle

Grumbold Flintwhistle stands in the mouth of the ice cave. "No Big Folk pass who do not know their rocks." The battle is a duel of geology facts, played through Popochiu's dialogue menu, so it is still one click per answer.

- **How it plays:** Grumbold asks a question. Beth picks one of three answers from a menu of big buttons (`GameRoom.choose()`): the right one, a nearly-right one, and a silly one. Five questions.
- **Can't lose:** a wrong answer gets a smug line from Grumbold, his explanation and a cheer from Bertie, then the question comes back at the end. The battle ends when all five have been answered right.
- **Bertie helps:** every question has a fourth button, "Bertie, help!", for a hint.
- **The questions** use real geology. Beth is the expert, so she gets to show off:
  1. Hardest mineral on the Mohs scale? *Diamond.* (Wrong: "Granite." Silly: "Gran's Christmas cake.")
  2. A boulder carried by ice and dropped far from home? *A glacial erratic.* (Callback to the boulder by her pond.)
  3. A long winding gravel ridge left by a river under a glacier? *An esker.*
  4. A pond made when a buried block of glacier ice melts? *A kettle hole.* Beth: "I could talk about kettle holes all day. And I do."
  5. How many layers does one varve have? *Two: a light summer one and a dark winter one, one varve a year.* This sets up the antidote in the finale.
- **Grumbold strikes back:** he gets a few smug ones in ("Ah, the Big Folk forget their schist.") and calls his own questions "a mere pebble of a question".
- **Winning:** Grumbold, very grudgingly, lets them in and gives Beth an ice axe "on loan, to be returned clean". He has been watching Dr Gneiss's neutrino beam from his cave and tells her where it comes from.
- **Note:** this is a quiz battle, not a copy of any game's insult-duel system. Beth doesn't collect comebacks, and there's no swordplay.

## Iceland: puzzle chain

Two rooms: the **Glacier** (where the helicopter lands) and the **Ice Cave**. Built Dec 2026, with `tests/iceland_test.gd`.

| Step | Room | Player does | Result | The real geology |
|---|---|---|---|---|
| 1 | Glacier | Lands | The Sniffer points at the ice cave. Flavour: the esker, an erratic, milky meltwater ("rock flour"), the volcano, the helicopter. | Eskers, erratics and rock flour are real glacial features; Iceland sits on the Mid-Atlantic Ridge. |
| 2 | Glacier | Clicks Grumbold or the cave | The rock-knowledge battle (above). Winning gets the ice axe "on loan", news of "the humming man", and Grumbold steps aside. | |
| 3 | Cave | Goes in | Blue ice. The Sniffer says the beam is behind Gneiss's steel door. | Old glacier ice is blue because the air has been squeezed out and it absorbs red light. |
| 4 | Cave | Looks at the ash layers | Black bands of volcanic ash, one per eruption; something is frozen among them. | Tephra layers date ice cores (tephrochronology). |
| 5 | Cave | Uses the ice axe on it | Gneiss's diary page: the password is his favourite eruption, "the one that stopped every plane in Europe". (The rock hammer is too blunt, the penknife too small.) | |
| 6 | Cave | Clicks the door | Gneiss jeers over the intercom. The keypad offers Laki, Katla, Hekla and Eyjafjallajökull; each wrong one gets a real fact. | Eyjafjallajökull's 2010 ash cloud grounded European flights. Laki 1783, Katla under Mýrdalsjökull, Hekla "the gateway to hell". |
| 7 | Cave | Picks Eyjafjallajökull | Beth pronounces it; Bertie tries ("Eye-a-fiddle-a-yoghurt?"). The door opens, the mountain stands up, and the "To be continued: the walking-mountain lair" card shows. | |

## Lair: puzzle chain

One room: the control room inside the walking mountain. Built Dec 2026, with `tests/lair_test.gd`.

| Step | Player does | Result | The real geology |
|---|---|---|---|
| 1 | Arrives | Gneiss gloats ("it's pronounced NICE"), hints there's "almost nothing" that can stop him, and goes to polish his cannon. | |
| 2 | Clicks the map screen | "Operation: Squash": a dotted line from Iceland to Beth's pond. Beth works out why: the Ice Age clay under her pond's varves is older than his beam, so it's the antidote, and he means to sit a mountain on it. | Varves are a yearly record; the bottom ones date from the end of the Ice Age. (Neutrino-proof clay is the game's nonsense science.) |
| 3 | Picks up three rocks | Basalt broken off the columns, a sandstone doorstop, and Gneiss's gneiss paperweight ("a ROCK-trait"). | Basalt columns crack into hexagons as lava cools. |
| 4 | Uses each rock on the Rock Cycle Lock | A menu: the volcano, layers or squeeze socket. A wrong pick gets the reason; the right one fills it. | Igneous, sedimentary, metamorphic: the rock cycle. |
| 5 | Pulls the lever | WALK to STOP. The mountain sits down right next to the pond. Gneiss comes back and starts charging his cannon: ten minutes. Beth and Bertie slide down the mountain's leg into their garden. | |

## Finale: puzzle chain

Back at the kettle pond (`PondFinale`, the pond's art re-rendered with the walking mountain parked in the field and its cannon aimed at the water). Gneiss stands by the sign calling out the cannon's charge after each step: 10, 30, 60, 90, 100 percent. A charge meter under the mountain and a growing glow at the muzzle show it too (review point 4). It only follows the story; nothing ever fires before Beth is ready, so there is no way to lose.

| Step | Player does | Result | Real geology |
|---|---|---|---|
| 1 | Clicks the coring rig | Extension rods down to the bottom: a six-metre core, laid out on the logging table. | Coring is how you sample lake mud in order. |
| 2 | Uses the hand lens on the core | Varves: light summer silt, dark winter mud, one pair a year. Twelve thousand is too many to count, so read the clues. A menu: the black band near the top, the pale band, the grey clay at the bottom. | The black band is ash from Eyjafjallajökull, 2010: 16 varves down (a callback to the ice cave). The pale band is a dry spell. Under the varves is Ice Age clay laid down in meltwater when the ice block melted and made the kettle hole. |
| 3 | Uses the penknife on the core | Cuts out the Ice Age clay. | Clay holds its shape when squeezed. |
| 4 | Uses the clay on Bertie | Bertie, "the best bowler in Year Six", bowls it into the cannon as it fires. The beam goes through the clay and comes out blue and calm; rocks stop hopping all over the world. The mountain sits down and becomes a hill ("a GNEISS hill"). The President phones. "Is it lunchtime yet?" "Yes, Bertie." Then the ending card. | |

The ending card's text is `ENDING` in `game/rooms/pond_finale/room_pond_finale.gd`: "THE END / Merry Christmas, Beth, Paul and Bertie! / Love from Jen and Beef x".

## Speech

Cutscenes call `system_text()` (in `GameRoom`), not `G.show_system_text()` directly: Popochiu unblocks the GUI when a system text closes. Lines appear in a white comic bubble with dark text and a tail pointing at the speaker (`game/gui/components/dialog_text/dialog_overhead/dialog_overhead_custom.gd`). The bubble's border is the speaker's `text_color`, darkened. Cutscenes call `G.block()` so clicks only move the dialogue on; `GameRoom` respects the block.

## Art

The cleaner cartoon look is made by scripts, like Paul's Pub Crawl:
- **Backgrounds:** `tools/blender/<room>.py` builds each room in Blender with cel shading (stepped light ramp) and dark outlines (an inverted hull). It renders at 1280x720 and writes hotspot and floor positions to `art/renders/<room>.json`. A few room scripts copy positions from that json into constants (BETH_START, FROM_CAVE, Gneiss's walk in the lair, the ambient effects): if a camera moves, update those too. `<room>_*.png` variants (the finale's hill) are copied next to the main background by `tools/layout.py`.
- **Characters and items:** `tools/sprites.py` draws them as smooth vector shapes with Pillow, at 4x size then shrunk for clean edges. Each sheet is 10 frames in one row: 0 idle, 1-8 walk, 9 talk, facing right.
- **Layout:** `tools/layout.py` copies the backgrounds, hotspot polygons, walk points and floors into the room scenes.

## Music and sound

All original, made from scratch by `tools/audio.py` (a small synth in plain Python, no samples): `python3 tools/audio.py` writes WAVs to `game/audio/music/` and `game/audio/sfx/`, and Godot imports them compressed (QOA). Music files loop (`edit/loop_mode=2` in their `.import`).

- **Tunes:** one adventure theme in C major, played on brass for the title, on a flute over plucked strings at the pond, fast and driving for the finale, and as a march for the ending card. Plus a tense march for the crisis room, a sneaky pizzicato tune for the museum, slow bells and pads for Iceland, and a minor villain tune for the lair.
- **Sounds:** the pebble's hop, splashes, crystal clinks, the phone, the helicopter, the Sniffer's beeps, buzz for a wrong answer and a click-and-chime for a right one, rumbles, the mountain's creak and thuds, the core coming up, Bertie's THWOCK and the cannon's boom. Picking anything up plays a little two-note chime; menu buttons tick.
- **How it plays:** `game/sound.gd` (autoload `Sound`) crossfades to each room's tune and plays the ending tune on the end card. Cutscenes don't need to ask for sounds: `GameRoom.system_text()` passes each line to `Sound.from_text()`, which plays the sound for words like "BZZT!", "RUMBLE..." or "Bring-bring!". Music and sounds have their own buses (Music, Effects), so the settings menu has a slider for each.

## Tech

- Godot 4.7 + Popochiu 2.2.1. Viewport 1280x720, smooth texture filtering.
- `addons/rlp_bootstrap` scaffolds rooms, characters, items, hotspots and props through Popochiu's factories: `godot --headless --editor --path . -- --rlp-bootstrap`.
- Web export is single-threaded, published to `gh-pages` by `tools/deploy_pages.sh`, with GoatCounter visit and play-time counts.

## Tests

`tests/run_tests.sh` runs each `tests/*_test.gd` in the real game, headless. `RLP_TEST=<name>` loads `tests/<name>_test.gd` (see `game/popochiu_globals.gd`). A test prints `[pass]` or `[fail]` lines and quits with code 0 or 1.

## Review, Dec 2026: improvements

From a full review of the art, screenshots and scripts. Ticked items are done.

Gameplay
- [x] 1. Late-game items ran off the inventory bar (about ten fit). Used-up items now go (the bucket after the pebble, the streak plate after the pond, Bertie's coin after the museum, the diary page after the door), and the bar shrinks its icons when it's full.
- [x] 2. Grumbold's question vanished while the answer buttons showed. `choose()` now takes a prompt, shown above the buttons (also on the keypad, the lock and the core).
- [x] 3. Clickable things can be hard to spot (the Sniffer, the crystal tray, the lair rocks). A gold star in the top bar, left of the settings button (or Space), outlines everything clickable in the room with a gold glow and a sparkle for a few seconds (`game/spotlight.gd`, autoload `Spotlight`). The pond tutorial text points at it.
- [x] 4. The finale countdown has no visible tension: a charge meter or a growing glow at the cannon. `CannonCharge` (`game/rooms/pond_finale/cannon_charge.gd`) draws a charge meter under the mountain and a glow at the muzzle that grows, warms from cyan to red and throbs faster. It fills with a whine each time Gneiss calls out 10, 30, 60, 90 and 100 percent, and goes with the flash when the cannon fires. Still only follows the story; it never fires early.

Story
- [x] 5. Beth's real work woven in (see "Beth's real work").
- [x] 6. Payoffs: the ice axe goes back to Grumbold clean, the tutorial pebble calms down and becomes Bertie's pet (Rocky), Gneiss ends up running the museum gift shop.
- [x] 7. A bigger ending: the President turns up in person ("Get me a MEDAL, STAT!"), then a credits roll before the family's message.

Graphics
- [x] 8. Beth's, Bertie's and the Curator's real looks. Beth is done (white hair, from a photo). Bertie stays as drawn: the user is happy with it and won't share photos of him, for his privacy, so don't ask. The Curator is Inge Lehmann (done).
- [x] 9. Wasted screen: the bottom third of most rooms is empty floor, and the top 120 px is under the inventory bar (hiding the museum sign, the lair cannon, the icicles). The indoor and glacier cameras now look at z 2.8 instead of 2.0 (everything sits about 58 px lower), the walkable floor stops at y -2.4 so nobody walks off the bottom, and the museum banner hangs lower. The pond keeps its camera: its top is only sky.
- [x] 10. Room fixes: the glacier is flat (crevasses, blue ice bands, far peaks); the ice cave's exit is a plain white disc and its ash bands float off the wall; the back lab has a bare wall and a stray shadow wedge; the café sign is cut off ("CA"); the lair window's sea is a flat strip and orange bars float on its walls. All fixed in the Blender scripts. The lab gained a deep time chart, a clock, a window on the hills and a rock cycle poster; the lair's bars are now glowing cracks in clear rock. `toon_kit.poly()` draws flat shapes flush on a wall.
- [x] 11. Gentle movement: pond ripples, volcano smoke, the seismograph needle, the blinking map, steam. `game/ambient.gd` draws them in code over the background (z -9), set per room in its `ROOMS` table in background pixels; GameRoom adds it on ready.
- [x] 12. The ending screen: show the mountain sat down as a hill, with confetti. `tools/blender/pond_hill.py` renders `pond_finale_hill.png`; after "RUMBLE... CREAK..." the ground shakes, dust rises and the background swaps to the hill (also on reload after the end). Confetti falls when the medal is pinned on.

## Still open

- Beth's personal details (her real ponds, fieldwork places, catchphrases, in-jokes, pets).
- Family cameos, and whether the world leader is a family cameo.
- Bertie's catchphrases beyond the rock puns.
