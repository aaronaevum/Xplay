#!/usr/bin/env python3
"""Generate the 1024x1024 App Icon for Xplay.

Design: an "X" letterform as the whole mark.
- Deep green-black vertical gradient background (from the app's dark
  green accent family).
- Two thick rounded strokes crossing to form a bold X: the
  back stroke is the app's dark green brightened (#3E9B63), the front
  stroke is clean off-white, so the crossing reads instantly.
- Where the strokes cross, a small play-triangle cut-out in the
  background colour sits in the centre — the "play" inside the X.
No text. Supersampled 4x for smooth edges.

Output: OpenXPlayCompanion/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png
"""
import os
import sys

try:
    from PIL import Image, ImageDraw
except ImportError:
    sys.exit("Pillow is required: pip install Pillow")

SIZE = 1024
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(
    ROOT, "OpenXPlayCompanion", "Assets.xcassets",
    "AppIcon.appiconset", "AppIcon-1024.png",
)

BG_TOP = (10, 26, 18)
BG_BOTTOM = (16, 46, 30)
GREEN = (62, 155, 99, 255)
WHITE = (245, 247, 245, 255)


def stroke(draw, p1, p2, width, fill):
    """A line with fully rounded caps."""
    draw.line([p1, p2], fill=fill, width=width)
    r = width // 2
    for (x, y) in (p1, p2):
        draw.ellipse([x - r, y - r, x + r, y + r], fill=fill)


def main():
    scale = 4
    s = SIZE * scale
    img = Image.new("RGB", (s, s), BG_TOP)
    d = ImageDraw.Draw(img, "RGBA")

    # Vertical gradient background.
    for y in range(s):
        t = y / s
        r = int(BG_TOP[0] + (BG_BOTTOM[0] - BG_TOP[0]) * t)
        g = int(BG_TOP[1] + (BG_BOTTOM[1] - BG_TOP[1]) * t)
        b = int(BG_TOP[2] + (BG_BOTTOM[2] - BG_TOP[2]) * t)
        d.line([(0, y), (s, y)], fill=(r, g, b))

    # X geometry: strokes run corner-ish to corner-ish with margins.
    m = int(s * 0.24)          # end margin from edges
    w = int(s * 0.17)          # stroke width
    tl = (m, m)
    tr = (s - m, m)
    bl = (m, s - m)
    br = (s - m, s - m)

    # Back stroke (green): top-right -> bottom-left.
    stroke(d, tr, bl, w, GREEN)
    # Front stroke (white): top-left -> bottom-right.
    stroke(d, tl, br, w, WHITE)

    # Play triangle cut-out at the centre, in a mid background tone so it
    # reads as a hole punched through the crossing.
    cx = cy = s // 2
    tw = int(s * 0.085)
    th = int(s * 0.105)
    mid = tuple((BG_TOP[i] + BG_BOTTOM[i]) // 2 for i in range(3)) + (255,)
    pts = [(cx - tw // 2, cy - th), (cx - tw // 2, cy + th), (cx + tw, cy)]
    d.polygon(pts, fill=mid)

    img = img.resize((SIZE, SIZE), Image.LANCZOS)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    img.save(OUT, "PNG")
    print(f"Wrote {OUT} ({SIZE}x{SIZE})")


if __name__ == "__main__":
    main()
