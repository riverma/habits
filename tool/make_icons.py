#!/usr/bin/env python3
"""Draws the Hibi app icon: one tally group (four strokes and a diagonal)
in Ink grays. Writes sources into assets/icon/ for flutter_launcher_icons-style
generation, plus the web icons. Run: python3 tool/make_icons.py"""
from PIL import Image, ImageDraw
import os

GROUND, MARK = (0x11, 0x11, 0x11), (0xEE, 0xEE, 0xEE)
SS = 4  # supersample

def tally(size, scale, bg, mark=MARK):
    """Tally group centred in `size`, occupying `scale` of the width."""
    s = size * SS
    img = Image.new('RGBA', (s, s), bg)
    d = ImageDraw.Draw(img)
    w = s * scale
    x0 = (s - w) / 2
    h = w * 0.82
    y0 = (s - h) / 2
    stroke = w * 0.085
    xs = [x0 + w * f for f in (0.14, 0.34, 0.54, 0.74)]
    for x in xs:
        d.line([(x, y0), (x, y0 + h)], fill=mark, width=int(stroke))
        for cy in (y0, y0 + h):
            d.ellipse([x - stroke / 2, cy - stroke / 2, x + stroke / 2, cy + stroke / 2], fill=mark)
    a, b = (x0 - w * 0.02, y0 + h * 0.86), (x0 + w * 0.90, y0 + h * 0.14)
    d.line([a, b], fill=mark, width=int(stroke))
    for c in (a, b):
        d.ellipse([c[0] - stroke / 2, c[1] - stroke / 2, c[0] + stroke / 2, c[1] + stroke / 2], fill=mark)
    return img.resize((size, size), Image.LANCZOS)

os.makedirs('assets/icon', exist_ok=True)
os.makedirs('web/icons', exist_ok=True)
full = tally(1024, 0.70, GROUND + (255,)).convert('RGB')      # iOS: opaque, square
full.save('assets/icon/icon.png')
tally(1024, 0.46, (0, 0, 0, 0)).save('assets/icon/icon_foreground.png')  # adaptive fg (safe zone)
for n in (192, 512):
    full.resize((n, n), Image.LANCZOS).save(f'web/icons/Icon-{n}.png')
for n in (192, 512):
    tally(n, 0.46, GROUND + (255,)).convert('RGB').save(f'web/icons/Icon-maskable-{n}.png')
full.resize((180, 180), Image.LANCZOS).save('web/apple-touch-icon.png')
full.resize((32, 32), Image.LANCZOS).save('web/favicon.png')
print('ok')
