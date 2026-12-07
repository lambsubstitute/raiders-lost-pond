"""Title screen: the kettle pond behind a pulp-adventure title.

    python3 tools/title.py      (after the kettle_pond render exists)

Writes game/rooms/title/props/bg_title.png.
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
FONT = "/System/Library/Fonts/Supplemental/Impact.ttf"
FONT2 = "/System/Library/Fonts/Supplemental/Arial Black.ttf"
INK = (28, 20, 24)


def outlined(d, xy, text, font, fill, stroke=8, anchor="mm"):
    d.text((xy[0] + 6, xy[1] + 8), text, font=font, fill=(0, 0, 0, 120), anchor=anchor, stroke_width=stroke,
           stroke_fill=(0, 0, 0, 120))
    d.text(xy, text, font=font, fill=fill, anchor=anchor, stroke_width=stroke, stroke_fill=INK)


def main():
    bg = Image.open(ROOT / "art/renders/kettle_pond.png").convert("RGB")
    bg = ImageEnhance.Brightness(bg.filter(ImageFilter.GaussianBlur(3))).enhance(0.8)
    # warm sunset wash
    wash = Image.new("RGB", bg.size, (255, 150, 60))
    img = Image.blend(bg, wash, 0.28).convert("RGBA")
    over = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(over)
    # sunburst behind the title
    cx, cy = 640, 250
    import math
    for k in range(24):
        a0, a1 = k * 15, k * 15 + 7
        pts = [(cx, cy)] + [(cx + 1400 * math.cos(math.radians(a)), cy + 1400 * math.sin(math.radians(a)))
                            for a in (a0, a1)]
        d.polygon(pts, fill=(255, 220, 120, 45))
    outlined(d, (640, 150), "RAIDERS OF THE", ImageFont.truetype(FONT, 76), (255, 214, 90))
    outlined(d, (640, 270), "LOST POND", ImageFont.truetype(FONT, 170), (255, 196, 60), stroke=10)
    outlined(d, (640, 385), "A DR BETH ADVENTURE", ImageFont.truetype(FONT2, 34), (255, 245, 225), stroke=5)
    outlined(d, (640, 640), "Made for Beth and Bertie, Christmas 2026", ImageFont.truetype(FONT2, 26), (255, 255, 255),
             stroke=4)
    img.alpha_composite(over)
    out = ROOT / "game/rooms/title/props/bg_title.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    img.convert("RGB").save(out)
    print("drew", out.relative_to(ROOT))


if __name__ == "__main__":
    main()
