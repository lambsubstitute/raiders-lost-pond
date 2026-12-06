"""Beth's kettle pond on a sunny morning: the tutorial room.

    /Applications/Blender.app/Contents/MacOS/Blender -b -P tools/blender/kettle_pond.py

A kettle hole: a pond left where a block of buried glacier ice melted at the end of the Ice
Age. Around it: reeds, a big glacial erratic (a boulder the ice carried here), Beth's coring
rig on a little pontoon, the reserve sign, and drumlins (smooth ice-shaped hills) behind.

Writes art/renders/kettle_pond.png and kettle_pond.json (hotspot rects, walk points, floor,
prop spots, figure height; all in 1280x720 game pixels).
"""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
import toon_kit as K  # noqa: E402

rng = random.Random(3)
K.reset_scene()
K.world_color(top=(0.30, 0.58, 0.92), horizon=(0.78, 0.90, 0.98))
K.camera((0, -16, 6.8), (0, 4, 0.0), lens=30)
K.sun((52, 0, 35), energy=3.0)

M = {
    "grass": K.toon("grass", (0.42, 0.70, 0.30)),
    "grass_far": K.toon("grass_far", (0.36, 0.62, 0.32)),
    "hill1": K.toon("hill1", (0.40, 0.64, 0.36)),
    "hill2": K.toon("hill2", (0.33, 0.55, 0.38)),
    "path": K.toon("path", (0.80, 0.70, 0.50)),
    "mud": K.toon("mud", (0.45, 0.33, 0.22)),
    "water": K.flat("water", (0.24, 0.52, 0.76)),
    "water_hi": K.flat("water_hi", (0.48, 0.74, 0.92)),
    "reed": K.toon("reed", (0.30, 0.55, 0.22)),
    "reed2": K.toon("reed2", (0.46, 0.66, 0.26)),
    "cattail": K.toon("cattail", (0.42, 0.25, 0.14)),
    "rock": K.toon("rock", (0.62, 0.60, 0.62)),
    "lichen": K.toon("lichen", (0.78, 0.80, 0.40)),
    "wood": K.toon("wood", (0.55, 0.36, 0.20)),
    "wood_dark": K.toon("wood_dark", (0.38, 0.24, 0.14)),
    "metal": K.toon("metal", (0.70, 0.74, 0.78)),
    "orange": K.toon("orange", (0.95, 0.50, 0.15)),
    "sign": K.toon("sign", (0.20, 0.42, 0.25)),
    "sign_text": K.flat("sign_text", (0.98, 0.95, 0.85)),
    "trunk": K.toon("trunk", (0.45, 0.30, 0.18)),
    "leaf": K.toon("leaf", (0.27, 0.52, 0.25)),
    "leaf2": K.toon("leaf2", (0.36, 0.60, 0.26)),
    "cloud": K.toon("cloud", (0.97, 0.97, 1.0), shade=0.86, steps=2),
    "flower_y": K.flat("flower_y", (1.0, 0.86, 0.25)),
    "flower_w": K.flat("flower_w", (1.0, 1.0, 1.0)),
    "flower_p": K.flat("flower_p", (0.85, 0.50, 0.85)),
}
hot = {}

# ---------------------------------------------------------------- ground ----
K.plane("ground", (120, 120), (0, 30, 0), M["grass"])
K.box("path", (26, 2.6, 0.02), (0, -3.6, 0.01), M["path"], outline=0)

# ---------------------------------------------------------------- drumlins ----
for i, (x, y, r, sx, mat) in enumerate([(-24, 42, 9, 2.4, "hill2"), (6, 48, 11, 2.6, "hill1"),
                                        (30, 40, 8, 2.2, "hill2"), (-6, 36, 7, 2.8, "hill1")]):
    K.blob(f"drumlin{i}", r, (x, y, -r * 0.25), M[mat], scale=(sx, 1, 0.55), outline=0.12)

# ------------------------------------------------------------------ trees ----
def tree(x, y, s=1.0):
    K.cyl("trunk", 0.25 * s, 2.4 * s, (x, y, 1.2 * s), M["trunk"], verts=10)
    for j in range(3):
        K.blob("leaves", 1.3 * s, (x + rng.uniform(-0.8, 0.8) * s, y + rng.uniform(-0.3, 0.3),
                                   (2.8 + j * 0.7) * s), M["leaf" if j % 2 else "leaf2"],
               scale=(1.1, 1, 0.9), jitter=0.12, seed=j + int(x * 10), subdiv=2, outline=0.05)


for x, y, s in [(-17, 16, 1.3), (-13, 21, 1.0), (14, 18, 1.2), (19, 14, 1.4), (-21, 12, 1.1), (10, 24, 0.9)]:
    tree(x, y, s)

# ----------------------------------------------------------------- clouds ----
for cx, cz, n in [(-16, 15, 4), (2, 17, 5), (19, 14, 3)]:
    for j in range(n):
        K.blob("cloud", 1.8 + rng.uniform(0, 0.8), (cx + j * 1.9 - n, 60, cz + rng.uniform(-0.5, 0.6)),
               M["cloud"], scale=(1.3, 0.6, 0.8), subdiv=2, outline=0.15)

# ------------------------------------------------------------------- pond ----
PX, PY = -1.6, 4.0
K.disc("pond_rim", 4.6, (PX, PY, 0.015), M["mud"], scale=(1.55, 0.82, 1), jitter=0.06, seed=2)
pond = K.disc("pond", 4.2, (PX, PY, 0.03), M["water"], scale=(1.55, 0.82, 1), jitter=0.06, seed=2)
K.disc("pond_hi", 1.4, (PX + 1.5, PY + 0.8, 0.04), M["water_hi"], scale=(2.2, 0.35, 1))
K.disc("pond_hi2", 0.8, (PX - 2.6, PY - 0.6, 0.04), M["water_hi"], scale=(2.0, 0.3, 1))
hot["Pond"] = [pond]

# ------------------------------------------------------------------ reeds ----
reeds = []
for i in range(46):
    x = -8.6 + rng.uniform(-1.6, 1.8)
    y = 1.6 + rng.uniform(-1.2, 2.2)
    h = rng.uniform(1.2, 2.4)
    tilt = (rng.uniform(-8, 8), rng.uniform(-8, 8), 0)
    reeds.append(K.cyl("reed", 0.06, h, (x, y, h / 2), M["reed" if i % 3 else "reed2"], rot=tilt,
                       verts=6, r2=0.01, outline=0.012))
    if i % 4 == 0:
        reeds.append(K.cyl("cattail", 0.09, 0.4, (x, y, h * 0.85), M["cattail"], rot=tilt, verts=8,
                           outline=0.012))
hot["Reeds"] = reeds

# ---------------------------------------------------------------- erratic ----
erratic = K.blob("erratic", 1.9, (7.0, 4.2, 1.15), M["rock"], scale=(1.35, 1.0, 0.9), jitter=0.16, seed=5,
                 subdiv=2, smooth=False, outline=0.05)
K.blob("lichen", 0.45, (6.2, 3.0, 1.9), M["lichen"], scale=(1, 0.5, 0.5), subdiv=1, outline=0.02)
K.blob("lichen2", 0.3, (7.9, 3.1, 1.2), M["lichen"], scale=(1, 0.5, 0.6), subdiv=1, outline=0.02)
hot["Erratic"] = [erratic]

# ------------------------------------------------------------- coring rig ----
RX, RY = 1.8, 1.3
rig = [K.box("pontoon", (2.4, 1.6, 0.18), (RX, RY, 0.12), M["wood"], bevel=0.03)]
for k in range(5):
    K.box("plank_gap", (0.03, 1.62, 0.01), (RX - 1.0 + k * 0.5, RY, 0.215), M["wood_dark"], outline=0)
top = (RX, RY + 0.1, 2.7)
for ang in (0, 120, 240):
    import math
    fx = RX + 0.9 * math.cos(math.radians(ang + 90))
    fy = RY + 0.6 * math.sin(math.radians(ang + 90))
    mid = ((fx + top[0]) / 2, (fy + top[1]) / 2, (0.2 + top[2]) / 2)
    dx, dy, dz = top[0] - fx, top[1] - fy, top[2] - 0.2
    length = (dx * dx + dy * dy + dz * dz) ** 0.5
    leg = K.cyl("leg", 0.06, length, mid, M["metal"], verts=8, outline=0.02)
    leg.rotation_mode = "QUATERNION"
    from mathutils import Vector
    leg.rotation_quaternion = Vector((dx, dy, dz)).to_track_quat("Z", "Y")
    rig.append(leg)
rig.append(K.box("winch", (0.5, 0.3, 0.3), (RX, RY + 0.1, 2.55), M["orange"], bevel=0.03))
rig.append(K.cyl("core_tube", 0.09, 2.2, (RX, RY + 0.1, 1.3), M["metal"], verts=10, outline=0.02))
hot["CoreRig"] = rig

# ------------------------------------------------------------------- sign ----
SX, SY = 8.4, 0.6
sign = [K.box("sign_post", (0.18, 0.18, 2.0), (SX, SY, 1.0), M["wood"]),
        K.box("sign_board", (2.6, 0.12, 1.3), (SX, SY - 0.12, 2.2), M["sign"], bevel=0.04)]
K.text("sign_txt", "KETTLE HOLE\nNATURE RESERVE", (SX, SY - 0.2, 2.2), M["sign_text"], size=0.34,
       font="/System/Library/Fonts/Supplemental/Arial Black.ttf")
hot["Sign"] = sign

# ---------------------------------------------------------------- flowers ----
for i in range(70):
    x, y = rng.uniform(-14, 14), rng.uniform(-6, 12)
    if abs(y + 3.6) < 1.5 or ((x - PX) / 7.2) ** 2 + ((y - PY) / 4.0) ** 2 < 1:
        continue
    K.blob("flower", 0.08, (x, y, 0.06), M[rng.choice(["flower_y", "flower_w", "flower_p"])], subdiv=1,
           outline=0)
for i in range(30):  # grass tufts
    x, y = rng.uniform(-14, 14), rng.uniform(-7, 8)
    if ((x - PX) / 7.2) ** 2 + ((y - PY) / 4.0) ** 2 < 1:
        continue
    K.cyl("tuft", 0.12, 0.35, (x, y, 0.15), M["reed2"], verts=5, r2=0.0, outline=0.01)

# ---------------------------------------------------------------- finale ----
# The same pond for the finale (tools/blender/pond_finale.py sets RLP_FINALE=1), with Dr Gneiss's
# walking mountain sitting in the field behind, its neutrino cannon aimed at the pond.
FINALE = os.environ.get("RLP_FINALE") == "1"
HILL = os.environ.get("RLP_HILL") == "1"  # the end of the finale: the mountain has sat down
WALK = {"Pond": (-1.6, -1.6), "Reeds": (-6.4, -1.8), "Erratic": (5.4, -1.6), "CoreRig": (1.8, -1.4),
        "Sign": (7.6, -1.6)}
if FINALE:
    import math as _m
    from mathutils import Vector as _V
    M["mrock"] = K.toon("mrock", (0.40, 0.36, 0.40))
    M["mrock_dk"] = K.toon("mrock_dk", (0.28, 0.25, 0.29))
    M["steel"] = K.toon("steel", (0.55, 0.58, 0.62))
    M["glow"] = K.flat("glow", (0.55, 1.0, 0.75), strength=1.6)
    MX, MY = 3.0, 24.0  # it has to fit under the top of the frame (about 6.5 m up)
if FINALE and HILL:
    # sat down for good: a low grassy hill with a few grey tors, the snow patch and the cannon lying in the grass
    hill = [K.blob("hill", 3.2, (MX, MY, 0.4), M["grass_far"], scale=(2.4, 1.3, 0.75), jitter=0.08, seed=11,
                   subdiv=3, outline=0.08)]
    for k, (dx, dz, r) in enumerate([(-1.6, 2.4, 0.8), (0.3, 2.7, 1.0), (2.2, 2.1, 0.7)]):
        hill.append(K.blob("tor", r, (MX + dx, MY - 0.6, dz), M["mrock"], scale=(1.2, 1, 0.8), jitter=0.2, seed=k,
                           subdiv=1, smooth=False, outline=0.04))
    hill.append(K.blob("snowpatch", 0.9, (MX + 0.3, MY - 0.8, 3.15), M["cloud"], scale=(1.5, 1, 0.3), subdiv=2,
                       outline=0.03))
    gun = K.cyl("cannon", 0.5, 4.0, (MX - 5.2, MY - 3.0, 0.5), M["steel"], rot=(0, 84, 25), verts=16, outline=0.04)
    hot["Mountain"] = hill + [gun]
    WALK["Mountain"] = (4.0, -1.8)
elif FINALE:
    mountain = [K.blob("mountain", 3.2, (MX, MY, 4.3), M["mrock"], scale=(1.6, 1.0, 0.8), jitter=0.12, seed=11,
                       subdiv=2, smooth=False, outline=0.08)]
    K.blob("snowcap", 1.4, (MX - 0.6, MY, 6.3), M["cloud"], scale=(1.4, 1, 0.35), subdiv=2, outline=0.05)
    for k, dx in enumerate((-2.6, 2.6)):  # two stumpy legs and big flat feet
        mountain.append(K.cyl(f"mleg{k}", 0.9, 2.4, (MX + dx, MY, 1.2), M["mrock_dk"], verts=10, outline=0.05))
        mountain.append(K.blob(f"mfoot{k}", 1.2, (MX + dx, MY - 0.8, 0.25), M["mrock_dk"],
                               scale=(1.1, 1.5, 0.35), subdiv=2, outline=0.05))
    base, tip = _V((MX - 1.8, MY - 2.4, 4.4)), _V((MX - 4.2, MY - 6.5, 3.4))  # the cannon, aimed at the pond
    d = tip - base
    gun = K.cyl("cannon", 0.55, d.length, tuple((base + tip) / 2), M["steel"], verts=16, outline=0.04)
    gun.rotation_mode = "QUATERNION"
    gun.rotation_quaternion = d.to_track_quat("Z", "Y")
    muzzle = K.cyl("muzzle", 0.7, 0.3, tuple(tip), M["glow"], verts=16, outline=0.04)
    muzzle.rotation_mode = "QUATERNION"
    muzzle.rotation_quaternion = d.to_track_quat("Z", "Y")
    hot["Mountain"] = mountain + [gun, muzzle]
    WALK["Mountain"] = (4.0, -1.8)

# ------------------------------------------------------------- projection ----
data = {
    "hotspots": {n: K.bbox_px(*objs) for n, objs in hot.items()},
    "walk_points": {n: [round(v) for v in K.to_px((x, y, 0))] for n, (x, y) in WALK.items()},
    "floor": [[round(v) for v in K.to_px(p)] for p in [(-11, -1.0, 0), (11, -1.0, 0), (11, -6.6, 0),
                                                        (-11, -6.6, 0)]],
    "spots": {
        "pebble": [round(v) for v in K.to_px((3.6, -2.6, 0))],
        "bucket": [round(v) for v in K.to_px((-6.9, 0.3, 0))],
        "beth": [round(v) for v in K.to_px((-2.5, -3.4, 0))],
        "bertie": [round(v) for v in K.to_px((-4.0, -2.4, 0))],
        "gneiss": [round(v) for v in K.to_px((7.2, -3.0, 0))],
        "coretable": [round(v) for v in K.to_px((4.4, -1.5, 0))],
        "president": [round(v) for v in K.to_px((-9.5, -3.4, 0))],
    },
    "figure_px": round(K.to_px((0, -3.4, 0))[1] - K.to_px((0, -3.4, 1.7))[1]),
}
K.render(("pond_finale_hill" if HILL else "pond_finale") if FINALE else "kettle_pond", data)
print(data)
