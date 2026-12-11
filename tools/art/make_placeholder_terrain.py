#!/usr/bin/env python3
"""Generate a painterly-looking placeholder battlefield (M1). Not final art.
Deterministic (fixed seed). Output: assets/_placeholder/terrain/terrain_field_placeholder.png
"""
import os
import numpy as np
from PIL import Image, ImageFilter, ImageDraw

W, H = 2048, 1280
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
rng = np.random.default_rng(216)


def noise(scale):
    small = rng.random((max(2, H // scale), max(2, W // scale)))
    img = Image.fromarray((small * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC)
    return np.asarray(img, dtype=np.float32) / 255.0


n = 0.5 * noise(256) + 0.3 * noise(64) + 0.2 * noise(16)
dry = noise(384)
grass = np.array([104, 124, 70], np.float32)
grass_dark = np.array([78, 98, 54], np.float32)
dry_col = np.array([158, 146, 98], np.float32)
t = n[..., None]
col = grass_dark * (1 - t) + grass * t
d = np.clip((dry[..., None] - 0.55) * 3.0, 0, 1)
col = col * (1 - d) + dry_col * d
img = Image.fromarray(np.clip(col, 0, 255).astype(np.uint8), "RGB")

draw = ImageDraw.Draw(img, "RGBA")
# Brush-like strokes for texture.
for _ in range(9000):
    x, y = rng.integers(0, W), rng.integers(0, H)
    length = rng.integers(6, 22)
    ang = rng.normal(-0.6, 0.25)
    shade = int(rng.integers(-30, 30))
    base = img.getpixel((int(x), int(y)))
    c = tuple(int(np.clip(v + shade, 0, 255)) for v in base) + (90,)
    draw.line([(x, y), (x + length * np.cos(ang), y + length * np.sin(ang))], fill=c, width=2)
# A river band along the west edge (Cannae slice: river on the Roman right, Polybius 3.113-114;
# generic placeholder, not a surveyed map) and a dirt track.
pts = [(110 + 35 * np.sin(y / 260.0) + 18 * np.sin(y / 89.0), y) for y in range(-20, H + 40, 20)]
draw.line(pts, fill=(196, 182, 130, 255), width=120, joint="curve")
draw.line(pts, fill=(70, 104, 118, 255), width=80, joint="curve")
draw.line([(x, y - 8) for x, y in pts], fill=(120, 150, 160, 120), width=20, joint="curve")
track = [(200 + i * 40, 1180 - i * 18 + 10 * np.sin(i)) for i in range(45)]
draw.line(track, fill=(150, 128, 92, 150), width=26, joint="curve")
img = img.filter(ImageFilter.GaussianBlur(0.8))

out = os.path.join(ROOT, "assets", "_placeholder", "terrain", "terrain_field_placeholder.png")
os.makedirs(os.path.dirname(out), exist_ok=True)
img.save(out, optimize=True)
print(out, img.size)
