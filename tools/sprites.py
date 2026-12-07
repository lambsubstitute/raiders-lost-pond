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

from PIL import Image, ImageDraw, ImageFont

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


def lehmann_hair(hx, hy, r):
    """Inge Lehmann: short, soft, wavy silver hair, swept back, down to the jaw at the back."""
    return [(hx - r * 1.05, hy - r * 0.75), (hx - r * 1.2, hy - r * 0.1), (hx - r * 1.1, hy + r * 0.6),
            (hx - r * 0.6, hy + r * 1.12), (hx + r * 0.2, hy + r * 1.22), (hx + r * 0.85, hy + r * 0.98),
            (hx + r * 1.08, hy + r * 0.55), (hx + r * 0.6, hy + r * 0.66), (hx + r * 0.15, hy + r * 0.5),
            (hx - r * 0.3, hy + r * 0.2), (hx - r * 0.5, hy - r * 0.35), (hx - r * 0.7, hy - r * 0.8)]


def lehmann_waves(pen, hx, hy, r):
    """Soft waves in Inge Lehmann's hair."""
    for cx, cy, a0, a1 in ((-0.55, 0.55, 20, 160), (0.15, 0.8, 20, 150), (-0.85, -0.1, 70, 200)):
        pen.arc((hx + r * cx, hy + r * cy), r * 0.35, r * 0.22, a0, a1, 0.006, rgb("#a8a39b"))


def oat_box(pen, hand):
    """One of the oatmeal boxes Inge Lehmann kept her earthquake record cards in."""
    x, y = hand[0] + 0.03, hand[1]
    for k in range(3):  # record cards poking out of the top
        pen.poly([(x - 0.03 + k * 0.03, y + 0.14), (x - 0.008 + k * 0.03, y + 0.14),
                  (x - 0.008 + k * 0.03, y + 0.09), (x - 0.03 + k * 0.03, y + 0.09)], rgb("#fbf7ec"))
    pen.poly([(x - 0.045, y + 0.1), (x + 0.07, y + 0.1), (x + 0.07, y - 0.07), (x - 0.045, y - 0.07)],
             rgb("#e0a640"))
    pen.poly([(x - 0.045, y + 0.035), (x + 0.07, y + 0.035), (x + 0.07, y - 0.015), (x - 0.045, y - 0.015)],
             rgb("#c0392b"), ink=False)


def gnome_hat_and_beard(pen, hx, hy, r):
    """Grumbold: a tall floppy red hat and a long white beard (tucked into his belt)."""
    pen.poly([(hx - r * 1.1, hy - r * 0.15), (hx + r * 1.15, hy - r * 0.05), (hx + r * 0.8, hy - r * 1.6),
              (hx + r * 0.25, hy - r * 2.3), (hx - r * 0.35, hy - r * 1.7)], rgb("#f2f0ea"))
    pen.poly([(hx - r * 1.15, hy + r * 0.45), (hx + r * 1.1, hy + r * 0.5), (hx + r * 0.6, hy + r * 1.4),
              (hx - r * 0.3, hy + r * 2.6), (hx - r * 1.4, hy + r * 3.0), (hx - r * 0.75, hy + r * 1.5)],
             rgb("#c8302a"))
    pen.ellipse((hx + r * 0.95, hy - r * 0.08), r * 0.3, r * 0.26, rgb("#f0a890"))


def gneiss_hair(hx, hy, r):
    """Wild, spiky black hair."""
    pts = [(hx - r * 1.0, hy - r * 0.2)]
    for k in range(9):
        a = math.pi * (0.95 - k * 0.11)
        rr = r * (1.55 if k % 2 == 0 else 1.05)
        pts.append((hx - r * 0.15 + rr * math.cos(a), hy + r * 0.2 + rr * math.sin(a)))
    pts += [(hx + r * 0.9, hy + r * 0.55), (hx + r * 0.2, hy + r * 0.65), (hx - r * 0.5, hy + r * 0.1)]
    return pts


def gneiss_goggles(pen, hx, hy, r):
    """A grey streak in the hair and goggles pushed up on the forehead."""
    pen.line((hx - r * 0.5, hy + r * 1.1), (hx + r * 0.1, hy + r * 1.6), 0.01, rgb("#d8d8d8"))
    pen.line((hx - r * 0.9, hy + r * 0.62), (hx + r * 0.95, hy + r * 0.72), 0.012, rgb("#3a3a3a"))
    pen.ellipse((hx + r * 0.55, hy + r * 0.75), r * 0.28, r * 0.24, rgb("#8fe8b0"))


def clipboard(pen, hand):
    x, y = hand
    pen.poly([(x - 0.02, y + 0.09), (x + 0.07, y + 0.09), (x + 0.07, y - 0.04), (x - 0.02, y - 0.04)],
             rgb("#b8864b"))
    pen.poly([(x - 0.005, y + 0.075), (x + 0.055, y + 0.075), (x + 0.055, y - 0.025), (x - 0.005, y - 0.025)],
             rgb("#ffffff"), ink=False)


LOOKS = {
    # Beth's white-blonde hair is from a photo; the rest are placeholder colours until more arrive.
    "beth": dict(
        skin=rgb("#f2c7a5"), skin_dark=rgb("#d9a985"), hair=rgb("#efebe2"), brow=rgb("#b3a58e"),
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
    "grumbold": dict(  # knee-high gnome
        skin=rgb("#f0c4a4"), skin_dark=rgb("#d6a585"), hair=rgb("#f2f0ea"), brow=rgb("#e0ded8"),
        top=rgb("#3d6b45"), sleeve=rgb("#3d6b45"), sleeve_dark=rgb("#30573a"), belt=rgb("#5a3a20"),
        trousers=rgb("#6b4a2a"), trousers_dark=rgb("#573c22"), shoe=rgb("#3a2414"),
        hat=gnome_hat_and_beard, head=0.17, leg=0.24, torso=0.24, torso_w=0.26, limb=0.09, stride=0.08,
    ),
    "gneiss": dict(  # the villain: lab coat, wild hair, goggles
        skin=rgb("#e8c2a6"), skin_dark=rgb("#cfa486"), hair=rgb("#1f1b22"), brow=rgb("#1f1b22"),
        top=rgb("#f2f2ee"), sleeve=rgb("#f2f2ee"), sleeve_dark=rgb("#d6d6d0"), tie=rgb("#6a2a8a"),
        trousers=rgb("#4a2a5a"), trousers_dark=rgb("#3a2048"), shoe=rgb("#151515"),
        hair_top=gneiss_hair, hat=gneiss_goggles, head=0.1, torso_w=0.18,
    ),
    "curator": dict(  # Inge Lehmann, Danish seismologist: silver hair, dark blue dress, an oatmeal box of cards
        skin=rgb("#f3cdb4"), skin_dark=rgb("#d9af93"), hair=rgb("#d9d6d0"), brow=rgb("#a8a39b"),
        top=rgb("#2f3d63"), sleeve=rgb("#2f3d63"), sleeve_dark=rgb("#25314f"), tie=None, belt=None,
        trousers=rgb("#2f3d63"), trousers_dark=rgb("#25314f"), shoe=rgb("#2a1c14"),
        hair_top=lehmann_hair, hat=lehmann_waves, head=0.102, torso_w=0.17, prop_in_hand=oat_box,
    ),
}
HEIGHTS = {"beth": 200, "bertie": 150, "president": 205, "aide": 196, "curator": 192, "grumbold": 100, "gneiss": 196}


HEADROOM = {"grumbold": 1.5}  # frame height / figure height; the gnome's hat is tall


def sheet(name):
    hpx = HEIGHTS[name]
    fw, fh = int(hpx * 0.9), int(hpx * HEADROOM.get(name, 1.12))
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


def draw_coin(pen, cx, cy, r=0.3):
    pen.ellipse((cx, cy), r, r, rgb("#c87533"))
    pen.ellipse((cx, cy), r * 0.75, r * 0.75, rgb("#d98b45"), ink=False)
    pen.ellipse((cx - r * 0.3, cy + r * 0.35), r * 0.2, r * 0.12, rgb("#f0b47a"), ink=False)


def draw_penknife(pen, cx, cy):
    pen.poly([(cx - 0.12, cy - 0.02), (cx + 0.38, cy + 0.32), (cx + 0.3, cy + 0.38), (cx - 0.16, cy + 0.08)],
             rgb("#c9d1d8"))
    pen.capsule((cx - 0.35, cy - 0.2), (cx - 0.05, cy + 0.04), 0.13, rgb("#c8202f"))
    pen.poly([(cx - 0.22, cy - 0.07), (cx - 0.17, cy - 0.12), (cx - 0.13, cy - 0.07), (cx - 0.17, cy - 0.03)],
             rgb("#ffffff"), ink=False)


# crystal looks: (body, light facet, shape)
CRYSTALS = {
    "milky": ("#ece6da", "#ffffff", "slab"),
    "purple": ("#9a5fd0", "#cfa8f0", "cube"),
    "clear": ("#d6eef8", "#ffffff", "prism"),
}


def draw_crystal(pen, cx, cy, kind, s=1.0, label=None):
    body, light, shape = CRYSTALS[kind]
    if shape == "slab":  # gypsum: flat, pearly blade
        pen.poly([(cx - 0.3 * s, cy - 0.18 * s), (cx + 0.18 * s, cy - 0.25 * s), (cx + 0.32 * s, cy + 0.12 * s),
                  (cx - 0.12 * s, cy + 0.26 * s)], rgb(body))
        pen.line((cx - 0.18 * s, cy - 0.1 * s), (cx + 0.15 * s, cy + 0.12 * s), 0.02 * s, rgb(light))
    elif shape == "cube":  # fluorite: cubes
        pen.poly([(cx - 0.25 * s, cy - 0.25 * s), (cx + 0.15 * s, cy - 0.25 * s), (cx + 0.15 * s, cy + 0.15 * s),
                  (cx - 0.25 * s, cy + 0.15 * s)], rgb(body))
        pen.poly([(cx - 0.25 * s, cy + 0.15 * s), (cx - 0.1 * s, cy + 0.28 * s), (cx + 0.3 * s, cy + 0.28 * s),
                  (cx + 0.15 * s, cy + 0.15 * s)], rgb(light))
        pen.poly([(cx + 0.15 * s, cy - 0.25 * s), (cx + 0.3 * s, cy - 0.12 * s), (cx + 0.3 * s, cy + 0.28 * s),
                  (cx + 0.15 * s, cy + 0.15 * s)], rgb("#7a45ad"))
    else:  # quartz: hexagonal prism with a point
        pen.poly([(cx - 0.14 * s, cy - 0.3 * s), (cx + 0.14 * s, cy - 0.3 * s), (cx + 0.14 * s, cy + 0.12 * s),
                  (cx, cy + 0.36 * s), (cx - 0.14 * s, cy + 0.12 * s)], rgb(body))
        pen.poly([(cx - 0.14 * s, cy - 0.3 * s), (cx - 0.03 * s, cy - 0.3 * s), (cx - 0.03 * s, cy + 0.14 * s),
                  (cx, cy + 0.36 * s), (cx - 0.14 * s, cy + 0.12 * s)], rgb(light), ink=False)
    if label:
        tag(pen, cx + 0.22 * s, cy - 0.28 * s, label, s)


def tag(pen, x, y, text, s=1.0):
    """A little white label with a number on it."""
    pen.ellipse((x, y), 0.13 * s, 0.13 * s, rgb("#fff5c8"))
    fnt = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Black.ttf", round(0.17 * s * pen.h))
    px, py = pen.p(x, y)
    pen.d.text((px, py), text, font=fnt, fill=INK, anchor="mm")


def draw_sniffer(pen, cx, cy, on=False):
    """Dr Gneiss's Neutrino Sniffer: a box with a dish, a dial and an empty crystal socket."""
    pen.poly([(cx - 0.35, cy - 0.2), (cx + 0.3, cy - 0.2), (cx + 0.3, cy + 0.15), (cx - 0.35, cy + 0.15)],
             rgb("#6b7d5a"))
    pen.capsule((cx + 0.15, cy + 0.15), (cx + 0.22, cy + 0.32), 0.03, rgb("#555555"))
    pen.ellipse((cx + 0.24, cy + 0.36), 0.16, 0.06, rgb("#c9d1d8"))
    pen.ellipse((cx - 0.15, cy - 0.02), 0.11, 0.11, rgb("#fffbe8"))
    ang = math.radians(135 if on else 200)
    pen.line((cx - 0.15, cy - 0.02), (cx - 0.15 + 0.09 * math.cos(ang), cy - 0.02 + 0.09 * math.sin(ang)), 0.02,
             rgb("#c8202f"))
    pen.ellipse((cx + 0.12, cy - 0.05), 0.06, 0.06, rgb("#7aff6a") if on else rgb("#3a3a3a"))
    if on:
        draw_crystal(pen, cx - 0.42, cy + 0.12, "clear", 0.35)
        for k in range(3):
            pen.arc((cx + 0.24, cy + 0.36), 0.22 + k * 0.08, 0.12 + k * 0.05, 200, 340, 0.015, rgb("#7aff6a"))


def draw_ice_axe(pen):
    pen.capsule((0.3, 0.12), (0.58, 0.8), 0.07, rgb("#2f5fa8"))
    pen.poly([(0.32, 0.78), (0.6, 0.86), (0.88, 0.7), (0.62, 0.8), (0.56, 0.72)], rgb("#c9d1d8"))
    pen.poly([(0.32, 0.78), (0.18, 0.86), (0.2, 0.72)], rgb("#c9d1d8"))


def draw_page(pen, cx, cy, s=1.0):
    pen.poly([(cx - 0.28 * s, cy - 0.34 * s), (cx + 0.26 * s, cy - 0.3 * s), (cx + 0.3 * s, cy + 0.34 * s),
              (cx - 0.24 * s, cy + 0.32 * s)], rgb("#f4ecd2"))
    for k in range(5):
        y = cy + (0.2 - k * 0.1) * s
        pen.line((cx - 0.17 * s, y), (cx + 0.17 * s, y + 0.01 * s), 0.015 * s, rgb("#7a6a5a"))
    pen.ellipse((cx + 0.12 * s, cy - 0.22 * s), 0.06 * s, 0.06 * s, rgb("#3fae5a"), ink=False)


ROCKS = {"basalt": "basalt", "sandstone": "sandstone", "gneiss": "gneiss_rock"}  # kind -> file name


def draw_rock(pen, cx, cy, kind, s=1.0):
    """Three rock types for Gneiss's Rock Cycle Lock."""
    if kind == "basalt":  # a chunk of hexagonal column: dark, fine-grained
        top = [(cx + 0.22 * s * math.cos(a), cy + 0.12 * s + 0.08 * s * math.sin(a))
               for a in [k * math.pi / 3 for k in range(6)]]
        pen.poly([(cx - 0.22 * s, cy + 0.12 * s), (cx - 0.22 * s, cy - 0.2 * s), (cx - 0.11 * s, cy - 0.26 * s),
                  (cx + 0.11 * s, cy - 0.26 * s), (cx + 0.22 * s, cy - 0.2 * s), (cx + 0.22 * s, cy + 0.12 * s)],
                 rgb("#34343a"))
        pen.poly(top, rgb("#55555e"))
    elif kind == "sandstone":  # a layered block
        pen.poly([(cx - 0.3 * s, cy - 0.2 * s), (cx + 0.3 * s, cy - 0.2 * s), (cx + 0.26 * s, cy + 0.18 * s),
                  (cx - 0.28 * s, cy + 0.2 * s)], rgb("#d9a86a"))
        for k, c in enumerate(("#c48a50", "#e8c48a", "#b97a44")):
            y = cy - 0.1 * s + k * 0.1 * s
            pen.line((cx - 0.28 * s, y), (cx + 0.27 * s, y + 0.01 * s), 0.025 * s, rgb(c))
    else:  # gneiss: stripy, banded
        pen.ellipse((cx, cy), 0.3 * s, 0.2 * s, rgb("#c9c2bc"))
        for k, c in enumerate(("#3a3436", "#e8e2dc", "#3a3436", "#b8a08a")):
            y = cy - 0.1 * s + k * 0.065 * s
            pen.arc((cx, y - 0.1 * s), 0.24 * s, 0.1 * s, 200, 340, 0.02 * s, rgb(c))


def draw_clay(pen, cx, cy, s=1.0):
    """A lump of grey-blue Ice Age clay, smooth and sticky."""
    pen.ellipse((cx, cy), 0.3 * s, 0.24 * s, rgb("#8e9aa6"))
    pen.ellipse((cx - 0.1 * s, cy + 0.08 * s), 0.08 * s, 0.05 * s, rgb("#b8c4ce"), ink=False)
    pen.arc((cx + 0.04 * s, cy - 0.02 * s), 0.14 * s, 0.08 * s, 20, 160, 0.015 * s, rgb("#6e7a86"))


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
    icon("coin", lambda p: draw_coin(p, 0.5, 0.5))
    icon("penknife", lambda p: draw_penknife(p, 0.5, 0.45))
    for kind in CRYSTALS:
        icon(f"crystal_{kind}", lambda p, k=kind: draw_crystal(p, 0.48, 0.48, k, 1.1))
    for name, kind, num in (("gypsum", "milky", "2"), ("fluorite", "purple", "4"), ("quartz", "clear", "7")):
        icon(name, lambda p, k=kind, n=num: draw_crystal(p, 0.45, 0.45, k, 1.0, label=n))
    icon("quartz_point", lambda p: draw_crystal(p, 0.5, 0.48, "clear", 1.2))
    icon("sniffer", lambda p: draw_sniffer(p, 0.52, 0.42, on=True))
    icon("ice_axe", draw_ice_axe)
    icon("diary_page", lambda p: draw_page(p, 0.5, 0.5))
    for kind in ROCKS:
        icon(ROCKS[kind], lambda p, k=kind: draw_rock(p, 0.5, 0.45, k, 1.3))
    icon("ice_age_clay", lambda p: draw_clay(p, 0.5, 0.45, 1.3))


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
    museum_props()


def museum_props():
    hall = "game/rooms/grand_hall/props"
    # Ichthyosaur skeleton on its board, 2 frames: wiggling one way, then the other.
    w, h = 300, 130
    img = canvas(w * 2, h)
    bone = rgb("#efe4c8")
    for k, sway in enumerate((1, -1)):
        pen = Pen(img, k * w * SS, h * SS, h * SS, outline=0.012)
        pts = [(0.25 + i * 0.13, 0.55 + sway * 0.12 * math.sin(i * 0.7 + 0.5)) for i in range(14)]
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            pen.capsule((x0, y0), (x1, y1), 0.035, bone)
        for i, (x, y) in enumerate(pts[1:11]):
            for dy in (0.14, -0.14):
                pen.capsule((x, y), (x - 0.04, y + dy * (1 - i / 14)), 0.022, bone)
        hx, hy = pts[0]
        pen.poly([(hx + 0.05, hy + 0.12), (hx - 0.12, hy + 0.08), (hx - 0.24, hy + 0.0), (hx - 0.12, hy - 0.08),
                  (hx + 0.05, hy - 0.1)], bone)
        pen.ellipse((hx - 0.03, hy + 0.03), 0.045, 0.045, rgb("#5a4a3a"))
        tx, ty = pts[-1]
        pen.poly([(tx, ty), (tx + 0.16, ty + 0.18), (tx + 0.08, ty), (tx + 0.16, ty - 0.18)], bone)
        for fx, fy in (pts[3], pts[8]):
            pen.poly([(fx, fy - 0.03), (fx - 0.1, fy - 0.24), (fx + 0.06, fy - 0.16)], bone)
    save(img, w * 2, h, f"{hall}/ichthyosaur/ichthyosaur.png")

    # Mohs display case: 10 numbered slots; 8 frames, frame = bitmask of the three refilled slots
    # (bit 0 gypsum in slot 2, bit 1 fluorite in slot 4, bit 2 quartz in slot 7).
    w, h = 160, 92
    img = canvas(w * 8, h)
    fixed = {1: "#e9e0d8", 3: "#f2f0ee", 5: "#7cc0c9", 6: "#e8b7a0", 8: "#f2d06b", 9: "#5a7fd8", 10: "#e6f6ff"}
    for f in range(8):
        pen = Pen(img, f * w * SS, h * SS, h * SS, outline=0.015)
        pen.poly([(0.05, 0.02), (1.69, 0.02), (1.69, 0.9), (0.05, 0.9)], rgb("#cfe7ef", 210))
        pen.poly([(0.05, 0.02), (1.69, 0.02), (1.69, 0.12), (0.05, 0.12)], rgb("#8a6a3f"))
        for i in range(10):
            x = 0.17 + (i % 5) * 0.35
            y = 0.68 if i < 5 else 0.3
            pen.ellipse((x, y - 0.1), 0.13, 0.03, rgb("#5a4632"), ink=False)
            n = i + 1
            filled = {2: f & 1, 4: f & 2, 7: f & 4}
            if n in fixed:
                pen.ellipse((x, y), 0.08, 0.08, rgb(fixed[n]))
            elif filled[n]:
                draw_crystal(pen, x, y, {2: "milky", 4: "purple", 7: "clear"}[n], 0.35)
            else:
                pen.ellipse((x, y), 0.06, 0.06, rgb("#3a2e24"), ink=False)
            tag(pen, x + 0.11, y + 0.13, str(n), 0.5)
    save(img, w * 8, h, f"{hall}/mohs_case/mohs_case.png")

    # Security shutter over the lab door (door_px is 107 x 177).
    w, h = 116, 184
    img = canvas(w, h)
    pen = Pen(img, 0, h * SS, h * SS, outline=0.008)
    W_ = w / h
    pen.poly([(0.0, 0.0), (W_, 0.0), (W_, 1.0), (0.0, 1.0)], rgb("#9aa3ab"))
    for k in range(1, 18):
        pen.line((0.01, k / 18), (W_ - 0.01, k / 18), 0.008, rgb("#6f7880"))
    pen.poly([(0.12, 0.42), (W_ - 0.12, 0.42), (W_ - 0.12, 0.55), (0.12, 0.55)], rgb("#f2c84b"))
    fnt = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Black.ttf", round(0.06 * pen.h))
    pen.d.text(pen.p(W_ / 2, 0.485), "LOCKED", font=fnt, fill=INK, anchor="mm")
    save(img, w, h, f"{hall}/shutter/shutter.png")

    for kind in CRYSTALS:
        w = 44
        img = canvas(w, w)
        draw_crystal(Pen(img, 0, w * SS, w * SS, outline=0.03), 0.5, 0.42, kind, 1.0)
        save(img, w, w, f"{hall}/crystal_{kind}/crystal_{kind}.png")

    lab = "game/rooms/back_lab/props"
    w, h = 80, 60
    img = canvas(w * 2, h)
    for k, on in enumerate((False, True)):
        draw_sniffer(Pen(img, k * w * SS, h * SS, h * SS, outline=0.02), 0.68, 0.4, on=on)
    save(img, w * 2, h, f"{lab}/sniffer/sniffer.png")
    for name, label in (("tray_quartz", "quartz?"), ("tray_spar", "calcite?")):
        w, h = 44, 46
        img = canvas(w, h)
        pen = Pen(img, 0, h * SS, h * SS, outline=0.03)
        pen.poly([(0.08, 0.02), (0.88, 0.02), (0.88, 0.2), (0.08, 0.2)], rgb("#fffbe8"))
        fnt = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial.ttf", round(0.15 * pen.h))
        pen.d.text(pen.p(0.48, 0.11), label, font=fnt, fill=INK, anchor="mm")
        if name == "tray_quartz":
            draw_crystal(pen, 0.48, 0.55, "clear", 0.8)
        else:  # calcite: a clear rhomb
            pen.poly([(0.2, 0.3), (0.62, 0.3), (0.8, 0.75), (0.38, 0.75)], rgb("#e8f6fb"))
            pen.line((0.3, 0.4), (0.5, 0.62), 0.02, rgb("#ffffff"))
        save(img, w, h, f"{lab}/{name}/{name}.png")
    iceland_props()


def iceland_props():
    cave = "game/rooms/ice_cave/props"
    # The diary page, frozen into a lump of ice in the ash wall.
    w, h = 56, 56
    img = canvas(w, h)
    pen = Pen(img, 0, h * SS, h * SS, outline=0.025)
    pen.poly([(0.08, 0.06), (0.9, 0.1), (0.95, 0.85), (0.12, 0.92)], rgb("#bfe6f7", 230))
    draw_page(pen, 0.5, 0.48, 0.9)
    pen.line((0.2, 0.75), (0.45, 0.85), 0.03, rgb("#ffffff", 200))
    save(img, w, h, f"{cave}/frozen_page/frozen_page.png")
    # Gneiss's steel door, 2 frames: shut (with keypad) and open (beam light pouring out).
    w, h = 108, 176
    img = canvas(w * 2, h)
    W_ = w / h
    fnt = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Black.ttf", round(0.09 * h * SS))
    for k in range(2):
        pen = Pen(img, k * w * SS, h * SS, h * SS, outline=0.008)
        if k == 0:
            pen.poly([(0.0, 0.0), (W_, 0.0), (W_, 1.0), (0.0, 1.0)], rgb("#8a9098"))
            for x in (0.06, W_ - 0.06):
                for y in (0.06, 0.5, 0.94):
                    pen.dot((x, y), 0.012, rgb("#5a6068"))
            pen.ellipse((W_ / 2, 0.7), 0.15, 0.15, rgb("#c8302a"))
            pen.d.text(pen.p(W_ / 2, 0.7), "G", font=fnt, fill=(255, 245, 220, 255), anchor="mm")
            pen.poly([(W_ - 0.2, 0.36), (W_ - 0.06, 0.36), (W_ - 0.06, 0.52), (W_ - 0.2, 0.52)], rgb("#2a2a30"))
            for i in range(3):
                for j in range(3):
                    pen.dot((W_ - 0.17 + i * 0.04, 0.4 + j * 0.04), 0.01, rgb("#7aff6a"))
        else:
            pen.poly([(0.0, 0.0), (W_, 0.0), (W_, 1.0), (0.0, 1.0)], rgb("#9cffc8"))
            pen.poly([(0.08, 0.0), (W_ - 0.08, 0.0), (W_ - 0.18, 0.9), (0.18, 0.9)], rgb("#e8fff2"), ink=False)
            pen.poly([(0.0, 0.0), (0.12, 0.04), (0.12, 0.96), (0.0, 1.0)], rgb("#8a9098"))
    save(img, w * 2, h, f"{cave}/steel_door/steel_door.png")
    lair_props()


def lair_props():
    lair = "game/rooms/lair/props"
    for kind, name in ROCKS.items():
        w = 56
        img = canvas(w, w)
        draw_rock(Pen(img, 0, w * SS, w * SS, outline=0.03), 0.5, 0.32, kind, 1.3)
        save(img, w, w, f"{lair}/{name}/{name}.png")
    # The Rock Cycle Lock: three sockets (volcano: igneous, layers: sedimentary, squeeze:
    # metamorphic). 8 frames, frame = bitmask of filled sockets (1 basalt, 2 sandstone, 4 gneiss).
    w, h = 120, 64
    img = canvas(w * 8, h)
    for f in range(8):
        pen = Pen(img, f * w * SS, h * SS, h * SS, outline=0.02)
        W_ = w / h
        pen.poly([(0.04, 0.04), (W_ - 0.04, 0.04), (W_ - 0.04, 0.96), (0.04, 0.96)], rgb("#3a3e46"))
        for i, kind in enumerate(ROCKS):
            x = 0.32 + i * 0.6
            filled = f & (1 << i)
            pen.ellipse((x, 0.38), 0.22, 0.22, rgb("#7aff6a") if filled else rgb("#1a1c20"))
            if filled:
                draw_rock(pen, x, 0.36, kind, 0.6)
            # symbol above each socket
            if i == 0:
                pen.poly([(x - 0.12, 0.66), (x + 0.12, 0.66), (x + 0.03, 0.86), (x - 0.03, 0.86)], rgb("#e8643a"))
            elif i == 1:
                for k in range(3):
                    pen.line((x - 0.13, 0.68 + k * 0.07), (x + 0.13, 0.68 + k * 0.07), 0.03, rgb("#e8c48a"))
            else:
                pen.line((x - 0.16, 0.76), (x - 0.04, 0.76), 0.03, rgb("#8fd0ff"))
                pen.line((x + 0.04, 0.76), (x + 0.16, 0.76), 0.03, rgb("#8fd0ff"))
                pen.poly([(x - 0.04, 0.82), (x, 0.76), (x - 0.04, 0.7)], rgb("#8fd0ff"), ink=False)
                pen.poly([(x + 0.04, 0.82), (x, 0.76), (x + 0.04, 0.7)], rgb("#8fd0ff"), ink=False)
    save(img, w * 8, h, f"{lair}/lock_panel/lock_panel.png")
    # The steering lever, 2 frames: forward (WALK) and pulled back (STOP).
    w, h = 64, 80
    img = canvas(w * 2, h)
    for k in range(2):
        pen = Pen(img, k * w * SS, h * SS, h * SS, outline=0.02)
        pen.poly([(0.15, 0.02), (0.65, 0.02), (0.65, 0.2), (0.15, 0.2)], rgb("#3a3e46"))
        tip = (0.62, 0.8) if k == 0 else (0.18, 0.8)
        pen.capsule((0.4, 0.18), tip, 0.05, rgb("#9aa3ab"))
        pen.ellipse(tip, 0.09, 0.09, rgb("#c8302a"))
        fnt = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Black.ttf", round(0.1 * pen.h))
        pen.d.text(pen.p(0.4, 0.11), "WALK" if k == 0 else "STOP", font=fnt, fill=(255, 245, 220, 255), anchor="mm")
    save(img, w * 2, h, f"{lair}/lever/lever.png")
    finale_props()


def finale_props():
    # Beth's logging table at the pond, 3 frames: empty, the pond core laid out on it, and the
    # core with the Ice Age clay cut out of its bottom end. The core reads top (left) to bottom:
    # brown varves, the black 2010 ash band, a pale dry-spell band, more varves, grey Ice Age clay.
    w, h = 230, 80
    img = canvas(w * 3, h)
    W_ = w / h
    for f in range(3):
        pen = Pen(img, f * w * SS, h * SS, h * SS, outline=0.02)
        for x in (0.25, W_ - 0.25):  # trestle legs
            pen.capsule((x - 0.08, 0.02), (x + 0.04, 0.5), 0.05, rgb("#7a5230"))
            pen.capsule((x + 0.08, 0.02), (x - 0.04, 0.5), 0.05, rgb("#7a5230"))
        pen.poly([(0.06, 0.5), (W_ - 0.06, 0.5), (W_ - 0.06, 0.6), (0.06, 0.6)], rgb("#a8743f"))
        if f == 0:
            continue
        x0, x1, y0, y1 = 0.16, W_ - 0.16, 0.62, 0.82
        clay_x = x1 - 0.5
        pen.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], rgb("#9aa3ab"))  # the core liner
        pen.poly([(x0 + 0.02, y0 + 0.03), (clay_x, y0 + 0.03), (clay_x, y1 - 0.03), (x0 + 0.02, y1 - 0.03)],
                 rgb("#7a5a3c"), ink=False)
        x = x0 + 0.04
        k = 0
        while x < clay_x - 0.01:  # varves: light summer silt, dark winter mud
            pen.line((x, y0 + 0.03), (x, y1 - 0.03), 0.012, rgb("#c9a878" if k % 2 else "#4e3624"))
            x += 0.028
            k += 1
        pen.poly([(0.42, y0 + 0.03), (0.46, y0 + 0.03), (0.46, y1 - 0.03), (0.42, y1 - 0.03)], rgb("#1c1a1c"),
                 ink=False)  # the ash band
        pen.poly([(1.2, y0 + 0.03), (1.3, y0 + 0.03), (1.3, y1 - 0.03), (1.2, y1 - 0.03)], rgb("#efe6cf"),
                 ink=False)  # the pale band
        if f == 1:  # the grey clay
            pen.poly([(clay_x, y0 + 0.03), (x1 - 0.02, y0 + 0.03), (x1 - 0.02, y1 - 0.03), (clay_x, y1 - 0.03)],
                     rgb("#8e9aa6"), ink=False)
        else:
            pen.poly([(clay_x, y0 + 0.03), (x1 - 0.02, y0 + 0.03), (x1 - 0.02, y1 - 0.03), (clay_x, y1 - 0.03)],
                     rgb("#5a6068"), ink=False)
            pen.ellipse((clay_x + 0.06, (y0 + y1) / 2), 0.04, 0.06, rgb("#8e9aa6"), ink=False)
    save(img, w * 3, h, "game/rooms/pond_finale/props/core_table/core_table.png")


if __name__ == "__main__":
    for n in LOOKS:
        sheet(n)
    icons()
    props()
