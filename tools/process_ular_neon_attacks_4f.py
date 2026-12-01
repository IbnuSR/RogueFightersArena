#!/usr/bin/env python3
"""Convert Ular Neon attack strips to exactly four 320x256 frames."""
from pathlib import Path
import shutil
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
FOLDER = ROOT / "assets" / "bosses" / "boss_ular_neon"
FRAME_W, FRAME_H = 320, 256

# Keep anticipation/contact/recovery poses in temporal order.
INDICES = {"attack_1": [0, 2, 4, 6], "attack_2": [0, 1, 3, 4],
           # The original attack_3 has three frames; hold the final recovery
           # frame for the fourth cell instead of inventing a new pose.
           "attack_3": [0, 1, 2, 2]}

for name, indices in INDICES.items():
    src = FOLDER / f"{name}.png"
    im = Image.open(src).convert("RGBA")
    if im.height != FRAME_H or im.width % FRAME_W != 0:
        raise ValueError(f"{src}: expected height 256 and frame width 320, got {im.size}")
    count = im.width // FRAME_W
    if max(indices) >= count:
        raise ValueError(f"{name}: source has {count} frames, indices={indices}")
    backup = src.with_suffix(src.suffix + ".bak")
    if not backup.exists():
        shutil.copy2(src, backup)
    out = Image.new("RGBA", (FRAME_W * 4, FRAME_H), (0, 0, 0, 0))
    for dst_i, src_i in enumerate(indices):
        out.paste(im.crop((src_i * FRAME_W, 0, (src_i + 1) * FRAME_W, FRAME_H)),
                  (dst_i * FRAME_W, 0))
    out.save(src)
    print(f"{name}: {count} -> 4 frames, {src}")