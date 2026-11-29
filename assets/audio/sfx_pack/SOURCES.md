# SFX Pack — Sumber & Lisensi

Semua file di folder ini adalah efek suara **non-vokal (CC0 / Public Domain)**, diunduh
11/29/2026 dari mirror GitHub OpenGameArt `zuujis-cc0` (lisensi CC0-1.0 di setiap repo,
terverifikasi dari `LICENSE` & `MANIFEST.tsv` masing-masing repo). Bebas dipakai di game
apa pun tanpa kredit.

## 1) OpenGameArt "25 sounds from Avalanche minigame" (fvcalderan) — CC0
Repo: https://github.com/zuujis-cc0/opengameart-sound-effect-3
Asli: https://opengameart.org/sites/default/files/25_sounds_from_avalanche_minigame.zip

| File lokal | Sumber asli |
|---|---|
| sfx_whoosh_light.ogg | Character/woosh0.ogg |
| sfx_whoosh_mid.ogg | Character/woosh1.ogg |
| sfx_whoosh_heavy.ogg | Character/woosh2.ogg |
| sfx_whoosh_jump.ogg | Character/jump.ogg |
| sfx_step_solid.ogg | Character/step_solid.ogg |
| sfx_step_soft.ogg | Character/step_snow.ogg |
| sfx_hit_light1.ogg | Character/hit0.ogg |
| sfx_hit_light2.ogg | Character/hit1.ogg |

## 2) OpenGameArt "150 Combat Sound Effects" — CC0
Repo: https://github.com/zuujis-cc0/opengameart-sound-effect
Asli: https://opengameart.org/sites/default/files/150gameeffectsounds.zip (folder 01_combat_melee)

| File lokal | Sumber asli |
|---|---|
| sfx_punch_heavy1/2/3.wav | impact_punch_heavy_000/001/002 (48 kHz 16 bit) |
| sfx_punch_medium1/2.wav | impact_punch_medium_000/002 |
| sfx_knife_slice1/2.wav | knife_slice / knife_slice2 |
| sfx_knife_draw1/2.wav | draw_knife1 / draw_knife2 |
| sfx_impact_small1/2/3.wav | SmallImpact_01/02/03 |
| sfx_impact_01/02.wav | Impact_01 / Impact_02 |
| sfx_boom_heavy.wav | Retro Impact 20_s05 |

## 3) Kenney "RPG Sound Effects (50 free sounds)" — CC0
Repo: https://github.com/zuujis-cc0/opengameart-kenney-sound-effect
Asli: https://opengameart.org/sites/default/files/RPGsounds_Kenney.zip

| File lokal | Sumber asli (OGG/) |
|---|---|
| sfx_footstep1..6.ogg | footstep00..footstep05 |
| sfx_sword_slice1/2.ogg | knifeSlice / knifeSlice2 |
| sfx_chop.ogg | chop |
| sfx_metal_click.ogg | metalClick |
| sfx_metal_latch.ogg | metalLatch |
| sfx_metal_pot.ogg | metalPot1 |
| sfx_cloth_thud.ogg | cloth1 |
| sfx_leather_drop.ogg | dropLeather |

## Catatan
- **Pixabay**: saat pengambilan aset, pixabay.com memblokir unduhan tanpa API key
  (HTTP 403) sehingga set Pixabay tidak dipakai. Kalau ada file SFX Pixabay (CC0),
  unduh manual dari pixabay.com/sound-effects, taruh di folder ini, sesuaikan
  mapping di `tools/generate_nonvocal_sfx.py`, lalu jalankan ulang skripnya.
- File SFX per karakter di `character_moves/` dan `character_attacks/` adalah
  **turunan prosedural** (pitch/tempo/filter per karakter & gerakan) dari file di
  folder ini, di-generate oleh `tools/generate_nonvocal_sfx.py` (FFmpeg).