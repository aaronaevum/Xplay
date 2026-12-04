#!/usr/bin/env python3
"""Generate the 1024x1024 App Icon for OpenXPlay Companion.

Draws a dark rounded-square background, a steering-wheel-like ring,
and a white play triangle in the centre. Uses PIL when available and
falls back to a minimal drawing via PIL only (PIL is required; if it is
missing the script exits with instructions).

Output: OpenXPlayCompanion/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png
"""
import math
import os
import sys

try:
    from PIL import Image, ImageDraw, ImageFont
except ImportError:
    sys.exit("Pillow is required: pip install Pillow")

SIZE = 1024
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(
    ROOT, "OpenXPlayCompanion", "Assets.xcassets",
    "AppIcon.appiconset", "AppIcon-1024.png",
)


def rounded(draw, box, radius, fill):
    draw.rounded_rectangle(box, radius=radius, fill=fill)


def main():
    # Supersample for smooth edges, then downscale.
    scale = 4
    s = SIZE * scale
    img = Image.new("RGB", (s, s), (11, 14, 25))
    d = ImageDraw.Draw(img, "RGBA")

    # Subtle vertical gradient.
    for y in range(s):
        t = y / s
        r = int(11 + 10 * t)
        g = int(14 + 18 * t)
        b = int(25 + 35 * t)
        d.line([(0, y), (s, y)], fill=(r, g, b))

    cx = cy = s // 2
    ring_r = int(s * 0.34)
    ring_w = int(s * 0.045)
    # Steering-wheel ring.
    d.ellipse([cx - ring_r, cy - ring_r, cx + ring_r, cy + ring_r],
              outline=(56, 189, 248, 255), width=ring_w)
    # Spokes.
    for angle_deg in (90, 210, 330):
        a = math.radians(angle_deg)
        x2 = cx + int(ring_r * math.cos(a))
        y2 = cy + int(ring_r * math.sin(a))
        d.line([(cx, cy), (x2, y2)], fill=(56, 189, 248, 255), width=ring_w)

    # Play triangle (white, centred slightly right).
    tri = int(s * 0.16)
    pts = [
        (cx - int(tri * 0.55), cy - tri),
        (cx - int(tri * 0.55), cy + tri),
        (cx + int(tri * 0.85), cy),
    ]
    d.rounded_rectangle([cx - int(s * 0.11), cy - int(s * 0.11),
                         cx + int(s * 0.11), cy + int(s * 0.11)],
                        radius=int(s * 0.05), fill=(11, 14, 25, 255))
    d.polygon(pts, fill=(255, 255, 255, 255))

    # "OXP" text at the bottom.
    try:
        font = ImageFont.truetype("DejaVuSans-Bold.ttf", int(s * 0.075))
    except Exception:
        font = ImageFont.load_default()
    text = "OXP"
    bbox = d.textbbox((0, 0), text, font=font)
    tw = bbox[2] - bbox[0]
    d.text(((s - tw) / 2 - bbox[0], s * 0.86), text,
           font=font, fill=(226, 232, 240, 255))

    img = img.resize((SIZE, SIZE), Image.LANCZOS)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    img.save(OUT, "PNG")
    print(f"Wrote {OUT} ({SIZE}x{SIZE})")


if __name__ == "__main__":
    main()
