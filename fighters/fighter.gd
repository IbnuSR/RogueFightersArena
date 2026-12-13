extends CharacterBody2D

signal health_changed(current: int, maximum: int)
signal died
signal got_hit(damage: int)
signal did_block()
signal meter_changed(value: float)
signal combo_changed(count: int)
signal did_special
signal did_throw
signal stance_changed(stance_name: String)

@export var body_color: Color = Color(0.2, 0.4, 1.0)
@export var walk_speed: float = 300.0
@export var jump_velocity: float = -900.0
@export var gravity: float = 2400.0
@export var max_health: int = 100
var dmg_mult: float = 1.0
var spd_mult: float = 1.0
@export var character_id: String = "samurai"

# Data sprite per karakter: [jumlah_frame, lebar_frame_px] untuk tiap animasi.
# (Dihitung dari file PNG aslinya, cocok dengan potongan di scene.)
const CHARACTERS := {
	"samurai": {
		"folder": "res://assets/fighters/fighter_samurai",
		"frame_h": 256,
		"sprite_scale": 1.0,
		"feet_y": 245,
		# Attack 3 digambar lebih kecil; scale 1.25 menyamakan tinggi badan
		# dengan animasi lain. Posisi Y dihitung dari titik kaki (feet_y=245)
		# supaya telapak tetap menapak di titik tanah yang sama.
		"anim_fix": {"attack_3": [1.25, -156.3]},
		"anim_speeds": {"idle": 4.0, "walk": 8.0, "run": 10.0, "jump": 6.0, "attack_1": 12.0, "attack_2": 9.0, "attack_3": 6.0, "shield": 8.0, "hurt": 8.0, "dead": 5.0},
		"frames": {
			"attack_1": [4, 256], "attack_2": [4, 256], "attack_3": [4, 256],
			"dead": [4, 256], "hurt": [4, 256], "idle": [4, 256],
			"jump": [4, 256], "run": [4, 256], "shield": [4, 256], "walk": [4, 256],
		},
	},
	"shinobi": {
		"folder": "res://assets/enemies/enemy_shinobi",
		"frame_h": 256,
		"sprite_scale": 1.154,
		"feet_y": 245,
		"frames": {
			"idle": [4, 256], "walk": [4, 256], "run": [4, 256], "jump": [4, 256],
			"attack_1": [4, 256], "attack_2": [4, 256], "attack_3": [4, 256],
			"shield": [4, 256], "hurt": [4, 256], "dead": [4, 256],
		},
	},
	"arga": {
		"folder": "res://assets/fighters/fighter_arga",
		# Skala 1.273 (10 Nov 2026): tinggi badan median idle Arga 188,5 px
		# x 1.273 = 240 px, sama dengan Samurai (247) & Shinobi (237).
		# Skala lama 0.949 warisan art lama -> Arga cuma 179 px, kekecilan.
		# anim_fix dihitung ulang dari skala baru (rumus process_arga_v2.py).
		"frame_h": 256,
		"sprite_scale": 1.273,
		"feet_y": 237,
		"stats": {"hp": 100, "dmg": 1.0, "spd": 1.0},
		"anim_fix": {"walk": [1.273, -157.7], "run": [1.368, -139.3], "jump": [1.423, -166.6], "attack_1": [1.184, -161.6], "attack_2": [1.273, -172.9], "attack_3": [1.273, -172.9], "shield": [0.955, -131.3], "hurt": [1.273, -172.9], "dead": [1.719, -230.0]},
		"anim_speeds": {"walk": 12.0, "attack_3": 13.0, "jump": 7.0},
		"frames": {
			"attack_1": [5, 149], "attack_2": [5, 156], "attack_3": [8, 302],
			"dead": [8, 185], "hurt": [4, 146], "idle": [6, 125],
			"jump": [5, 189], "run": [6, 140], "shield": [4, 165], "walk": [10, 130],
		},
	},
	"marco": {
		"folder": "res://assets/fighters/fighter_marco",
		"frame_h": 256,
		"sprite_scale": 1.120,
		"feet_y": 256,
		"stats": {"hp": 90, "dmg": 0.9, "spd": 1.15},
		"frames": {
			"idle": [8, 256],
			"walk": [8, 256],
			"run": [7, 256],
			"jump": [8, 256],
			"attack_1": [6, 256],
			"attack_2": [6, 256],
			"attack_3": [10, 256],
			"shield": [5, 256],
			"hurt": [3, 256],
			"dead": [7, 256],
		},
	},
	"dmitri": {
		"folder": "res://assets/fighters/fighter_dmitri",
		"frame_h": 256,
		"sprite_scale": 1.0,
		"feet_y": 245,
		"stats": {"hp": 140, "dmg": 1.2, "spd": 0.85},
		"anim_fix": {"walk": [1.0, -140.0], "run": [1.0, -140.0], "jump": [1.0, -140.0], "attack_1": [1.0, -140.0], "attack_2": [1.0, -140.0], "attack_3": [1.0, -140.0], "shield": [1.0, -140.0], "hurt": [1.0, -140.0], "dead": [1.0, -140.0]},
		"anim_speeds": {"idle": 5.0, "walk": 8.0, "run": 9.0, "jump": 7.0, "attack_1": 8.0, "attack_2": 6.0, "attack_3": 5.0, "shield": 7.0, "hurt": 7.0, "dead": 5.0},
		"frames": {
			"idle": [4, 256],
			"walk": [4, 256],
			"run": [4, 256],
			"jump": [4, 256],
			"attack_1": [4, 256],
			"attack_2": [4, 256],
			"attack_3": [4, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [4, 256],
		},
	},
	"lin": {
		"folder": "res://assets/fighters/fighter_lin",
		"frame_h": 256,
		"sprite_scale": 1.050,
		"feet_y": 256,
		"stats": {"hp": 90, "dmg": 0.8, "spd": 1.05},
		"anim_speeds": {"attack_1": 24.0, "attack_2": 18.0, "attack_3": 13.5},
		"frames": {
			"idle": [6, 256],
			"walk": [5, 256],
			"run": [6, 256],
			"jump": [7, 256],
			"attack_1": [8, 256],
			"attack_2": [8, 256],
			"attack_3": [8, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [5, 256],
		},
	},
	"nok": {
		"folder": "res://assets/fighters/fighter_nok",
		"frame_h": 256,
		"sprite_scale": 1.154,
		"feet_y": 245,
		"stats": {"hp": 105, "dmg": 1.1, "spd": 1.0},
		"frames": {
			"idle": [4, 256],
			"walk": [4, 256],
			"run": [4, 256],
			"jump": [4, 256],
			"attack_1": [4, 256],
			"attack_2": [4, 256],
			"attack_3": [4, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [4, 256],
		},
	},
	"sora": {
		"folder": "res://assets/fighters/fighter_sora",
		"frame_h": 256,
		"sprite_scale": 1.039,
		"feet_y": 256,
		"stats": {"hp": 95, "dmg": 1.0, "spd": 1.05},
		"anim_fix": {"walk": [1.039, -143.0], "run": [1.039, -127.4], "jump": [1.039, -118.1], "attack_1": [1.039, -143.0], "attack_2": [1.039, -143.0], "attack_3": [1.039, -140.9], "shield": [1.039, -143.0], "hurt": [1.039, -143.0], "dead": [1.385, -187.2]},
		"anim_speeds": {"idle": 4.0, "walk": 8.0, "run": 10.0, "jump": 6.0, "attack_1": 12.0, "attack_2": 9.0, "attack_3": 6.0, "shield": 12.0, "hurt": 8.0, "dead": 5.0},
		"frames": {
			"idle": [4, 256],
			"walk": [4, 256],
			"run": [4, 256],
			"jump": [4, 256],
			"attack_1": [4, 256],
			"attack_2": [4, 256],
			"attack_3": [4, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [4, 256],
		},
	},
	"tyrone": {
		"folder": "res://assets/fighters/fighter_tyrone",
		"frame_h": 256,
		"sprite_scale": 1.212,
		"feet_y": 229,
		"stats": {"hp": 110, "dmg": 1.15, "spd": 0.95},
		
		"anim_fix": {"walk": [1.212, -144.5], "run": [1.212, -140.9], "jump": [1.212, -149.4], "attack_1": [1.212, -151.8], "attack_2": [1.212, -153.0], "attack_3": [1.212, -159.1], "shield": [1.138, -144.3], "hurt": [1.212, -153.0], "dead": [1.212, -133.0]},
		"anim_speeds": {"idle": 4.0, "walk": 8.0, "run": 10.0, "jump": 6.0, "attack_1": 12.0, "attack_2": 9.0, "attack_3": 6.0, "shield": 4.0, "hurt": 8.0, "dead": 5.0},
		"frames": {
			"idle": [4, 256],
			"walk": [4, 256],
			"run": [4, 256],
			"jump": [4, 256],
			"attack_1": [4, 256],
			"attack_2": [4, 256],
			"attack_3": [4, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [4, 256],
		},
	},
	"han": {
		"folder": "res://assets/fighters/fighter_han",
		"frame_h": 256,
		"sprite_scale": 1.267,
		"feet_y": 241,
		"stats": {"hp": 90, "dmg": 1.0, "spd": 1.1},
		"anim_fix": {"walk": [1.267, -152.5], "run": [1.267, -150.0], "jump": [1.267, -149.4], "attack_1": [1.267, -148.7], "attack_2": [1.267, -151.2], "attack_3": [1.267, -152.5], "shield": [1.267, -151.2], "hurt": [1.267, -151.2], "dead": [1.267, -143.6]},
		"anim_speeds": {"idle": 4.0, "walk": 8.0, "run": 10.0, "jump": 6.0, "attack_1": 12.0, "attack_2": 9.0, "attack_3": 6.0, "shield": 8.0, "hurt": 8.0, "dead": 5.0},
		"frames": {
			"idle": [4, 256],
			"walk": [4, 256],
			"run": [4, 256],
			"jump": [4, 256],
			"attack_1": [4, 256],
			"attack_2": [4, 256],
			"attack_3": [4, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [4, 256],
		},
	},
	"valeria": {
		"folder": "res://assets/fighters/fighter_valeria",
		"frame_h": 256,
		"sprite_scale": 1.154,
		"feet_y": 245,
		"stats": {"hp": 95, "dmg": 1.05, "spd": 1.1},
		"anim_fix": {"walk": [1.154, -144.4], "run": [1.154, -140.9], "jump": [1.154, -137.5], "attack_1": [1.154, -144.4], "attack_2": [1.154, -144.4], "attack_3": [1.154, -144.4], "shield": [1.154, -144.4], "hurt": [1.154, -144.4], "dead": [1.154, -144.4]},
		"anim_speeds": {"idle": 4.0, "walk": 8.0, "run": 10.0, "jump": 6.0, "attack_1": 12.0, "attack_2": 9.0, "attack_3": 6.0, "shield": 8.0, "hurt": 8.0, "dead": 5.0},
		"frames": {
			"idle": [4, 256],
			"walk": [4, 256],
			"run": [4, 256],
			"jump": [4, 256],
			"attack_1": [4, 256],
			"attack_2": [4, 256],
			"attack_3": [4, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [4, 256],
		},
	},
	"anika": {
		"folder": "res://assets/fighters/fighter_anika",
		"frame_h": 256,
		"sprite_scale": 1.20,
		"feet_y": 256,
		"stats": {"hp": 85, "dmg": 0.9, "spd": 1.2},
		"frames": {
			"idle": [6, 256],
			"walk": [6, 256],
			"run": [6, 256],
			"jump": [4, 256],
			"attack_1": [6, 256],
			"attack_2": [5, 256],
			"attack_3": [5, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [4, 256],
		},
	},
	"buruh_bayaran": {
		# Badan asli AI (bukan palette swap): 10 animasi prosedural dari
		# gambar badan unik (tools/build_enemy_strips_fine.py). Badan 220 px,
		# scale 240/220 = 1.091, kaki y=256, tanpa anim_fix.
		"folder": "res://assets/fighters/fighter_buruh",
		"frame_h": 256,
		"sprite_scale": 1.195,
		"feet_y": 245,
		"stats": {"hp": 120, "dmg": 1.1, "spd": 0.8},
		"anim_fix": {"walk": [1.195, -150.0], "run": [1.195, -150.0], "jump": [1.195, -150.0], "attack_1": [1.195, -150.0], "attack_2": [1.195, -150.0], "attack_3": [1.195, -150.0], "shield": [1.195, -150.0], "hurt": [1.195, -150.0], "dead": [1.195, -150.0]},
		"anim_speeds": {"idle": 4.0, "walk": 8.0, "run": 10.0, "jump": 6.0, "attack_1": 12.0, "attack_2": 9.0, "attack_3": 6.0, "shield": 8.0, "hurt": 8.0, "dead": 5.0},
		"frames": {
			"idle": [4, 256],
			"walk": [4, 256],
			"run": [4, 256],
			"jump": [4, 256],
			"attack_1": [4, 256],
			"attack_2": [4, 256],
			"attack_3": [4, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [4, 256],
		},
	},
	"penyelundup": {
		# Badan asli AI (bukan palette swap): 10 animasi prosedural dari
		# gambar badan unik (tools/build_enemy_strips_fine.py). Badan 220 px,
		# scale 240/220 = 1.091, kaki y=256, tanpa anim_fix.
		"folder": "res://assets/fighters/fighter_penyelundup",
		"frame_h": 256,
		"sprite_scale": 1.159,
		"feet_y": 245,
		"stats": {"hp": 85, "dmg": 0.9, "spd": 1.2},
		"anim_fix": {"walk": [1.159, -151.4], "run": [1.159, -150.8], "jump": [1.159, -150.8], "attack_1": [1.159, -150.8], "attack_2": [1.159, -150.8], "attack_3": [1.159, -150.8], "shield": [1.159, -150.8], "hurt": [1.159, -150.8], "dead": [1.159, -150.8]},
		"anim_speeds": {"idle": 4.0, "walk": 8.0, "run": 10.0, "jump": 6.0, "attack_1": 12.0, "attack_2": 9.0, "attack_3": 6.0, "shield": 8.0, "hurt": 8.0, "dead": 5.0},
		"frames": {
			"idle": [4, 256],
			"walk": [4, 256],
			"run": [4, 256],
			"jump": [4, 256],
			"attack_1": [4, 256],
			"attack_2": [4, 256],
			"attack_3": [4, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [4, 256],
		},
	},
	"geng_jalanan": {
		# Badan asli AI (bukan palette swap): 10 animasi prosedural dari
		# gambar badan unik (tools/build_enemy_strips_fine.py). Badan 220 px,
		# scale 240/220 = 1.091, kaki y=256, tanpa anim_fix.
		"folder": "res://assets/fighters/fighter_geng",
		"frame_h": 256,
		"sprite_scale": 1.159,
		"feet_y": 245,
		"stats": {"hp": 95, "dmg": 1.0, "spd": 1.0},
		"anim_fix": {"walk": [1.159, -151.4], "run": [1.159, -151.4], "jump": [1.159, -151.4], "attack_1": [1.159, -151.4], "attack_2": [1.159, -151.4], "attack_3": [1.159, -151.4], "shield": [1.159, -151.4], "hurt": [1.159, -151.4], "dead": [1.159, -151.4]},
		"anim_speeds": {"idle": 4.0, "walk": 8.0, "run": 10.0, "jump": 6.0, "attack_1": 12.0, "attack_2": 9.0, "attack_3": 6.0, "shield": 8.0, "hurt": 8.0, "dead": 5.0},
		"frames": {
			"idle": [4, 256],
			"walk": [4, 256],
			"run": [4, 256],
			"jump": [4, 256],
			"attack_1": [4, 256],
			"attack_2": [4, 256],
			"attack_3": [4, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [4, 256],
		},
	},
	"akrobat": {
		# Badan asli AI (bukan palette swap): 10 animasi prosedural dari
		# gambar badan unik (tools/build_enemy_strips_fine.py). Badan 220 px,
		# scale 240/220 = 1.091, kaki y=256, tanpa anim_fix.
		"folder": "res://assets/fighters/fighter_akrobat",
		"frame_h": 256,
		"sprite_scale": 1.159,
		"feet_y": 245,
		"stats": {"hp": 85, "dmg": 0.9, "spd": 1.25},
		"anim_fix": {"walk": [1.159, -151.4], "run": [1.159, -151.4], "jump": [1.159, -151.4], "attack_1": [1.159, -151.4], "attack_2": [1.159, -151.4], "attack_3": [1.159, -151.4], "shield": [1.159, -151.4], "hurt": [1.159, -151.4], "dead": [1.159, -151.4]},
		"anim_speeds": {"idle": 4.0, "walk": 10.0, "run": 12.0, "jump": 8.0, "attack_1": 14.0, "attack_2": 11.0, "attack_3": 8.0, "shield": 10.0, "hurt": 10.0, "dead": 5.0},
		"frames": {
			"idle": [4, 256],
			"walk": [4, 256],
			"run": [4, 256],
			"jump": [4, 256],
			"attack_1": [4, 256],
			"attack_2": [4, 256],
			"attack_3": [4, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [4, 256],
		},
	},
	"murid_dojo": {
		# Desain baru sprite sheet (256x256 uniform): 10 animasi dari
		# aset asli AI hand-drawn. Badan 206 px, scale 1.124 (tinggi 231.5 px),
		# kaki y=256 seragam tanpa anim_fix.
		"folder": "res://assets/fighters/fighter_murid",
		"frame_h": 256,
		"sprite_scale": 1.124,
		"feet_y": 256,
		"stats": {"hp": 100, "dmg": 1.0, "spd": 1.0},
		"frames": {
			"idle": [6, 256],
			"walk": [5, 256],
			"run": [7, 256],
			"jump": [8, 256],
			"attack_1": [6, 256],
			"attack_2": [5, 256],
			"attack_3": [7, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [4, 256],
		},
	},
	"pengawal_elit": {
		# Badan asli AI (bukan palette swap): 10 animasi prosedural dari
		# gambar badan unik (tools/build_enemy_strips_fine.py). Badan 220 px,
		# scale 240/220 = 1.091, kaki y=256, tanpa anim_fix.
		"folder": "res://assets/fighters/fighter_pengawal",
		"frame_h": 256,
		"sprite_scale": 1.159,
		"feet_y": 245,
		"stats": {"hp": 115, "dmg": 1.1, "spd": 1.0},
		"anim_fix": {"walk": [1.159, -151.4], "run": [1.159, -151.4], "jump": [1.159, -151.4], "attack_1": [1.159, -151.4], "attack_2": [1.159, -151.4], "attack_3": [1.159, -151.4], "shield": [1.159, -151.4], "hurt": [1.159, -151.4], "dead": [1.159, -151.4]},
		"anim_speeds": {"idle": 4.0, "walk": 8.0, "run": 10.0, "jump": 6.0, "attack_1": 12.0, "attack_2": 9.0, "attack_3": 6.0, "shield": 8.0, "hurt": 8.0, "dead": 5.0},
		"frames": {
			"idle": [4, 256],
			"walk": [4, 256],
			"run": [4, 256],
			"jump": [4, 256],
			"attack_1": [4, 256],
			"attack_2": [4, 256],
			"attack_3": [4, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [4, 256],
		},
	},
	"kapten_brak": {
		"folder": "res://assets/bosses/boss_kapten_brak",
		"frame_h": 256,
		"sprite_scale": 1.15,
		"feet_y": 256,
		"stats": {"hp": 160, "dmg": 1.2, "spd": 0.85},
		"anim_speeds": {
			"idle": 4.0,
			"walk": 6.0,
			"run": 8.0,
			"jump": 6.0,
			"attack_1": 8.0,
			"attack_2": 8.0,
			"attack_3": 6.0,
			"shield": 4.0,
			"hurt": 6.0,
			"dead": 4.0
		},
		"frames": {
			"idle": [4, 256],
			"walk": [4, 256],
			"run": [4, 256],
			"jump": [4, 256],
			"attack_1": [4, 256],
			"attack_2": [4, 256],
			"attack_3": [4, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [4, 256],
		},
	},
	"ular_neon": {
		# Badan asli AI (bukan palette swap): 10 animasi prosedural dari
		# 1 gambar badan (tools/build_boss_strips.py). Badan 220 px,
		# scale 240/220 = 1.091, kaki y=256, tanpa anim_fix.
		"folder": "res://assets/bosses/boss_ular_neon",
		"frame_h": 256,
		"sprite_scale": 1.039,
		"feet_y": 251,
		"stats": {"hp": 130, "dmg": 1.1, "spd": 1.3},
		"anim_fix": {"walk": [1.039, -138.3], "run": [1.039, -136.2], "jump": [1.039, -107.9], "attack_1": [1.039, -133.7], "attack_2": [1.039, -112.0], "attack_3": [1.039, -104.2], "shield": [1.039, -133.7], "hurt": [1.039, -138.3], "dead": [1.039, -38.7]},
		"anim_speeds": {"idle": 4.0, "walk": 8.0, "run": 10.0, "jump": 6.0, "attack_1": 12.0, "attack_2": 9.0, "attack_3": 6.0, "shield": 12.0, "hurt": 8.0, "dead": 5.0},
		"frames": {
			"idle": [4, 256],
			"walk": [4, 256],
			"run": [4, 256],
			"jump": [4, 256],
			"attack_1": [4, 256],
			"attack_2": [4, 256],
			"attack_3": [4, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [4, 256],
		},
	},
	"guru_sunyi": {
		# Badan asli AI (bukan palette swap): 10 animasi prosedural dari
		# 1 gambar badan (tools/build_boss_strips.py). Badan 220 px,
		# scale 240/220 = 1.091, kaki y=256, tanpa anim_fix.
		"folder": "res://assets/bosses/boss_guru_sunyi",
		"frame_h": 256,
		"sprite_scale": 1.194,
		"feet_y": 246,
		"stats": {"hp": 150, "dmg": 1.1, "spd": 0.95},
		"anim_fix": {"walk": [1.194, -150.4], "run": [1.194, -150.4], "jump": [1.194, -150.4], "attack_1": [1.194, -150.4], "attack_2": [1.194, -150.4], "attack_3": [1.194, -150.4], "shield": [1.194, -150.4], "hurt": [1.194, -150.4], "dead": [1.194, -150.4]},
		"anim_speeds": {"idle": 4.0, "walk": 8.0, "run": 10.0, "jump": 6.0, "attack_1": 12.0, "attack_2": 9.0, "attack_3": 6.0, "shield": 8.0, "hurt": 8.0, "dead": 5.0},
		"frames": {
			"idle": [4, 256],
			"walk": [4, 256],
			"run": [4, 256],
			"jump": [4, 256],
			"attack_1": [4, 256],
			"attack_2": [4, 256],
			"attack_3": [4, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [4, 256],
		},
	},
	"alaric_voss": {
		# Boss akhir Chapter 4 (GDD v2.0 §4): badan asli AI, 10 animasi
		# prosedural dari 1 gambar badan (tools/build_boss_strips.py).
		# Badan 220 px, scale 240/220 = 1.091, kaki y=256, tanpa anim_fix.
		"folder": "res://assets/bosses/boss_alaric_voss",
		"frame_h": 256,
		"sprite_scale": 1.35,
		"feet_y": 245,
		"stats": {"hp": 200, "dmg": 1.3, "spd": 1.0},
		"anim_fix": {"walk": [1.35, -168.0], "run": [1.35, -168.0], "jump": [1.35, -168.0], "attack_1": [1.35, -168.0], "attack_2": [1.35, -168.0], "attack_3": [1.35, -168.0], "shield": [1.35, -168.0], "hurt": [1.35, -168.0], "dead": [1.35, -189.0]},
		"anim_speeds": {"idle": 5.0, "walk": 8.0, "run": 9.0, "jump": 7.0, "attack_1": 8.0, "attack_2": 6.0, "attack_3": 6.0, "shield": 7.0, "hurt": 7.0, "dead": 5.0},
		"frames": {
			"idle": [4, 256],
			"walk": [4, 256],
			"run": [4, 256],
			"jump": [4, 256],
			"attack_1": [4, 256],
			"attack_2": [4, 256],
			"attack_3": [4, 256],
			"shield": [4, 256],
			"hurt": [4, 256],
			"dead": [4, 256],
		},
	},
}

# Kecepatan animasi per jenis (fps) — idle lambat, serangan cepat & snappy
const ANIM_SPEEDS := {
	"idle": 5.0, "walk": 10.0, "run": 12.0, "jump": 9.0,
	"attack_1": 14.0, "attack_2": 12.0, "attack_3": 10.0,
	"shield": 6.0, "hurt": 10.0, "dead": 6.0,
}

# Data serangan. Nama key SAMA PERSIS dengan nama animasi di SpriteFrames
const ATTACKS := {
	"attack_1": {"damage": 6, "startup": 0.08, "active": 0.08, "recovery": 0.15,
		"reach": 80.0, "height": -120.0, "size": Vector2(70, 40)},
	"attack_2": {"damage": 10, "startup": 0.12, "active": 0.10, "recovery": 0.22,
		"reach": 90.0, "height": -125.0, "size": Vector2(80, 45)},
	"attack_3": {"damage": 15, "startup": 0.18, "active": 0.12, "recovery": 0.30,
		"reach": 110.0, "height": -100.0, "size": Vector2(100, 50)},
}

const STAND_HEIGHT := 180.0
const CROUCH_HEIGHT := 110.0
const BODY_WIDTH := 80.0

@onready var body: ColorRect = $Body
@onready var nose: ColorRect = $Nose
@onready var shape_node: CollisionShape2D = $CollisionShape2D
@onready var hitbox: Area2D = $Hitbox
@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var hitbox_visual: ColorRect = $Hitbox/ColorRect
@onready var sprite: AnimatedSprite2D = $Sprite

var health: int
var facing := 1
var is_crouching := false
var is_attacking := false
var attack_active := false
var is_dead := false
var is_hurt := false
var can_fight := false
var current_damage := 0
var already_hit: Array = []
var opponent: Node2D = null

# --- Mekanik GDD v2.0 (hitstun, blockstun, kombo, meter, throw, jongkok) ---
# Nilai default sesuai tugas; lihat _compute_hit_damage / take_damage.
const METER_MAX := 100.0
const METER_GAIN_HIT := 12.0    # menyerang yang kena
const METER_GAIN_HURT := 8.0    # terkena serangan
const METER_GAIN_BLOCK := 4.0   # menangkis
const SPECIAL_DAMAGE := 25      # jurus spesial: flat, tidak kena scaling kombo
const THROW_DAMAGE := 8
# Jarak throw 100px (BUKAN 70): lebar badan 80px membuat jarak pusat dua
# petarung praktis tidak pernah <80px (fisika mendorong badan yang
# berhimpitan); 70px tidak akan pernah tercapai saat berhadapan.
const THROW_RANGE := 100.0
const THROW_KNOCKDOWN := 0.6    # lawan tidak bisa bergerak setelah dilempar

var meter: float = 0.0
var combo_count: int = 0
var last_combo: int = 0         # kombo terakhir yang mendarat (untuk HUD/arena)
var hitstun_timer: float = 0.0  # >0 = korban tidak bisa bergerak/menyerang
var blockstun_timer: float = 0.0
var knockback_timer: float = 0.0
var throw_cd: float = 0.0
var combo_reset_timer: float = 0.0
var block_hold_time: float = 0.0  # berapa lama tombol block sedang ditahan
var counter_buff: bool = false  # Sora: serangan berikutnya +50% (habis 1x pakai)
var stance_name: String = "menyerang"  # Arga: "menyerang" / "bertahan"
var trait_id: String = "none"
var character_data_res: Resource = null  # .tres data/characters/<id>.tres bila ada
var current_attack_name: String = ""
var current_is_special: bool = false
var current_is_crouch_attack: bool = false
var _special_flash_timer: float = 0.0

# Trait per karakter bila .tres tidak ada (fallback; .tres menimpa ini).
const TRAIT_BY_CHARACTER := {
	"samurai": "none", "shinobi": "shinobi_swift", "arga": "arga_stance",
	"marco": "marco_lowkick", "dmitri": "dmitri_throw", "lin": "lin_combo",
	"nok": "nok_close", "sora": "sora_counter", "tyrone": "tyrone_jab",
	"han": "han_longkick", "valeria": "valeria_air", "anika": "anika_flex",
}

# input_state disesuaikan dengan nama aksi baru
var input_state := {
	"left": false, "right": false,
	"jump": false, "block": false, "crouch": false,
	"attack_1": false, "attack_2": false, "attack_3": false,
	"special": false, "throw": false,
}

func _ready() -> void:
	set_character(character_id)
	shape_node.shape = shape_node.shape.duplicate()
	hitbox_shape.shape = hitbox_shape.shape.duplicate()
	health = max_health
	hitbox.monitoring = false
	hitbox_visual.hide()
	add_to_group("fighters")
	_apply_facing()

	if body: body.visible = false
	if nose: nose.visible = false


# Membangun SpriteFrames dari folder karakter (dipakai untuk ganti samurai/shinobi)
func set_character(char_id: String) -> void:
	if sprite == null:
		sprite = get_node_or_null("Sprite")
	var requested_id := char_id
	if not CHARACTERS.has(char_id):
		char_id = "samurai"
	character_id = char_id
	var data: Dictionary = CHARACTERS[char_id]
	char_data = data
	var frame_data: Dictionary = data["frames"]
	var frame_h: int = data.get("frame_h", 128)
	# Override kecepatan animasi per karakter (mis. Arga: walk/attack_3/jump
	# disesuaikan dengan jumlah frame & durasi geraknya); kalau tidak ada,
	# pakai ANIM_SPEEDS global.
	var speed_over: Dictionary = data.get("anim_speeds", {})
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for anim_name in frame_data:
		frames.add_animation(anim_name)
		var spec: Array = frame_data[anim_name]
		var count: int = spec[0]
		var frame_w: int = spec[1]
		var texture_name: String = anim_name
		var tex: Texture2D = load(data["folder"] + "/" + texture_name + ".png")
		for i in count:
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(i * frame_w, 0, frame_w, frame_h)
			frames.add_frame(anim_name, at)
		frames.set_animation_speed(anim_name,
			float(speed_over.get(anim_name, ANIM_SPEEDS.get(anim_name, 8.0))))
		# FIX (2026-11-10): animasi "dead" JANGAN looping — kalau looping,
		# karakter yang sudah pingsan akan bangun lagi (frame awal = berdiri)
		# lalu tidur lagi, berulang-ulang. Dengan loop=false, animasi mati
		# berhenti di frame terakhir (terbaring) dan diam di sana sampai
		# ronde berikutnya (reset_for_next_round mainkan "idle" lagi).
		# Animasi lain tetap looping seperti biasa.
		frames.set_animation_loop(anim_name, anim_name != "dead")
	
	if sprite != null:
		sprite.sprite_frames = frames
		var sc: float = float(data.get("sprite_scale", 3.0))
		base_scale = sc
		# Samakan tinggi visual & posisi kaki di tanah untuk semua karakter.
		# Kaki (feet_y, dalam px frame) diposisikan di y=-10 seperti samurai.
		var feet_y: float = float(data.get("feet_y", frame_h))
		base_pos_y = -10.0 + (frame_h * sc) / 2.0 - feet_y * sc
		sprite.scale = Vector2.ONE * sc
		sprite.position.y = base_pos_y
		_apply_anim_fix("idle")
		sprite.play("idle")
	
	var stats: Dictionary = data.get("stats", {})
	max_health = int(stats.get("hp", 100))
	dmg_mult = float(stats.get("dmg", 1.0))
	spd_mult = float(stats.get("spd", 1.0))
	# Data .tres (data/characters/<id>.tres) menimpa stat & trait bila ada;
	# frame/anim_fix/sprite_scale tetap dari CHARACTERS di atas.
	# requested_id dipakai supaya musuh/boss (yang tidak ada di CHARACTERS
	# dan jatuh ke sprite samurai) tetap dapat stat dari .tres-nya sendiri.
	_load_character_data(requested_id)
	if character_data_res == null and requested_id != char_id:
		_load_character_data(char_id)


# Membaca stat + trait dari .tres bila ada; fallback ke dict di atas.
# Sengaja duck-typing (tanpa `as CharacterData`) supaya tetap jalan
# walau global class cache belum dibangun saat headless test.
func _load_character_data(req_id: String) -> void:
	character_data_res = null
	trait_id = TRAIT_BY_CHARACTER.get(character_id, "none")
	var path := "res://data/characters/%s.tres" % req_id
	if not ResourceLoader.exists(path):
		return
	var cd = load(path)
	if cd == null:
		return
	character_data_res = cd
	max_health = int(cd.get("hp"))
	dmg_mult = float(cd.get("dmg"))
	spd_mult = float(cd.get("spd"))
	trait_id = String(cd.get("trait_id"))
	if health > max_health:
		health = max_health


func is_blocking() -> bool:
	# Menangkis = tahan tombol block sambil berdiri, tidak sedang
	# menyerang dan tidak sedang hitstun. (Jongkok BUKAN block.)
	return input_state["block"] and is_on_floor() and not is_attacking and hitstun_timer <= 0.0

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	# Timer mekanik: hitstun/blockstun/knockback/kombo.
	hitstun_timer = maxf(hitstun_timer - delta, 0.0)
	blockstun_timer = maxf(blockstun_timer - delta, 0.0)
	knockback_timer = maxf(knockback_timer - delta, 0.0)
	throw_cd = maxf(throw_cd - delta, 0.0)
	combo_reset_timer = maxf(combo_reset_timer - delta, 0.0)
	if combo_reset_timer <= 0.0 and combo_count > 0:
		combo_count = 0
		combo_changed.emit(0)
	is_hurt = hitstun_timer > 0.0
	if _special_flash_timer > 0.0:
		_special_flash_timer -= delta
		if _special_flash_timer <= 0.0:
			sprite.modulate = Color.WHITE

	if is_dead:
		velocity.x = 0.0
		move_and_slide()
		_update_animation()
		return

	if not can_fight:
		velocity.x = 0.0
		move_and_slide()
		_update_animation()
		return

	_update_facing()
	# Block (tahan tombol block, berdiri) dan jongkok (tombol crouch)
	# adalah DUA state terpisah; block menang bila keduanya ditekan.
	var want_block: bool = input_state["block"] and is_on_floor() and not is_attacking
	if want_block:
		block_hold_time += delta
	else:
		block_hold_time = 0.0
	# Jongkok dinonaktifkan: tidak ada aset sprite jongkok, jadi mekaniknya
	# tidak diaktifkan (is_crouching selalu false).

	var stunned := hitstun_timer > 0.0 or blockstun_timer > 0.0
	if knockback_timer > 0.0:
		# Knockback: badan terdorong menjauh, kontrol pemain mati sementara.
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
	elif stunned or is_attacking:
		velocity.x = move_toward(velocity.x, 0.0, 2600.0 * delta)
		# Input yang ditekan saat stun/menyerang dibuang (tidak di-buffer).
		for a in ["attack_1", "attack_2", "attack_3", "special", "throw", "jump"]:
			input_state[a] = false
	else:
		# Gerak pakai akselerasi biar halus (tidak patah-patah)
		var dir := 0.0
		if input_state["left"]: dir -= 1.0
		if input_state["right"]: dir += 1.0
		var speed_mult := 1.0
		if is_crouching:
			# Jongkok: diam, kecuali Anika (lentur) jalan pelan 50%.
			speed_mult = 0.5 if trait_id == "anika_flex" else 0.0
		var target_vx := dir * walk_speed * spd_mult * speed_mult
		var accel := 2600.0 if is_on_floor() else 1400.0
		velocity.x = move_toward(velocity.x, target_vx, accel * delta)

		if input_state["jump"] and is_on_floor() and not is_crouching:
			velocity.y = jump_velocity
			Audio.play_sfx("jump", -8.0)
			input_state["jump"] = false
		# Serangan boleh dari tanah maupun udara (Valeria: serangan udara).
		# Jongkok cuma boleh attack_1 (versi rendah).
		for attack_name in ATTACKS:
			if input_state[attack_name]:
				input_state[attack_name] = false
				if is_crouching and attack_name != "attack_1":
					break
				_attack(attack_name, is_crouching)
				break

	if not stunned and not is_attacking:
		# Jurus spesial & throw (sekali tekan).
		if input_state["special"]:
			input_state["special"] = false
			_try_special()
		elif input_state["throw"]:
			input_state["throw"] = false
			_try_throw()

	var was_floor := is_on_floor()
	move_and_slide()
	if not was_floor and is_on_floor():
		Audio.play_sfx("land", -10.0)
	_check_hits()
	_update_animation()


func _update_animation():
	if not sprite: return

	sprite.flip_h = (facing == -1)

	if is_dead:
		_play_safe("dead")
	elif is_hurt:
		_play_safe("hurt")
	elif is_attacking:
		pass
	elif is_crouching or input_state["block"]:
		# Jongkok memakai anim "shield" (pose paling rendah yang ada;
		# belum ada strip animasi jongkok khusus).
		_play_safe("shield")
	elif not is_on_floor():
		_play_safe("jump")
	elif abs(velocity.x) > 10.0:
		# FIX (2026-11-10, versi GitHub a12c7e4): game ini tidak punya
		# mekanik lari — semua gerak horizontal adalah jalan kaki
		# (walk_speed), jadi pakai animasi "walk" agar sprite sesuai
		# dengan gerakannya. Sebelumnya "run" selalu menang, jadi
		# animasi "walk" tidak pernah main. ("run" tetap tersedia
		# kalau mekanik lari ditambahkan di kemudian hari.)
		if _has_anim("walk"):
			_play_safe("walk")
		elif _has_anim("run"):
			_play_safe("run")
		else:
			_play_safe("idle")
	else:
		_play_safe("idle")


func _has_anim(anim_name: String) -> bool:
	if sprite and sprite.sprite_frames:
		return sprite.sprite_frames.has_animation(anim_name)
	return false

var base_scale := 3.0
var base_pos_y := -202.0
var char_data: Dictionary = {}

func _play_safe(anim_name: String):
	if _has_anim(anim_name) and sprite.animation != anim_name:
		sprite.play(anim_name)
		_play_move_sfx(anim_name)
	_apply_anim_fix(anim_name)


func _apply_anim_fix(anim_name: String):
	# Samakan ukuran badan tiap animasi (koreksi inkonsistensi art).
	var fix: Dictionary = char_data.get("anim_fix", {})
	if fix.has(anim_name):
		var f: Array = fix[anim_name]
		sprite.scale = Vector2.ONE * float(f[0])
		sprite.position.y = float(f[1])
	else:
		sprite.scale = Vector2.ONE * base_scale
		sprite.position.y = base_pos_y



func _update_facing() -> void:
	# Jangan membalik badan saat sedang menyerang
	# atau terkena serangan.
	if is_attacking or is_dead or is_hurt:
		return

	if knockback_timer > 0.0 or blockstun_timer > 0.0:
		return

	var new_facing: int = facing

	# Saat menyerang atau menangkis, hadapkan ke lawan.
	var combat_input: bool = (
		input_state["attack_1"]
		or input_state["attack_2"]
		or input_state["attack_3"]
		or input_state["special"]
		or input_state["throw"]
		or input_state["block"]
	)

	if combat_input:
		if not is_instance_valid(opponent):
			_find_opponent()

		if is_instance_valid(opponent):
			new_facing = 1 if opponent.global_position.x >= global_position.x else -1

	# Saat berjalan, hadapkan sesuai tombol arah.
	elif input_state["left"] and not input_state["right"]:
		new_facing = -1

	elif input_state["right"] and not input_state["left"]:
		new_facing = 1

	# Terapkan perubahan arah hadap.
	if new_facing != facing:
		facing = new_facing
		_apply_facing()

	sprite.flip_h = (facing == -1)



func _find_opponent() -> void:
	for f in get_tree().get_nodes_in_group("fighters"):
		if f != self:
			opponent = f as Node2D
			return


func _apply_facing() -> void:
	if nose: nose.position = Vector2(facing * 30.0 - 10.0, -100.0)


func _attack(attack_name: String, from_crouch: bool = false, is_special: bool = false) -> void:
	var atk: Dictionary = ATTACKS[attack_name]
	is_attacking = true
	attack_active = false
	hitbox.monitoring = false
	current_attack_name = attack_name
	current_is_special = is_special
	current_is_crouch_attack = from_crouch
	var attack_sfx: String = await _attack_sfx_for_character(attack_name)
	var attack_volume: float = -4.0 if attack_name == "attack_1" else -2.0
	Audio.play_sfx(attack_sfx, attack_volume)
	# Damage dasar (sebelum scaling kombo & trait — dihitung saat kena
	# di _compute_hit_damage). Special: damage flat 25.
	if is_special:
		current_damage = SPECIAL_DAMAGE
	else:
		current_damage = int(atk["damage"] * dmg_mult)
	already_hit.clear()
	_setup_hitbox(atk)

	# Mainkan animasi serangan (nama key = nama animasi)
	_play_safe(attack_name)

	# Trait kecepatan startup/recovery.
	var startup: float = atk["startup"]
	var recovery: float = atk["recovery"]
	if trait_id == "tyrone_jab" and attack_name == "attack_1":
		startup *= 0.7
		recovery *= 0.7
	elif trait_id == "shinobi_swift" and attack_name == "attack_1":
		startup *= 0.8
	elif trait_id == "anika_flex" and from_crouch and attack_name == "attack_1":
		startup *= 0.8
		recovery *= 0.8

	await get_tree().create_timer(startup).timeout
	if is_dead or not is_attacking:
		hitbox.monitoring = false
		attack_active = false
		return
	attack_active = true
	hitbox.monitoring = true

	await get_tree().create_timer(atk["active"]).timeout
	hitbox.monitoring = false
	attack_active = false

	await get_tree().create_timer(recovery).timeout
	is_attacking = false
	current_attack_name = ""


func _play_move_sfx(move_name: String) -> void:
	# Suara fisik gerakan (non-vokal) dari character_moves/
	var path := "res://assets/audio/character_moves/%s_%s.ogg" % [character_id, move_name]
	if ResourceLoader.exists(path):
		Audio.play_sfx(path, -4.0)


func _attack_sfx_for_character(attack_name: String) -> String:
	# Setiap karakter dan jurus memiliki variasi pitch/warna suara tersendiri (non-vokal).
	var attack_id := attack_name if attack_name in ["attack_1", "attack_2", "attack_3"] else "attack_1"
	var custom_sfx := "res://assets/audio/character_attacks/%s_%s.ogg" % [character_id, attack_id]
	if ResourceLoader.exists(custom_sfx):
		return custom_sfx
	var profile: Dictionary = {
		"samurai": "swing_heavy",
		"shinobi": "swing",
		"arga": "hit",
		"marco": "block",
		"dmitri": "hit_heavy",
		"lin": "swing",
		"nok": "hit",
		"sora": "block",
		"tyrone": "hit_heavy",
		"han": "swing_heavy",
		"valeria": "swing",
		"anika": "jump",
		"buruh_bayaran": "hit_heavy",
		"penyelundup": "hit",
		"pengawal_elit": "block",
		"murid_dojo": "swing",
		"geng_jalanan": "hit",
		"kapten_brak": "hit_heavy",
		"alaric_voss": "hit_heavy",
		"guru_sunyi": "block",
		"ular_neon": "swing",
	}
	var base_sfx: String = str(profile.get(character_id, "swing"))
	if attack_name == "attack_3" and base_sfx in ["swing", "hit"]:
		return "hit_heavy"
	return base_sfx


func _setup_hitbox(atk: Dictionary) -> void:
	# Hitbox tidak menutupi seluruh jarak serangan: sisakan margin kecil dari
	# badan penyerang agar pukulan benar-benar perlu menyentuh hurtbox lawan.
	var box_size: Vector2 = atk["size"]
	box_size.x = maxf(box_size.x - 8.0, 24.0)
	box_size.y = maxf(box_size.y - 6.0, 24.0)
	if character_id == "kapten_brak":
		box_size *= 1.5 # Anchor itu besar!
	(hitbox_shape.shape as RectangleShape2D).size = box_size
	hitbox_visual.size = box_size
	hitbox_visual.position = -box_size / 2.0
	var reach := float(atk["reach"]) + _reach_bonus(current_attack_name)
	hitbox.position = Vector2(facing * reach, float(atk["height"]))


# Bonus jangkauan dari trait (Arga stance menyerang, Marco, Han, special).
func _reach_bonus(attack_name: String) -> float:
	var bonus := 0.0
	if trait_id == "arga_stance" and stance_name == "menyerang":
		bonus += 15.0
	if trait_id == "marco_lowkick" and attack_name in ["attack_1", "attack_2"]:
		bonus += 10.0
	if trait_id == "han_longkick" and attack_name == "attack_3":
		bonus += 40.0
	if current_is_special:
		bonus += 20.0
	if character_id == "kapten_brak":
		bonus += 25.0
	return bonus


# Damage akhir saat pukulan mendarat: scaling kombo + trait penyerang.
# Dipanggil dari _check_hits (penyerang yang menghitung), BUKAN dari korban.
func _compute_hit_damage(victim: Node) -> int:
	if current_is_special:
		# Special: damage flat 25, tidak kena scaling kombo.
		_gain_meter(METER_GAIN_HIT)
		return SPECIAL_DAMAGE
	# Kombo: serangan yang mengenai lawan yang masih dalam hitstun.
	var in_hitstun: bool = victim.get("hitstun_timer") > 0.0
	if in_hitstun:
		combo_count += 1
	else:
		combo_count = 1
	last_combo = combo_count
	combo_reset_timer = 0.5
	combo_changed.emit(combo_count)
	var dmg := float(current_damage) * _combo_scale(combo_count)
	dmg = _apply_attacker_traits(dmg, victim)
	_gain_meter(METER_GAIN_HIT)
	return maxi(int(round(dmg)), 1)


# Skala damage per hit beruntun: 100% -> 85% -> 70% -> ... (min 50%).
# Lin (kombo panjang): pengurangan lebih ringan, 95% -> 90% -> ... (min 50%).
func _combo_scale(n: int) -> float:
	var step := 0.05 if trait_id == "lin_combo" else 0.15
	return maxf(1.0 - float(n - 1) * step, 0.5)


func _apply_attacker_traits(dmg: float, victim: Node) -> float:
	var dist := absf(victim.global_position.x - global_position.x)
	match trait_id:
		"arga_stance":
			if stance_name == "menyerang":
				dmg *= 1.2
			else:
				dmg *= 0.9
		"nok_close":
			# Jarak <100px (BUKAN 60): lebar badan 80px membuat jarak pusat
			# minimum ~80px; 60px praktis tidak pernah tercapai.
			if dist < 100.0:
				dmg *= 1.25
		"sora_counter":
			if counter_buff:
				dmg *= 1.5
				counter_buff = false
		"valeria_air":
			if not is_on_floor():
				dmg *= 1.3
		"marco_lowkick":
			if current_is_crouch_attack and current_attack_name == "attack_1":
				dmg += 2.0
		"han_longkick":
			if current_attack_name == "attack_3":
				dmg += 3.0
	return dmg


func _gain_meter(amount: float) -> void:
	if is_dead:
		return
	meter = clampf(meter + amount, 0.0, METER_MAX)
	meter_changed.emit(meter)


# Jurus spesial: butuh meter penuh (100). Damage 25, anim attack_3,
# meter kembali 0, flash emas sesaat + signal did_special untuk efek arena.
func _try_special() -> void:
	if meter < METER_MAX or is_attacking or is_crouching:
		return
	if hitstun_timer > 0.0 or blockstun_timer > 0.0:
		return
	meter = 0.0
	meter_changed.emit(meter)
	did_special.emit()
	sprite.modulate = Color(1.0, 0.85, 0.3)
	_special_flash_timer = 0.25
	_attack("attack_3", false, true)


# Throw: jarak <100px DAN lawan sedang block -> menembus block, damage
# 8 (Dmitri 14), lawan terpental jauh + knockdown 0.6 dtk. Cooldown 1 dtk.
func _play_throw_anim() -> void:
	# Animasi meraih lawan (meminjam attack_1), tanpa hitbox: damage throw
	# diterapkan langsung oleh _try_throw, bukan lewat hitbox.
	is_attacking = true
	attack_active = false
	hitbox.monitoring = false
	current_attack_name = "throw"
	_play_safe("attack_1")
	await get_tree().create_timer(0.3).timeout
	if is_dead:
		return
	is_attacking = false
	current_attack_name = ""


func _try_throw() -> void:
	if throw_cd > 0.0 or is_attacking or is_crouching:
		return
	if hitstun_timer > 0.0 or blockstun_timer > 0.0:
		return
	# Gerakan meraih selalu dimainkan (termasuk saat whiff), damage hanya
	# jika lawan dalam jangkauan dan sedang block.
	_play_throw_anim()
	if not is_instance_valid(opponent):
		_find_opponent()
		if not is_instance_valid(opponent):
			return
	var dist := absf(opponent.global_position.x - global_position.x)
	if dist > THROW_RANGE:
		return
	if not opponent.has_method("is_blocking") or not opponent.is_blocking():
		return
	throw_cd = 1.0
	var dmg := THROW_DAMAGE
	var kb := 450.0
	if trait_id == "dmitri_throw":
		dmg = 14
		kb = 600.0
	did_throw.emit()
	Audio.play_sfx("swing_heavy", -2.0)
	opponent.take_damage(dmg, self, "throw", true)
	# Knockdown: terpental lebih jauh & tidak bisa bergerak 0.6 dtk.
	opponent.set("hitstun_timer", THROW_KNOCKDOWN)
	opponent.set("knockback_timer", 0.3)
	var away := 1.0 if opponent.global_position.x >= global_position.x else -1.0
	var ov: Vector2 = opponent.get("velocity")
	opponent.set("velocity", Vector2(away * kb, ov.y))
	_gain_meter(METER_GAIN_HIT)


# Arga: tiap berhasil menangkis, kuda-kuda berganti menyerang <-> bertahan.
func _toggle_stance() -> void:
	if trait_id != "arga_stance":
		return
	stance_name = "bertahan" if stance_name == "menyerang" else "menyerang"
	stance_changed.emit(stance_name)


func _check_hits() -> void:
	if not attack_active or not hitbox.monitoring: return
	for b in hitbox.get_overlapping_bodies():
		if b == self or b in already_hit: continue
		if not b.has_method("take_damage"): continue
		if b.get("is_dead"): continue
		# Serangan ATAS (attack_3) tidak mengenai lawan yang sedang jongkok.
		if current_attack_name == "attack_3" and b.get("is_crouching"):
			already_hit.append(b)
			continue
		already_hit.append(b)
		b.take_damage(_compute_hit_damage(b), self, current_attack_name)


func take_damage(amount: int, attacker: Node2D = null, attack_name: String = "", unblockable: bool = false) -> void:
	if is_dead: return
	# Menyerang bukan invulnerability frame. Hurtbox badan tetap aktif selama
	# startup, active, dan recovery; serangan yang saling bertemu tetap trade.

	# Serangan atas tidak mengenai lawan yang jongkok (pengaman kedua;
	# _check_hits penyerang sudah mem-filter).
	if attack_name == "attack_3" and is_crouching and not unblockable:
		return

	# LOGIKA BLOCK: Jika sedang menangkis (berdiri), damage diabaikan,
	# korban masuk blockstun singkat + meter +4. attack_3 yang ditangkis
	# memberi chip damage 2 HP (tidak bisa membunuh: HP minimal 1).
	if not unblockable and is_blocking():
		Audio.play_sfx("block", -2.0)
		# Sora (counter): block yang baru dimulai <0.15 dtk = perfect block.
		if trait_id == "sora_counter" and block_hold_time <= 0.15:
			counter_buff = true
		var stun := 0.15
		if trait_id == "arga_stance" and stance_name == "bertahan":
			stun *= 0.5
		blockstun_timer = stun
		_gain_meter(METER_GAIN_BLOCK)
		if attack_name == "attack_3":
			var chip := 0
			if not (trait_id == "arga_stance" and stance_name == "bertahan"):
				chip = 2
			if chip > 0:
				health = maxi(health - chip, 1)
				health_changed.emit(health, max_health)
		did_block.emit()
		# Arga: tiap berhasil menangkis, kuda-kuda berganti.
		if trait_id == "arga_stance":
			_toggle_stance()
		return # Keluar dari fungsi, health TIDAK berkurang (kecuali chip) dan tidak masuk status 'hurt'

	# Jika tidak block, baru terkena damage normal: hitstun + knockback.
	health = maxi(health - amount, 0)
	health_changed.emit(health, max_health)
	got_hit.emit(amount)
	_gain_meter(METER_GAIN_HURT)
	# Pukulan yang benar-benar mengenai badan memotong serangan lawan;
	# tidak ada armor/invulnerability hanya karena sedang attack.
	is_attacking = false
	attack_active = false
	hitbox.monitoring = false

	# Hitstun ~0.25 dtk, skala dengan damage (6 dmg -> 0.23 dtk, 25 -> 0.38).
	hitstun_timer = 0.18 + float(amount) * 0.008
	is_hurt = true
	# Knockback menjauh dari penyerang (tanpa penyerang: ke belakang).
	var away := -float(facing)
	if is_instance_valid(attacker):
		away = 1.0 if global_position.x >= attacker.global_position.x else -1.0
	velocity.x = away * (250.0 + float(amount) * 10.0)
	knockback_timer = 0.22

	if health == 0:
		is_dead = true
		hitbox.monitoring = false
		died.emit()


func _set_crouch(value: bool) -> void:
	if value == is_crouching: return
	is_crouching = value
	var h := CROUCH_HEIGHT if value else STAND_HEIGHT
	body.size = Vector2(BODY_WIDTH, h)
	body.position = Vector2(-BODY_WIDTH / 2.0, -h)
	var rect := shape_node.shape as RectangleShape2D
	rect.size = Vector2(BODY_WIDTH, h)
	shape_node.position = Vector2(0, -h / 2.0)


func start_fighting():
	can_fight = true


# Fungsi untuk mereset petarung di awal ronde baru
func reset_for_next_round():
	health = max_health
	is_dead = false
	is_attacking = false
	attack_active = false
	is_hurt = false
	can_fight = false # Akan diaktifkan lagi oleh arena saat countdown selesai
	velocity = Vector2.ZERO
	hitbox.monitoring = false
	# Reset semua state mekanik GDD v2.0 (meter & kombo tidak dibawa ke ronde baru).
	meter = 0.0
	combo_count = 0
	last_combo = 0
	hitstun_timer = 0.0
	blockstun_timer = 0.0
	knockback_timer = 0.0
	throw_cd = 0.0
	combo_reset_timer = 0.0
	block_hold_time = 0.0
	counter_buff = false
	stance_name = "menyerang"
	current_attack_name = ""
	current_is_special = false
	current_is_crouch_attack = false
	_special_flash_timer = 0.0
	_set_crouch(false)
	sprite.modulate = Color.WHITE
	meter_changed.emit(0.0)
	combo_changed.emit(0)

	# Update UI bar nyawa
	health_changed.emit(health, max_health)

	# Kembalikan animasi ke idle
	_play_safe("idle")
