"""Inside Grumbold's ice cave, under the glacier.

    /Applications/Blender.app/Contents/MacOS/Blender -b -P tools/blender/ice_cave.py

Blue glacier ice banded with black volcanic ash (each band an eruption), icicles, a steaming
fumarole (Iceland: fire under the ice), the bright way out (back left) and Dr Gneiss's steel
door, glowing green at the edges (the door itself is a prop). The diary page frozen in the
ash wall is a prop too. Writes art/renders/ice_cave.png and .json.
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import toon_kit as K  # noqa: E402

K.reset_scene()
K.world_color(top=(0.15, 0.30, 0.45), horizon=(0.30, 0.50, 0.65))
K.camera((0, -11, 3.4), (0, 4, 2.8), lens=28)
K.sun((60, 0, 20), energy=1.6, color=(0.80, 0.92, 1.0))

M = {
    "ice": K.toon("ice", (0.55, 0.80, 0.94)),
    "ice_lt": K.toon("ice_lt", (0.78, 0.92, 0.99)),
    "ice_dk": K.toon("ice_dk", (0.32, 0.58, 0.80)),
    "ice_flat": K.flat("ice_flat", (0.62, 0.84, 0.96)),
    "floor": K.toon("floor", (0.70, 0.86, 0.95)),
    "ash": K.toon("ash", (0.15, 0.15, 0.18)),
    "ash_lt": K.toon("ash_lt", (0.35, 0.34, 0.38)),
    "rock": K.toon("rock", (0.30, 0.28, 0.30)),
    "rock_rust": K.toon("rock_rust", (0.62, 0.38, 0.22)),
    "steam": K.toon("steam", (0.95, 0.97, 1.0), shade=0.9, steps=2),
    "steel": K.toon("steel", (0.55, 0.58, 0.62)),
    "exit": K.flat("exit", (0.62, 0.80, 0.98), strength=1.25),
    "snow": K.flat("snow", (0.97, 0.98, 1.0), strength=1.2),
    "far_peak": K.flat("far_peak", (0.42, 0.48, 0.58)),
    "gravel": K.flat("gravel", (0.30, 0.29, 0.31)),
    "beam": K.flat("beam", (0.55, 1.0, 0.75), strength=1.6),
    "sulphur": K.toon("sulphur", (0.92, 0.82, 0.25)),
}
hot = {}

# --- floor and walls of ice
K.plane("floor", (40, 40), (0, 0, 0), M["floor"])
for k, (x, y, r) in enumerate([(-4, -1, 1.6), (3, 1.5, 1.3), (-1, 3, 1.0), (6, -2, 1.2)]):
    K.disc("floor_patch", r, (x, y, 0.004), M["ice_lt"], scale=(1.8, 1, 1), jitter=0.2, seed=k)
K.box("back_wall", (30, 0.3, 12), (0, 6.6, 6), M["ice"], outline=0)
K.box("side_wall_l", (0.3, 20, 12), (-11.5, 0, 6), M["ice_dk"], outline=0.03)
K.box("side_wall_r", (0.3, 20, 12), (11.5, 0, 6), M["ice_dk"], outline=0.03)
for k, x in enumerate((-10.6, 6.2, 10.0)):
    K.blob("ice_bulge", 1.6, (x, 6.3, 2.0 + 1.5 * (k % 2)), M["ice_flat"], scale=(1.2, 0.4, 1.8), jitter=0.12,
           seed=k, subdiv=2, outline=0.03)
K.box("ceiling", (30, 14, 0.4), (0, 0, 8.6), M["ice_dk"], outline=0)

# --- ash layers in the left wall: black bands of tephra, one per eruption, in a cut face of old ice
# Everything sits flush on the wall's front face (y 6.45), so nothing floats or casts a shadow.
FACE = 6.44
ash = [K.poly("ash_face", [(-6.4, FACE, 0.4), (-0.9, FACE, 0.4), (-0.7, FACE, 3.0), (-1.1, FACE, 5.4),
                           (-6.1, FACE, 5.5), (-6.6, FACE, 3.2)], M["ice_dk"])]
for k, (z, h) in enumerate([(0.9, 0.12), (1.5, 0.22), (2.3, 0.08), (2.8, 0.3), (3.6, 0.1), (4.2, 0.18),
                            (4.9, 0.08)]):
    tilt = 0.12 * (k % 3 - 1)
    ash.append(K.poly("ash_band", [(-6.4, FACE - 0.01, z - h / 2 - tilt), (-0.9, FACE - 0.01, z - h / 2 + tilt),
                                   (-0.9, FACE - 0.01, z + h / 2 + tilt), (-6.4, FACE - 0.01, z + h / 2 - tilt)],
                      M["ash"] if k % 2 else M["ash_lt"]))
hot["AshLayers"] = ash

# --- the way out, back left: a short ice tunnel with daylight, gravel and a far peak at the end
ex = []
for k, (r, mat) in enumerate([(1.55, "ice_dk"), (1.3, "ice"), (1.08, "ice_lt")]):
    ex.append(K.disc("tunnel", r, (-7.8, FACE - 0.01 * (k + 1), 1.35), M[mat], scale=(1, 1, 1.15), verts=32,
                     jitter=0.05, seed=k))
    ex[-1].rotation_euler = (math.radians(90), 0, 0)
ex.append(K.disc("exit", 0.86, (-7.8, FACE - 0.04, 1.3), M["exit"], scale=(1, 1, 1.15), verts=32))
ex[-1].rotation_euler = (math.radians(90), 0, 0)
ex.append(K.poly("exit_peak", [(-8.35, FACE - 0.05, 0.75), (-7.85, FACE - 0.05, 1.75), (-7.2, FACE - 0.05, 0.75)],
                 M["far_peak"]))
ex.append(K.poly("exit_snow", [(-8.02, FACE - 0.06, 1.42), (-7.85, FACE - 0.06, 1.75), (-7.63, FACE - 0.06, 1.42)],
                 M["snow"]))
ex.append(K.poly("exit_gravel", [(-8.55, FACE - 0.07, 0.35), (-7.05, FACE - 0.07, 0.35), (-7.1, FACE - 0.07, 0.8),
                                 (-8.5, FACE - 0.07, 0.8)], M["gravel"]))
hot["CaveExit"] = ex

# --- Gneiss's steel door, back right of centre: frame and glow here, the door is a prop
K.box("door_frame", (2.4, 0.3, 3.5), (2.0, 6.4, 1.75), M["rock"], outline=0.03, bevel=0.05)
K.box("door_glow", (2.1, 0.1, 3.2), (2.0, 6.25, 1.6), M["beam"], outline=0)
door = K.box("door_ref", (1.8, 0.05, 3.0), (2.0, 6.2, 1.5), M["steel"], outline=0)
door_box = K.bbox_px(door)
door.hide_render = True
K.box("pipe", (0.2, 0.2, 4.6), (3.6, 6.35, 4.6), M["steel"], outline=0.02)
K.box("pipe2", (2.6, 0.2, 0.2), (2.4, 6.35, 6.8), M["steel"], outline=0.02)

# --- fumarole, front right: a ring of rusty rocks, sulphur crust and steam
fum = []
for k in range(8):
    a = k * 2 * math.pi / 8
    fum.append(K.blob("fum_rock", 0.35, (5.6 + 0.8 * math.cos(a), 1.6 + 0.45 * math.sin(a), 0.2),
                      M["rock_rust"] if k % 2 else M["rock"], jitter=0.25, seed=k, subdiv=1, outline=0.02))
fum.append(K.disc("sulphur", 0.6, (5.6, 1.6, 0.06), M["sulphur"], scale=(1, 0.6, 1), jitter=0.2, seed=3))
for k in range(5):
    fum.append(K.blob("steam", 0.45 + 0.15 * k, (5.6 + 0.2 * math.sin(k * 2), 1.6, 0.8 + 0.75 * k), M["steam"],
                      jitter=0.15, seed=k, subdiv=2, outline=0.02))
hot["Fumarole"] = fum

# --- icicles hanging from the ceiling at the front of the back wall
ici = []
for k in range(16):
    x = -8 + k * 1.05
    h = 0.8 + 0.6 * ((k * 7) % 5) / 4
    ici.append(K.cyl("icicle", 0.14, h, (x, 5.6, 7.2 - h / 2), M["ice_lt"], r2=0.0, rot=(180, 0, 0), verts=6,
                     outline=0.015))
hot["Icicles"] = ici

K.point((2.0, 4.5, 1.5), 150, (0.55, 1.0, 0.75), radius=0.6)
K.point((5.6, 1.6, 2.0), 150, (1.0, 0.85, 0.6), radius=0.5)
K.point((0, -4, 4), 280, (0.9, 0.96, 1.0), radius=1.0)

WALK = {"CaveExit": (-6.6, 1.2), "AshLayers": (-3.6, 2.6), "Fumarole": (4.2, 0.8), "Icicles": (0.0, 2.0)}
data = {
    "hotspots": {n: K.bbox_px(*objs) for n, objs in hot.items()},
    "walk_points": {n: [round(v) for v in K.to_px((x, y, 0))] for n, (x, y) in WALK.items()},
    "floor": [[round(v) for v in K.to_px(p)] for p in [(-7, 3.4, 0), (6.5, 3.4, 0), (7, -2.4, 0), (-7, -2.4, 0)]],
    "spots": {
        "beth": [round(v) for v in K.to_px((-5.4, 1.0, 0))],
        "bertie": [round(v) for v in K.to_px((-6.6, 1.4, 0))],
        "frozenpage": [round(v) for v in K.to_px((-2.8, 6.4, 1.7))],
        "steeldoor": [round(v) for v in K.to_px((2.0, 6.2, 0.0))],
    },
    "door_px": door_box,
    "figure_px": round(K.to_px((0, -1.4, 0))[1] - K.to_px((0, -1.4, 1.7))[1]),
}
K.render("ice_cave", data)
print(data)
