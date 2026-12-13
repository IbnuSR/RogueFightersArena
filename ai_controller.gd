
extends Node

# ==================================================
# PENGATURAN AI NPC
# ==================================================

@export var agresivitas: float = 0.6
@export var waktu_reaksi: float = 0.4
@export var jarak_serang: float = 110.0
@export var peluang_tangkis: float = 0.55
# Reflek bertahan: jeda sebelum guard naik setelah melihat serangan pemain.
@export var reflek_delay: float = 0.18
# Lama guard ditahan dan cooldown sebelum bisa menangkis lagi.
@export var tangkis_hold: float = 0.35
@export var tangkis_cd: float = 0.8
# Celah terbuka setelah berhasil menangkis: AI tidak reflek bertahan
# selama ini, jadi pemain punya kesempatan menyerang.
@export var celah_setelah_tangkis: float = 0.5

@export var jarak_minimum: float = 85.0
@export var jarak_respons_lompat: float = 320.0

# ==================================================
# VARIABEL AI
# ==================================================

var boss_pattern: String = ""
var phase2: bool = false

var player: Node2D

var attack_cd: float = 0.0
var block_cd: float = 0.0
var block_timer: float = 0.0
var retreat_timer: float = 0.0
var reflek_timer: float = -1.0
var celah_timer: float = 0.0

var combo_step: int = 0

var player_was_in_air: bool = false
var player_was_attacking: bool = false
var fight_was_active: bool = false


# ==================================================
# INISIALISASI
# ==================================================

func _ready() -> void:
	_find_player.call_deferred()
	var fighter := get_parent()
	if fighter != null and fighter.has_signal("did_block"):
		fighter.did_block.connect(_on_fighter_did_block)


func _on_fighter_did_block() -> void:
	# Berhasil menangkis: guard segera turun dan celah terbuka sejenak.
	block_timer = minf(block_timer, 0.12)
	celah_timer = celah_setelah_tangkis


func _find_player() -> void:

	for f in get_tree().get_nodes_in_group("fighters"):

		if f != get_parent():

			player = f as Node2D
			break


# ==================================================
# RESET AI
# ==================================================

func _reset_ai() -> void:

	attack_cd = waktu_reaksi
	block_cd = 0.0
	block_timer = 0.0
	reflek_timer = -1.0
	celah_timer = 0.0

	combo_step = 0

	player_was_in_air = false
	player_was_attacking = false
	fight_was_active = false


# ==================================================
# ARAH HADAP NPC
# ==================================================

func _face_player(fighter: Node) -> void:

	if not is_instance_valid(player):
		return

	if fighter.is_attacking or fighter.is_hurt:
		return

	var direction: int = 1

	if player.global_position.x < fighter.global_position.x:
		direction = -1

	fighter.facing = direction

	if fighter.has_method("_apply_facing"):
		fighter._apply_facing()

	if fighter.sprite:
		fighter.sprite.flip_h = (direction == -1)


# ==================================================
# MENGHENTIKAN PERGERAKAN
# ==================================================

func _stop_move(fighter: Node) -> void:

	fighter.input_state["left"] = false
	fighter.input_state["right"] = false


# ==================================================
# MENDEKATI PEMAIN
# ==================================================

func _move_to_player(fighter: Node) -> void:

	_stop_move(fighter)

	var distance := absf(
		player.global_position.x -
		fighter.global_position.x
	)

	# Jangan terus maju jika terlalu dekat.
	if distance <= jarak_minimum:
		return

	if player.global_position.x < fighter.global_position.x:

		fighter.input_state["left"] = true

	else:

		fighter.input_state["right"] = true


# ==================================================
# PEMILIHAN SERANGAN
# ==================================================

func _pick_attack() -> String:

	if combo_step == 1:

		combo_step = 0
		return "attack_2"

	var r := randf()

	if r < 0.5:
		return "attack_1"

	elif r < 0.8:
		return "attack_2"

	return "attack_3"


# ==================================================
# PROSES UTAMA AI
# ==================================================

func _physics_process(delta: float) -> void:

	var fighter = get_parent()

	if not is_instance_valid(fighter):
		return

	# Bersihkan input sebelumnya.
	for key in fighter.input_state:
		fighter.input_state[key] = false

	# Cari pemain jika belum ditemukan.
	if not is_instance_valid(player):
		_find_player()

	if not is_instance_valid(player):
		return

	# ==================================================
	# DIAM SELAMA COUNTDOWN DAN SETELAH KO
	# ==================================================

	if (
		not fighter.can_fight
		or not player.can_fight
		or fighter.is_dead
		or player.is_dead
	):

		_stop_move(fighter)

		fighter.velocity.x = 0.0

		_reset_ai()

		if (
			not fighter.is_dead
			and not player.is_dead
			and not fighter.can_fight
			and not player.can_fight
		):
			_face_player(fighter)

		return

	# ==================================================
	# PERTARUNGAN BARU DIMULAI
	# ==================================================

	if not fight_was_active:

		fight_was_active = true

		attack_cd = waktu_reaksi

		_face_player(fighter)

	# ==================================================
	# HITUNG JARAK PEMAIN
	# ==================================================

	var dist := absf(
		player.global_position.x -
		fighter.global_position.x
	)

	# ==================================================
	# TIMER
	# ==================================================

	attack_cd = maxf(attack_cd - delta, 0.0)
	block_cd = maxf(block_cd - delta, 0.0)
	block_timer = maxf(block_timer - delta, 0.0)
	retreat_timer = maxf(retreat_timer - delta, 0.0)
	celah_timer = maxf(celah_timer - delta, 0.0)
	if reflek_timer > 0.0:
		reflek_timer -= delta
		if reflek_timer <= 0.0:
			reflek_timer = -1.0
			block_timer = tangkis_hold
			block_cd = tangkis_cd

	# ==================================================
	# DETEKSI AKTIVITAS PEMAIN
	# ==================================================

	var player_body := player as CharacterBody2D

	if player_body == null:
		return

	var player_in_air := not player_body.is_on_floor()

	var player_started_jump := (
		player_in_air
		and not player_was_in_air
		and player_body.velocity.y < 0.0
	)

	player_was_in_air = player_in_air

	var player_attacking: bool = player.is_attacking

	var player_started_attack := (
		player_attacking
		and not player_was_attacking
	)

	player_was_attacking = player_attacking

	# ==================================================
	# JANGAN BERGERAK KETIKA TERKENA SERANGAN
	# ==================================================

	if (
		fighter.is_hurt
		or fighter.hitstun_timer > 0.0
		or fighter.blockstun_timer > 0.0
		or fighter.knockback_timer > 0.0
	):

		_stop_move(fighter)

		return

	# ==================================================
	# TUNGGU SERANGAN NPC SELESAI
	# ==================================================

	if fighter.is_attacking:

		_stop_move(fighter)

		return

	# Mundur sejenak (jeda bernapas) setelah menyerang.
	if retreat_timer > 0.0 and fighter.is_on_floor():
		_stop_move(fighter)
		if player.global_position.x < fighter.global_position.x:
			fighter.input_state["right"] = true
		else:
			fighter.input_state["left"] = true
		return

	# Selalu menghadap pemain ketika siap bertarung.
	_face_player(fighter)

	# ==================================================
	# TANGKISAN YANG SEDANG BERLANGSUNG
	# ==================================================

	if block_timer > 0.0:

		if fighter.is_on_floor():

			_stop_move(fighter)

			fighter.input_state["block"] = true

			return

	# ==================================================
	# LOMPAT MENGIKUTI PEMAIN
	# ==================================================

	if player_started_jump:

		if (
			fighter.is_on_floor()
			and not fighter.is_crouching
			and dist <= jarak_respons_lompat
		):

			_stop_move(fighter)

			fighter.input_state["jump"] = true

			return

	# ==================================================
	# TANGKIS SERANGAN PEMAIN
	# ==================================================

	# Sedang dalam jeda reflek: diam bersiap, guard naik saat jeda habis.
	if reflek_timer > 0.0:
		_stop_move(fighter)
		return

	if (
		player_started_attack
		and block_cd <= 0.0
		and celah_timer <= 0.0
		and fighter.is_on_floor()
		and dist <= jarak_serang + 90.0
	):

		if randf() < peluang_tangkis:

			_stop_move(fighter)

			if reflek_delay <= 0.0:
				fighter.input_state["block"] = true
				block_timer = tangkis_hold
				block_cd = tangkis_cd
			else:
				reflek_timer = reflek_delay

			return

	# ==================================================
	# PEMAIN JAUH: DEKATI
	# ==================================================

	if dist > jarak_serang:

		_move_to_player(fighter)

		return

	# ==================================================
	# PEMAIN DEKAT: BERHENTI
	# ==================================================

	_stop_move(fighter)

	# Kurangi pergerakan sisa karena akselerasi.
	fighter.velocity.x = 0.0

	# ==================================================
	# MENUNGGU COOLDOWN SERANGAN
	# ==================================================

	if attack_cd > 0.0:
		return

	# Jangan memukul pemain yang terlalu tinggi di udara.
	var vertical_distance := absf(
		player.global_position.y -
		fighter.global_position.y
	)

	if vertical_distance > 140.0:
		return

	# ==================================================
	# SERANGAN NPC
	# ==================================================

	if randf() <= agresivitas or combo_step > 0:

		_face_player(fighter)

		var atk := _pick_attack()

		fighter.input_state[atk] = true

		# Peluang melakukan kombo.
		if (
			atk == "attack_1"
			and randf() < agresivitas * 0.35
		):

			combo_step = 1

			attack_cd = 0.45

		else:

			attack_cd = waktu_reaksi + randf() * 0.5
			# Sesekali mundur sejenak setelah menyerang agar pertarungan bernapas.
			if randf() < 0.35:
				retreat_timer = 0.45

	else:

		# Tunggu kesempatan berikutnya tanpa mundur.
		attack_cd = 0.15
