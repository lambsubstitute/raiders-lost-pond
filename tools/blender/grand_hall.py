"""The Grand Hall of the (made-up) Grand Museum of Geology, where the exhibits have come alive.

    /Applications/Blender.app/Contents/MacOS/Blender -b -P tools/blender/grand_hall.py

Stone hall with a chequered floor: reception desk (left), gift-shop shelves, the Mohs display
plinth (the case itself is a prop), a wall mount for the ichthyosaur (also a prop), a giant
amethyst geode, a meteorite on a pedestal, the café counter and the staff-only lab door, which
the shutter prop covers. Writes art/renders/grand_hall.png and .json.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import toon_kit as K  # noqa: E402

BLACK = "/System/Library/Fonts/Supplemental/Arial Black.ttf"

K.reset_scene()
K.world_color(top=(0.3, 0.3, 0.35), horizon=(0.4, 0.4, 0.45))
K.camera((0, -11, 3.4), (0, 4, 2.0), lens=28)
K.sun((55, 0, 25), energy=2.6, color=(1.0, 0.96, 0.9))

M = {
    "tile_a": K.toon("tile_a", (0.93, 0.87, 0.74)),
    "tile_b": K.toon("tile_b", (0.72, 0.42, 0.30)),
    "wall": K.toon("wall", (0.86, 0.78, 0.62)),
    "wall_dark": K.toon("wall_dark", (0.70, 0.62, 0.48)),
    "trim": K.toon("trim", (0.55, 0.36, 0.22)),
    "stone": K.toon("stone", (0.78, 0.76, 0.72)),
    "banner": K.toon("banner", (0.20, 0.30, 0.55)),
    "gold": K.toon("gold", (0.95, 0.78, 0.30)),
    "wood": K.toon("wood", (0.50, 0.30, 0.17)),
    "wood_top": K.toon("wood_top", (0.62, 0.40, 0.24)),
    "shelf": K.toon("shelf", (0.92, 0.90, 0.86)),
    "mug_r": K.toon("mug_r", (0.85, 0.25, 0.25)),
    "mug_b": K.toon("mug_b", (0.25, 0.45, 0.85)),
    "pencil": K.toon("pencil", (0.95, 0.80, 0.20)),
    "rock_grey": K.toon("rock_grey", (0.50, 0.48, 0.50)),
    "amethyst": K.toon("amethyst", (0.62, 0.35, 0.80)),
    "amethyst_lt": K.toon("amethyst_lt", (0.85, 0.65, 0.95)),
    "meteor": K.toon("meteor", (0.25, 0.22, 0.22)),
    "glass": K.flat("glass", (0.78, 0.90, 0.95)),
    "door": K.toon("door", (0.40, 0.24, 0.14)),
    "sign": K.toon("sign", (0.90, 0.20, 0.20)),
    "white": K.toon("white", (0.97, 0.97, 0.95)),
    "pot": K.toon("pot", (0.80, 0.42, 0.26)),
    "soil": K.toon("soil", (0.35, 0.24, 0.16)),
    "leaf": K.toon("leaf", (0.30, 0.62, 0.30)),
    "banana": K.toon("banana", (0.98, 0.85, 0.25)),
    "apple": K.toon("apple", (0.85, 0.20, 0.20)),
    "coffee": K.toon("coffee", (0.20, 0.20, 0.22)),
    "rope": K.toon("rope", (0.75, 0.15, 0.20)),
    "brass": K.toon("brass", (0.85, 0.68, 0.30)),
    "lamp": K.flat("lamp", (1.0, 0.95, 0.8)),
    "sign_text": K.flat("sign_text", (1.0, 0.97, 0.88)),
    "ink_text": K.flat("ink_text", (0.15, 0.12, 0.12)),
}
hot = {}

# --- floor: big chequered tiles
K.plane("floor", (40, 40), (0, 0, 0), M["tile_a"])
for i in range(-10, 11):
    for j in range(-4, 7):
        if (i + j) % 2 == 0:
            K.plane("tile", (1.5, 1.5), (i * 1.5, j * 1.5, 0.005), M["tile_b"])

# --- walls, pilasters and the museum banner
K.box("back_wall", (30, 0.3, 10), (0, 6.3, 5), M["wall"], outline=0)
K.box("skirting", (30, 0.35, 0.4), (0, 6.1, 0.2), M["trim"], outline=0.02)
K.box("cornice", (30, 0.5, 0.35), (0, 6.05, 7.6), M["trim"], outline=0.02)
for x in (-9.6, -4.6, 4.6, 9.6):
    K.box("pilaster", (0.8, 0.4, 7.6), (x, 6.0, 3.8), M["stone"], outline=0.03)
    K.box("pilaster_cap", (1.1, 0.5, 0.3), (x, 5.95, 7.45), M["stone"], outline=0.03)
K.box("banner", (8.0, 0.1, 1.0), (0, 6.05, 6.85), M["banner"], outline=0.03)
K.text("banner_txt", "THE GRAND MUSEUM OF GEOLOGY", (0, 5.98, 6.85), M["gold"], size=0.46, font=BLACK)
K.box("side_wall_l", (0.3, 20, 10), (-11.5, 0, 5), M["wall_dark"], outline=0.03)
K.box("side_wall_r", (0.3, 20, 10), (11.5, 0, 5), M["wall_dark"], outline=0.03)

# --- ichthyosaur wall mount (the skeleton is a prop) with a plaque and a rope barrier
K.box("ichthy_board", (5.6, 0.12, 2.6), (0, 6.1, 3.9), M["wall_dark"], outline=0.03, bevel=0.05)
K.box("ichthy_plaque", (1.6, 0.08, 0.45), (0, 6.0, 2.25), M["brass"], outline=0.02)
K.text("plaque_txt", "ICHTHYOSAUR\nJurassic, 190 million years", (0, 5.94, 2.25), M["ink_text"], size=0.13)
for x in (-2.4, 2.4):
    K.cyl("rope_post", 0.08, 1.0, (x, 4.4, 0.5), M["brass"], verts=10, outline=0.02)
    K.blob("rope_knob", 0.12, (x, 4.4, 1.05), M["brass"], subdiv=1, outline=0.02)
K.cyl("rope", 0.04, 4.8, (0, 4.4, 0.85), M["rope"], rot=(0, 90, 0), verts=8, outline=0.01)

# --- reception desk (left)
desk = [K.box("reception", (3.0, 1.0, 1.2), (-6.4, 2.0, 0.6), M["wood"], bevel=0.04),
        K.box("reception_top", (3.2, 1.2, 0.1), (-6.4, 2.0, 1.25), M["wood_top"], bevel=0.02)]
K.box("bell_base", (0.25, 0.25, 0.05), (-5.5, 1.8, 1.32), M["brass"], outline=0.01)
K.blob("bell", 0.13, (-5.5, 1.8, 1.42), M["brass"], scale=(1, 1, 0.7), subdiv=2, outline=0.015)
K.box("reception_sign", (1.4, 0.06, 0.4), (-6.4, 1.38, 0.8), M["banner"], outline=0.02)
K.text("reception_txt", "WELCOME", (-6.4, 1.34, 0.8), M["sign_text"], size=0.22, font=BLACK)
hot["Reception"] = desk

# --- gift shop shelves against the back wall, left
shop = [K.box("shop_shelves", (2.6, 0.6, 2.8), (-7.6, 5.6, 1.4), M["shelf"], bevel=0.03)]
for z in (0.6, 1.4, 2.2):
    K.box("shelf_board", (2.5, 0.65, 0.06), (-7.6, 5.5, z), M["wood_top"], outline=0.01)
for k, x in enumerate((-8.5, -8.0, -7.5, -6.9)):
    K.cyl("mug", 0.16, 0.3, (x, 5.4, 1.6), M["mug_r"] if k % 2 else M["mug_b"], verts=14, outline=0.015)
for k, x in enumerate((-8.4, -7.8, -7.2)):
    K.blob("shop_rock", 0.2, (x, 5.4, 0.8), M["rock_grey"] if k != 1 else M["amethyst"], jitter=0.2, seed=k,
           subdiv=1, outline=0.015)
K.cyl("pencil_pot", 0.18, 0.35, (-6.75, 5.4, 2.42), M["mug_b"], verts=14, outline=0.015)
for k in range(4):
    K.cyl("pencil", 0.025, 0.5, (-6.8 + k * 0.035, 5.4, 2.65), M["pencil"], rot=(0, -8 + k * 6, 0), verts=6,
          outline=0.008)
K.box("shop_sign", (1.6, 0.06, 0.4), (-7.6, 5.5, 3.1), M["sign"], outline=0.02)
K.text("shop_txt", "GIFT SHOP", (-7.6, 5.45, 3.1), M["sign_text"], size=0.22, font=BLACK)
hot["GiftShop"] = shop

# --- Mohs display plinth (the case on top is a prop)
K.box("mohs_plinth", (1.8, 1.0, 1.0), (-2.2, 2.2, 0.5), M["stone"], bevel=0.04)

# --- giant amethyst geode on a low plinth
K.box("geode_plinth", (2.0, 1.4, 0.5), (2.6, 4.0, 0.25), M["stone"], bevel=0.04)
geode = [K.blob("geode_shell", 0.95, (2.6, 4.1, 1.4), M["rock_grey"], scale=(1, 0.8, 1.15), jitter=0.12, seed=4,
                subdiv=2)]
geode.append(K.disc("geode_face", 0.78, (2.6, 3.32, 1.4), M["amethyst"], scale=(1, 1, 1), verts=24, jitter=0.08,
                    seed=2))
geode[-1].rotation_euler = (1.5708, 0, 0)
for k, (dx, dz) in enumerate([(-0.3, 0.2), (0.25, 0.35), (0.0, -0.25), (0.35, -0.1), (-0.35, -0.3), (0.05, 0.5)]):
    geode.append(K.cyl("geode_xtal", 0.13, 0.35, (2.6 + dx, 3.25, 1.4 + dz), M["amethyst_lt"], r2=0.0,
                       rot=(90, 0, 0), verts=6, outline=0.01))
hot["Geode"] = geode

# --- meteorite on a pedestal under a glass dome frame
met = [K.cyl("met_pedestal", 0.5, 1.1, (5.6, 3.4, 0.55), M["stone"], verts=20)]
met.append(K.blob("meteorite", 0.42, (5.6, 3.4, 1.45), M["meteor"], jitter=0.25, seed=9, subdiv=2, outline=0.03))
for dx in (-0.55, 0.55):
    met.append(K.box("met_glass", (0.04, 0.04, 1.1), (5.6 + dx, 3.0, 1.65), M["glass"], outline=0.01))
met.append(K.box("met_glass_top", (1.14, 0.04, 0.04), (5.6, 3.0, 2.2), M["glass"], outline=0.01))
hot["Meteorite"] = met

# --- staff-only lab door, back right (the shutter prop sits over it)
K.box("door_frame", (2.0, 0.3, 3.3), (7.6, 6.05, 1.65), M["trim"], outline=0.03)
door = K.box("lab_door", (1.6, 0.2, 3.0), (7.6, 5.95, 1.5), M["door"], outline=0.02)
K.box("door_sign", (1.4, 0.06, 0.45), (7.6, 5.8, 3.65), M["white"], outline=0.02)
K.text("door_txt", "STAFF ONLY: LAB", (7.6, 5.76, 3.65), M["sign"], size=0.17, font=BLACK)
hot["LabDoor"] = [door]

# --- café counter, front right
cafe = [K.box("cafe_counter", (2.4, 1.0, 1.15), (8.4, 1.4, 0.58), M["white"], bevel=0.04),
        K.box("cafe_top", (2.6, 1.2, 0.1), (8.4, 1.4, 1.2), M["wood_top"], bevel=0.02)]
cafe.append(K.box("coffee_machine", (0.6, 0.5, 0.7), (9.1, 1.6, 1.6), M["coffee"], bevel=0.04))
K.cyl("fruit_bowl", 0.35, 0.18, (7.9, 1.3, 1.33), M["white"], r2=0.22, verts=20, outline=0.015)
for k, (dx, m) in enumerate([(-0.12, "apple"), (0.12, "apple"), (0.0, "apple")]):
    K.blob("fruit", 0.12, (7.9 + dx, 1.3 + 0.05 * k, 1.48 + 0.06 * (k == 2)), M[m], subdiv=2, outline=0.012)
K.cyl("banana", 0.06, 0.45, (8.15, 1.25, 1.5), M["banana"], rot=(0, 70, 20), verts=8, outline=0.012)
K.box("cafe_sign", (1.6, 0.06, 0.45), (8.4, 1.95, 2.55), M["sign"], outline=0.02)
K.cyl("cafe_sign_pole", 0.03, 0.8, (8.4, 1.95, 2.0), M["brass"], verts=6, outline=0.01)
K.text("cafe_txt", "CAFÉ", (8.4, 1.9, 2.55), M["sign_text"], size=0.28, font=BLACK)
hot["Cafe"] = cafe

# --- big plant pot, front left
pot = [K.cyl("plant_pot", 0.6, 0.9, (-8.2, -0.6, 0.45), M["pot"], r2=0.45, verts=20)]
pot.append(K.disc("soil", 0.56, (-8.2, -0.6, 0.91), M["soil"], verts=20))
for k in range(7):
    import math
    a = k * 2 * math.pi / 7
    pot.append(K.blob("leaf", 0.35, (-8.2 + 0.4 * math.cos(a), -0.6 + 0.2 * math.sin(a), 1.6 + 0.25 * (k % 3)),
                      M["leaf"], scale=(0.5, 0.25, 1.2), subdiv=2, outline=0.015))
hot["PlantPot"] = pot

# --- lighting: chandeliers
for x in (-5, 0, 5):
    K.cyl("chain", 0.02, 1.6, (x, 3.0, 8.6), M["brass"], verts=6, outline=0)
    K.blob("chandelier", 0.35, (x, 3.0, 7.7), M["lamp"], scale=(1.4, 1.4, 0.6), subdiv=2, outline=0.02)
    K.point((x, 3.0, 7.0), 450, (1, 0.92, 0.75), radius=0.6)
K.point((0, -4, 4), 300, (1, 0.97, 0.9), radius=1.0)

WALK = {"Reception": (-5.0, 0.3), "GiftShop": (-6.4, 0.6), "Geode": (2.6, 0.5), "Meteorite": (5.0, 0.4),
        "LabDoor": (7.2, 0.6), "Cafe": (7.2, 0.0), "PlantPot": (-7.0, -1.0)}
door_box = K.bbox_px(door)
data = {
    "hotspots": {n: K.bbox_px(*objs) for n, objs in hot.items()},
    "walk_points": {n: [round(v) for v in K.to_px((x, y, 0))] for n, (x, y) in WALK.items()},
    "floor": [[round(v) for v in K.to_px(p)] for p in [(-9, 0.8, 0), (9, 0.8, 0), (9, -3.2, 0), (-9, -3.2, 0)]],
    "spots": {
        "beth": [round(v) for v in K.to_px((-0.8, -1.4, 0))],
        "bertie": [round(v) for v in K.to_px((-2.2, -0.8, 0))],
        "curator": [round(v) for v in K.to_px((-4.4, 1.2, 0))],
        "ichthyosaur": [round(v) for v in K.to_px((0, 6.0, 2.75))],
        "mohscase": [round(v) for v in K.to_px((-2.2, 2.2, 1.0))],
        "shutter": [round(v) for v in K.to_px((7.6, 5.95, 0.0))],
        "crystalmilky": [round(v) for v in K.to_px((1.2, 4.0, 0.0))],
        "crystalpurple": [round(v) for v in K.to_px((-6.75, 5.3, 2.62))],
        "crystalclear": [round(v) for v in K.to_px((-8.05, -0.75, 0.93))],
    },
    "door_px": door_box,
    "figure_px": round(K.to_px((0, -1.4, 0))[1] - K.to_px((0, -1.4, 1.7))[1]),
}
K.render("grand_hall", data)
print(data)
