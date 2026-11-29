from pathlib import Path
from PIL import Image

root = Path('assets/bosses/boss_kapten_brak')
names = ['attack_1', 'attack_2', 'attack_3', 'dead', 'hurt', 'idle', 'jump', 'run', 'shield', 'walk']
for name in names:
    source = Image.open(root / f'{name}.png').convert('RGBA')
    frame_width = source.width // 4
    sheet = Image.new('RGBA', (1280, 320), (0, 0, 0, 0))
    for index in range(4):
        frame = source.crop((index * frame_width, 0, (index + 1) * frame_width, source.height))
        frame.thumbnail((304, 304), Image.Resampling.LANCZOS)
        x = index * 320 + (320 - frame.width) // 2
        y = 320 - frame.height
        sheet.paste(frame, (x, y), frame)
    sheet.save(root / f'{name}.png')
    print(name, source.size, '->', sheet.size)
