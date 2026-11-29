# Attack SFX source

# Attack SFX source (DEPRECATED)

> **DITINGGALKAN 11/29/2026** — file `character_attacks/` sekarang di-generate
> dari aset SFX CC0 (OpenGameArt via GitHub; **non-vokal**, tanpa unduhan
> YouTube) oleh `tools/generate_nonvocal_sfx.py`. Sumber & lisensi:
> `assets/audio/sfx_pack/SOURCES.md`.

Source video: https://www.youtube.com/watch?v=VF6fH_o-Fdk
Title: Attack & Kampf Sounds für Spiele & Videos (No Copyright)
Uploader: Parolärm (Soundeffekte)

The audio was downloaded for a one-off university project demo and processed with FFmpeg into short OGG clips. The source description states CC0 1.0 Public Domain and links the original Freesound sources.

Processing scripts:
- `.make_youtube_attack_sfx.py`
- `assets/audio/youtube_source/parolaerm_attack_fight.wav`

The generated clips are in `assets/audio/character_attacks/` and are mapped by `fighters/fighter.gd` for `attack_1`, `attack_2`, and `attack_3`.
