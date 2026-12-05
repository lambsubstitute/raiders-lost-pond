"""Copy the art into the Popochiu scenes: backgrounds, hotspots, floors, props, sprites, icons.

    python3 tools/layout.py

Room geometry comes from art/renders/<room>.json, written by the Blender scripts, so click
areas always match the art. Popochiu's factories drop new hotspots and walkable areas at the
screen centre with a 24 px square; this rewrites those overrides with absolute polygons (node at
0,0). Idempotent: safe to re-run after regenerating any art.
"""
import json
import re
import shutil
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
W, H = 1280, 720

DESC = {
    "Pond": "Kettle pond", "Reeds": "Reeds", "Erratic": "Big boulder", "CoreRig": "Coring rig",
    "Sign": "Sign", "WorldMap": "World map", "Start": "Start",
}
CHARS = {"beth": "Beth", "bertie": "Bertie", "president": "Prime President", "aide": "Aide"}
ROOM_CHARS = {"kettle_pond": ["bertie"], "crisis_room": ["president", "aide"]}
ROOM_FLAGS = {"title": {"has_player": "false", "hide_gui": "true"},
              "crisis_room": {"has_player": "false", "hide_gui": "true"}}
PROPS = {  # room -> prop -> (png, hframes, description)
    "kettle_pond": {"Pebble": ("pebble.png", 2, "Hopping pebble"), "Bucket": ("bucket.png", 1, "Old bucket")},
}


def rect(x0, y0, x1, y1):
    return [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]


def vec_array(pts):
    return "PackedVector2Array(" + ", ".join(f"{round(x)}, {round(y)}" for x, y in pts) + ")"


def set_node_props(text, node_name, parent, props):
    """Replace (or add) properties in the block of [node name=X parent=Y ...]."""
    pat = re.compile(r'(\[node name="%s"(?: type="[^"]*")? parent="%s"[^\]]*\]\n)(.*?)(?=\n\[|\Z)'
                     % (node_name, re.escape(parent)), re.S)
    m = pat.search(text)
    if not m:
        raise SystemExit(f"node {parent}/{node_name} not found")
    lines = [ln for ln in m.group(2).split("\n") if ln.strip()]
    keep = [ln for ln in lines if ln.split(" = ")[0] not in props]
    body = "\n".join(keep + [f"{k} = {v}" for k, v in props.items()])
    return text[: m.start()] + m.group(1) + body + "\n" + text[m.end():]


def set_root_props(text, props):
    m = re.search(r'(\[node name="\w+" type="\w+"[^\]]*\]\n)(.*?)(?=\n\[|\Z)', text, re.S)
    lines = [ln for ln in m.group(2).split("\n") if ln.strip() and ln.split(" = ")[0] not in props]
    body = "\n".join(lines + [f"{k} = {v}" for k, v in props.items()])
    return text[: m.start()] + m.group(1) + body + "\n" + text[m.end():]


def next_ext_id(text):
    ids = [int(i.split("_")[0]) for i in re.findall(r'id="(\d+_\w+)"', text)]
    return max(ids, default=0) + 1


def ensure_ext(text, typ, path, tag):
    m = re.search(r'\[ext_resource type="%s"[^\]]*path="%s" id="([^"]+)"\]' % (typ, re.escape(path)), text)
    if m:
        return text, m.group(1)
    eid = f"{next_ext_id(text)}_{tag}"
    line = f'[ext_resource type="{typ}" path="{path}" id="{eid}"]'
    exts = list(re.finditer(r"^\[ext_resource .*\]$", text, re.M))
    if exts:
        text = text[: exts[-1].end()] + "\n" + line + text[exts[-1].end():]
    else:
        text = text.replace("\n\n", "\n\n" + line + "\n\n", 1)
    return text, eid


def load_json(room):
    p = ROOT / "art" / "renders" / f"{room}.json"
    return json.loads(p.read_text()) if p.exists() else None


# ----------------------------------------------------------------- rooms ----
def room_background(room, text):
    src = ROOT / "art" / "renders" / f"{room}.png"
    dst = ROOT / f"game/rooms/{room}/props/bg_{room}.png"
    if src.exists():
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy(src, dst)
    if not dst.exists():
        return text
    text, eid = ensure_ext(text, "Texture2D", f"res://game/rooms/{room}/props/bg_{room}.png", "bg")
    if 'name="Background"' not in text:
        text = text.replace('[node name="WalkableAreas"',
                            '[node name="Background" type="Sprite2D" parent="."]\n'
                            f'z_index = -10\ntexture = ExtResource("{eid}")\ncentered = false\n\n'
                            '[node name="WalkableAreas"', 1)
    return text


def bake_floor(room, poly):
    p = ROOT / f"game/rooms/{room}/walkable_areas/floor/walkable_area_floor.tscn"
    t = p.read_text()
    arr = vec_array(poly)
    idx = ", ".join(str(i) for i in range(len(poly)))
    t = re.sub(r"outlines = Array\[PackedVector2Array\]\(\[.*?\]\)\n(?:vertices = .*\n)?(?:polygons = .*\n)?",
               f"outlines = Array[PackedVector2Array]([{arr}])\nvertices = {arr}\npolygons = [PackedInt32Array({idx})]\n",
               t)
    t = re.sub(r'(\[node name="Floor" type="Node2D"[^\]]*\]\n)position = Vector2\([^)]*\)\n', r"\1", t)
    t = re.sub(r"^interaction_polygon = .*$", f"interaction_polygon = Array[PackedVector2Array]([{arr}])", t,
               flags=re.M)
    p.write_text(t)


def layout_room(room):
    path = ROOT / f"game/rooms/{room}/room_{room}.tscn"
    text = path.read_text()
    text = room_background(room, text)
    if room in ROOM_FLAGS:
        text = set_root_props(text, ROOM_FLAGS[room])
    d = load_json(room)
    if room == "title":
        floor = rect(10, 600, 1270, 710)
        text = set_node_props(text, "Start", "Hotspots", {
            "position": "Vector2(0, 0)", "description": '"Start"', "baseline": 0,
            "walk_to_point": "Vector2(640, 650)", "interaction_polygon": vec_array(rect(0, 0, W, H))})
    else:
        xs = [min(W - 10, max(10, x)) for x, _ in d["floor"]]
        ys = [y for _, y in d["floor"]]
        floor = rect(min(xs), min(ys), max(xs), min(H - 12, max(ys)))
        for name, (x0, y0, x1, y1) in d["hotspots"].items():
            wx, wy = d["walk_points"].get(name, ((x0 + x1) / 2, floor[0][1] + 10))
            wx = min(floor[1][0] - 20, max(floor[0][0] + 20, wx))
            wy = max(floor[0][1] + 12, wy)
            text = set_node_props(text, name, "Hotspots", {
                "position": "Vector2(0, 0)", "description": f'"{DESC.get(name, name)}"', "baseline": y1,
                "walk_to_point": f"Vector2({round(wx)}, {round(wy)})",
                "interaction_polygon": vec_array(rect(x0, y0, x1, y1))})
    text = set_node_props(text, "Floor", "WalkableAreas", {
        "position": "Vector2(0, 0)",
        "interaction_polygon": f"Array[PackedVector2Array]([{vec_array(floor)}])"})
    bake_floor(room, floor)

    for prop, (png, frames, desc) in PROPS.get(room, {}).items():
        x, y = d["spots"][prop.lower()]
        img = Image.open(ROOT / f"game/rooms/{room}/props/{prop.lower()}/{png}")
        fw, fh = img.width // frames, img.height
        poly = rect(-fw / 2, -fh, fw / 2, 0)
        text = set_node_props(text, prop, "Props", {
            "position": f"Vector2({x}, {y})", "description": f'"{desc}"', "baseline": 0,
            # stand beside it, on the floor (the bucket sits up in the reeds, behind the walk band)
            "walk_to_point": f"Vector2({-fw // 2 - 50}, {max(8, floor[0][1] + 20 - y)})",
            "interaction_polygon": vec_array(poly)})
        pp = ROOT / f"game/rooms/{room}/props/{prop.lower()}/prop_{prop.lower()}.tscn"
        pt = pp.read_text()
        pt, eid = ensure_ext(pt, "Texture2D", f"res://game/rooms/{room}/props/{prop.lower()}/{png}", "tex")
        pt = set_node_props(pt, "Sprite2D", ".", {"texture": f'ExtResource("{eid}")', "hframes": frames,
                                                   "offset": f"Vector2(0, {-fh / 2})"})
        pt = re.sub(r"^texture_filter = 1\n", "", pt, flags=re.M)
        pt = re.sub(r'(\[node name="InteractionPolygon"[^\]]*\]\n(?:visible = false\n)?(?:modulate = .*\n)?)'
                    r"polygon = PackedVector2Array\([^)]*\)", r"\1polygon = " + vec_array(poly), pt)
        pp.write_text(pt)

    for c in ROOM_CHARS.get(room, []):
        x, y = d["spots"][c]
        scene = f"res://game/characters/{c}/character_{c}.tscn"
        node = f"Character{c.capitalize()}"
        text, eid = ensure_ext(text, "PackedScene", scene, c)
        if f'name="{node}"' not in text:
            text = text.rstrip("\n") + f'\n\n[node name="{node}" parent="Characters" instance=ExtResource("{eid}")]\n'
        text = set_node_props(text, node, "Characters", {"position": f"Vector2({x}, {y})"})
    text = re.sub(r"\n{3,}", "\n\n", text)
    path.write_text(text)
    print("laid out", room)


# ------------------------------------------------------------ characters ----
def character(c):
    p = ROOT / f"game/characters/{c}/character_{c}.tscn"
    t = p.read_text()
    img = Image.open(ROOT / f"game/characters/{c}/{c}.png")
    fh = img.height
    t, eid = ensure_ext(t, "Texture2D", f"res://game/characters/{c}/{c}.png", "sheet")
    t = set_node_props(t, "Sprite2D", ".", {"texture": f'ExtResource("{eid}")', "hframes": 10,
                                             "offset": f"Vector2(0, {-fh / 2 + 4})"})
    t = set_root_props(t, {"description": f'"{CHARS[c]}"', "flips_when": 2})
    p.write_text(t)
    g = ROOT / f"game/characters/{c}/character_{c}.gd"
    gs = g.read_text()
    if "extends PopochiuCharacter" in gs:
        g.write_text(gs.replace("extends PopochiuCharacter", "extends CartoonActor", 1))
    print("character", c)


def item_icon(item):
    p = ROOT / f"game/inventory_items/{item}/inventory_item_{item}.tscn"
    t = p.read_text()
    t, eid = ensure_ext(t, "Texture2D", f"res://game/inventory_items/{item}/{item}.png", "icon")
    t = set_root_props(t, {"texture": f'ExtResource("{eid}")'})
    t = re.sub(r"^texture_filter = 1\n", "", t, flags=re.M)
    p.write_text(t)


if __name__ == "__main__":
    for r in ("title", "crisis_room", "kettle_pond"):
        layout_room(r)
    for c in CHARS:
        character(c)
    for it in sorted(x.name for x in (ROOT / "game/inventory_items").iterdir() if x.is_dir()):
        item_icon(it)
    print("items done")
