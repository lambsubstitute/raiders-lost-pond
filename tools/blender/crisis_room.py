"""The crisis room: the cold open where the Prime President of Earth needs a geologist, stat.

    python3 tools/world_map.py
    /Applications/Blender.app/Contents/MacOS/Blender -b -P tools/blender/crisis_room.py

A wood-panelled war room: the giant world map screen, a desk with the big red phone, flags
of Earth and a row of world clocks. Writes art/renders/crisis_room.png and .json.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import toon_kit as K  # noqa: E402

K.reset_scene()
K.world_color(top=(0.05, 0.05, 0.1), horizon=(0.1, 0.1, 0.15))
K.camera((0, -11, 3.4), (0, 4, 2.0), lens=28)
K.sun((60, 0, 20), energy=2.0, color=(1.0, 0.95, 0.9))

M = {
    "carpet": K.toon("carpet", (0.55, 0.12, 0.16)),
    "carpet_edge": K.toon("carpet_edge", (0.85, 0.65, 0.25)),
    "floor": K.toon("floor", (0.35, 0.22, 0.14)),
    "panel": K.toon("panel", (0.42, 0.26, 0.16)),
    "panel_dark": K.toon("panel_dark", (0.30, 0.18, 0.11)),
    "wall": K.toon("wall", (0.20, 0.25, 0.40)),
    "frame": K.toon("frame", (0.15, 0.15, 0.18)),
    "desk": K.toon("desk", (0.38, 0.22, 0.12)),
    "desk_top": K.toon("desk_top", (0.20, 0.38, 0.25)),
    "phone": K.toon("phone", (0.85, 0.12, 0.12)),
    "paper": K.toon("paper", (0.97, 0.96, 0.92)),
    "pole": K.toon("pole", (0.85, 0.70, 0.30)),
    "flag": K.toon("flag", (0.20, 0.45, 0.85)),
    "flag_globe": K.flat("flag_globe", (0.55, 0.85, 0.55)),
    "clock": K.toon("clock", (0.96, 0.95, 0.90)),
    "lamp": K.flat("lamp", (1.0, 0.92, 0.7)),
    "alert": K.flat("alert", (1.0, 0.2, 0.15)),
}
hot = {}

# floor, walls
K.plane("floor", (40, 40), (0, 0, 0), M["floor"])
K.disc("carpet_edge", 5.6, (0, 0.5, 0.01), M["carpet_edge"], scale=(1.6, 0.75, 1))
K.disc("carpet", 5.3, (0, 0.5, 0.02), M["carpet"], scale=(1.6, 0.75, 1))
K.box("back_wall", (30, 0.3, 9), (0, 6.2, 4.5), M["wall"], outline=0)
K.box("wainscot", (30, 0.4, 1.4), (0, 6.0, 0.7), M["panel"], outline=0.02)
for x in range(-14, 15, 2):
    K.box("panel_line", (0.06, 0.05, 1.3), (x, 5.78, 0.7), M["panel_dark"], outline=0)
K.box("side_wall_l", (0.3, 20, 9), (-9.5, 0, 4.5), M["wall"], outline=0.03)
K.box("side_wall_r", (0.3, 20, 9), (9.5, 0, 4.5), M["wall"], outline=0.03)

# the big screen
K.box("screen_frame", (9.4, 0.25, 5.4), (0, 5.95, 4.0), M["frame"], bevel=0.05)
screen = K.plane("screen", (9.0, 5.06), (0, 5.8, 4.0), K.image_mat("map", os.path.join(K.ROOT, "art", "world_map.png")),
                 rot=(90, 0, 0))
hot["WorldMap"] = [screen]

# clocks
for i, x in enumerate((-7.2, -5.6, 5.6, 7.2)):
    K.cyl("clock", 0.55, 0.12, (x, 5.95, 5.2), M["clock"], rot=(90, 0, 0), verts=32, outline=0.03)
    K.box("hand", (0.05, 0.02, 0.4), (x, 5.85, 5.35), M["frame"], rot=(0, 30 * i, 0), outline=0)

# alert lamps
for x in (-6.4, 6.4):
    K.blob("alert", 0.35, (x, 5.9, 7.3), M["alert"], subdiv=2, outline=0.03)
    K.point((x, 5.0, 7.0), 300, (1, 0.2, 0.15), radius=0.5)

# flags of Earth
for x in (-7.8, 7.8):
    K.cyl("pole", 0.07, 4.6, (x, 4.6, 2.3), M["pole"], verts=10, outline=0.02)
    K.blob("finial", 0.15, (x, 4.6, 4.7), M["pole"], subdiv=1, outline=0.02)
    K.box("flag", (1.6, 0.05, 1.1), (x + (0.8 if x < 0 else -0.8), 4.6, 3.9), M["flag"], outline=0.03)
    K.cyl("flag_globe", 0.32, 0.07, (x + (0.8 if x < 0 else -0.8), 4.55, 3.9), M["flag_globe"], rot=(90, 0, 0),
          verts=24, outline=0)

# the desk with the big red phone
K.box("desk", (4.2, 1.6, 1.0), (0, 1.8, 0.5), M["desk"], bevel=0.05)
K.box("desk_top", (4.4, 1.8, 0.1), (0, 1.8, 1.05), M["desk_top"], bevel=0.02)
K.box("phone_base", (0.6, 0.45, 0.2), (1.1, 1.6, 1.2), M["phone"], bevel=0.05)
K.cyl("phone_handset", 0.09, 0.7, (1.1, 1.6, 1.38), M["phone"], rot=(0, 90, 0), verts=12, outline=0.02)
for k in range(3):
    K.box("papers", (0.7, 0.5, 0.02), (-1.0 + k * 0.05, 1.7 + k * 0.03, 1.12 + k * 0.02), M["paper"],
          rot=(0, 0, 8 * k - 6), outline=0.01)

# ceiling lamps hanging into view
for x in (-4, 4):
    K.cyl("lamp_cord", 0.02, 2.0, (x, 2.5, 8.0), M["frame"], verts=6, outline=0)
    K.cyl("lamp_shade", 0.7, 0.5, (x, 2.5, 6.9), M["desk_top"], r2=0.2, verts=24, outline=0.03)
    K.point((x, 2.5, 6.4), 500, (1, 0.9, 0.7), radius=0.4)

data = {
    "hotspots": {n: K.bbox_px(*objs) for n, objs in hot.items()},
    "walk_points": {"WorldMap": [round(v) for v in K.to_px((0, 0.4, 0))]},
    "floor": [[round(v) for v in K.to_px(p)] for p in [(-7, 0.6, 0), (7, 0.6, 0), (7, -3, 0), (-7, -3, 0)]],
    "spots": {
        "president": [round(v) for v in K.to_px((2.6, 0.3, 0))],
        "aide": [round(v) for v in K.to_px((-2.8, -0.3, 0))],
    },
    "figure_px": round(K.to_px((0, 0, 0))[1] - K.to_px((0, 0, 1.8))[1]),
}
K.render("crisis_room", data)
print(data)
