"""The crisis-room wall screen: a cartoon world map with rock-alert markers.

    python3 tools/world_map.py

Writes art/world_map.png (used as an image texture by tools/blender/crisis_room.py).
Continents are rough hand-placed blobs, not real outlines: it's a cartoon screen.
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
W, H = 1600, 900
FONT = "/System/Library/Fonts/Supplemental/Arial Black.ttf"

CONTINENTS = [
    # North America
    [(170, 190), (300, 150), (430, 170), (520, 230), (470, 300), (420, 330), (380, 420), (330, 460), (300, 420),
     (240, 360), (200, 300), (150, 260)],
    # South America
    [(380, 480), (450, 470), (520, 520), (500, 620), (450, 720), (420, 780), (400, 700), (370, 580)],
    # Europe
    [(740, 190), (820, 170), (880, 200), (860, 260), (800, 290), (760, 270), (730, 230)],
    # Africa
    [(760, 320), (870, 310), (930, 380), (920, 480), (870, 600), (830, 640), (800, 560), (760, 450), (730, 380)],
    # Asia
    [(880, 170), (1050, 140), (1250, 160), (1380, 220), (1350, 300), (1260, 360), (1150, 420), (1050, 400),
     (960, 340), (900, 260)],
    # Australia
    [(1220, 560), (1330, 540), (1400, 590), (1380, 660), (1290, 680), (1220, 640)],
    # Greenland
    [(560, 110), (640, 100), (660, 150), (610, 190), (560, 160)],
]
ALERTS = [(300, 250), (450, 600), (800, 230), (850, 450), (1100, 260), (1300, 610), (1200, 330), (600, 140),
          (360, 380)]


def main():
    img = Image.new("RGB", (W, H), (14, 40, 78))
    d = ImageDraw.Draw(img)
    for x in range(0, W, 80):
        d.line([(x, 0), (x, H)], fill=(24, 58, 104), width=2)
    for y in range(0, H, 80):
        d.line([(0, y), (W, y)], fill=(24, 58, 104), width=2)
    for c in CONTINENTS:
        d.polygon(c, fill=(62, 168, 120), outline=(150, 230, 190), width=5)
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    g = ImageDraw.Draw(glow)
    for x, y in ALERTS:
        g.ellipse([x - 46, y - 46, x + 46, y + 46], fill=(255, 60, 50, 110))
    glow = glow.filter(ImageFilter.GaussianBlur(10))
    img.paste(glow, (0, 0), glow)
    for x, y in ALERTS:
        d.ellipse([x - 18, y - 18, x + 18, y + 18], fill=(255, 80, 60), outline=(255, 230, 200), width=4)
    f = ImageFont.truetype(FONT, 64)
    d.rectangle([0, 0, W, 100], fill=(170, 20, 30))
    d.text((W // 2, 50), "GLOBAL ROCK ALERT", font=f, fill=(255, 240, 200), anchor="mm")
    f2 = ImageFont.truetype(FONT, 36)
    d.rectangle([0, H - 70, W, H], fill=(10, 24, 50))
    d.text((W // 2, H - 35), "HOPPING ROCKS REPORTED: 47 COUNTRIES AND RISING", font=f2, fill=(255, 200, 80),
           anchor="mm")
    out = ROOT / "art" / "world_map.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    img.save(out)
    print("drew", out.relative_to(ROOT))


if __name__ == "__main__":
    main()
