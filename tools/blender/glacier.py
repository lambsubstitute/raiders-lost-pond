"""The snout of an Icelandic glacier, where the helicopter drops Beth and Bertie.

    /Applications/Blender.app/Contents/MacOS/Blender -b -P tools/blender/glacier.py

Black volcanic outwash gravel, braided meltwater channels running from the ice cave, an esker
(a winding gravel ridge laid down by a river under the ice), a glacial erratic, the red
helicopter, and a smoking volcano behind. Grumbold the gnome stands at the cave mouth.
Writes art/renders/glacier.png and .json.
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import toon_kit as K  # noqa: E402

K.reset_scene()
K.world_color(top=(0.45, 0.58, 0.75), horizon=(0.82, 0.86, 0.90))
K.camera((0, -11, 3.4), (0, 4, 2.8), lens=28)
K.sun((48, 0, -30), energy=2.8, color=(1.0, 0.97, 0.92))

M = {
    "gravel": K.toon("gravel", (0.26, 0.25, 0.27)),
    "gravel_lt": K.toon("gravel_lt", (0.38, 0.37, 0.39)),
    "ice": K.toon("ice", (0.86, 0.94, 0.98)),
    "ice_blue": K.toon("ice_blue", (0.55, 0.78, 0.92)),
    "ice_dirty": K.toon("ice_dirty", (0.55, 0.58, 0.62)),
    "cave": K.flat("cave", (0.10, 0.28, 0.45)),
    "cave_deep": K.flat("cave_deep", (0.05, 0.14, 0.25)),
    "water": K.flat("water", (0.50, 0.72, 0.85)),
    "water_hi": K.flat("water_hi", (0.80, 0.92, 0.98)),
    "rock": K.toon("rock", (0.45, 0.44, 0.46)),
    "moss": K.toon("moss", (0.55, 0.65, 0.35)),
    "mountain": K.toon("mountain", (0.36, 0.38, 0.44)),
    "snow": K.toon("snow", (0.95, 0.97, 1.0)),
    "volcano": K.toon("volcano", (0.30, 0.26, 0.26)),
    "smoke": K.toon("smoke", (0.75, 0.74, 0.76), shade=0.85, steps=2),
    "heli": K.toon("heli", (0.85, 0.18, 0.15)),
    "heli_white": K.toon("heli_white", (0.95, 0.95, 0.95)),
    "glass": K.flat("glass", (0.60, 0.80, 0.92)),
    "dark": K.toon("dark", (0.15, 0.15, 0.17)),
    "beam": K.flat("beam", (0.55, 1.0, 0.75), strength=1.4),
}
hot = {}

# --- ground: black outwash gravel with lighter patches
K.plane("ground", (120, 120), (0, 30, 0), M["gravel"])
for k, (x, y, r) in enumerate([(-5, -2, 1.4), (2, -1.5, 1.0), (-1, 2.5, 1.2), (6, 1, 0.9), (-8, 3, 1.5)]):
    K.disc("patch", r, (x, y, 0.004), M["gravel_lt"], scale=(1.6, 1, 1), jitter=0.2, seed=k)

# --- mountains and the volcano far behind
for k, (x, y, r, h) in enumerate([(-30, 75, 12, 19), (-8, 85, 15, 25), (12, 78, 11, 20), (32, 82, 14, 23),
                                  (48, 70, 11, 16)]):
    K.cyl("mountain", r, h, (x, y, h / 2), M["mountain"], r2=r * 0.06, verts=6 + k % 2, outline=0.1)
    K.cyl("snowcap", r * 0.42, h * 0.42, (x, y - 0.3, h * 0.79), M["snow"], r2=r * 0.05, verts=6 + k % 2,
          outline=0.06)
vol = [K.cyl("volcano", 9, 9, (-14, 40, 4.5), M["volcano"], r2=2.2, verts=12, outline=0.06)]
vol.append(K.cyl("vol_snow", 3.6, 2.6, (-14, 39.6, 7.9), M["snow"], r2=2.2, verts=12, outline=0.04))
for k in range(5):
    vol.append(K.blob("smoke", 1.4 + 0.5 * k, (-14 + 1.2 * k, 40, 10.5 + 2.2 * k), M["smoke"], jitter=0.2,
                      seed=k, subdiv=2, outline=0.04))
hot["Volcano"] = vol

# --- the glacier snout across the back, with the ice cave
# a steep front face, a long slope rising behind it, and broken seracs along the top edge
K.box("glacier_face", (34, 6, 4.4), (0, 10.0, 2.2), M["ice"], outline=0.05)
K.box("glacier_slope", (34, 24, 2.0), (0, 22.0, 5.2), M["ice"], rot=(10, 0, 0), outline=0.05)
for k in range(14):
    x = -15 + k * 2.3
    K.blob("serac", 1.3, (x, 7.6 + 0.3 * (k % 3), 4.3 + 0.3 * (k % 2)), M["ice"] if k % 3 else M["ice_blue"],
           scale=(1.0, 0.8, 0.7), jitter=0.3, seed=k, subdiv=1, outline=0.04)
# blue bands of old compressed snow across the face, and deep crevasses splitting it
for k, (z, h) in enumerate([(0.9, 0.22), (1.9, 0.12), (2.7, 0.3), (3.6, 0.14)]):
    K.box("ice_band", (34, 0.04, h), (0, 6.985, z), M["ice_blue"], rot=(0, 0.8 * (k % 2) - 0.4, 0), outline=0)
for k, (x, w, h) in enumerate([(-11, 0.5, 3.6), (-7.2, 0.35, 2.6), (-3.4, 0.6, 4.0), (0.4, 0.3, 2.2),
                               (7.2, 0.55, 3.8), (11.0, 0.4, 3.0)]):
    top, lean = 4.4, 0.25 * (k % 3 - 1)
    K.poly("crevasse", [(x - w, 6.95, top), (x + w, 6.95, top), (x + lean, 6.95, top - h)], M["ice_blue"])
    K.poly("crevasse_deep", [(x - w * 0.45, 6.94, top), (x + w * 0.45, 6.94, top),
                             (x + lean * 0.8, 6.94, top - h * 0.8)], M["cave_deep"])
K.blob("dirty_ice", 1.0, (0, 6.9, 0.2), M["ice_dirty"], scale=(17, 0.8, 0.4), subdiv=2, outline=0.03)
cave = [K.disc("cave_mouth", 1.7, (3.0, 6.93, 1.2), M["cave"], scale=(1, 1, 1.15), verts=32)]
cave[-1].rotation_euler = (math.radians(90), 0, 0)
cave.append(K.disc("cave_deep", 1.1, (3.0, 6.91, 1.0), M["cave_deep"], scale=(1, 1, 1.2), verts=32))
cave[-1].rotation_euler = (math.radians(90), 0, 0)
cave.append(K.disc("beam_glow", 0.35, (3.0, 6.89, 0.9), M["beam"], verts=20))
cave[-1].rotation_euler = (math.radians(90), 0, 0)
hot["CaveMouth"] = cave

# --- meltwater: braided channels from the cave towards the front right
river = []
for k, (x0, y0, x1, y1, w) in enumerate([(3.0, 6.5, 4.4, 3.5, 0.8), (4.4, 3.5, 5.0, 0.5, 1.0),
                                         (5.0, 0.5, 7.5, -3.5, 1.3), (4.4, 3.5, 6.6, 1.6, 0.6),
                                         (6.6, 1.6, 8.5, -1.0, 0.7)]):
    length = math.hypot(x1 - x0, y1 - y0)
    ang = math.degrees(math.atan2(y1 - y0, x1 - x0))
    river.append(K.plane("river", (length + w, w), ((x0 + x1) / 2, (y0 + y1) / 2, 0.01 + 0.002 * k), M["water"],
                         rot=(0, 0, ang)))
    K.plane("river_hi", (length * 0.6, w * 0.18), ((x0 + x1) / 2, (y0 + y1) / 2, 0.02 + 0.002 * k),
            M["water_hi"], rot=(0, 0, ang))
hot["River"] = river

# --- the esker: a long winding gravel ridge, back left
esker = []
for k in range(12):
    t = k / 11
    x = -9.5 + 7.0 * t
    y = 6.0 - 2.4 * t + 0.8 * math.sin(t * 6)
    esker.append(K.blob("esker", 0.9, (x, y, 0.2), M["gravel_lt"], scale=(1.0, 0.8, 0.85), jitter=0.12, seed=k,
                        subdiv=2, outline=0.03))
hot["Esker"] = esker

# --- a glacial erratic with moss on top
err = [K.blob("erratic", 0.75, (-1.6, 4.0, 0.6), M["rock"], scale=(1.3, 1.0, 0.9), jitter=0.2, seed=5, subdiv=2)]
err.append(K.blob("moss", 0.4, (-1.5, 4.0, 1.25), M["moss"], scale=(1.4, 1.0, 0.35), jitter=0.2, seed=2, subdiv=2,
                  outline=0.015))
hot["Erratic"] = err

# --- the helicopter, front left
heli = [K.blob("heli_body", 1.0, (-6.6, 1.6, 1.1), M["heli"], scale=(1.5, 0.9, 0.85), subdiv=3)]
heli.append(K.blob("heli_glass", 0.62, (-5.4, 1.4, 1.3), M["glass"], scale=(0.8, 0.9, 0.85), subdiv=3,
                   outline=0.02))
heli.append(K.box("heli_stripe", (2.6, 1.86, 0.18), (-6.7, 1.6, 0.9), M["heli_white"], outline=0.02))
heli.append(K.cyl("heli_tail", 0.18, 3.2, (-9.1, 1.6, 1.45), M["heli"], rot=(0, 85, 0), r2=0.1, verts=12,
                  outline=0.02))
heli.append(K.box("heli_fin", (0.5, 0.08, 0.8), (-10.6, 1.6, 1.8), M["heli"], outline=0.02))
heli.append(K.cyl("heli_mast", 0.08, 0.5, (-6.6, 1.6, 2.1), M["dark"], verts=8, outline=0.01))
for a in (10, 100):
    heli.append(K.box("rotor", (5.2, 0.18, 0.05), (-6.6, 1.6, 2.36), M["dark"], rot=(0, 0, a), outline=0.01))
for dy in (-0.6, 0.6):
    heli.append(K.box("skid", (2.6, 0.08, 0.08), (-6.6, 1.6 + dy, 0.08), M["dark"], outline=0.01))
    for dx in (-0.6, 0.6):
        K.box("strut", (0.06, 0.06, 0.35), (-6.6 + dx, 1.6 + dy, 0.25), M["dark"], outline=0.0)
hot["Helicopter"] = heli

# --- scattered stones
for k, (x, y, r) in enumerate([(-3.5, -1.8, 0.18), (1.5, -2.6, 0.22), (6.8, 3.2, 0.3), (-0.5, 1.2, 0.15),
                               (2.4, 2.8, 0.2)]):
    K.blob("stone", r, (x, y, r * 0.5), M["rock"], jitter=0.25, seed=k, subdiv=1, outline=0.015)

K.point((0, -4, 4), 250, (1, 0.97, 0.92), radius=1.0)

WALK = {"CaveMouth": (2.6, 3.4), "Esker": (-4.5, 2.8), "Erratic": (-1.2, 2.8), "River": (3.6, 0.2),
        "Helicopter": (-4.4, 0.0), "Volcano": (-2.5, 2.4)}
data = {
    "hotspots": {n: K.bbox_px(*objs) for n, objs in hot.items()},
    "walk_points": {n: [round(v) for v in K.to_px((x, y, 0))] for n, (x, y) in WALK.items()},
    "floor": [[round(v) for v in K.to_px(p)] for p in [(-7.5, 3.8, 0), (7.5, 3.8, 0), (7.5, -2.4, 0),
                                                       (-7.5, -2.4, 0)]],
    "spots": {
        "beth": [round(v) for v in K.to_px((-3.6, 0.2, 0))],
        "bertie": [round(v) for v in K.to_px((-4.8, 0.7, 0))],
        "grumbold": [round(v) for v in K.to_px((1.7, 4.4, 0))],
        "grumbold_aside": [round(v) for v in K.to_px((0.4, 4.6, 0))],
    },
    "figure_px": round(K.to_px((0, -1.4, 0))[1] - K.to_px((0, -1.4, 1.7))[1]),
}
K.render("glacier", data)
print(data)
