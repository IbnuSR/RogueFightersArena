#!/usr/bin/env python3
"""Integrate Tyrone's new 4-frame 256x256 sprite sheets."""
import os, re, math, shutil
from statistics import median
from PIL import Image

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FOLDER = os.path.join(BASE, "assets", "fighters", "fighter_tyrone")
FGD = os.path.join(BASE, "fighters", "fighter.gd")
FW = 256
ANIMS = ["idle", "walk", "run", "jump", "attack_1", "attack_2", "attack_3", "shield", "hurt", "dead"]
SPEEDS = {"idle": 4.0, "walk": 8.0, "run": 10.0, "jump": 6.0,
          "attack_1": 12.0, "attack_2": 9.0, "attack_3": 6.0,
          "shield": 4.0, "hurt": 8.0, "dead": 5.0}

def frames(anim):
    im = Image.open(os.path.join(FOLDER, anim + ".png")).convert("RGBA")
    return [im.crop((i * FW, 0, (i + 1) * FW, FW)) for i in range(4)]

def metric(frame):
    a = frame.getchannel("A")
    bb = a.getbbox()
    if not bb: raise ValueError("empty frame")
    px = a.load()
    area = sum(1 for y in range(bb[1], bb[3], 2) for x in range(bb[0], bb[2], 2) if px[x, y] > 10)
    return {"bb": bb, "h": bb[3]-bb[1], "feet": bb[3], "area": area, "cx": (bb[0]+bb[2])/2}

def recenter(anim):
    fs = frames(anim); ms = [metric(f) for f in fs]
    target = median(m["cx"] for m in ms)
    out = Image.new("RGBA", (FW * 4, FW), (0, 0, 0, 0))
    for i, (f, m) in enumerate(zip(fs, ms)):
        x0, y0, x1, y1 = m["bb"]
        crop = f.crop((x0, y0, x1, y1))
        px = i * FW + round(FW / 2 - m["cx"]) + x0
        if px < i * FW or px + crop.width > (i + 1) * FW:
            raise ValueError("%s frame %d meluber" % (anim, i))
        out.alpha_composite(crop, (px, y0))
    path = os.path.join(FOLDER, anim + ".png")
    bak = path + ".bak"
    if not os.path.exists(bak): shutil.copy2(path, bak)
    out.save(path)
    print("%s centered: %s -> %.1f" % (anim, [round(m["cx"], 1) for m in ms], target))

def main():
    # Align every grounded animation; jump keeps intentional vertical motion.
    for anim in ["idle", "walk", "run", "attack_1", "attack_2", "attack_3", "shield", "hurt"]:
        recenter(anim)
    recenter("jump")
    data = {}
    for anim in ANIMS:
        ms = [metric(f) for f in frames(anim)]
        data[anim] = {k: median(m[k] for m in ms) for k in ("h", "feet", "area")}
    idle = data["idle"]
    scale = round(240.0 / idle["h"], 3)
    fixes = {}
    for anim in ANIMS:
        m = data[anim]
        hf = idle["h"] / m["h"]
        af = math.sqrt(idle["area"] / m["area"])
        factor = math.sqrt(hf * af) if ((hf > 1.05 and af > 1.05) or (hf < .95 and af < .95)) else 1.0
        factor = max(.90, min(1.15, factor)) if anim == "run" else max(.75, min(1.35, factor))
        s = scale * factor
        fixes[anim] = [round(s, 3), round(-10.0 + FW*s/2.0 - m["feet"]*s, 1)]
    src = open(FGD, encoding="utf-8").read()
    match = re.search(r'\t"tyrone": \{.*?\n\t\},', src, re.S)
    if not match: raise ValueError("blok Tyrone tidak ditemukan")
    block = match.group(0)
    block = re.sub(r'"sprite_scale": [0-9.]+', '"sprite_scale": %.3f' % scale, block)
    block = re.sub(r'"feet_y": \d+', '"feet_y": %d' % int(idle["feet"]), block)
    block = re.sub(r'"anim_fix": \{[^}]*\},', '', block)
    block = re.sub(r'"anim_speeds": \{[^}]*\},', '', block)
    fs = ", ".join('"%s": [%s, %s]' % (a, *fixes[a]) for a in ANIMS if a != "idle")
    ss = ", ".join('"%s": %s' % (a, SPEEDS[a]) for a in ANIMS)
    block = block.replace('"frames": {', '"anim_fix": {%s},\n\t\t"anim_speeds": {%s},\n\t\t"frames": {' % (fs, ss), 1)
    for a in ANIMS: block = re.sub(r'"%s": \[\d+, \d+\]' % a, '"%s": [4, 256]' % a, block, count=1)
    open(FGD, "w", encoding="utf-8").write(src[:match.start()] + block + src[match.end():])
    print("Tyrone updated: scale=%.3f feet_y=%d" % (scale, idle["feet"]))

if __name__ == "__main__": main()