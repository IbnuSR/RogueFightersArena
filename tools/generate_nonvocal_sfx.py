#!/usr/bin/env python3
"""Generate SFX non-vokal untuk semua 22 karakter & semua gerakan.

Sumber: aset SFX CC0 di assets/audio/sfx_pack/ (OpenGameArt via mirror GitHub
zuujis-cc0; lihat assets/audio/sfx_pack/SOURCES.md). TIDAK memakai suara vokal
dan TIDAK memakai klip dari YouTube (pengganti set lama, FFmpeg saja).

Output:
- assets/audio/character_moves/<char>_<move>.ogg   (walk, run, jump, attack_1..3, shield, hurt, dead)
- assets/audio/character_attacks/<char>_attack_N.ogg (variasi serangan per jurus)

Setiap karakter dapat pitch/tempo/filter berbeda (dirotasi per index) supaya
warna suaranya khas, sesuai gaya: blade (pedang), kick (agile), heavy (berat).

Cara pakai:
  ffmpeg -version    (butuh filter rubberband; build WinGet default sudah punya)
  python tools/generate_nonvocal_sfx.py
"""
import shutil
import subprocess
import sys
from pathlib import Path

root = Path(__file__).parent.parent
pack = root / "assets" / "audio" / "sfx_pack"
moves_dir = root / "assets" / "audio" / "character_moves"
attacks_dir = root / "assets" / "audio" / "character_attacks"

# Semua 22 karakter (13 pemain + 9 musuh/boss)
CHARS = [
    "samurai", "shinobi", "arga", "marco", "dmitri", "lin", "nok", "sora",
    "tyrone", "han", "valeria", "anika", "buruh_bayaran", "penyelundup",
    "geng_jalanan", "akrobat", "murid_dojo", "pengawal_elit", "kapten_brak",
    "ular_neon", "guru_sunyi", "alaric_voss",
]

# Gaya bertarung per karakter -> menentukan warna SFX serangan
STYLE = {
    "samurai": "blade", "shinobi": "blade", "murid_dojo": "blade",
    "sora": "blade", "pengawal_elit": "blade", "guru_sunyi": "blade",
    "arga": "kick", "lin": "kick", "valeria": "kick", "anika": "kick",
    "marco": "kick", "han": "kick", "akrobat": "kick",
    "penyelundup": "kick", "ular_neon": "kick",
    "tyrone": "heavy", "dmitri": "heavy", "nok": "heavy",
    "buruh_bayaran": "heavy", "geng_jalanan": "heavy",
    "kapten_brak": "heavy", "alaric_voss": "heavy",
}

# Sumber per gaya: (swing1, swing2, swing3, impact1, impact2, impact3)
# swing = desingan LIMB-nya (pedang/kick/tinju) supaya terasa sesuai gerak,
# impact = benturan saat mendarat.
STYLE_SOURCES = {
    "blade": {
        "swing": ["sfx_sword_slice1.ogg", "sfx_knife_slice1.wav", "sfx_knife_slice2.wav"],
        "impact": ["sfx_impact_small2.wav", "sfx_hit_light1.ogg", "sfx_punch_medium2.wav"],
    },
    "kick": {
        "swing": ["sfx_whoosh_light.ogg", "sfx_whoosh_mid.ogg", "sfx_whoosh_heavy.ogg"],
        "impact": ["sfx_impact_small1.wav", "sfx_hit_light2.ogg", "sfx_punch_medium1.wav"],
    },
    # Tinju: swing = desingan LUNGAN (whoosh), impact = PUKULAN (punch),
    # bukan desingan pisau -> cocok buat dmitri/tyrone/buruh/geng.
    "heavy": {
        "swing": ["sfx_whoosh_light.ogg", "sfx_whoosh_mid.ogg", "sfx_whoosh_heavy.ogg"],
        "impact": ["sfx_punch_medium1.wav", "sfx_punch_heavy1.wav", "sfx_punch_heavy2.wav"],
    },
}
# Jatuhan/slam berat di attack_3 (leher/grappler & boss). Dmitri (judo throw)
# dapat suara "badan jatuh", bukan tebasan atau pukulan.
SLAM3 = {"dmitri", "kapten_brak", "alaric_voss"}

STEPS = ["sfx_footstep1.ogg", "sfx_footstep2.ogg", "sfx_footstep3.ogg",
         "sfx_footstep4.ogg", "sfx_footstep5.ogg", "sfx_footstep6.ogg"]
SHIELDS = ["sfx_metal_click.ogg", "sfx_metal_latch.ogg", "sfx_metal_pot.ogg"]


def src(name):
    p = pack / name
    if not p.exists():
        print(f"ERROR: sumber tidak ada: {p}", file=sys.stderr)
        sys.exit(1)
    return str(p)


def run_ffmpeg(args, label):
    cmd = ["ffmpeg", "-y", "-loglevel", "error"] + args
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        print(f"FFmpeg gagal ({label}):\n{r.stderr}", file=sys.stderr)
        return False
    return True


def gen_moves(char_id, ci):
    """Generate file character_moves untuk satu karakter."""
    style = STYLE.get(char_id, "kick")
    s = STYLE_SOURCES[style]
    step = STEPS[ci % len(STEPS)]
    step_alt = STEPS[(ci + 2) % len(STEPS)]
    shield = SHIELDS[ci % len(SHIELDS)]
    # Rotasi pitch/tempo per karakter (warna suara khas)
    base_pitch = 0.90 + (ci % 5) * 0.05      # 0.90 .. 1.10
    tempo = 0.95 + (ci % 3) * 0.05           # 0.95 / 1.00 / 1.05

    out = {}

    def single(move, files, dur, pitch, vol, lp=None, hp=None, tempo_adj=None):
        """Campur 1..2 sumber jadi satu klip pendek.

        Satu input  -> seluruh rantai filter digabung jadi satu cabang (jangan
                      pecah ke label [b0] lalu sambung [m] yang tak ada).
        Dua input   -> cabang [b0]/[b1] disatukan amix, lalu rantai [m].
        """
        n = len(files)
        inputs = []
        inputs = ["-i", src(files[0])]
        if n == 1:
            fgraph = (f"[0:a]aresample=44100,atrim=0:{dur},atempo={tempo_adj or tempo},"
                      f"{('lowpass=%d,' % lp) if lp else ''}"
                      f"{('highpass=%d,' % hp) if hp else ''}"
                      f"rubberband=pitch={pitch},volume={vol},aresample=44100[out]")
        else:
            inputs += ["-i", src(files[1])]
            at = tempo_adj if tempo_adj is not None else tempo
            fgraph = (
                "[0:a]aresample=44100,atrim=0:%s,atempo=%s[b0];"
                "[1:a]aresample=44100,adelay=40|40,atrim=0:%s[b1];"
                "[b0][b1]amix=inputs=2:duration=first:dropout_transition=0:normalize=0,"
                "atrim=0:%s%s%srubberband=pitch=%s,volume=%s,aresample=44100[out]"
            ) % (
                dur, at, dur, dur,
                (",lowpass=%d," % lp) if lp else "",
                (",highpass=%d," % hp) if hp else "",
                pitch, vol,
            )
        dst = moves_dir / f"{char_id}_{move}.ogg"
        out[move] = run_ffmpeg(
            inputs + ["-filter_complex", fgraph, "-map", "[out]",
                     "-c:a", "libvorbis", "-q:a", "4", str(dst)],
            f"{char_id}/{move}")

    # walk: langkah kaki lembut (dua variasi langkah berurutan)
    single("walk", [step, step_alt], 0.30, base_pitch + 0.05, 0.55, lp=1500)
    # run: langkah lebih cepat & sedikit lebih keras
    single("run", [step_alt, step], 0.30, base_pitch + 0.10, 0.70, lp=2500,
           tempo_adj=tempo + 0.10)
    # jump: desingan naik
    single("jump", ["sfx_whoosh_jump.ogg"], 0.35, base_pitch + 0.05, 0.80, hp=250,
           tempo_adj=tempo)
    # serangan: desingan (swing) + benturan (impact), benturan menyusul 110-200ms
    for n, (dur, delay_ms, boost) in enumerate(
            [("0.40", "110", 1.00), ("0.45", "140", 1.10), ("0.55", "200", 1.20)],
            start=1):
        move = f"attack_{n}"
        files = [s["swing"][n - 1], s["impact"][n - 1]]
        if n == 3 and char_id in SLAM3:
            # Grappler/leher: swing jadi "badan jatuh", impact jadi "gema berat"
            files[0] = "sfx_leather_drop.ogg"
            files[1] = "sfx_boom_heavy.wav"
        inputs = ["-i", src(files[0]), "-i", src(files[1])]
        fgraph = (
            f"[0:a]aresample=44100,atrim=0:{dur},atempo={tempo}[s];"
            f"[1:a]aresample=44100,adelay={delay_ms}|{delay_ms},atrim=0:{dur}[i];"
            f"[s][i]amix=inputs=2:duration=first:dropout_transition=0:normalize=0,"
            f"atrim=0:{dur},rubberband=pitch={base_pitch},volume={boost},"
            f"aresample=44100[out]"
        )
        dst = moves_dir / f"{char_id}_{move}.ogg"
        out[move] = run_ffmpeg(
            inputs + ["-filter_complex", fgraph, "-map", "[out]",
                     "-c:a", "libvorbis", "-q:a", "4", str(dst)],
            f"{char_id}/{move}")
    # shield: ketukan logam
    single("shield", [shield], 0.30, base_pitch + 0.10, 0.90, lp=4000, hp=200)
    # hurt: benturan ringan + kain (tanpa geraman)
    single("hurt", ["sfx_impact_small1.wav", "sfx_cloth_thud.ogg"], 0.35,
           base_pitch - 0.10, 0.90, lp=3000)
    # dead: badan jatuh + gema berat
    single("dead", ["sfx_leather_drop.ogg", "sfx_boom_heavy.wav"], 0.80,
           base_pitch - 0.25, 1.00, lp=1000)
    return out


def gen_attacks(char_id, ci):
    """Generate file character_attacks (diputar fighter.gd saat menyerang)."""
    style = STYLE.get(char_id, "kick")
    s = STYLE_SOURCES[style]
    tempo = 1.00 + (ci % 4) * 0.04
    out = {}
    for n in (1, 2, 3):
        dur = ("0.35", "0.40", "0.48")[n - 1]
        delay_ms = ("90", "130", "190")[n - 1]
        pitch = (0.80 + (ci % 4) * 0.06) + (0.10 if n == 2 else -0.05 if n == 3 else 0.0)
        imp = s["impact"][n - 1]
        swing = s["swing"][n - 1]
        if n == 3 and char_id in SLAM3:
            swing = "sfx_leather_drop.ogg"  # grappler: swing jadi badan-jatuh
            imp = "sfx_boom_heavy.wav"       # impact jadi gema berat
        inputs = ["-i", src(swing), "-i", src(imp)]
        fgraph = (
            f"[0:a]aresample=44100,atrim=0:{dur},atempo={tempo}[s];"
            f"[1:a]aresample=44100,adelay={delay_ms}|{delay_ms},atrim=0:{dur}[i];"
            f"[s][i]amix=inputs=2:duration=first:dropout_transition=0:normalize=0,"
            f"atrim=0:{dur},rubberband=pitch={pitch:.2f},volume=1.1,"
            f"aresample=44100[out]"
        )
        if n == 3:
            fgraph = fgraph.replace("volume=1.1,", "volume=1.1,aecho=0.8:0.88:15:0.25,")
        dst = attacks_dir / f"{char_id}_attack_{n}.ogg"
        out[f"attack_{n}"] = run_ffmpeg(
            inputs + ["-filter_complex", fgraph, "-map", "[out]",
                     "-c:a", "libvorbis", "-q:a", "5", str(dst)],
            f"{char_id}/attack_{n}")
    return out


def clean_outputs():
    """Hapus file lama (ogg + .import yatim) agar tidak ada sisa set lama."""
    for d in (moves_dir, attacks_dir):
        d.mkdir(parents=True, exist_ok=True)
        for f in d.glob("*.ogg"):
            f.unlink()
            imp = f.with_name(f.name + ".import")
            if imp.exists():
                imp.unlink()


def main():
    if shutil.which("ffmpeg") is None:
        print("ffmpeg tidak ditemukan di PATH.", file=sys.stderr)
        return 1
    bad = [f.name for f in sorted(pack.iterdir())
           if f.suffix.lower() in (".ogg", ".wav") and f.stat().st_size < 200]
    if bad:
        print(f"ERROR: sumber cacat/kecil: {bad}", file=sys.stderr)
        return 1
    clean_outputs()
    total, ok = 0, 0
    for ci, char_id in enumerate(CHARS):
        for res in gen_moves(char_id, ci).values():
            total += 1
            ok += int(res)
        for res in gen_attacks(char_id, ci).values():
            total += 1
            ok += int(res)
        print(f"[{ci + 1:2d}/22] {char_id:<16} {ok}/{total} ok")
    print(f"\nSelesai: {ok}/{total} file SFX digenerate.")
    print(f"  - {moves_dir}")
    print(f"  - {attacks_dir}")
    print("Langkah lanjut: import ulang di Godot (F5 / --import) supaya .import dibuat.")
    return 0


if __name__ == "__main__":
    sys.exit(main())