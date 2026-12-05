# Raiders of the Lost Pond — Design

A point-and-click comedy adventure made for Beth (a geologist who studies glacial ponds) as a Christmas 2026 present. Beth plays it on a laptop and rarely plays games, so everything bends towards "easy to pick up, impossible to get stuck".

## Pillars

1. **Beth is the hero.** Dr Beth: fedora, satchel, rock hammer. An action geologist in the pulp-adventure style. The game is a genre homage; it copies no specific game's plot, characters, puzzles or art.
2. **The villain's science is nonsense; Beth's is real.** Neutrinos mutating rocks is gloriously silly. Every puzzle she solves uses real geology (Mohs hardness, streak tests, rock layers, eskers, fossils, varves).
3. **Nobody gets stuck.** One click does everything. No death, no dead ends. Bertie gives hints that start as a nudge and end with the answer. Once he has given the answer, he tells a rock pun before giving it again.
4. **Light and very family friendly.** Rock puns welcome.

## Cast

| Character | Role |
|---|---|
| Dr Beth | Player character. Glacial-pond geologist. |
| Bertie (10) | Beth's son, always at her side. Clicking him gives a hint for the current step. Snacks on fresh food. Can't stop making rock puns; Beth groans at every other one. Not playable for now. |
| The Prime President of Earth | Pompous world leader. Says "Get me a geologist, stat!" in the cold open. |
| The Aide | The President's nervous assistant. |
| Grumbold Flintwhistle | A gnome, about knee high, who has guarded the ice cave for four hundred years. Pompous, proud and very literal, with a long beard tucked into his belt. Calls humans "Big Folk". Holds the rock-knowledge battle. Written in the dry, wordy, affectionate style of comic fantasy novels, but an original character. |
| Dr Igneous Gneiss ("it's pronounced *nice*") | Villain. Fires a giant neutrino beam that makes rocks come alive. Wants to rule the world from a walking mountain. |

## Story and route

1. **Crisis room (cold open, cutscene).** Rocks are hopping all over the world. The President: "Get me a geologist, stat!" The Aide names Dr Beth, who studies glacial ponds.
2. **Beth's kettle pond (tutorial).** Beth and Bertie are coring pond mud when a pebble starts hopping. She catches it, streak-tests it and finds rainbow glitter: neutrinos! The President phones and sends a helicopter.
3. **Geology museum / university lab.** Get her kit and work out what the neutrinos do.
4. **Iceland glacier and ice cave.** Trace where the pond's ancient ice came from. The gnome Grumbold Flintwhistle blocks the cave and only lets in someone who beats him in a rock-knowledge battle.
5. **Gneiss's walking-mountain lair.**
6. **Finale back at the pond.** Count back through the varves (real yearly glacial-lake mud layers) to the Ice Age layer, the one stuff neutrinos can't touch. Core it out and fire the antidote.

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

## Iceland: the rock-knowledge battle

Grumbold Flintwhistle stands in the mouth of the ice cave. "No Big Folk pass who do not know their rocks." The battle is a duel of geology facts, played through Popochiu's dialogue menu, so it is still one click per answer.

- **How it plays:** Grumbold asks a question. Beth picks one of three answers: the right one, a nearly-right one, and a silly one. Five questions; Beth needs three right to win.
- **Can't lose:** a wrong answer gets a smug line from Grumbold and a pun from Bertie, then the question comes back later in the battle. If Beth loses, Grumbold demands a rematch "for the honour of the gnomes".
- **Bertie helps:** clicking Bertie during the battle gives a hint as usual.
- **The questions** use real geology. Beth is the expert, so she gets to show off:
  1. Hardest mineral on the Mohs scale? *Diamond.* (Wrong: "Granite." Silly: "Gran's Christmas cake.")
  2. A boulder carried by ice and dropped far from home? *A glacial erratic.* (Callback to the boulder by her pond.)
  3. A long winding gravel ridge left by a river under a glacier? *An esker.*
  4. A pond made when a buried block of glacier ice melts? *A kettle hole.* Beth: "I could talk about kettle holes all day. And I do."
  5. How many layers does one varve have? *Two: a light summer one and a dark winter one, one varve a year.* This sets up the antidote in the finale.
- **Grumbold strikes back:** he gets a few smug ones in ("Ah, the Big Folk forget their schist.") and calls his own questions "a mere pebble of a question".
- **Winning:** Grumbold, very grudgingly, lets them in and gives Beth an ice axe "on loan, to be returned clean". He has been watching Dr Gneiss's neutrino beam from his cave and tells her where it comes from.
- **Note:** this is a quiz battle, not a copy of any game's insult-duel system. Beth doesn't collect comebacks, and there's no swordplay.

## Speech

Lines appear in a white comic bubble with dark text and a tail pointing at the speaker (`game/gui/components/dialog_text/dialog_overhead/dialog_overhead_custom.gd`). The bubble's border is the speaker's `text_color`, darkened. Cutscenes call `G.block()` so clicks only move the dialogue on; `GameRoom` respects the block.

## Art

The cleaner cartoon look is made by scripts, like Paul's Pub Crawl:
- **Backgrounds:** `tools/blender/<room>.py` builds each room in Blender with cel shading (stepped light ramp) and dark outlines (an inverted hull). It renders at 1280x720 and writes hotspot and floor positions to `art/renders/<room>.json`.
- **Characters and items:** `tools/sprites.py` draws them as smooth vector shapes with Pillow, at 4x size then shrunk for clean edges. Each sheet is 10 frames in one row: 0 idle, 1-8 walk, 9 talk, facing right.
- **Layout:** `tools/layout.py` copies the backgrounds, hotspot polygons, walk points and floors into the room scenes.

## Tech

- Godot 4.7 + Popochiu 2.2.1. Viewport 1280x720, smooth texture filtering.
- `addons/rlp_bootstrap` scaffolds rooms, characters, items, hotspots and props through Popochiu's factories: `godot --headless --editor --path . -- --rlp-bootstrap`.
- Web export is single-threaded, published to `gh-pages` by `tools/deploy_pages.sh`, with GoatCounter visit and play-time counts.

## Tests

`tests/run_tests.sh` runs each `tests/*_test.gd` in the real game, headless. `RLP_TEST=<name>` loads `tests/<name>_test.gd` (see `game/popochiu_globals.gd`). A test prints `[pass]` or `[fail]` lines and quits with code 0 or 1.

## Still open

- Beth's personal details (her real ponds, fieldwork places, catchphrases, in-jokes, pets).
- Family cameos, and whether the world leader is a family cameo.
- Bertie's catchphrases beyond the rock puns.
- Music and sound effects.
- The ending message (written by the family).
