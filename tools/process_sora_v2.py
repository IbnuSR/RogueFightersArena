#!/usr/bin/env python3
"""Integrasi aset Sora desain baru (30 Nov 2026): 10 strip 4 frame 256x256.

- jump.png di-re-register (backup dulu ke jump.png.bak): konten tiap frame
  dipusatkan ke median cx antar frame, posisi vertikal (kaki) tetap —
  tanpa ini badan Sora bergeser cx 113->175 (62 px) saat lompat, dan
  karena animasi jump looping di udara, badan akan 'bergoyang' lalu snap.
- sprite_scale & feet_y diukur dari idle (tinggi badan on-screen ~240 px,
  standar proyek: Arga 240, Samurai 247, Shinobi 237).
- anim_fix dihitung dengan rumus normalize_anim_size.py (faktor dari tinggi
  & luas vs idle, clamp [0.75, 1.35]).
- anim_speeds baru untuk strip 4 frame: kecepatan attack disamakan dengan
  durasi total serangan (startup+active+recovery di ATTACKS) supaya animasi
  tidak loop balik ke frame 0 di tengah serangan (pop).
"""
import os
import re
import math
import shutil
from statistics import median
from PIL import Image

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FOLDER = os.path.join(BASE, "assets", "fighters", "fighter_sora")
FGD = os.path.join(BASE, "fighters", "fighter.gd")
FW = 256
ANIMS = ["idle", "walk", "run", "jump", "attack_1", "attack_2", "attack_3",
         "shield", "hurt", "dead"]
TARGET_ONSCREEN_H = 240.0

# Kecepatan animasi 4 frame (fps) — attack dipasangkan ke durasi total.
ANIM_SPEEDS = {"idle": 4.0, "walk": 8.0, "run": 10.0, "jump": 6.0,
               "attack_1": 12.0, "attack_2": 9.0, "attack_3": 6.0,
               "shield": 4.0, "hurt": 8.0, "dead": 5.0}


def frame_metrics(frame):
    a = frame.split()[3]
    bb = a.getbbox()
    if not bb:
        return None
    px = a.load()
    area = sum(1 for y in range(bb[1], bb[3], 2)
               for x in range(bb[0], bb[2], 2) if px[x, y] > 10)
    return {"bb": bb, "h": bb[3] - bb[1], "feet": bb[3], "area": area,
            "cx": (bb[0] + bb[2]) / 2}


def load_frames(anim):
    im = Image.open(os.path.join(FOLDER, anim + ".png")).convert("RGBA")
    return [im.crop((i * FW, 0, (i + 1) * FW, im.size[1])) for i in range(4)]


def recenter_jump():
    """Pusatkan konten tiap frame ke median cx; vertikal tidak disentuh."""
    frames = load_frames("jump")
    mets = [frame_metrics(f) for f in frames]
    tgt_cx = median([m["cx"] for m in mets])
    strip = Image.new("RGBA", (FW * 4, FW), (0, 0, 0, 0))
    print("jump re-register: cx %s -> %.1f" % (
        [round(m["cx"], 1) for m in mets], tgt_cx))
    for i, (f, m) in enumerate(zip(frames, mets)):
        x0, y0, x1, y1 = m["bb"]
        crop = f.crop((x0, y0, x1, y1))
        px = i * FW + int(round(FW / 2 - m["cx"])) + x0
        assert px >= 0 and px + crop.size[0] <= (i + 1) * FW, \
            "konten jump f%d meluber setelah re-center" % i
        strip.alpha_composite(crop, (px, y0))
    bak = os.path.join(FOLDER, "jump.png.bak")
    if not os.path.exists(bak):
        shutil.copy2(os.path.join(FOLDER, "jump.png"), bak)
        print("backup jump.png -> jump.png.bak")
    strip.save(os.path.join(FOLDER, "jump.png"))
    print("jump.png tersimpan (4 frame 256x256, konten terpusat)")


def main():
    recenter_jump()
    results = {}
    for anim in ANIMS:
        mets = [frame_metrics(f) for f in load_frames(anim)]
        mets = [m for m in mets if m]
        results[anim] = dict(zip(("h", "feet", "area"),
                                 map(median,
                                     ([x[k] for x in mets]
                                      for k in ("h", "feet", "area")))))
    idle = results["idle"]
    scale = round(TARGET_ONSCREEN_H / idle["h"], 3)
    feet_y = int(idle["feet"])
    print("\nidle: h=%.1f -> sprite_scale=%.3f, feet_y=%d" %
          (idle["h"], scale, feet_y))
    fixes = {"idle": [scale, round(-10.0 + (FW * scale) / 2.0 - feet_y * scale, 1)]}
    for anim in ANIMS:
        if anim == "idle":
            continue
        m = results[anim]
        h_factor = idle["h"] / m["h"]
        a_factor = math.sqrt(idle["area"] / m["area"])
        agree_up = h_factor > 1.05 and a_factor > 1.05
        agree_dn = h_factor < 0.95 and a_factor < 0.95
        factor = math.sqrt(h_factor * a_factor) if (agree_up or agree_dn) else 1.0
        lo, hi = (0.90, 1.15) if anim == "run" else (0.75, 1.35)
        factor = max(lo, min(hi, factor))
        ns = scale * factor
        npy = -10.0 + (FW * ns) / 2.0 - m["feet"] * ns
        fixes[anim] = [round(ns, 3), round(npy, 1)]
        print("%-10s f=%.3f -> [%s, %s]" % (anim, factor, fixes[anim][0], fixes[anim][1]))

    # tulis blok "sora" di fighter.gd
    src = open(FGD).read()
    m = re.search(r'\t"sora": \{.*?\n\t\},', src, re.S)
    block = m.group(0)
    block = re.sub(r'"sprite_scale": [0-9.]+', '"sprite_scale": %s' % scale, block)
    block = re.sub(r'"feet_y": \d+', '"feet_y": %d' % feet_y, block)
    block = re.sub(r'"anim_fix": \{[^}]*\},', '', block)
    block = re.sub(r'"anim_speeds": \{[^}]*\},', '', block)
    fix_str = ", ".join('"%s": [%s, %s]' % (a, fixes[a][0], fixes[a][1])
                        for a in ["walk", "run", "jump", "attack_1", "attack_2",
                                  "attack_3", "shield", "hurt", "dead"])
    spd_str = ", ".join('"%s": %s' % (a, ANIM_SPEEDS[a]) for a in ANIMS)
    block = block.replace('"frames": {',
                          '"anim_fix": {%s},\n\t\t"anim_speeds": {%s},\n\t\t"frames": {'
                          % (fix_str, spd_str), 1)
    for anim in ANIMS:
        block = re.sub(r'"%s": \[\d+, \d+\]' % anim,
                       '"%s": [4, 256]' % anim, block, count=1)
    src = src[:m.start()] + block + src[m.end():]
    open(FGD, "w").write(src)
    print("\nfighter.gd diperbarui (blok sora): frames=[4,256] semua animasi, "
          "sprite_scale=%.3f, feet_y=%d, anim_fix + anim_speeds baru" %
          (scale, feet_y))


if __name__ == "__main__":
    main()
