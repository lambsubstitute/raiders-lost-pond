"""The control room inside Dr Gneiss's walking mountain.

    /Applications/Blender.app/Contents/MacOS/Blender -b -P tools/blender/lair.py

Rough basalt walls, a cluster of hexagonal basalt columns (left), the round hatch back to the
ice cave, Gneiss's map screen (a dotted line from Iceland to Beth's pond), a round window on
the sea, the neutrino cannon's barrel coming down through the ceiling, the control console
(the lock panel and lever are props on it) and Gneiss's desk. Writes art/renders/lair.png
and .json.
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import toon_kit as K  # noqa: E402

BLACK = "/System/Library/Fonts/Supplemental/Arial Black.ttf"

K.reset_scene()
K.world_color(top=(0.18, 0.16, 0.20), horizon=(0.28, 0.24, 0.28))
K.camera((0, -11, 3.4), (0, 4, 2.8), lens=28)
K.sun((55, 0, 25), energy=1.8, color=(1.0, 0.9, 0.85))

M = {
    "rock": K.toon("rock", (0.30, 0.27, 0.30)),
    "rock_lt": K.toon("rock_lt", (0.42, 0.38, 0.40)),
    "floor": K.toon("floor", (0.36, 0.33, 0.34)),
    "flag": K.toon("flag", (0.45, 0.41, 0.42)),
    "basalt": K.toon("basalt", (0.22, 0.22, 0.25)),
    "steel": K.toon("steel", (0.55, 0.58, 0.62)),
    "steel_dk": K.toon("steel_dk", (0.30, 0.32, 0.36)),
    "screen": K.flat("screen", (0.05, 0.22, 0.12)),
    "screen_land": K.flat("screen_land", (0.25, 0.85, 0.45)),
    "screen_dot": K.flat("screen_dot", (0.95, 0.95, 0.40)),
    "screen_x": K.flat("screen_x", (1.0, 0.25, 0.25)),
    "sky": K.flat("sky", (0.55, 0.75, 0.95)),
    "sea": K.flat("sea", (0.18, 0.40, 0.65)),
    "cloud": K.flat("cloud", (0.95, 0.97, 1.0)),
    "beam": K.flat("beam", (0.55, 1.0, 0.75), strength=1.6),
    "wood": K.toon("wood", (0.40, 0.22, 0.16)),
    "wood_top": K.toon("wood_top", (0.52, 0.30, 0.20)),
    "red": K.toon("red", (0.80, 0.18, 0.16)),
    "orange": K.toon("orange", (0.95, 0.55, 0.15)),
    "white": K.toon("white", (0.95, 0.94, 0.90)),
    "lava": K.flat("lava", (1.0, 0.45, 0.10), strength=1.4),
    "glow": K.flat("glow", (0.45, 0.24, 0.20)),
    "sea_lt": K.flat("sea_lt", (0.40, 0.62, 0.85)),
    "island": K.flat("island", (0.25, 0.30, 0.28)),
    "sign_text": K.flat("sign_text", (1.0, 0.97, 0.88)),
    "ink_text": K.flat("ink_text", (0.15, 0.12, 0.12)),
}
hot = {}

# --- floor, walls, ceiling
K.plane("floor", (40, 40), (0, 0, 0), M["floor"])
for i in range(-8, 9):
    for j in range(-4, 6):
        if (i * 3 + j) % 4 == 0:
            K.disc("flag", 0.55, (i * 1.3 + 0.3 * (j % 2), j * 1.2, 0.004), M["flag"], scale=(1.3, 0.8, 1), verts=7,
                   jitter=0.15, seed=i * 10 + j)
K.box("back_wall", (30, 0.3, 12), (0, 6.6, 6), M["rock"], outline=0)
K.box("side_wall_l", (0.3, 20, 12), (-11.5, 0, 6), M["rock"], outline=0.03)
K.box("side_wall_r", (0.3, 20, 12), (11.5, 0, 6), M["rock"], outline=0.03)
for k, (x, z, r) in enumerate([(-9.5, 6.5, 1.6), (-2.5, 6.8, 1.2), (3.0, 6.4, 1.4), (9.8, 2.0, 1.5),
                               (-10.5, 1.2, 1.2), (6.5, 7.0, 1.3)]):
    K.blob("wall_lump", r, (x, 6.4, z), M["rock_lt"], scale=(1.3, 0.4, 1.0), jitter=0.25, seed=k, subdiv=1,
           outline=0.03)
K.box("ceiling", (30, 14, 0.4), (0, 0, 8.6), M["rock"], outline=0)
# lava glow seams in the back wall
# jagged cracks running down the wall face (y 6.45) in clear rock, each with a dull glow round it
for k, (x, z0, z1) in enumerate([(-5.4, 6.0, 3.3), (-0.2, 7.6, 5.6), (6.9, 5.6, 2.5)]):
    wob = [0.0, 0.06, -0.03, 0.09, 0.02, -0.05, 0.04, -0.02, 0.07, 0.0]
    n = len(wob)
    pts = [(x + wob[(i + 3 * k) % n] - 0.04 * i * (k - 1), z0 + (z1 - z0) * i / (n - 1)) for i in range(n)]
    K.blob("crack_glow", 0.5, (x - 0.18 * (k - 1), 6.47, (z0 + z1) / 2), M["glow"], scale=(0.7, 0.05, abs(z0 - z1) * 1.1),
           subdiv=2, outline=0)
    for i, ((xa, za), (xb, zb)) in enumerate(zip(pts, pts[1:])):
        w = 0.045 - 0.004 * i
        K.poly("crack", [(xa - w, 6.43, za), (xb - w, 6.43, zb), (xb + w, 6.43, zb), (xa + w, 6.43, za)], M["lava"])

# --- hexagonal basalt columns, left
cols = []
for k, (x, y, h) in enumerate([(-9.2, 4.8, 4.2), (-8.4, 5.4, 5.0), (-7.6, 4.6, 3.0), (-8.6, 3.8, 2.0),
                               (-6.9, 5.3, 4.0), (-7.8, 3.4, 1.2), (-9.6, 3.2, 2.6), (-6.4, 4.1, 1.6)]):
    cols.append(K.cyl("column", 0.48, h, (x, y, h / 2), M["basalt"], verts=6, outline=0.03))
hot["Columns"] = cols

# --- round hatch back to the ice cave, back left of centre
hatch = [K.cyl("hatch_rim", 1.25, 0.2, (-4.4, 6.35, 1.4), M["steel_dk"], rot=(90, 0, 0), verts=24, outline=0.03)]
hatch.append(K.cyl("hatch", 1.05, 0.2, (-4.4, 6.25, 1.4), M["steel"], rot=(90, 0, 0), verts=24, outline=0.02))
hatch.append(K.cyl("hatch_wheel", 0.4, 0.08, (-4.4, 6.1, 1.4), M["red"], rot=(90, 0, 0), verts=12, outline=0.015))
hot["Hatch"] = hatch

# --- the map screen: Iceland, Britain, and a dotted line to the pond
scr = [K.box("screen_frame", (4.4, 0.2, 2.6), (-0.4, 6.35, 3.9), M["steel_dk"], outline=0.03)]
scr.append(K.box("screen", (4.0, 0.1, 2.2), (-0.4, 6.22, 3.9), M["screen"], outline=0))
scr.append(K.disc("iceland", 0.45, (-1.7, 6.15, 4.5), M["screen_land"], scale=(1.4, 1, 0.8), verts=12, jitter=0.2,
                  seed=1))
scr.append(K.disc("britain", 0.4, (0.9, 6.15, 3.5), M["screen_land"], scale=(0.6, 1, 1.4), verts=12, jitter=0.25,
                  seed=2))
for o in scr[-2:]:
    o.rotation_euler = (math.radians(90), 0, 0)
for k in range(9):
    t = k / 8
    d = K.disc("dot", 0.05, (-1.2 + 2.1 * t, 6.14, 4.3 - 0.9 * t + 0.25 * math.sin(t * 3.1)), M["screen_dot"],
               verts=8)
    d.rotation_euler = (math.radians(90), 0, 0)
    scr.append(d)
K.text("screen_x", "X", (1.0, 6.13, 3.3), M["screen_x"], size=0.3, font=BLACK)
K.text("screen_title", "OPERATION: SQUASH", (-0.4, 6.13, 4.8), M["screen_dot"], size=0.18, font=BLACK)
hot["MapScreen"] = scr

# --- round window on the sea, back right
win = [K.cyl("window_rim", 1.55, 0.25, (4.6, 6.35, 3.8), M["steel_dk"], rot=(90, 0, 0), verts=28, outline=0.03)]
sky = K.disc("window_sky", 1.35, (4.6, 6.2, 3.8), M["sky"], verts=28)
sky.rotation_euler = (math.radians(90), 0, 0)
win.append(sky)
# the sea fills the bottom of the round window up to a horizon, with a far island and wave glints
R, CX, CZ, HZ, Y = 1.35, 4.6, 3.8, 3.55, 6.17
A0 = math.asin((HZ - CZ) / R)  # the horizon's angle on the rim, below the centre
arc = [(CX + R * math.cos(a), Y, CZ + R * math.sin(a))
       for a in [math.pi - A0 + (math.pi + 2 * A0) * i / 24 for i in range(25)]]
win.append(K.poly("window_sea", arc, M["sea"]))
win.append(K.poly("island", [(4.9, Y - 0.01, HZ), (5.15, Y - 0.01, HZ + 0.28), (5.35, Y - 0.01, HZ + 0.22),
                             (5.6, Y - 0.01, HZ)], M["island"]))
for k, (dx, dz, w) in enumerate([(-0.6, -0.25, 0.35), (0.2, -0.45, 0.45), (-0.2, -0.8, 0.3), (0.6, -0.15, 0.25)]):
    win.append(K.box("wave", (w, 0.02, 0.04), (CX + dx, Y - 0.02, HZ + dz), M["sea_lt"], outline=0))
for k, (dx, dz) in enumerate([(-0.5, 0.5), (0.4, 0.8), (0.7, 0.2)]):
    win.append(K.blob("cloud", 0.25, (4.6 + dx, 6.12, 3.8 + dz), M["cloud"], scale=(1.6, 0.3, 0.7), subdiv=1,
                      outline=0.01))
hot["Window"] = win

# --- the neutrino cannon's barrel, coming down through the ceiling, back right
can = [K.cyl("cannon", 0.9, 6.0, (8.6, 5.4, 6.0), M["steel"], rot=(25, 0, 0), r2=0.7, verts=20, outline=0.04)]
for z in (5.0, 6.6, 8.0):
    can.append(K.cyl("cannon_ring", 1.0, 0.25, (8.6, 5.4 - (8.6 - z) * 0.45, z - 0.3), M["steel_dk"], rot=(25, 0, 0),
                     verts=20, outline=0.02))
muzzle = K.disc("muzzle", 0.62, (8.6, 4.15, 3.25), M["beam"], verts=20)
muzzle.rotation_euler = (math.radians(25 + 90), 0, 0)
can.append(muzzle)
hot["Cannon"] = can

# --- control console, centre back (lock panel and lever props sit on it)
K.box("console", (3.0, 1.0, 1.1), (1.2, 4.4, 0.55), M["steel_dk"], bevel=0.04)
K.box("console_top", (3.2, 1.2, 0.1), (1.2, 4.4, 1.15), M["steel"], rot=(-8, 0, 0), bevel=0.02)
for k, x in enumerate((0.2, 0.5, 2.0, 2.3)):
    K.blob("button", 0.07, (x, 4.0, 1.18), M["red"] if k % 2 else M["orange"], subdiv=1, outline=0.01)

# --- Gneiss's desk, front right
desk = [K.box("desk", (2.6, 1.1, 1.1), (6.2, 1.0, 0.55), M["wood"], bevel=0.04),
        K.box("desk_top", (2.8, 1.3, 0.1), (6.2, 1.0, 1.15), M["wood_top"], bevel=0.02)]
desk.append(K.box("puffs", (0.5, 0.25, 0.65), (7.1, 1.2, 1.52), M["orange"], outline=0.015))
K.text("puffs_txt", "LAVA\nPUFFS", (7.1, 1.06, 1.55), M["ink_text"], size=0.1, font=BLACK)
desk.append(K.cyl("mug", 0.14, 0.28, (6.3, 0.8, 1.34), M["white"], verts=14, outline=0.015))
desk.append(K.box("frame", (0.45, 0.05, 0.55), (5.3, 1.4, 1.5), M["red"], rot=(-10, 0, -8), outline=0.015))
hot["Desk"] = desk

K.point((8.6, 3.0, 3.0), 200, (0.55, 1.0, 0.75), radius=0.6)
K.point((0, -4, 4), 300, (1, 0.92, 0.85), radius=1.0)
K.point((-0.4, 4.5, 4.0), 120, (0.4, 1.0, 0.6), radius=0.5)

WALK = {"Hatch": (-4.4, 3.2), "Columns": (-6.0, 2.4), "MapScreen": (-0.4, 3.4), "Window": (4.2, 3.4),
        "Cannon": (6.8, 3.4), "Desk": (4.6, 0.6)}
data = {
    "hotspots": {n: K.bbox_px(*objs) for n, objs in hot.items()},
    "walk_points": {n: [round(v) for v in K.to_px((x, y, 0))] for n, (x, y) in WALK.items()},
    "floor": [[round(v) for v in K.to_px(p)] for p in [(-7.5, 3.6, 0), (7.5, 3.6, 0), (7.5, -2.4, 0),
                                                       (-7.5, -2.4, 0)]],
    "spots": {
        "beth": [round(v) for v in K.to_px((-4.0, 2.6, 0))],
        "bertie": [round(v) for v in K.to_px((-5.2, 2.4, 0))],
        "gneiss": [round(v) for v in K.to_px((3.0, 3.0, 0))],
        "basalt": [round(v) for v in K.to_px((-6.4, 0.6, 0))],
        "sandstone": [round(v) for v in K.to_px((-2.7, 3.9, 0))],
        "gneissrock": [round(v) for v in K.to_px((5.7, 0.9, 1.2))],
        "lockpanel": [round(v) for v in K.to_px((0.7, 4.3, 1.2))],
        "lever": [round(v) for v in K.to_px((2.2, 4.3, 1.2))],
    },
    "figure_px": round(K.to_px((0, -1.4, 0))[1] - K.to_px((0, -1.4, 1.7))[1]),
}
K.render("lair", data)
print(data)
