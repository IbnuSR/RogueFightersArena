# Rogue Fighters Arena

Game fighting 2D yang dibuat dengan **Godot 4.7** — 22 petarung, 4 chapter mode cerita,
mode Free Battle, dan dukungan penuh untuk PC maupun Android.

## Fitur

- **Mode Cerita (Story Mode)** — 4 chapter, masing-masing 3 stage + 1 boss:
  1. **Dermaga** — Buruh Bayaran, Penyelundup, Geng Jalanan, boss **Kapten Brak**
  2. **Lorong Neon** — Dmitri, Lin, Nok, boss **Ular Neon**
  3. **Dojo Bayangan** — Sora, Tyrone, Han, boss **Guru Sunyi**
  4. **Menara Voss** — Valeria, Anika, Murid Dojo, boss **Alaric Voss**
- **Free Battle** — lawan AI (1 pemain) atau versus 2 pemain di satu perangkat,
  semua karakter terbuka.
- **22 karakter** — 12 protagonis, 6 musuh, 4 boss, masing-masing dengan statistik
  dan ciri khas bertarung sendiri.
- **Sistem unlock** — mulai dengan Samurai, Shinobi, Arga, dan Marco; karakter lain
  terbuka dengan menyelesaikan stage. Akrobat terbuka setelah Chapter 2 stage 4,
  Pengawal Elit setelah Chapter 4 stage 3.
- **Pertarungan best-of-3** — menangkan 2 ronde, timer 60 detik per ronde.
  Jika waktu habis, ronde ditentukan dari persentase HP tersisa.
- **AI 3 tingkat kesulitan** — MUDAH, NORMAL, SUSAH (default: SUSAH).
  AI punya refleks menangkis serangan pemain, dengan celah setelah menangkis
  agar pemain tetap bisa membalas.
- **Sistem pertarungan** — 3 serangan per karakter, block/tangkis (chip damage
  kecil), combo scaling, throw anti-block, efek hit-stop, screen shake,
  dan slow-motion saat K.O.
- **Audio** — SFX gerakan khas per karakter (sumber CC0, lihat
  `assets/audio/sfx_pack/SOURCES.md`), musik latar, dan announcer vokal
  ("Round Won!", "Stage Clear!", nama pemenang, nama karakter saat memilih).
- **Visual** — background video animasi di menu dan arena, sprite pixel-art
  4 frame per gerakan, tampilan responsif yang menyesuaikan semua ukuran
  layar HP tanpa memotong teks desain.
- **Settings** — volume musik & SFX, pilihan kesulitan, hapus progres
  (dengan konfirmasi).
- **Kontrol sentuh Android** — 8 tombol layar: gerak kiri/kanan, lompat,
  serangan 1/2/3, block, dan pause.

## Cara Main

### PC

1. Buka project ini di Godot 4.7, tekan **F5** (Play).
2. Di menu utama pilih **STORY MODE** untuk mode cerita atau **FREE BATTLE**
   untuk pertarungan bebas.
3. Pilih karakter, lalu menangkan 2 ronde untuk memenangkan pertandingan.

### Android

Unduh APK dari tab **Actions** di GitHub (artifact `RogueFightersArena-APK`
dari run terakhir), atau ekspor sendiri (lihat bagian Build di bawah).
Saat pertama memasang, izinkan "instal aplikasi dari sumber tidak dikenal"
untuk aplikasi file manager yang dipakai.

## Kontrol

### Pemain 1 (keyboard)

| Tombol | Aksi |
|---|---|
| A / D | Gerak kiri / kanan |
| Spasi | Lompat |
| S | Block / tangkis (tahan) |
| J / K / L | Serangan 1 / 2 / 3 |
| I | Throw (banting musuh yang sedang block, jarak dekat) |

### Pemain 2 (versus lokal)

| Tombol | Aksi |
|---|---|
| Panah kiri / kanan | Gerak |
| Panah atas | Lompat |
| Panah bawah | Block / tangkis (tahan) |
| , / . / / | Serangan 1 / 2 / 3 |
| M | Throw |

**ESC** = pause.

### Layar sentuh (Android)

- Kiri bawah: gerak kiri / kanan
- Kanan bawah: lompat (pojok), serangan 1 di kirinya, serangan 2 di atasnya,
  serangan 3 diagonal, block di sisi dalam
- Atas tengah: pause

## Build APK Android

### Cara cloud (GitHub Actions)

1. Buka tab **Actions** → workflow **Build Android APK**.
2. Klik **Run workflow** (branch `main`).
3. Setelah selesai, unduh artifact **RogueFightersArena-APK**.

Workflow hanya berjalan manual agar kuota Actions tidak terbuang.

### Cara lokal

Butuh Godot 4.7.2 + export templates, Android SDK (platform-tools,
platform android-35, build-tools 35.0.0), JDK, dan debug keystore.
Atur path-nya di Editor Settings Godot, lalu:

```
Godot --headless --path . --export-debug Android build/RogueFightersArena.apk
```

## Struktur Proyek

- `fighters/fighter.gd` — inti petarung: fisik, serangan, block, throw,
  data 22 karakter, dan pembuatan animasi dari sprite sheet.
- `HumanController.gd` — input pemain (keyboard & sentuh) dengan buffer
  agar tidak ada input yang hilang.
- `ai_controller.gd` — otak musuh: agresivitas, jarak, refleks tangkis.
- `arenas/` — arena Chapter 1–4 dan Free Battle: aturan ronde, timer,
  popup hasil stage, unlock karakter.
- `scripts/manager/` — GameState, GameSession, ProgressManager (save
  progres & settings), AudioManager.
- `scripts/ui/video_cover.gd` — background video responsif (mode contain
  agar teks desain tidak terpotong di layar HP mana pun).
- `ui/` — layar pilih karakter, settings, kontrol sentuh.
- `assets/` — sprite karakter, background video, audio, dan UI.
- `tests/` — tes headless (frame animasi, progres cerita, keadilan arena).

Menjalankan tes:

```
Godot --headless --path . --script res://tests/story_mode.gd
```

## Kredit

Dikembangkan oleh tim RogueFightersArena (IbnuSR, Muhammad Iqbal Rakha',
MuhFerdian). Efek suara berasal dari sumber CC0 — daftar lengkapnya ada di
`assets/audio/sfx_pack/SOURCES.md`.
