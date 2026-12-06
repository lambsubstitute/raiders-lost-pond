"""The museum's Back Lab, behind the staff-only door. Dr Gneiss's old desk is still here.

    /Applications/Blender.app/Contents/MacOS/Blender -b -P tools/blender/back_lab.py

Door back to the hall (back left), Gneiss's dusty desk with photo and letter (left; the Sniffer
prop sits on it), a bench with a microscope and the crystal tray (centre; the tray crystals are
props), a rock saw, a seismograph on the wall and a big globe on a stand (front right).
Writes art/renders/back_lab.png and .json.
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import toon_kit as K  # noqa: E402

BLACK = "/System/Library/Fonts/Supplemental/Arial Black.ttf"

K.reset_scene()
K.world_color(top=(0.3, 0.32, 0.35), horizon=(0.4, 0.42, 0.45))
K.camera((0, -11, 3.4), (0, 4, 2.8), lens=28)
K.sun((55, 0, 25), energy=2.4, color=(0.95, 0.97, 1.0))

M = {
    "floor": K.toon("floor", (0.55, 0.60, 0.58)),
    "floor_b": K.toon("floor_b", (0.48, 0.53, 0.51)),
    "wall": K.toon("wall", (0.78, 0.84, 0.80)),
    "wall_dark": K.toon("wall_dark", (0.62, 0.68, 0.65)),
    "trim": K.toon("trim", (0.35, 0.40, 0.42)),
    "door": K.toon("door", (0.40, 0.24, 0.14)),
    "wood": K.toon("wood", (0.50, 0.30, 0.17)),
    "wood_top": K.toon("wood_top", (0.62, 0.40, 0.24)),
    "steel": K.toon("steel", (0.70, 0.72, 0.75)),
    "steel_dk": K.toon("steel_dk", (0.35, 0.37, 0.40)),
    "bench": K.toon("bench", (0.92, 0.92, 0.90)),
    "black": K.toon("black", (0.12, 0.12, 0.14)),
    "paper": K.toon("paper", (0.97, 0.96, 0.90)),
    "photo": K.toon("photo", (0.55, 0.50, 0.42)),
    "frame": K.toon("frame", (0.85, 0.68, 0.30)),
    "dust": K.toon("dust", (0.72, 0.70, 0.66)),
    "red": K.toon("red", (0.85, 0.22, 0.20)),
    "blade": K.toon("blade", (0.80, 0.82, 0.86)),
    "sea": K.toon("sea", (0.25, 0.50, 0.85)),
    "land": K.toon("land", (0.40, 0.70, 0.35)),
    "brass": K.toon("brass", (0.85, 0.68, 0.30)),
    "tray": K.toon("tray", (0.25, 0.25, 0.30)),
    "rock": K.toon("rock", (0.55, 0.50, 0.48)),
    "lamp": K.flat("lamp", (1.0, 0.98, 0.9)),
    "sign_text": K.flat("sign_text", (1.0, 0.97, 0.88)),
    "ink_text": K.flat("ink_text", (0.15, 0.12, 0.12)),
    "trace": K.flat("trace", (0.15, 0.15, 0.20)),
}
hot = {}

# --- floor: lino tiles
K.plane("floor", (40, 40), (0, 0, 0), M["floor"])
for i in range(-10, 11):
    for j in range(-4, 7):
        if (i + j) % 2 == 0:
            K.plane("tile", (1.0, 1.0), (i * 1.0, j * 1.0, 0.005), M["floor_b"])

# --- walls
K.box("back_wall", (30, 0.3, 10), (0, 6.3, 5), M["wall"], outline=0)
K.box("skirting", (30, 0.35, 0.4), (0, 6.1, 0.2), M["trim"], outline=0.02)
for side in (-1, 1):
    # the side walls used to throw a big shadow wedge across the back wall
    K.box("side_wall", (0.3, 20, 10), (11.5 * side, 0, 5), M["wall_dark"], outline=0.03).visible_shadow = False
K.box("shelf_high", (6.0, 0.5, 0.08), (-1.0, 6.0, 4.6), M["wood_top"], outline=0.015)
for k, x in enumerate((-3.4, -2.6, -1.8, -0.8, 0.2, 1.2)):
    K.blob("shelf_rock", 0.25 + 0.05 * (k % 2), (x, 5.95, 4.9), M["rock"], jitter=0.25, seed=k, subdiv=1,
           outline=0.015)
K.box("lab_sign", (2.4, 0.06, 0.5), (-1.0, 6.05, 5.6), M["trim"], outline=0.02)
K.text("lab_sign_txt", "MINERAL LAB", (-1.0, 6.0, 5.6), M["sign_text"], size=0.28, font=BLACK)

# --- wall decorations: a deep time chart over the door, a clock, a window on the hills, a rock cycle poster
WF = 6.13  # just proud of the back wall
K.box("time_frame", (1.9, 0.06, 2.3), (-6.0, WF, 5.0), M["trim"], outline=0.02)
TIME = [("QUATERNARY", (0.98, 0.95, 0.55)), ("NEOGENE", (0.98, 0.85, 0.35)), ("PALEOGENE", (0.96, 0.66, 0.38)),
        ("CRETACEOUS", (0.55, 0.78, 0.40)), ("JURASSIC", (0.35, 0.72, 0.85)), ("TRIASSIC", (0.62, 0.45, 0.70)),
        ("PERMIAN", (0.85, 0.40, 0.30)), ("CARBONIFEROUS", (0.45, 0.58, 0.58)), ("DEVONIAN", (0.75, 0.55, 0.35))]
for k, (name, col) in enumerate(TIME):
    z = 5.95 - 0.21 * k
    K.box("era", (1.7, 0.04, 0.2), (-6.0, WF - 0.03, z), K.flat("era%d" % k, col), outline=0)
    K.text("era_txt", name, (-6.0, WF - 0.06, z), M["ink_text"], size=0.11, font=BLACK)
K.text("time_txt", "DEEP TIME", (-6.0, WF - 0.03, 6.3), M["ink_text"], size=0.2, font=BLACK)
clock = [K.cyl("clock", 0.45, 0.08, (2.4, WF - 0.02, 5.7), M["paper"], rot=(90, 0, 0), verts=24, outline=0.04)]
clock.append(K.box("hand_h", (0.05, 0.03, 0.26), (2.4, WF - 0.08, 5.8), M["black"], outline=0))
clock.append(K.box("hand_m", (0.04, 0.03, 0.36), (2.52, WF - 0.09, 5.76), M["black"], rot=(0, 70, 0), outline=0))
K.box("window", (2.8, 0.1, 1.8), (6.4, WF, 5.6), M["trim"], outline=0.03)
K.box("window_sky", (2.5, 0.05, 1.5), (6.4, WF - 0.05, 5.6), K.flat("win_sky", (0.62, 0.80, 0.96)), outline=0)
K.poly("hills", [(5.15, WF - 0.08, 4.85), (5.6, WF - 0.08, 5.55), (6.0, WF - 0.08, 5.3), (6.5, WF - 0.08, 5.95),
                 (7.0, WF - 0.08, 5.45), (7.65, WF - 0.08, 5.7), (7.65, WF - 0.08, 4.85)], M["land"])
K.box("window_bar", (0.06, 0.05, 1.5), (6.4, WF - 0.1, 5.6), M["trim"], outline=0)
K.box("rock_cycle", (2.0, 0.05, 2.3), (8.8, WF, 3.4), M["paper"], outline=0.02)
K.text("cycle_txt", "THE ROCK CYCLE", (8.8, WF - 0.04, 4.3), M["ink_text"], size=0.15, font=BLACK)
for k, (dx, dz, col, name) in enumerate([(0, 0.25, (0.85, 0.35, 0.25), "IGNEOUS"),
                                        (-0.5, -0.55, (0.90, 0.78, 0.50), "SEDIMENTARY"),
                                        (0.5, -0.55, (0.60, 0.45, 0.75), "METAMORPHIC")]):
    K.cyl("cycle_rock", 0.26, 0.04, (8.8 + dx, WF - 0.04, 3.4 + dz), K.flat("cyc%d" % k, col), rot=(90, 0, 0),
          verts=7, outline=0.015)
    K.text("cycle_name", name, (8.8 + dx, WF - 0.07, 3.4 + dz - 0.38), M["ink_text"], size=0.09, font=BLACK)

# --- door back to the hall, back left
K.box("door_frame", (2.0, 0.3, 3.3), (-6.0, 6.05, 1.65), M["trim"], outline=0.03)
door = K.box("hall_door", (1.6, 0.2, 3.0), (-6.0, 5.95, 1.5), M["door"], outline=0.02)
K.blob("door_knob", 0.08, (-5.4, 5.8, 1.4), M["brass"], subdiv=1, outline=0.01)
hot["HallDoor"] = [door]

# --- Gneiss's old desk, front left, thick with dust
desk = [K.box("desk", (2.8, 1.2, 1.1), (-4.4, 1.4, 0.55), M["wood"], bevel=0.04),
        K.box("desk_top", (3.0, 1.4, 0.1), (-4.4, 1.4, 1.15), M["wood_top"], bevel=0.02)]
desk.append(K.box("photo_frame", (0.7, 0.06, 0.55), (-5.3, 1.75, 1.5), M["frame"], rot=(-10, 0, 10), outline=0.015))
desk.append(K.box("photo", (0.56, 0.05, 0.42), (-5.3, 1.71, 1.5), M["photo"], rot=(-10, 0, 10), outline=0))
desk.append(K.box("letter", (0.6, 0.8, 0.01), (-3.7, 1.2, 1.21), M["paper"], rot=(0, 0, 12), outline=0.01))
desk.append(K.box("letter_red", (0.5, 0.05, 0.012), (-3.72, 1.5, 1.22), M["red"], rot=(0, 0, 12), outline=0))
for k in range(5):
    K.blob("dust", 0.12, (-4.9 + 0.4 * k, 1.0 + 0.1 * (k % 2), 1.21), M["dust"], scale=(1.5, 1, 0.2), subdiv=1,
           outline=0)
hot["Desk"] = desk

# --- bench with the microscope (centre back); the crystal tray is props on the bench
K.box("bench", (4.0, 1.1, 1.0), (0.4, 4.6, 0.5), M["bench"], bevel=0.03)
K.box("bench_top", (4.2, 1.3, 0.1), (0.4, 4.6, 1.05), M["black"], bevel=0.02)
K.box("tray", (1.2, 0.7, 0.06), (1.3, 4.4, 1.13), M["tray"], outline=0.015)
scope = [K.box("scope_base", (0.6, 0.5, 0.12), (-0.8, 4.7, 1.16), M["black"], outline=0.015)]
scope.append(K.box("scope_arm", (0.14, 0.2, 0.9), (-0.95, 4.8, 1.65), M["steel_dk"], rot=(0, -12, 0), outline=0.015))
scope.append(K.cyl("scope_tube", 0.1, 0.7, (-0.75, 4.65, 1.95), M["steel"], rot=(0, 20, 0), verts=12, outline=0.015))
scope.append(K.box("scope_stage", (0.45, 0.4, 0.05), (-0.75, 4.65, 1.45), M["steel_dk"], outline=0.01))
hot["Microscope"] = scope

# --- rock saw, centre left back
saw = [K.box("saw_body", (1.4, 0.9, 0.9), (-2.6, 4.8, 0.45), M["steel_dk"], bevel=0.04)]
saw.append(K.box("saw_table", (1.6, 1.0, 0.08), (-2.6, 4.8, 0.95), M["steel"], outline=0.015))
saw.append(K.cyl("saw_blade", 0.45, 0.04, (-2.6, 4.8, 1.0), M["blade"], rot=(0, 90, 0), verts=24, outline=0.015))
saw.append(K.blob("saw_rock", 0.25, (-2.3, 4.7, 1.15), M["rock"], jitter=0.2, seed=3, subdiv=1, outline=0.015))
K.box("saw_sign", (0.9, 0.05, 0.3), (-2.6, 4.3, 0.55), M["red"], outline=0.01)
K.text("saw_txt", "ROCK SAW", (-2.6, 4.27, 0.55), M["sign_text"], size=0.11, font=BLACK)
hot["RockSaw"] = saw

# --- seismograph on the wall, right, scribbling
seis = [K.box("seis_case", (2.4, 0.3, 1.4), (4.4, 6.0, 3.0), M["steel"], bevel=0.04)]
seis.append(K.box("seis_paper", (2.0, 0.05, 0.9), (4.4, 5.83, 3.0), M["paper"], outline=0.01))
pts = []
for k in range(24):
    x = 3.5 + k * 0.075
    z = 3.0 + 0.35 * math.sin(k * 1.7) * (0.3 + 0.7 * (k / 23))
    pts.append((x, z))
for (x0, z0), (x1, z1) in zip(pts, pts[1:]):
    length = math.hypot(x1 - x0, z1 - z0)
    ang = math.degrees(math.atan2(z1 - z0, x1 - x0))
    K.box("trace", (length, 0.01, 0.025), ((x0 + x1) / 2, 5.8, (z0 + z1) / 2), M["trace"], rot=(0, -ang, 0),
          outline=0)
# the pen is drawn and animated in game/ambient.gd, from spots.seis_pivot to spots.seis_tip
K.box("seis_label", (1.2, 0.05, 0.25), (4.4, 5.83, 3.9), M["trim"], outline=0.01)
K.text("seis_txt", "SEISMOGRAPH", (4.4, 5.8, 3.9), M["sign_text"], size=0.12, font=BLACK)
hot["Seismograph"] = seis

# --- big globe on a stand, front right
globe = [K.cyl("globe_foot", 0.5, 0.1, (5.0, 1.4, 0.05), M["wood"], verts=20)]
globe.append(K.cyl("globe_post", 0.08, 1.2, (5.0, 1.4, 0.65), M["wood"], verts=10, outline=0.015))
globe.append(K.blob("globe", 0.85, (5.0, 1.4, 2.1), M["sea"], subdiv=3, outline=0.025))
for k, (dx, dz, sc) in enumerate([(-0.35, 0.3, 0.35), (0.25, 0.4, 0.3), (0.1, -0.25, 0.4), (-0.3, -0.35, 0.22),
                                  (-0.15, 0.62, 0.14)]):
    globe.append(K.blob("land", sc, (5.0 + dx, 0.62, 2.1 + dz), M["land"], scale=(1, 0.3, 0.8), jitter=0.3,
                        seed=k, subdiv=1, outline=0.01))
ring = K.cyl("globe_ring", 0.95, 0.05, (5.0, 1.4, 2.1), M["brass"], rot=(90, 0, 23), verts=32, outline=0.01)
hot["Globe"] = globe

# --- lighting: strip lights
for x in (-4, 0, 4):
    K.box("strip", (2.4, 0.3, 0.1), (x, 3.0, 8.0), M["lamp"], outline=0.015)
    K.point((x, 3.0, 7.2), 420, (0.95, 0.98, 1.0), radius=0.8)
K.point((0, -4, 4), 300, (1, 0.97, 0.9), radius=1.0)

WALK = {"HallDoor": (-6.0, 1.0), "Desk": (-3.0, 0.0), "Microscope": (-0.8, 2.6), "RockSaw": (-2.6, 2.6),
        "Seismograph": (4.0, 2.6), "Globe": (3.6, 0.6)}
data = {
    "hotspots": {n: K.bbox_px(*objs) for n, objs in hot.items()},
    "walk_points": {n: [round(v) for v in K.to_px((x, y, 0))] for n, (x, y) in WALK.items()},
    "floor": [[round(v) for v in K.to_px(p)] for p in [(-7, 3.0, 0), (6.5, 3.0, 0), (7, -2.4, 0), (-7, -2.4, 0)]],
    "spots": {
        "beth": [round(v) for v in K.to_px((-5.4, 0.6, 0))],
        "bertie": [round(v) for v in K.to_px((-6.6, 0.9, 0))],
        "sniffer": [round(v) for v in K.to_px((-4.4, 1.3, 1.2))],
        "trayquartz": [round(v) for v in K.to_px((1.0, 4.4, 1.16))],
        "trayspar": [round(v) for v in K.to_px((1.6, 4.4, 1.16))],
        "seis_pivot": [round(v) for v in K.to_px((5.48, 5.8, 3.42))],
        "seis_tip": [round(v) for v in K.to_px((5.22, 5.8, 2.98))],
    },
    "door_px": K.bbox_px(door),
    "figure_px": round(K.to_px((0, -1.4, 0))[1] - K.to_px((0, -1.4, 1.7))[1]),
}
K.render("back_lab", data)
print(data)
