#!/usr/bin/env python3
"""Ukur metrik badan 4-frame 256x256 aset Sora baru, hitung
sprite_scale, feet_y, dan anim_fix sesuai rumus normalize_anim_size.py.
Hanya mencetak hasil — tidak mengubah fighter.gd."""
import os
import math
from statistics import median
from PIL import Image

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FOLDER = os.path.join(BASE, "assets", "fighters", "fighter_sora")
ANIMS = ["idle", "walk", "run", "jump", "attack_1", "attack_2", "attack_3",
         "shield", "hurt", "dead"]
FW = 256
TARGET_ONSCREEN_H = 240.0  # standar proyek: tinggi badan ~240px di layar


def frame_metrics(frame):
    a = frame.split()[3]
    bb = a.getbbox()
    if not bb:
        return None
    px = a.load()
    area = sum(1 for y in range(bb[1], bb[3], 2)
               for x in range(bb[0], bb[2], 2) if px[x, y] > 10)
    return {"h": bb[3] - bb[1], "feet": bb[3], "area": area,
            "cx": (bb[0] + bb[2]) / 2}


results = {}
for anim in ANIMS:
    im = Image.open(os.path.join(FOLDER, anim + ".png")).convert("RGBA")
    mets = [frame_metrics(im.crop((i * FW, 0, (i + 1) * FW, im.size[1])))
            for i in range(4)]
    mets = [m for m in mets if m]
    m = dict(zip(("h", "feet", "area", "cx"),
                 map(median, ([x[k] for x in mets] for k in ("h", "feet", "area", "cx")))))
    results[anim] = m
    print("%-10s h=%6.1f feet=%6.1f area~%7.0f cx=%s" % (
        anim, m["h"], m["feet"], m["area"], [round(x["cx"], 1) for x in mets]))

idle = results["idle"]
scale = TARGET_ONSCREEN_H / idle["h"]
print("\nidle acuan: h=%.1f -> base sprite_scale = %.3f, feet_y = %d" % (
    idle["h"], scale, int(idle["feet"])))
fh = 256
for anim in ANIMS:
    m = results[anim]
    h_factor = idle["h"] / m["h"]
    a_factor = math.sqrt(idle["area"] / m["area"])
    agree_up = h_factor > 1.05 and a_factor > 1.05
    agree_dn = h_factor < 0.95 and a_factor < 0.95
    factor = math.sqrt(h_factor * a_factor) if (agree_up or agree_dn) else 1.0
    lo, hi = (0.90, 1.15) if anim == "run" else (0.75, 1.35)
    factor = max(lo, min(hi, factor))
    ns = scale * factor
    npy = -10.0 + (fh * ns) / 2.0 - m["feet"] * ns
    print("%-10s h_f=%.2f a_f=%.2f f=%.3f -> [%.3f, %.1f]" % (
        anim, h_factor, a_factor, factor, ns, npy))
