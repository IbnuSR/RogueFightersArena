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
    # Boss/enemy entries may be runtime fallbacks in CHARACTERS; their
    # portraits still need to come from their actual idle sheets.
    folders.update({
        "shinobi": "assets/enemies/enemy_shinobi",
        "buruh_bayaran": "assets/fighters/fighter_buruh",
        "penyelundup": "assets/fighters/fighter_penyelundup",
        "geng_jalanan": "assets/fighters/fighter_geng",
        "akrobat": "assets/fighters/fighter_akrobat",
        "murid_dojo": "assets/fighters/fighter_murid",
        "pengawal_elit": "assets/fighters/fighter_pengawal",
        "kapten_brak": "assets/bosses/boss_kapten_brak",
        "ular_neon": "assets/bosses/boss_ular_neon",
        "guru_sunyi": "assets/bosses/boss_guru_sunyi",
        "alaric_voss": "assets/bosses/boss_alaric_voss",
    })
    return folders


def frame_widths():
    src = open(os.path.join(BASE, "fighters", "fighter.gd")).read()
    widths = {}
    for m in re.finditer(r'\t"(\w+)": \{.*?\n\t\},', src, re.S):
        block = m.group(0)
        idle = re.search(r'"idle": \[\d+, (\d+)\]', block)
        if idle:
            widths[m.group(1)] = int(idle.group(1))
    # Runtime boss/enemy entries use the same 256px idle strips.
    for cid in ("buruh_bayaran", "penyelundup", "geng_jalanan",
                "akrobat", "murid_dojo", "pengawal_elit", "kapten_brak",
                "ular_neon", "guru_sunyi", "alaric_voss"):
        widths[cid] = 256
    widths["shinobi"] = 128
    return widths


def make_portrait(folder: str, frame_width: int) -> Image.Image:
    """Crop frame 0 idle.png, trim transparan, tinggi 200 px."""
    path = os.path.join(BASE, folder, "idle.png")
    im = Image.open(path).convert("RGBA")
    # Lebar frame: dari tabel fighter.gd tidak perlu — pakai 1/4 strip bila
    # strip 4-frame 256px (1024x256); fallback: deteksi lewat import file.
    fw = frame_width if im.size[0] > im.size[1] else im.size[0]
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
    widths = frame_widths()
    targets = [c for c in folders if c in sys.argv[1:]] if len(sys.argv) > 1 \
        else list(folders)
    for cid in targets:
        out = make_portrait(folders[cid], widths.get(cid, 256))
        dst = os.path.join(BASE, "assets", "ui", "portraits", cid + ".png")
        out.save(dst)
        print("%-14s %s  (%dx%d dari frame 0 idle %s)" %
              (cid, out.size, out.width, out.height, folders[cid]))
    print("Selesai: %d potret diregenerasi" % len(targets))


if __name__ == "__main__":
    main()
