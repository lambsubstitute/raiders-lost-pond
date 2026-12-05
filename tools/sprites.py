"""Cartoon characters, props and inventory icons for Raiders of the Lost Pond.

    python3 tools/sprites.py

Everything is drawn as vector shapes with Pillow at 4x size, then shrunk with Lanczos for
clean, smooth edges. Characters are side-on (facing right; Popochiu flips them to face left)
with dark ink outlines to match the cel-shaded Blender rooms.

Character sheets: one row of 10 frames: 0 idle, 1-8 walk cycle, 9 talk (mouth open).
Writes game/characters/<name>/<name>.png, room props and item icons.
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SS = 4  # supersample
INK = (28, 20, 24, 255)
FRAMES = 10


def rgb(h, a=255):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (a,)


class Pen:
    """Draws in figure units (1.0 = figure height) on a supersampled canvas, origin at feet."""

    def __init__(self, img, ox, oy, height, outline=0.012):
        self.d = ImageDraw.Draw(img)
        self.ox, self.oy, self.h = ox, oy, height
        self.o = max(2, outline * height)

    def p(self, x, y):
        return (self.ox + x * self.h, self.oy - y * self.h)

    def capsule(self, a, b, w, fill, ink=True):
        (x0, y0), (x1, y1) = self.p(*a), self.p(*b)
        wpx = w * self.h
        layers = ([(INK, wpx + 2 * self.o)] if ink else []) + [(fill, wpx)]
        for col, ww in layers:
            self.d.line([(x0, y0), (x1, y1)], fill=col, width=max(1, round(ww)))
            r = ww / 2
            for x, y in ((x0, y0), (x1, y1)):
                self.d.ellipse([x - r, y - r, x + r, y + r], fill=col)

    def ellipse(self, c, rx, ry, fill, ink=True):
        x, y = self.p(*c)
        rx, ry = rx * self.h, ry * self.h
        if ink:
            self.d.ellipse([x - rx - self.o, y - ry - self.o, x + rx + self.o, y + ry + self.o], fill=INK)
        self.d.ellipse([x - rx, y - ry, x + rx, y + ry], fill=fill)

    def poly(self, pts, fill, ink=True):
        q = [self.p(*pt) for pt in pts]
        if ink:
            self.d.polygon(q, fill=fill, outline=INK, width=round(self.o * 2))
        else:
            self.d.polygon(q, fill=fill)

    def line(self, a, b, w, fill):
        self.d.line([self.p(*a), self.p(*b)], fill=fill, width=max(1, round(w * self.h)))

    def dot(self, c, r, fill):
        x, y = self.p(*c)
        r = r * self.h
        self.d.ellipse([x - r, y - r, x + r, y + r], fill=fill)

    def arc(self, c, rx, ry, start, end, w, fill):
        x, y = self.p(*c)
        rx, ry = rx * self.h, ry * self.h
        self.d.arc([x - rx, y - ry, x + rx, y + ry], start, end, fill=fill, width=max(1, round(w * self.h)))


def leg_pose(phase, stride=0.14):
    """Hip-relative foot offsets for one walk phase (0..1) -> (front foot, back foot, lifts)."""
    s = math.sin(phase * 2 * math.pi)
    c = math.cos(phase * 2 * math.pi)
    return s * stride, -s * stride, max(0, c) * 0.04, max(0, -c) * 0.04


# ------------------------------------------------------------ the people ----
def person(pen, look, phase=None, talk=False):
    """Generic cartoon adult/child, side-on facing right. `look` holds colours and proportions."""
    L = look
    leg_len = L.get("leg", 0.42)
    hip = (0.0, leg_len + 0.02)
    bob = 0.0
    if phase is not None:
        f, b, lf, lb = leg_pose(phase, L.get("stride", 0.13))
        bob = abs(math.sin(phase * 2 * math.pi)) * 0.012
        arm = -math.sin(phase * 2 * math.pi) * 0.10
    else:
        f, b, lf, lb, arm = 0.03, -0.03, 0, 0, 0.0
    hip = (hip[0], hip[1] + bob)
    shoulder_y = hip[1] + L.get("torso", 0.28)
    head_r = L.get("head", 0.085)
    head_c = (0.015, shoulder_y + head_r * 1.05)
    lw = L.get("limb", 0.065)

    def leg(dx, lift, col, shoe):
        foot = (dx, 0.03 + lift)
        knee = ((hip[0] + dx) / 2 + 0.02, (hip[1] + foot[1]) / 2 + 0.01)
        pen.capsule(hip, knee, lw * 1.15, col)
        pen.capsule(knee, foot, lw, col)
        pen.ellipse((dx + 0.03, 0.025 + lift), 0.05, 0.028, shoe)

    # back leg, back arm, body, front leg, front arm, head
    leg(b, lb, L["trousers_dark"], L["shoe"])
    back_hand = (0.0 - arm * 0.9, shoulder_y - 0.22)
    pen.capsule((0.0, shoulder_y - 0.03), back_hand, lw * 0.95, L["sleeve_dark"])
    pen.ellipse(back_hand, 0.028, 0.028, L["skin_dark"])
    if L.get("backpack"):
        pen.poly([(-0.16, shoulder_y - 0.02), (-0.07, shoulder_y), (-0.06, hip[1] + 0.04), (-0.17, hip[1] + 0.06)],
                 L["backpack"])
    # torso
    tw = L.get("torso_w", 0.17)
    pen.poly([(-tw / 2, shoulder_y), (tw / 2, shoulder_y), (tw / 2 + 0.01, hip[1] - 0.02),
              (-tw / 2 - 0.01, hip[1] - 0.02)], L["top"])
    if L.get("tie"):
        pen.poly([(tw / 2 - 0.035, shoulder_y - 0.01), (tw / 2 - 0.005, shoulder_y - 0.01),
                  (tw / 2 - 0.01, shoulder_y - 0.17), (tw / 2 - 0.03, shoulder_y - 0.17)], L["tie"])
    if L.get("strap"):
        pen.line((-tw / 2 + 0.01, shoulder_y - 0.005), (tw / 2, hip[1] + 0.02), 0.025, L["strap"])
    if L.get("belt"):
        pen.poly([(-tw / 2 - 0.01, hip[1] + 0.02), (tw / 2 + 0.01, hip[1] + 0.02), (tw / 2 + 0.01, hip[1] - 0.02),
                  (-tw / 2 - 0.01, hip[1] - 0.02)], L["belt"])
    if L.get("hammer"):  # rock hammer hanging from the belt
        pen.capsule((-0.05, hip[1]), (-0.07, hip[1] - 0.13), 0.022, rgb("#8a5a2b"))
        pen.poly([(-0.12, hip[1] - 0.13), (-0.02, hip[1] - 0.12), (-0.02, hip[1] - 0.15), (-0.12, hip[1] - 0.16)],
                 rgb("#9aa3ab"))
    if L.get("satchel"):
        pen.poly([(0.05, hip[1] + 0.06), (0.15, hip[1] + 0.06), (0.15, hip[1] - 0.05), (0.05, hip[1] - 0.05)],
                 L["satchel"])
        pen.line((0.05, hip[1] + 0.03), (0.15, hip[1] + 0.03), 0.01, INK)
    leg(f, lf, L["trousers"], L["shoe"])
    neck_top = (head_c[0], head_c[1] - head_r * 0.8)
    pen.capsule((0.0, shoulder_y), neck_top, 0.04, L["skin"], ink=False)
    # head
    pen.ellipse(head_c, head_r * 0.95, head_r, L["skin"])
    hx, hy = head_c
    if L.get("hair_back"):
        pen.poly(L["hair_back"](hx, hy, head_r), L["hair"])
    if L.get("hair_top"):
        pen.poly(L["hair_top"](hx, hy, head_r), L["hair"])
    r = head_r
    pen.ellipse((hx - r * 0.3, hy - r * 0.02), r * 0.13, r * 0.18, L["skin"])  # ear
    pen.arc((hx - r * 0.3, hy - r * 0.02), r * 0.06, r * 0.09, 270, 90, 0.004, L["skin_dark"])
    pen.ellipse((hx + r * 0.9, hy - r * 0.05), r * 0.17, r * 0.15, L["skin"], ink=False)  # nose
    pen.arc((hx + r * 0.9, hy - r * 0.05), r * 0.17, r * 0.15, 290, 110, 0.006, INK)
    ex, ey = hx + r * 0.48, hy + r * 0.18
    pen.ellipse((ex, ey), r * 0.15, r * 0.21, (255, 255, 255, 255), ink=False)
    pen.dot((ex + r * 0.06, ey - r * 0.02), r * 0.09, INK)
    pen.dot((ex + r * 0.09, ey + r * 0.03), r * 0.03, (255, 255, 255, 255))
    pen.line((ex - r * 0.18, ey + r * 0.36), (ex + r * 0.16, ey + r * 0.42), 0.007, L.get("brow", L["hair"]))
    pen.ellipse((hx + r * 0.35, hy - r * 0.3), r * 0.13, r * 0.08, L.get("cheek", rgb("#f29a8a", 120)), ink=False)
    if L.get("glasses"):
        pen.arc((ex, ey), r * 0.3, r * 0.3, 0, 360, 0.006, INK)
        pen.line((ex - r * 0.3, ey + r * 0.02), (hx - r * 0.25, hy + r * 0.12), 0.006, INK)
    if talk:
        pen.ellipse((hx + r * 0.6, hy - r * 0.48), r * 0.2, r * 0.16, rgb("#7a2a2a"))
    else:
        pen.arc((hx + r * 0.55, hy - r * 0.38), r * 0.25, r * 0.17, 20, 130, 0.008, INK)
    if L.get("hat"):
        L["hat"](pen, hx, hy, head_r)
    # front arm, swinging opposite to the front leg
    front_hand = (0.03 + arm, shoulder_y - 0.22)
    elbow = ((0.0 + front_hand[0]) / 2 + 0.02, shoulder_y - 0.11)
    pen.capsule((0.0, shoulder_y - 0.03), elbow, lw * 0.95, L["sleeve"])
    fore = L.get("forearm", L["sleeve"])
    pen.capsule(elbow, front_hand, lw * 0.85, fore)
    pen.ellipse(front_hand, 0.03, 0.03, L["skin"])
    if L.get("prop_in_hand"):
        L["prop_in_hand"](pen, front_hand)


def fedora(pen, hx, hy, r):
    band = rgb("#4a2f1c")
    felt = rgb("#a9773e")
    pen.poly([(hx - r * 1.55, hy + r * 0.55), (hx + r * 1.7, hy + r * 0.62), (hx + r * 1.6, hy + r * 0.8),
              (hx - r * 1.45, hy + r * 0.74)], felt)
    pen.poly([(hx - r * 0.95, hy + r * 0.7), (hx + r * 1.0, hy + r * 0.72), (hx + r * 0.85, hy + r * 1.45),
              (hx + r * 0.1, hy + r * 1.3), (hx - r * 0.8, hy + r * 1.45)], felt)
    pen.poly([(hx - r * 0.95, hy + r * 0.7), (hx + r * 1.0, hy + r * 0.72), (hx + r * 0.97, hy + r * 0.92),
              (hx - r * 0.93, hy + r * 0.9)], band, ink=False)


def bertie_hair(hx, hy, r):
    return [(hx - r * 1.0, hy - r * 0.1), (hx - r * 1.05, hy + r * 0.6), (hx - r * 0.6, hy + r * 1.15),
            (hx - r * 0.1, hy + r * 1.05), (hx + r * 0.2, hy + r * 1.25), (hx + r * 0.55, hy + r * 1.0),
            (hx + r * 0.95, hy + r * 0.95), (hx + r * 0.85, hy + r * 0.5), (hx + r * 0.2, hy + r * 0.6),
            (hx - r * 0.35, hy + r * 0.25), (hx - r * 0.55, hy - r * 0.2)]


def beth_hair(hx, hy, r):
    return [(hx - r * 0.9, hy + r * 0.75), (hx - r * 1.2, hy - r * 0.4), (hx - r * 1.25, hy - r * 1.55),
            (hx - r * 0.75, hy - r * 1.7), (hx - r * 0.55, hy - r * 0.6), (hx - r * 0.1, hy + r * 0.2),
            (hx + r * 0.55, hy + r * 0.45), (hx + r * 0.9, hy + r * 0.7)]


def president_hair(hx, hy, r):
    return [(hx - r * 1.0, hy - r * 0.2), (hx - r * 0.95, hy + r * 0.75), (hx - r * 0.2, hy + r * 1.15),
            (hx + r * 0.8, hy + r * 1.05), (hx + r * 1.05, hy + r * 0.75), (hx + r * 0.3, hy + r * 0.75),
            (hx - r * 0.45, hy + r * 0.2), (hx - r * 0.6, hy - r * 0.3)]


def aide_hair(hx, hy, r):
    return [(hx - r * 1.0, hy - r * 0.1), (hx - r * 0.9, hy + r * 0.85), (hx + r * 0.1, hy + r * 1.1),
            (hx + r * 0.95, hy + r * 0.85), (hx + r * 0.9, hy + r * 0.6), (hx - r * 0.4, hy + r * 0.55),
            (hx - r * 0.6, hy - r * 0.2)]


def clipboard(pen, hand):
    x, y = hand
    pen.poly([(x - 0.02, y + 0.09), (x + 0.07, y + 0.09), (x + 0.07, y - 0.04), (x - 0.02, y - 0.04)],
             rgb("#b8864b"))
    pen.poly([(x - 0.005, y + 0.075), (x + 0.055, y + 0.075), (x + 0.055, y - 0.025), (x - 0.005, y - 0.025)],
             rgb("#ffffff"), ink=False)


LOOKS = {
    # Placeholder colours until the family sends photos (hair, skin and so on).
    "beth": dict(
        skin=rgb("#f2c7a5"), skin_dark=rgb("#d9a985"), hair=rgb("#7a4a2a"), brow=rgb("#5a3420"),
        top=rgb("#d8c18f"), sleeve=rgb("#d8c18f"), sleeve_dark=rgb("#bfa676"), forearm=rgb("#f2c7a5"),
        trousers=rgb("#6e5b3e"), trousers_dark=rgb("#5a4a32"), shoe=rgb("#4a3020"),
        belt=rgb("#4a2f1c"), strap=rgb("#5c3a1e"), satchel=rgb("#8a5a2b"), hammer=True,
        hat=fedora, hair_back=beth_hair, head=0.105, torso_w=0.16,
    ),
    "bertie": dict(
        skin=rgb("#f4cdb0"), skin_dark=rgb("#dcb091"), hair=rgb("#8a5a32"),
        top=rgb("#3f9a5b"), sleeve=rgb("#3f9a5b"), sleeve_dark=rgb("#327c49"),
        trousers=rgb("#3d5a8a"), trousers_dark=rgb("#324a72"), shoe=rgb("#e8e8e8"),
        backpack=rgb("#e0663a"), hair_top=bertie_hair, head=0.14, leg=0.36, torso=0.24, torso_w=0.17,
        limb=0.075, stride=0.11,
    ),
    "president": dict(
        skin=rgb("#f0c09a"), skin_dark=rgb("#d6a27c"), hair=rgb("#c9c9c9"), brow=rgb("#9a9a9a"),
        top=rgb("#22325c"), sleeve=rgb("#22325c"), sleeve_dark=rgb("#1a2748"), tie=rgb("#c8202f"),
        trousers=rgb("#22325c"), trousers_dark=rgb("#1a2748"), shoe=rgb("#151515"),
        hair_top=president_hair, head=0.108, torso_w=0.22, belt=None,
    ),
    "aide": dict(
        skin=rgb("#c99572"), skin_dark=rgb("#ad7c5c"), hair=rgb("#2a2a2a"),
        top=rgb("#8a8f99"), sleeve=rgb("#8a8f99"), sleeve_dark=rgb("#737882"), tie=rgb("#2f5fa8"),
        trousers=rgb("#5b606a"), trousers_dark=rgb("#4b5058"), shoe=rgb("#2a1c14"),
        hair_top=aide_hair, glasses=True, head=0.1, torso_w=0.14, prop_in_hand=clipboard,
    ),
}
HEIGHTS = {"beth": 200, "bertie": 150, "president": 205, "aide": 196}


def sheet(name):
    hpx = HEIGHTS[name]
    fw, fh = int(hpx * 0.9), int(hpx * 1.12)
    big = Image.new("RGBA", (fw * FRAMES * SS, fh * SS), (0, 0, 0, 0))
    for i in range(FRAMES):
        frame = Image.new("RGBA", (fw * SS, fh * SS), (0, 0, 0, 0))
        pen = Pen(frame, fw * SS * 0.48, fh * SS - 2 * SS, hpx * SS)
        if i == 0:
            person(pen, LOOKS[name])
        elif i <= 8:
            person(pen, LOOKS[name], phase=(i - 1) / 8)
        else:
            person(pen, LOOKS[name], talk=True)
        big.paste(frame, (i * fw * SS, 0))
    out = big.resize((fw * FRAMES, fh), Image.LANCZOS)
    path = ROOT / f"game/characters/{name}/{name}.png"
    path.parent.mkdir(parents=True, exist_ok=True)
    out.save(path)
    print("sheet", path.relative_to(ROOT), out.size)


# ------------------------------------------------------------ props/icons ----
def canvas(w, h):
    return Image.new("RGBA", (w * SS, h * SS), (0, 0, 0, 0))


def save(img, w, h, rel):
    path = ROOT / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    img.resize((w, h), Image.LANCZOS).save(path)
    print("drew", rel)


def draw_pebble(pen, cx, cy, calm=False):
    """A round granite pebble with googly eyes; fizzes with neutrino sparkles unless calm."""
    pen.ellipse((cx, cy), 0.42, 0.32, rgb("#a8a4a8"))
    for dx, dy, c in [(-0.2, 0.05, "#f0d6d0"), (0.15, -0.12, "#5a5458"), (0.05, 0.15, "#f0d6d0"),
                      (-0.05, -0.18, "#5a5458"), (0.25, 0.1, "#f0d6d0")]:
        pen.ellipse((cx + dx, cy + dy), 0.045, 0.035, rgb(c), ink=False)
    for ex in (-0.1, 0.12):
        pen.ellipse((cx + ex, cy + 0.08), 0.09, 0.1, rgb("#ffffff"))
        pen.dot((cx + ex + 0.03, cy + (0.05 if calm else 0.09)), 0.04, INK)
    if calm:
        pen.arc((cx, cy - 0.06), 0.1, 0.05, 20, 160, 0.02, INK)
    else:
        pen.ellipse((cx + 0.01, cy - 0.12), 0.06, 0.05, rgb("#7a2a2a"))
        for sx, sy in [(-0.5, 0.35), (0.5, 0.4), (0.0, 0.5), (-0.45, -0.1), (0.48, 0.0)]:
            star(pen, cx + sx, cy + sy, 0.07)


def star(pen, x, y, r, col="#ff4fd8"):
    pts = []
    for k in range(8):
        a = k * math.pi / 4
        rr = r if k % 2 == 0 else r * 0.35
        pts.append((x + rr * math.cos(a), y + rr * math.sin(a)))
    pen.poly(pts, rgb(col), ink=False)


def draw_bucket(pen, cx, cy, water=False):
    pen.poly([(cx - 0.32, cy + 0.3), (cx + 0.32, cy + 0.3), (cx + 0.24, cy - 0.32), (cx - 0.24, cy - 0.32)],
             rgb("#9fb0bd"))
    pen.ellipse((cx, cy + 0.3), 0.32, 0.08, rgb("#5d7cab") if water else rgb("#6f7f8c"))
    pen.line((cx - 0.3, cy + 0.06), (cx + 0.28, cy + 0.06), 0.02, rgb("#7d8d99"))
    pen.arc((cx, cy + 0.3), 0.3, 0.4, 180, 360, 0.025, INK)
    if water:
        pen.ellipse((cx + 0.08, cy + 0.31), 0.1, 0.025, rgb("#a8d4f0"), ink=False)


def icons():
    S = 80

    def icon(name, fn):
        img = canvas(S, S)
        pen = Pen(img, 0, S * SS, S * SS, outline=0.02)
        fn(pen)
        save(img, S, S, f"game/inventory_items/{name}/{name}.png")

    icon("rock_hammer", lambda p: (p.capsule((0.3, 0.15), (0.62, 0.75), 0.09, rgb("#8a5a2b")),
                                   p.poly([(0.38, 0.82), (0.86, 0.66), (0.9, 0.74), (0.45, 0.92)], rgb("#9aa3ab"))))
    icon("hand_lens", lambda p: (p.capsule((0.2, 0.2), (0.45, 0.45), 0.09, rgb("#2b2b2b")),
                                 p.ellipse((0.6, 0.6), 0.25, 0.25, rgb("#b8e0f5")),
                                 p.ellipse((0.53, 0.68), 0.07, 0.05, rgb("#ffffff"), ink=False)))
    icon("streak_plate", lambda p: (p.poly([(0.12, 0.3), (0.88, 0.3), (0.88, 0.7), (0.12, 0.7)], rgb("#fbf8f0")),
                                    p.line((0.25, 0.5), (0.55, 0.5), 0.03, rgb("#c7c0b0"))))
    icon("apple", lambda p: (p.ellipse((0.5, 0.45), 0.3, 0.28, rgb("#d6312f")),
                             p.capsule((0.5, 0.7), (0.55, 0.85), 0.04, rgb("#6b4a2a")),
                             p.ellipse((0.66, 0.8), 0.1, 0.05, rgb("#4f9a3a")),
                             p.ellipse((0.4, 0.55), 0.06, 0.08, rgb("#f08a80"), ink=False)))
    icon("bucket", lambda p: draw_bucket(p, 0.5, 0.45))
    icon("bucket_of_water", lambda p: draw_bucket(p, 0.5, 0.45, water=True))
    icon("pebble", lambda p: draw_pebble(p, 0.5, 0.45, calm=True))


def props():
    # The hopping pebble in the kettle-pond room: 2 frames side by side (fizzing, calm).
    w = 90
    img = canvas(w * 2, w)
    for k, calm in enumerate((False, True)):
        pen = Pen(img, k * w * SS, w * SS, w * SS, outline=0.02)
        draw_pebble(pen, 0.5, 0.36, calm=calm)
    save(img, w * 2, w, "game/rooms/kettle_pond/props/pebble/pebble.png")
    w = 80
    img = canvas(w, w)
    draw_bucket(Pen(img, 0, w * SS, w * SS, outline=0.02), 0.5, 0.4)
    save(img, w, w, "game/rooms/kettle_pond/props/bucket/bucket.png")


if __name__ == "__main__":
    for n in LOOKS:
        sheet(n)
    icons()
    props()
