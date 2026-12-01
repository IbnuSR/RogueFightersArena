#!/usr/bin/env python3
"""Regenerasi potret karakter (assets/ui/portraits/<id>.png) dari strip idle
terbaru. Metode sesuai docs/ASSET_NOTES.md: crop frame 0 strip idle ->
trim transparan -> resize ke tinggi 200 px.

Pakai:  python tools/regen_portrait.py sora
Atau:   python tools/regen_portrait.py  (semua karakter di fighter.gd)
"""
import os
import re
import sys
from PIL import Image

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PORT_H = 200


def char_folders():
    """Ambil semua id -> folder dari tabel CHARACTERS di fighter.gd."""
    src = open(os.path.join(BASE, "fighters", "fighter.gd")).read()
    folders = {}
    for m in re.finditer(r'"(\w+)": \{\s*\n\t\t"folder": "([^"]+)"', src):
        folders[m.group(1)] = m.group(2).replace("res://", "")
    return folders


def make_portrait(folder: str) -> Image.Image:
    """Crop frame 0 idle.png, trim transparan, tinggi 200 px."""
    path = os.path.join(BASE, folder, "idle.png")
    im = Image.open(path).convert("RGBA")
    # Lebar frame: dari tabel fighter.gd tidak perlu — pakai 1/4 strip bila
    # strip 4-frame 256px (1024x256); fallback: deteksi lewat import file.
    fw = im.size[0] // 4 if im.size[0] > im.size[1] else im.size[0]
    frame0 = im.crop((0, 0, fw, im.size[1]))
    bb = frame0.getbbox()
    if not bb:
        raise SystemExit("idle.png frame 0 kosong (transparan penuh)")
    content = frame0.crop(bb)
    scale = PORT_H / content.height
    out = content.resize((round(content.width * scale), PORT_H), Image.LANCZOS)
    return out


def main():
    folders = char_folders()
    targets = [c for c in folders if c in sys.argv[1:]] if len(sys.argv) > 1 \
        else list(folders)
    for cid in targets:
        out = make_portrait(folders[cid])
        dst = os.path.join(BASE, "assets", "ui", "portraits", cid + ".png")
        out.save(dst)
        print("%-14s %s  (%dx%d dari frame 0 idle %s)" %
              (cid, out.size, out.width, out.height, folders[cid]))
    print("Selesai: %d potret diregenerasi" % len(targets))


if __name__ == "__main__":
    main()
