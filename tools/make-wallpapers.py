#!/usr/bin/env python3
"""Erzeugt die eigenen (freien) Kiesel-Hintergrundbilder. Benötigt Pillow.
Aufruf aus dem Projektordner:  python3 tools/make-wallpapers.py"""
from PIL import Image, ImageDraw, ImageFilter
import random

W, H = 1920, 1080
OUT = "profile/airootfs/usr/share/backgrounds/kiesel"
SPECS = {
    "meer":    ((12, 38, 58),  [((52, 128, 160), (0.25, 0.35), 620), ((120, 190, 200), (0.8, 0.75), 540), ((30, 80, 130), (0.65, 0.2), 420)]),
    "wald":    ((22, 40, 28),  [((86, 140, 90), (0.3, 0.7), 640), ((170, 200, 120), (0.78, 0.3), 480), ((40, 90, 60), (0.55, 0.95), 420)]),
    "sand":    ((58, 36, 30),  [((214, 140, 100), (0.7, 0.4), 640), ((240, 200, 150), (0.25, 0.25), 500), ((150, 80, 70), (0.4, 0.9), 460)]),
    "flieder": ((34, 28, 52),  [((140, 110, 200), (0.3, 0.4), 620), ((210, 170, 220), (0.75, 0.7), 520), ((80, 60, 140), (0.8, 0.15), 420)]),
}

for name, (bg, blobs) in SPECS.items():
    layer = Image.new("RGB", (W, H), bg)
    d = ImageDraw.Draw(layer)
    for col, (cx, cy), r in blobs:
        x, y = cx * W, cy * H
        d.ellipse([x - r, y - r, x + r, y + r], fill=col)
    layer = layer.filter(ImageFilter.GaussianBlur(220))
    peb = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    p = ImageDraw.Draw(peb)
    random.seed(name)
    for i in range(5):
        col = blobs[i % 3][0]
        light = tuple(min(255, int(c * 1.15 + 18)) for c in col)
        w = random.randint(260, 520)
        h = int(w * random.uniform(0.6, 0.85))
        x = random.randint(-100, W - 200)
        y = random.randint(-80, H - 200)
        p.rounded_rectangle([x, y, x + w, y + h], radius=int(h * 0.48), fill=light + (70,))
    peb = peb.filter(ImageFilter.GaussianBlur(6))
    out = layer.convert("RGBA")
    out.alpha_composite(peb)
    out.convert("RGB").save(f"{OUT}/{name}.png", optimize=True)
    print("geschrieben:", f"{OUT}/{name}.png")
