"""Export an Aseprite animation as a 256x256 horizontal spritesheet.

Example (Windows):
  python tools/aseprite_export_256.py \
    --aseprite "C:\\Path\\Aseprite.exe" \
    --input "C:\\Path\\Sprite.aseprite" \
    --output "assets\\bosses\\boss_kapten_brak\\idle.png"

The source file is not modified. Each exported frame is fitted into a transparent
256x256 canvas and aligned by its bottom edge, then saved as one horizontal PNG.
Requires Pillow: python -m pip install pillow
"""
from __future__ import annotations

import argparse
import shutil
import subprocess
import tempfile
from pathlib import Path

from PIL import Image


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--aseprite", required=True, type=Path)
    parser.add_argument("--input", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--size", type=int, default=256)
    args = parser.parse_args()

    if not args.aseprite.exists():
        raise SystemExit(f"Aseprite tidak ditemukan: {args.aseprite}")
    if not args.input.exists():
        raise SystemExit(f"File input tidak ditemukan: {args.input}")

    with tempfile.TemporaryDirectory(prefix="aseprite_frames_") as temp:
        temp_dir = Path(temp)
        pattern = temp_dir / "frame-{frame}.png"
        command = [
            str(args.aseprite), "-b", str(args.input),
            "--save-as", str(pattern),
        ]
        print("Menjalankan:", " ".join(f'"{x}"' if " " in x else x for x in command))
        result = subprocess.run(command, check=False)
        if result.returncode != 0:
            raise SystemExit(f"Aseprite gagal dengan kode {result.returncode}")

        frames = sorted(temp_dir.glob("frame-*.png"), key=lambda p: int(p.stem.split("-")[-1]))
        if not frames:
            raise SystemExit("Tidak ada frame yang diekspor Aseprite.")

        size = args.size
        output = Image.new("RGBA", (size * len(frames), size), (0, 0, 0, 0))
        for index, frame_path in enumerate(frames):
            image = Image.open(frame_path).convert("RGBA")
            image.thumbnail((size, size), Image.Resampling.LANCZOS)
            x = index * size + (size - image.width) // 2
            y = size - image.height
            output.alpha_composite(image, (x, y))

        args.output.parent.mkdir(parents=True, exist_ok=True)
        output.save(args.output)
        print(f"Selesai: {args.output} ({len(frames)} frame, {output.size[0]}x{output.size[1]})")


if __name__ == "__main__":
    main()
