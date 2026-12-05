# Raiders of the Lost Pond — Design

A point-and-click comedy adventure made for Beth (a geologist who studies glacial ponds) as a Christmas 2026 present. Beth plays it on a laptop and rarely plays games, so everything bends towards "easy to pick up, impossible to get stuck".

## Pillars

1. **Beth is the hero.** Dr Beth: fedora, satchel, rock hammer. An action geologist in the pulp-adventure style. The game is a genre homage; it copies no specific game's plot, characters, puzzles or art.
2. **The villain's science is nonsense; Beth's is real.** Neutrinos mutating rocks is gloriously silly. Every puzzle she solves uses real geology (Mohs hardness, streak tests, rock layers, eskers, fossils, varves).
3. **Nobody gets stuck.** One click does everything. No death, no dead ends. Bertie gives hints that start as a nudge and end with the answer.
4. **Light and very family friendly.** Rock puns welcome.

## Cast

| Character | Role |
|---|---|
| Dr Beth | Player character. Glacial-pond geologist. |
| Bertie (10) | Beth's son, always at her side. Clicking him gives a hint for the current step. Snacks on fresh food. Not playable for now. |
| The Prime President of Earth | Pompous world leader. Says "Get me a geologist, stat!" in the cold open. |
| The Aide | The President's nervous assistant. |
| Dr Igneous Gneiss ("it's pronounced *nice*") | Villain. Fires a giant neutrino beam that makes rocks come alive. Wants to rule the world from a walking mountain. |

## Story and route

1. **Crisis room (cold open, cutscene).** Rocks are hopping all over the world. The President: "Get me a geologist, stat!" The Aide names Dr Beth, who studies glacial ponds.
2. **Beth's kettle pond (tutorial).** Beth and Bertie are coring pond mud when a pebble starts hopping. She catches it, streak-tests it and finds rainbow glitter: neutrinos! The President phones and sends a helicopter.
3. **Geology museum / university lab.** Get her kit and work out what the neutrinos do.
4. **Iceland glacier and ice cave.** Trace where the pond's ancient ice came from.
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
- Bertie's catchphrases.
- Music and sound effects. Autosave.
- The ending message (written by the family).
