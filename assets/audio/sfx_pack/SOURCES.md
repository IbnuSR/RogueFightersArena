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
## Rombak total SFX karakter (2026-12-11)

Semua file di `character_moves/` (198) dan `character_attacks/` (66) dibuat ulang
dari sumber CC0 berikut, dilapisi grunt/teriakan jurus, dinormalisasi (loudnorm
-16 LUFS) dan di-encode OGG Vorbis. Palet per karakter disesuaikan senjata/gaya
(samurai katana+sandal kayu, shinobi kunai senyap, tyrone tinju, nok muay thai,
dmitri sambo, valeria luchadora, han aura, guru_sunyi telapak+air, alaric_voss
energi gelap, ular_neon listrik, kapten_brak besi, dst). Skrip pembangunan
disimpan di workspace Muse (`sfx_overhaul/build_batch1.py`, `build_batch2.py`).

Sumber tambahan (semua CC0 / Public Domain, bebas komersial tanpa kredit):
- Kenney Impact Sounds, RPG Audio, Digital Audio, Sci-fi Sounds, Voiceover Pack
  (kenney.nl, License.txt CC0 di tiap paket)
- OpenGameArt "150 Combat Sound Effects" (CC0, LICENSES.txt)
- OpenGameArt RPG Sound Pack (artisticdude, CC0)
- OpenGameArt "25 sounds from Avalanche minigame" (fvcalderan, CC0)
- OpenGameArt grunt pria 15 file (qubodup, CC0)
- OpenGameArt grunt wanita (CC0, di-slice jadi 7 potongan)
- OpenGameArt death/pain grunts pria (CC0)

Catatan: file lama di folder ini (sfx_pack) tetap dipertahankan sebagai bahan
mentah; turunan prosedural lama di character_moves/character_attacks sudah
digantikan hasil rombak ini.


Catatan revisi (2026-12-11, hari yang sama): atas keputusan pemilik proyek,
seluruh SFX karakter dibuat ulang TANPA vokal/grunt â€” murni efek suara yang
dimantapkan (bass boost ringan, kompresi, sub-thump tambahan pada attack_3,
hurt, dan dead; loudnorm -15 LUFS). Sumber CC0 yang sama seperti di atas,
minus sumber grunt.


## Rombak SFX global (2026-12-12)

25 file di assets/audio/ (swing, swing_heavy, hit, hit_heavy, block,
jump, land, ko, bell, ui_click, ui_hover, ui_select, countdown,
round_1, round_2, round_3, final_round, ready, fight, winner,
you_win, you_lose, game_over, round_win, choose_your_character)
dibuat ulang dari sumber CC0 yang sama (Kenney Impact, Kenney Digital,
Kenney Voiceover untuk announcer, OpenGameArt 150 Combat) dengan
rantai pemantapan yang sama (bass, kompresi, sub-thump pada
hit_heavy/ko, loudnorm -15 LUFS; UI -16 LUFS). Announcer memakai
suara manusia Kenney Voiceover; round_1/2/3 dirangkai dari potongan
"round" + angka, fight memakai "go" + denting lonceng.
choose_your_character dibuat dengan TTS (Muse) lalu diproses
pitch-down ringan + rantai yang sama. File .wav lama bernama sama
(countdown, swing, swing_heavy, ui_click, ui_hover, ui_select)
dihapus agar .ogg baru yang terbaca audio_manager.gd. BGM tidak
diubah.

