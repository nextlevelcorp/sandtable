#!/usr/bin/env python3
"""Bake cut-out rig animations into horizontal sprite sheets (M1 placeholder art).

Input:  tools/art/rig_parts/<rig_id>/rig.json + part PNGs (from the art trial,
        derived from Gemini reference images, see assets/_placeholder/README.md).
Output: assets/_placeholder/characters/<faction>/<unit>/<faction>_<unit>_<state>_<dir>.png
        Frames are FRAME x FRAME px, left to right, wrapping after COLUMNS; feet pivot at FEET.

The poses mirror the art trial's preview (art-trial/ai-rig/source/airig.js) and
add hit / victory. Rotation angles are degrees, positive = clockwise on screen.
Requires Python 3 with Pillow and NumPy. Dev tool only; not part of the game.
"""
import json
import math
import os
import sys

import numpy as np
from PIL import Image

FRAME = 256
COLUMNS = 8  # keeps every sheet <= 2048 px wide (ART_BIBLE §7)
FEET = (128, 240)
TARGET_HEIGHT = 200  # character height in px inside the frame (ART_BIBLE §7)
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

RIGS = {
    # rig_id: (faction, unit, direction, attack style)
    "rom_inf_hastatus_se": ("rom", "inf_hastatus", "se", "thrust"),
    "car_inf_iberian": ("car", "inf_iberian", "se", "overhead"),
}


def smooth(t):
    return t * t * (3 - 2 * t)


def keyed(keys, t):
    for a, b in zip(keys, keys[1:]):
        if a[0] <= t <= b[0]:
            k = smooth((t - a[0]) / (b[0] - a[0]))
            names = set(a[1]) | set(b[1])
            return {n: a[1].get(n, 0) + (b[1].get(n, 0) - a[1].get(n, 0)) * k for n in names}
    return keys[-1][1]


def pose_idle(t):
    s = math.sin(t * 2 * math.pi)
    return {"y": s * 2, "torso": s * 0.6, "head": -s * 1.2, "shield": s * 0.8, "arm_upper": s * 1.5, "arm_fore": -s}


def pose_walk(t):
    a = t * 2 * math.pi
    s, c = math.sin(a), math.cos(a)
    return {"y": -abs(s) * 6 + 3, "torso": 1.5 * s, "head": -1.5 * s,
            "legA_thigh": -11 * s, "legB_thigh": 11 * s,
            "legA_shin": 14 * max(0.0, c), "legB_shin": 14 * max(0.0, -c),
            "arm_upper": 9 * s, "arm_fore": -4 * s, "shield": -1.5 * s}


ATTACK = {
    "thrust": [(0, {}),
               (0.3, {"x": -6, "torso": 3, "arm_upper": 22, "arm_fore": 12, "shield": 1, "head": 1}),
               (0.5, {"x": 14, "torso": -5, "arm_upper": -62, "arm_fore": 30, "shield": -3, "head": -2, "legA_thigh": 6, "legB_thigh": -6}),
               (0.65, {"x": 12, "torso": -4, "arm_upper": -58, "arm_fore": 28, "shield": -3, "head": -2, "legA_thigh": 5, "legB_thigh": -5}),
               (1, {})],
    "overhead": [(0, {}),
                 (0.38, {"x": -6, "torso": 4, "arm_upper": -165, "arm_fore": -10, "head": 2, "shield": 1}),
                 (0.55, {"x": 14, "torso": -6, "arm_upper": -48, "arm_fore": 22, "head": -3, "shield": -3, "legA_thigh": 6, "legB_thigh": -6}),
                 (0.68, {"x": 12, "torso": -5, "arm_upper": -44, "arm_fore": 20, "head": -3, "shield": -3, "legA_thigh": 5, "legB_thigh": -5}),
                 (1, {})],
}
HIT = [(0, {}), (0.3, {"x": -10, "torso": 6, "head": 8, "arm_upper": 10, "shield": 4}), (1, {})]
VICTORY_UP = {"arm_upper": -125, "arm_fore": -15, "torso": -2, "head": -4}
VICTORY = [(0, {}), (0.35, VICTORY_UP), (0.65, dict(VICTORY_UP, y=-4)), (1, VICTORY_UP)]

# state: (frames, pose function of t in [0,1))
def animations(style):
    return {
        "idle": (8, pose_idle),
        "walk": (8, pose_walk),
        "attack": (10, lambda t: keyed(ATTACK[style], t)),
        "hit": (6, lambda t: keyed(HIT, t)),
        "victory": (8, lambda t: keyed(VICTORY, t)),
    }


def rot_about(px, py, deg):
    r = math.radians(deg)
    c, s = math.cos(r), math.sin(r)
    return np.array([[c, -s, px - c * px + s * py], [s, c, py - s * px - c * py], [0, 0, 1]])


def render(rig, images, pose, scale):
    canvas = Image.new("RGBA", (FRAME, FRAME), (0, 0, 0, 0))
    rx, ry = rig["root"]
    # source space -> frame space: feet (root) to FEET, scaled.
    to_frame = np.array([[scale, 0, FEET[0] - rx * scale], [0, scale, FEET[1] - ry * scale], [0, 0, 1]])
    base = np.array([[1, 0, pose.get("x", 0)], [0, 1, pose.get("y", 0)], [0, 0, 1]], dtype=float)
    by_name = {p["name"]: p for p in rig["parts"]}
    world = {}

    def w(name):
        if name not in world:
            p = by_name[name]
            parent = base if p["parent"] == "root" else w(p["parent"])
            world[name] = parent @ rot_about(p["pivot"][0], p["pivot"][1], pose.get(name, 0))
        return world[name]

    for p in sorted(rig["parts"], key=lambda q: q["z"]):
        img = images[p["name"]]
        ox, oy = p["offset"]
        m = to_frame @ w(p["name"]) @ np.array([[1, 0, ox], [0, 1, oy], [0, 0, 1]])
        inv = np.linalg.inv(m)
        layer = img.transform((FRAME, FRAME), Image.AFFINE, tuple(inv[:2].flatten()), resample=Image.BICUBIC)
        canvas = Image.alpha_composite(canvas, layer)
    return canvas


def main():
    for rig_id, (faction, unit, direction, style) in RIGS.items():
        rig_dir = os.path.join(ROOT, "tools", "art", "rig_parts", rig_id)
        rig = json.load(open(os.path.join(rig_dir, "rig.json")))
        images = {p["name"]: Image.open(os.path.join(rig_dir, p["file"])).convert("RGBA") for p in rig["parts"]}
        top = min(p["offset"][1] for p in rig["parts"])
        scale = TARGET_HEIGHT / float(rig["root"][1] - top)
        out_dir = os.path.join(ROOT, "assets", "_placeholder", "characters", faction, unit)
        os.makedirs(out_dir, exist_ok=True)
        for state, (frames, pose_fn) in animations(style).items():
            cols = min(frames, COLUMNS)
            rows = (frames + COLUMNS - 1) // COLUMNS
            sheet = Image.new("RGBA", (FRAME * cols, FRAME * rows), (0, 0, 0, 0))
            for i in range(frames):
                frame = render(rig, images, pose_fn(i / frames), scale)
                sheet.paste(frame, ((i % COLUMNS) * FRAME, (i // COLUMNS) * FRAME))
            path = os.path.join(out_dir, f"{faction}_{unit}_{state}_{direction}.png")
            sheet.save(path, optimize=True)
            print(path, sheet.size)
    return 0


if __name__ == "__main__":
    sys.exit(main())
