#!/usr/bin/env python3
"""Unduh SFX CC0 dari GitHub (mirror OpenGameArt zuujis-cc0 + Kenney) ke scratch/sfx_sources/.
Semua file berlisensi CC0-1.0 (public domain). Sumber:
- https://github.com/zuujis-cc0/opengameart-sound-effect-3
- https://github.com/zuujis-cc0/opengameart-sound-effect
- https://github.com/zuujis-cc0/opengameart-kenney-sound-effect
"""
import urllib.request
from pathlib import Path

OUT = Path(__file__).parent / "sfx_sources"
OUT.mkdir(exist_ok=True)

B3 = "https://raw.githubusercontent.com/zuujis-cc0/opengameart-sound-effect-3/main/"
B1 = "https://raw.githubusercontent.com/zuujis-cc0/opengameart-sound-effect/main/"
BK = "https://raw.githubusercontent.com/zuujis-cc0/opengameart-kenney-sound-effect/main/"

# (url, nama_lokal)
FILES = [
    # --- Avalanche minigame pack (repo-3): whoosh/jump/step/hit, OGG kecil ---
    (B3 + "25-sounds-from-avalanche-minigame/25_sounds_from_avalanche_minigame/Character/woosh0.ogg", "woosh0.ogg"),
    (B3 + "25-sounds-from-avalanche-minigame/25_sounds_from_avalanche_minigame/Character/woosh1.ogg", "woosh1.ogg"),
    (B3 + "25-sounds-from-avalanche-minigame/25_sounds_from_avalanche_minigame/Character/woosh2.ogg", "woosh2.ogg"),
    (B3 + "25-sounds-from-avalanche-minigame/25_sounds_from_avalanche_minigame/Character/jump.ogg", "jump.ogg"),
    (B3 + "25-sounds-from-avalanche-minigame/25_sounds_from_avalanche_minigame/Character/step_solid.ogg", "step_solid.ogg"),
    (B3 + "25-sounds-from-avalanche-minigame/25_sounds_from_avalanche_minigame/Character/step_snow.ogg", "step_snow.ogg"),
    (B3 + "25-sounds-from-avalanche-minigame/25_sounds_from_avalanche_minigame/Character/hit0.ogg", "hit0.ogg"),
    (B3 + "25-sounds-from-avalanche-minigame/25_sounds_from_avalanche_minigame/Character/hit1.ogg", "hit1.ogg"),
    # --- 150 Combat Sound Effects (repo-1): impact/pukulan/pisaunya, WAV 48kHz ---
    (B1 + "150-combat-sound-effects/150gameeffectsounds/01_combat_melee/impact_punch_heavy_000_48kHz_16bit_0.65s_8fb58ba7_s02.wav", "punch_heavy_0.wav"),
    (B1 + "150-combat-sound-effects/150gameeffectsounds/01_combat_melee/impact_punch_heavy_001_48kHz_16bit_0.54s_fb104b0a_s02.wav", "punch_heavy_1.wav"),
    (B1 + "150-combat-sound-effects/150gameeffectsounds/01_combat_melee/impact_punch_heavy_002_48kHz_16bit_0.46s_565485a1_s02.wav", "punch_heavy_2.wav"),
    (B1 + "150-combat-sound-effects/150gameeffectsounds/01_combat_melee/impact_punch_medium_000_48kHz_16bit_0.36s_bd322da3_s02.wav", "punch_medium_0.wav"),
    (B1 + "150-combat-sound-effects/150gameeffectsounds/01_combat_melee/impact_punch_medium_001_48kHz_16bit_0.35s_fbeb7339_s02.wav", "punch_medium_1.wav"),
    (B1 + "150-combat-sound-effects/150gameeffectsounds/01_combat_melee/impact_punch_medium_002_48kHz_16bit_0.42s_212c5895_s02.wav", "punch_medium_2.wav"),
    (B1 + "150-combat-sound-effects/150gameeffectsounds/01_combat_melee/knife_slice_48kHz_16bit_0.51s_9438a1db_s03.wav", "knife_slice.wav"),
    (B1 + "150-combat-sound-effects/150gameeffectsounds/01_combat_melee/knife_slice2_48kHz_16bit_0.56s_d1b73212_s03.wav", "knife_slice2.wav"),
    (B1 + "150-combat-sound-effects/150gameeffectsounds/01_combat_melee/draw_knife1_48kHz_16bit_0.4s_12000eb6_s03.wav", "draw_knife1.wav"),
    (B1 + "150-combat-sound-effects/150gameeffectsounds/01_combat_melee/draw_knife2_48kHz_16bit_0.45s_51d1db1d_s03.wav", "draw_knife2.wav"),
    (B1 + "150-combat-sound-effects/150gameeffectsounds/01_combat_melee/SmallImpact_01_s01.wav", "small_impact1.wav"),
    (B1 + "150-combat-sound-effects/150gameeffectsounds/01_combat_melee/SmallImpact_02_s01.wav", "small_impact2.wav"),
    (B1 + "150-combat-sound-effects/150gameeffectsounds/01_combat_melee/SmallImpact_03_s01.wav", "small_impact3.wav"),
    (B1 + "150-combat-sound-effects/150gameeffectsounds/01_combat_melee/Impact_01_s01.wav", "impact_01.wav"),
    (B1 + "150-combat-sound-effects/150gameeffectsounds/01_combat_melee/Impact_02_s01.wav", "impact_02.wav"),
    (B1 + "150-combat-sound-effects/150gameeffectsounds/01_combat_melee/Retro%20Impact%2020_s05.wav", "retro_impact.wav"),
    # --- Kenney RPG SFX (repo Kenney, CC0): footstep, pisaunya, logam ---
    (BK + "50-rpg-sound-effects/RPGsounds_Kenney/OGG/footstep00.ogg", "footstep00.ogg"),
    (BK + "50-rpg-sound-effects/RPGsounds_Kenney/OGG/footstep01.ogg", "footstep01.ogg"),
    (BK + "50-rpg-sound-effects/RPGsounds_Kenney/OGG/footstep02.ogg", "footstep02.ogg"),
    (BK + "50-rpg-sound-effects/RPGsounds_Kenney/OGG/footstep03.ogg", "footstep03.ogg"),
    (BK + "50-rpg-sound-effects/RPGsounds_Kenney/OGG/footstep04.ogg", "footstep04.ogg"),
    (BK + "50-rpg-sound-effects/RPGsounds_Kenney/OGG/footstep05.ogg", "footstep05.ogg"),
    (BK + "50-rpg-sound-effects/RPGsounds_Kenney/OGG/knifeSlice.ogg", "kenney_knifeSlice.ogg"),
    (BK + "50-rpg-sound-effects/RPGsounds_Kenney/OGG/knifeSlice2.ogg", "kenney_knifeSlice2.ogg"),
    (BK + "50-rpg-sound-effects/RPGsounds_Kenney/OGG/chop.ogg", "kenney_chop.ogg"),
    (BK + "50-rpg-sound-effects/RPGsounds_Kenney/OGG/metalClick.ogg", "kenney_metalClick.ogg"),
    (BK + "50-rpg-sound-effects/RPGsounds_Kenney/OGG/metalLatch.ogg", "kenney_metalLatch.ogg"),
    (BK + "50-rpg-sound-effects/RPGsounds_Kenney/OGG/metalPot1.ogg", "kenney_metalPot1.ogg"),
    (BK + "50-rpg-sound-effects/RPGsounds_Kenney/OGG/cloth1.ogg", "kenney_cloth1.ogg"),
    (BK + "50-rpg-sound-effects/RPGsounds_Kenney/OGG/dropLeather.ogg", "kenney_dropLeather.ogg"),
]

ok, fail = 0, 0
for url, name in FILES:
    dst = OUT / name
    if dst.exists() and dst.stat().st_size > 0:
        ok += 1
        continue
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "roguefightersarena-assets"})
        with urllib.request.urlopen(req, timeout=60) as r, dst.open("wb") as f:
            f.write(r.read())
        ok += 1
        print("OK   %-28s %6d bytes" % (name, dst.stat().st_size))
    except Exception as e:
        fail += 1
        print("FAIL %s -> %s" % (url, e))
print("Selesai: %d ok, %d gagal" % (ok, fail))