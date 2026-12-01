
extends Node2D

## Arena: mengatur ronde, timer, pause,
## game over, efek, dan mode permainan.

const HumanControllerScript := preload("res://HumanController.gd")

const ROUND_TIME := 60.0
const WINS_REQUIRED := 2


# ==========================================
# GAMBAR COUNTDOWN
# ==========================================

const IMG_ROUND_1 := "res://assets/image/round/round1.png"
const IMG_ROUND_2 := "res://assets/image/round/round2.png"
const IMG_FINAL_ROUND := "res://assets/image/round/final_round.png"

const IMG_READY := "res://assets/image/round/ready.png"
const IMG_FIGHT := "res://assets/image/round/fight.png"

# ==========================================
# GAMBAR HASIL PERTARUNGAN
# ==========================================

const IMG_KO := "res://assets/image/round/KO.png"

const IMG_WIN := "res://assets/image/round/kamu_menang.png"

const IMG_LOSE := "res://assets/image/round/musuh_menang.png"

const IMG_UNLOCK := "res://assets/image/round/karakter_terbuka.png"

# ==========================================
# GAMBAR STAGE SELESAI
# ==========================================

const IMG_STAGE_COMPLETE_CH1 := "res://assets/image/round/stage%d.png"

const IMG_STAGE_COMPLETE_CH2 := "res://assets/image/round/chapter2/stage%d.png"

# UKURAN MAKSIMUM POPUP STAGE

const STAGE_POPUP_SIZE := Vector2(900, 510)

# POSISI POPUP

const STAGE_POPUP_OFFSET := Vector2(0, 0)

# WARNA BACKGROUND GELAP

const STAGE_OVERLAY_COLOR := Color(0, 0, 0, 0.75)

# ==========================================
# UKURAN GAMBAR COUNTDOWN
# ==========================================

const ROUND_IMAGE_SIZE := Vector2(650, 200)
const READY_IMAGE_SIZE := Vector2(600, 180)
const FIGHT_IMAGE_SIZE := Vector2(700, 220)

# ==========================================
# UKURAN GAMBAR HASIL PERTARUNGAN
# ==========================================

const KO_IMAGE_SIZE := Vector2(750, 400)
const WIN_IMAGE_SIZE := Vector2(850, 300)
const LOSE_IMAGE_SIZE := Vector2(850, 300)

const UNLOCK_POPUP_SIZE := Vector2(900, 492)

# Posisi tambahan gambar
# X positif = kanan
# X negatif = kiri
# Y positif = bawah
# Y negatif = atas

const COUNTDOWN_OFFSET := Vector2(0, 0)


# Posisi spawn awal tiap ronde: pemain di kiri, musuh di tepi kanan arena.
# Musuh "masuk" berjalan dari kanan ke kiri seolah baru masuk ke arena.
const SPAWN_P1 := Vector2(232, 636)
const SPAWN_P2 := Vector2(1150, 636)


# ==========================================
# DURASI COUNTDOWN
# ==========================================

const ROUND_DURATION := 1.1
const READY_DURATION := 0.8
const FIGHT_DURATION := 0.8


# ==========================================
# PORTRAIT KARAKTER
# ==========================================

const PORTRAIT_PATH := "res://assets/image/HUD/karakter_HUD/%s.png"


# ==========================================
# NODE ARENA
# ==========================================

@onready var fighter_1 = $Fighter
@onready var fighter_2 = $Fighter2

@onready var p1_bar: ProgressBar = $HUD/P1Bar
@onready var p2_bar: ProgressBar = $HUD/P2Bar

@onready var p1_name: Label = $HUD/P1Name
@onready var p2_name: Label = $HUD/P2Name

# Portrait HUD

@onready var p1_portrait: TextureRect = $HUD/P1Portrait
@onready var p2_portrait: TextureRect = $HUD/P2Portrait

# Timer dan countdown

@onready var timer_label: Label = $HUD/TimerLabel
@onready var countdown_label: Label = $CanvasLayer/CountdownLabel

# Background

@onready var background: Sprite2D = $Background
@onready var video_background: VideoStreamPlayer = $VideoBackground

# Camera

@onready var camera: Camera2D = $Camera2D

# Indikator kemenangan

@onready var p1_win_1: ColorRect = $HUD/P1Win1
@onready var p1_win_2: ColorRect = $HUD/P1Win2
@onready var p2_win_1: ColorRect = $HUD/P2Win1
@onready var p2_win_2: ColorRect = $HUD/P2Win2

# Overlay

@onready var ko_label: Label = $OverlayLayer/KOLabel
@onready var pause_menu: Control = $OverlayLayer/PauseMenu
@onready var gameover_menu: Control = $OverlayLayer/GameOverMenu

@onready var winner_label: Label = $OverlayLayer/GameOverMenu/Center/Panel/VBox/WinnerLabel
@onready var btn_rematch: Button = $OverlayLayer/GameOverMenu/Center/Panel/VBox/BtnRematch
@onready var btn_go_menu: Button = $OverlayLayer/GameOverMenu/Center/Panel/VBox/BtnGoMenu


# ==========================================
# BACKGROUND
# ==========================================

var list_background: Array[Texture2D] = [
	preload("res://assets/backgrounds/castle.png"),
	preload("res://assets/backgrounds/dead_forest.png"),
	preload("res://assets/backgrounds/terrace.png"),
	preload("res://assets/backgrounds/throne_room.png")
]

var bg_index: int = 0

# true setelah ronde pertama free-battle di-random, supaya rotasi antar-ronde
# tetap berurutan (tidak di-random ulang tiap ronde). Di-reset saat match baru.
var _free_battle_started: bool = false


# ==========================================
# STATUS PERTANDINGAN
# ==========================================

var p1_wins: int = 0
var p2_wins: int = 0

var time_left: float = ROUND_TIME

var round_active: bool = false
var match_over: bool = false
var is_paused: bool = false

var shake: float = 0.0
var ko_active: bool = false

var _phase2_shown: bool = false
var _story_chapter_done: bool = false


# ==========================================
# NODE GAMBAR COUNTDOWN
# ==========================================

# Dibuat secara otomatis melalui script.

var countdown_image: TextureRect


# ==========================================
# POPUP STAGE SELESAI
# ==========================================

var _stage_layer: CanvasLayer
var _stage_popup: Control

var _stage_template: TextureRect

var _stage_restart_button: Button
var _stage_select_button: Button

var _stage_popup_active: bool = false

# ==========================================
# POPUP KARAKTER BARU
# ==========================================

var _unlock_layer: CanvasLayer
var _unlock_popup: Control

var _unlock_portrait: TextureRect
var _unlock_name: Label
var _unlock_button: Button

var _unlock_popup_active: bool = false
var _pending_chapter_complete: bool = false


# ==========================================
# PORTRAIT HUD
# ==========================================

func _update_portraits() -> void:

	_update_single_portrait(
		p1_portrait,
		GameState.p1_character,
		"Player 1"
	)

	_update_single_portrait(
		p2_portrait,
		GameState.p2_character,
		"Player 2"
	)

	# Player 1 menghadap kanan

	p1_portrait.flip_h = false

	# Player 2 menghadap kiri

	p2_portrait.flip_h = true


func _update_single_portrait(
	portrait: TextureRect,
	character_id: String,
	player_name: String
) -> void:

	var portrait_path := PORTRAIT_PATH % character_id

	if ResourceLoader.exists(portrait_path):

		portrait.texture = load(portrait_path)
		portrait.visible = true

	else:

		portrait.texture = null

		push_warning(
			"Portrait %s tidak ditemukan: %s" %
			[player_name, portrait_path]
		)


# ==========================================
# STORY MODE
# ==========================================

func _is_story() -> bool:

	return GameSession.mode == GameSession.Mode.STORY


func _story_chapter():

	if GameSession.chapter_id == "":
		return null

	return load(
		"res://data/chapters/%s.tres" %
		GameSession.chapter_id
	)


func _story_opponent_id() -> String:

	var chapter = _story_chapter()

	if chapter == null:

		return GameState.p2_character

	var stages: Array = chapter.get("stages")

	if GameSession.stage_index < stages.size():

		return String(
			stages[GameSession.stage_index]
		)

	return String(chapter.get("boss_id"))


func _story_is_boss_stage() -> bool:

	var chapter = _story_chapter()

	if chapter == null:

		return false

	var stages: Array = chapter.get("stages")

	return GameSession.stage_index >= stages.size()


func _story_wins_required() -> int:

	return WINS_REQUIRED


# ==========================================
# BOSS AI
# ==========================================

func _apply_boss_ai() -> void:

	var ai = fighter_2.get_node_or_null("AIController")

	if ai == null:

		return

	var pattern := ""

	var cd = null

	var path := "res://data/characters/%s.tres" % GameState.p2_character

	if ResourceLoader.exists(path):

		cd = load(path)

	if cd != null:

		match String(cd.get("trait_id")):

			"boss_charge":
				pattern = "charge"

			"boss_hitrun":
				pattern = "hitrun"

			"boss_counter":
				pattern = "counter"

			"boss_voss":
				pattern = "charge"

	ai.set("boss_pattern", pattern)

	ai.set("phase2", false)

	_phase2_shown = false


# ==========================================
# ENTER TREE
# ==========================================

func _enter_tree() -> void:

	if _is_story():

		if GameSession.player_id != "":

			GameState.p1_character = GameSession.player_id

		GameState.p2_character = _story_opponent_id()

		if GameSession.chapter_id != "":

			GameSession.arena_id = GameSession.chapter_id

	else:

		if GameSession.player_id != "":

			GameState.p1_character = GameSession.player_id

		if GameSession.opponent_id != "":

			GameState.p2_character = GameSession.opponent_id

	$Fighter.character_id = GameState.p1_character

	$Fighter2.character_id = GameState.p2_character


# ==========================================
# READY
# ==========================================

func _ready() -> void:

	fighter_1.set_character(GameState.p1_character)

	fighter_2.set_character(GameState.p2_character)


	# ======================================
	# PORTRAIT KARAKTER
	# ======================================

	_update_portraits()


	# ======================================
	# CONTROLLER
	# ======================================

	_setup_controllers()


	# ======================================
	# HEALTH BAR
	# ======================================

	_setup_bar(fighter_1, p1_bar)

	_setup_bar(fighter_2, p2_bar)


	# ======================================
	# SIGNAL FIGHTER
	# ======================================

	fighter_1.died.connect(
		_on_fighter_died.bind(fighter_1)
	)

	fighter_2.died.connect(
		_on_fighter_died.bind(fighter_2)
	)

	fighter_1.got_hit.connect(
		_on_fighter_got_hit.bind(fighter_1)
	)

	fighter_2.got_hit.connect(
		_on_fighter_got_hit.bind(fighter_2)
	)

	fighter_1.did_block.connect(
		_on_fighter_blocked.bind(fighter_1)
	)

	fighter_2.did_block.connect(
		_on_fighter_blocked.bind(fighter_2)
	)


	# ======================================
	# NAMA KARAKTER
	# ======================================

	p1_name.text = "%s · %s" % [
		GameState.p1_label(),
		GameState.p1_character.to_upper()
	]

	p2_name.text = "%s · %s" % [
		GameState.p2_label(),
		GameState.p2_character.to_upper()
	]


	# ======================================
	# RESET HUD
	# ======================================

	_reset_win_boxes()

	_update_timer_label()


	# ======================================
	# KONTROL MOBILE
	# ======================================

	if OS.has_feature("mobile") and ResourceLoader.exists(
		"res://ui/touch_controls/touch_controls.tscn"
	):

		var tc_scene = load(
			"res://ui/touch_controls/touch_controls.tscn"
		)

		if tc_scene:

			var tc = tc_scene.instantiate()

			add_child(tc)


	# ======================================
	# BOSS AI DAN STAGE SCALING
	# ======================================

	_apply_boss_ai()

	_apply_stage_scaling()


	# ======================================
	# TOMBOL PAUSE
	# ======================================

	$OverlayLayer/PauseMenu/Center/Panel/VBox/BtnResume.pressed.connect(
		_toggle_pause
	)

	$OverlayLayer/PauseMenu/Center/Panel/VBox/BtnRestart.pressed.connect(
		_on_restart
	)

	$OverlayLayer/PauseMenu/Center/Panel/VBox/BtnMenu.pressed.connect(
		_on_quit_to_menu
	)


	# ======================================
	# TOMBOL GAME OVER
	# ======================================

	$OverlayLayer/GameOverMenu/Center/Panel/VBox/BtnRematch.pressed.connect(
		_on_restart
	)

	$OverlayLayer/GameOverMenu/Center/Panel/VBox/BtnGoMenu.pressed.connect(
		_on_quit_to_menu
	)


	# ======================================
	# EFEK TOMBOL
	# ======================================

	for button in [
		$OverlayLayer/PauseMenu/Center/Panel/VBox/BtnResume,
		$OverlayLayer/PauseMenu/Center/Panel/VBox/BtnRestart,
		$OverlayLayer/PauseMenu/Center/Panel/VBox/BtnMenu,
		$OverlayLayer/GameOverMenu/Center/Panel/VBox/BtnRematch,
		$OverlayLayer/GameOverMenu/Center/Panel/VBox/BtnGoMenu
	]:

		UIButtonEffects.apply(button)


	# ======================================
	# MUSIC DAN BACKGROUND
	# ======================================

	_play_battle_music()

	_set_background()


	# ======================================
	# MEMBUAT NODE GAMBAR COUNTDOWN
	# ======================================

	_setup_countdown_image()


	# ======================================
	# MULAI COUNTDOWN
	# ======================================

	_start_countdown()


# ==========================================
# MUSIC
# ==========================================

func _play_battle_music() -> void:

	if _is_story():

		var chapter = _story_chapter()

		if chapter != null and "arena_bgm" in chapter and chapter.arena_bgm != "":

			Audio.play_music(chapter.arena_bgm)

			return

		if GameSession.chapter_id != "":

			Audio.play_chapter_music(
				GameSession.chapter_id
			)

			return

	elif GameSession.arena_id != "":

		Audio.play_chapter_music(
			GameSession.arena_id
		)

		return

	Audio.play_music("bgm_battle")


# ==========================================
# STAGE SCALING
# ==========================================

func _apply_stage_scaling() -> void:

	if not _is_story() or _story_is_boss_stage():

		return

	var scaled_hp := int(round(
		fighter_2.max_health *
		(1.0 + 0.1 * GameSession.stage_index)
	))

	fighter_2.max_health = scaled_hp

	fighter_2.health = scaled_hp

	fighter_2.health_changed.emit(
		scaled_hp,
		scaled_hp
	)


# ==========================================
# CONTROLLERS
# ==========================================

func _setup_controllers() -> void:

	if GameState.mode == GameState.MODE_VERSUS:

		var ai := fighter_2.get_node_or_null("AIController")

		if ai:

			ai.queue_free()

		var hc: Node = HumanControllerScript.new()

		hc.set("input_prefix", "p2")

		hc.name = "HumanController"

		fighter_2.add_child(hc)

	else:

		var ai2 := fighter_2.get_node_or_null("AIController")

		if ai2:

			GameState.apply_difficulty(ai2)


# ==========================================
# PROCESS
# ==========================================

func _process(delta: float) -> void:


	# ======================================
	# BOSS PHASE 2
	# ======================================

	if (
		_is_story()
		and _story_is_boss_stage()
		and round_active
		and not _phase2_shown
	):

		var ai = fighter_2.get_node_or_null("AIController")

		if ai != null and fighter_2.health <= fighter_2.max_health / 2:

			ai.set("phase2", true)

			_phase2_shown = true

			if GameState.p2_character == "alaric_voss":

				ai.set("boss_pattern", "hitrun")

				ai.set("peluang_tangkis", 0.5)

			Audio.play_sfx("bell", -2.0)

			# FASE 2 MASIH MENGGUNAKAN TEKS

			_hide_countdown()

			countdown_label.visible = true

			countdown_label.add_theme_font_size_override(
				"font_size",
				80
			)

			countdown_label.add_theme_color_override(
				"font_color",
				Color(1.0, 0.4, 0.3)
			)

			countdown_label.text = "FASE 2!"

			await get_tree().create_timer(1.5).timeout

			if (
				not match_over
				and round_active
				and countdown_label.text == "FASE 2!"
			):

				countdown_label.visible = false


	# ======================================
	# TIMER RONDE
	# ======================================

	if round_active and not is_paused and not match_over:

		time_left -= delta

		_update_timer_label()

		if time_left <= 0.0:

			_on_timeout()


	# ======================================
	# SCREEN SHAKE
	# ======================================

	if shake > 0.0:

		shake = maxf(
			0.0,
			shake - delta * 2.5
		)

		camera.offset = Vector2(
			randf_range(-1.0, 1.0),
			randf_range(-1.0, 1.0)
		) * shake * 22.0

	elif camera.offset != Vector2.ZERO:

		camera.offset = Vector2.ZERO


# ==========================================
# INPUT
# ==========================================

func _unhandled_input(event: InputEvent) -> void:

	# BLOKIR INPUT SAAT POPUP KARAKTER

	if _unlock_popup_active:

		get_viewport().set_input_as_handled()

		return


	# ======================================
	# INPUT POPUP STAGE SELESAI
	# ======================================

	if _stage_popup_active:

		if event is InputEventKey:

			if event.pressed and not event.echo:

				if event.keycode == KEY_R:

					_on_stage_restart()

				elif event.keycode == KEY_M:

					_on_stage_select()

		get_viewport().set_input_as_handled()

		return


	# ======================================
	# PAUSE
	# ======================================

	if (
		event.is_action_pressed("pause")
		and not match_over
		and round_active
	):

		_toggle_pause()

		get_viewport().set_input_as_handled()

		return


	# ======================================
	# GAME OVER
	# ======================================

	if match_over and event is InputEventKey:

		if event.pressed and not event.echo:

			if event.keycode == KEY_R:

				_on_restart()

			elif event.keycode == KEY_M:

				_on_quit_to_menu()


# ==========================================
# TIMER
# ==========================================

func _update_timer_label() -> void:

	timer_label.text = str(
		int(
			ceil(
				maxf(time_left, 0.0)
			)
		)
	)


# ==========================================
# BACKGROUND
# ==========================================

func _set_background() -> void:

	if video_background:

		video_background.visible = false


	# ======================================
	# BACKGROUND STORY MODE CHAPTER 1
	# ======================================

	if _is_story() and GameSession.chapter_id == "ch1":

		var stage_number := clampi(
			GameSession.stage_index + 1,
			1,
			4
		)

		var stage_path := (
			"res://assets/backgrounds/chapter1/stage%d.jpg"
			% stage_number
		)

		var video_path := (
			"res://assets/backgrounds/chapter1/stage%d.ogv"
			% stage_number
		)

		if background and ResourceLoader.exists(stage_path):

			background.texture = load(stage_path)

			background.visible = true

		if video_background and ResourceLoader.exists(video_path):

			video_background.stream = load(video_path)

			video_background.visible = true

			video_background.play()

		return


	# ======================================
	# BACKGROUND BERDASARKAN ARENA
	# ======================================

	if GameSession.arena_id != "":

		var chapter: ChapterData = load(
			"res://data/chapters/%s.tres"
			% GameSession.arena_id
		)

		if chapter and chapter.arena_bg != "" and background:

			background.texture = load(chapter.arena_bg)

			background.visible = true

			return


	# ======================================
	# BACKGROUND FREE BATTLE
	# ======================================
	# Pakai asset background yang sudah ada, di-random di ronde pertama,
	# lalu berganti tiap ronde (dipelihara _next_free_battle_background).

	if list_background.size() > 0 and background:

		# Random hanya untuk ronde pertama (bg_index=0), agar tiap match
		# mulai dari latar acak; rotasi antar-ronde tetap berurutan.
		if bg_index == 0 and not _free_battle_started:

			bg_index = randi() % list_background.size()

			_free_battle_started = true

		background.texture = list_background[bg_index]

		background.visible = true


# ==========================================
# MEMBUAT NODE GAMBAR COUNTDOWN
# ==========================================

func _setup_countdown_image() -> void:

	# Jika node sudah ada, gunakan node tersebut.

	var existing_node = get_node_or_null(
		"CanvasLayer/CountdownImage"
	)

	if existing_node is TextureRect:

		countdown_image = existing_node

	else:

		countdown_image = TextureRect.new()

		countdown_image.name = "CountdownImage"

		$CanvasLayer.add_child(countdown_image)


	# ======================================
	# PENGATURAN GAMBAR
	# ======================================

	countdown_image.expand_mode = (
		TextureRect.EXPAND_IGNORE_SIZE
	)

	countdown_image.stretch_mode = (
		TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	)

	countdown_image.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	countdown_image.texture_filter = (
		CanvasItem.TEXTURE_FILTER_LINEAR
	)

	countdown_image.z_index = 10

	countdown_image.visible = false


	# ======================================
	# ANCHOR TENGAH LAYAR
	# ======================================

	countdown_image.set_anchors_and_offsets_preset(
		Control.PRESET_CENTER
	)

	countdown_label.visible = false


# ==========================================
# MENAMPILKAN GAMBAR COUNTDOWN
# ==========================================

func _show_countdown_image(
	image_path: String,
	fallback_text: String,
	image_size: Vector2
) -> void:

	# SEMBUNYIKAN GAMBAR DAN TEKS SEBELUMNYA

	_hide_countdown()


	# ======================================
	# CEK GAMBAR
	# ======================================

	if ResourceLoader.exists(image_path):

		var texture = load(image_path)

		if texture is Texture2D:

			countdown_image.texture = texture


			# ==================================
			# UKURAN GAMBAR
			# ==================================

			countdown_image.size = image_size


			# ==================================
			# POSISI TENGAH LAYAR
			# ==================================

			countdown_image.set_anchors_preset(
				Control.PRESET_CENTER
			)

			countdown_image.offset_left = (
				-image_size.x / 2.0
				+ COUNTDOWN_OFFSET.x
			)

			countdown_image.offset_right = (
				image_size.x / 2.0
				+ COUNTDOWN_OFFSET.x
			)

			countdown_image.offset_top = (
				-image_size.y / 2.0
				+ COUNTDOWN_OFFSET.y
			)

			countdown_image.offset_bottom = (
				image_size.y / 2.0
				+ COUNTDOWN_OFFSET.y
			)

			countdown_image.pivot_offset = (
				image_size / 2.0
			)

			countdown_image.scale = Vector2.ONE

			countdown_image.modulate = Color.WHITE

			countdown_image.visible = true

			return


	# ======================================
	# TEKS CADANGAN
	# ======================================
	# Jika gambar belum tersedia,
	# tampilkan tulisan seperti sebelumnya.

	countdown_label.text = fallback_text

	countdown_label.visible = true


# ==========================================
# MENYEMBUNYIKAN COUNTDOWN
# ==========================================

func _hide_countdown() -> void:

	if is_instance_valid(countdown_image):

		countdown_image.visible = false

	if is_instance_valid(countdown_label):

		countdown_label.visible = false


# ==========================================
# POSISI SPAWN AWAL RONDE
# ==========================================

## Reset posisi kedua fighter ke titik spawn (pemain kiri, musuh kanan),
## lalu atur facing-nya menghadap lawan. Dipanggil di awal tiap ronde
## (_start_countdown) supaya musuh selalu "masuk" berjalan dari kanan.
func _reset_fighter_positions() -> void:

	fighter_1.global_position = SPAWN_P1

	fighter_2.global_position = SPAWN_P2

	fighter_1.velocity = Vector2.ZERO

	fighter_2.velocity = Vector2.ZERO

	# facing: pemain (kiri) menghadap kanan (+1), musuh (kanan) menghadap kiri (-1)
	fighter_1.facing = 1
	fighter_2.facing = -1

	if is_instance_valid(fighter_1) and fighter_1.has_method("_apply_facing"):
		fighter_1._apply_facing()

	if is_instance_valid(fighter_2) and fighter_2.has_method("_apply_facing"):
		fighter_2._apply_facing()


# ==========================================
# COUNTDOWN
# ==========================================

func _start_countdown() -> void:

	# Reset posisi: pemain di kiri, musuh masuk dari tepi kanan
	_reset_fighter_positions()

	round_active = false

	time_left = ROUND_TIME

	_update_timer_label()


	# ======================================
	# NONAKTIFKAN KONTROL FIGHTER
	# ======================================

	fighter_1.can_fight = false

	fighter_2.can_fight = false

	_hide_countdown()


	# ======================================
	# PENGATURAN TEKS CADANGAN
	# ======================================

	countdown_label.add_theme_font_size_override(
		"font_size",
		120
	)

	countdown_label.add_theme_color_override(
		"font_color",
		Color(1.0, 0.88, 0.2)
	)

	countdown_label.add_theme_color_override(
		"font_outline_color",
		Color.BLACK
	)

	countdown_label.add_theme_constant_override(
		"outline_size",
		22
	)


	# ======================================
	# MENENTUKAN RONDE
	# ======================================

	var cur_round := p1_wins + p2_wins + 1


	# ======================================
	# FINAL ROUND
	# ======================================

	if (
		p1_wins == WINS_REQUIRED - 1
		and p2_wins == WINS_REQUIRED - 1
	):

		_show_countdown_image(
			IMG_FINAL_ROUND,
			"FINAL ROUND",
			ROUND_IMAGE_SIZE
		)

		Audio.play_sfx(
			"final_round",
			-2.0
		)


	# ======================================
	# ROUND 1
	# ======================================

	elif cur_round == 1:

		_show_countdown_image(
			IMG_ROUND_1,
			"ROUND 1",
			ROUND_IMAGE_SIZE
		)

		Audio.play_sfx(
			"round_1",
			-2.0
		)


	# ======================================
	# ROUND 2
	# ======================================

	elif cur_round == 2:

		_show_countdown_image(
			IMG_ROUND_2,
			"ROUND 2",
			ROUND_IMAGE_SIZE
		)

		Audio.play_sfx(
			"round_2",
			-2.0
		)


	# ======================================
	# ROUND LAINNYA
	# ======================================

	else:

		countdown_label.text = (
			"ROUND %d" % cur_round
		)

		countdown_label.visible = true

		Audio.play_sfx(
			"round_3",
			-2.0
		)


	# ======================================
	# DURASI GAMBAR ROUND
	# ======================================

	await get_tree().create_timer(
		ROUND_DURATION
	).timeout


	# ======================================
	# READY
	# ======================================

	_show_countdown_image(
		IMG_READY,
		"READY",
		READY_IMAGE_SIZE
	)

	Audio.play_sfx(
		"ready",
		-2.0
	)

	await get_tree().create_timer(
		READY_DURATION
	).timeout


	# ======================================
	# FIGHT!
	# ======================================

	countdown_label.add_theme_font_size_override(
		"font_size",
		140
	)

	countdown_label.add_theme_color_override(
		"font_color",
		Color(1.0, 0.25, 0.15)
	)

	_show_countdown_image(
		IMG_FIGHT,
		"FIGHT!",
		FIGHT_IMAGE_SIZE
	)

	Audio.play_sfx(
		"fight",
		-1.0
	)

	Audio.play_sfx(
		"bell",
		-2.0
	)

	await get_tree().create_timer(
		FIGHT_DURATION
	).timeout


	# ======================================
	# SEMBUNYIKAN COUNTDOWN
	# ======================================

	_hide_countdown()


	# ======================================
	# MULAI PERTARUNGAN
	# ======================================

	fighter_1.start_fighting()

	fighter_2.start_fighting()

	round_active = true


# ==========================================
# FIGHTER DEATH / KO
# ==========================================

func _on_fighter_died(fighter) -> void:

	if match_over or not round_active:
		return

	round_active = false
	ko_active = true

	fighter_1.can_fight = false
	fighter_2.can_fight = false

	_hide_countdown()

	# SEMBUNYIKAN TEKS KO LAMA
	ko_label.visible = false

	# TAMPILKAN GAMBAR KO
	if ResourceLoader.exists(IMG_KO):

		_show_countdown_image(
			IMG_KO,
			"K.O.!",
			KO_IMAGE_SIZE
		)

	else:

		ko_label.visible = true

	Audio.play_sfx("ko")

	# EFEK SLOW MOTION
	Engine.time_scale = 0.25

	await get_tree().create_timer(
		1.4,
		true,
		false,
		true
	).timeout

	Engine.time_scale = 1.0

	_hide_countdown()

	ko_label.visible = false
	ko_active = false

	_resolve_round(
		fighter == fighter_2,
		"K.O.!"
	)



# ==========================================
# TIMEOUT
# ==========================================

func _on_timeout() -> void:

	if match_over or not round_active:

		return

	round_active = false

	_hide_countdown()

	var h1: int = fighter_1.health

	var h2: int = fighter_2.health


	# ======================================
	# RONDE SERI
	# ======================================

	if h1 == h2:

		countdown_label.visible = true

		countdown_label.add_theme_font_size_override(
			"font_size",
			80
		)

		countdown_label.add_theme_color_override(
			"font_color",
			Color.YELLOW
		)

		countdown_label.text = "SERI! RONDE DIULANG"

		Audio.play_sfx(
			"bell",
			-4.0
		)

		await get_tree().create_timer(
			2.0
		).timeout

		_hide_countdown()

		_start_next_round()

	else:

		_resolve_round(
			h1 > h2,
			"WAKTU HABIS!"
		)


# ==========================================
# HASIL RONDE
# ==========================================

func _resolve_round(
	p1_won: bool,
	reason: String
) -> void:

	round_active = false

	fighter_1.can_fight = false
	fighter_2.can_fight = false

	_hide_countdown()

	countdown_label.add_theme_font_size_override(
		"font_size", 72
	)

	countdown_label.add_theme_color_override(
		"font_outline_color",
		Color.BLACK
	)

	countdown_label.add_theme_constant_override(
		"outline_size", 16
	)

	# ======================================
	# PLAYER 1 MENANG
	# ======================================

	if p1_won:

		p1_wins += 1

		_light_up_box(
			p1_wins,
			[p1_win_1, p1_win_2]
		)

		countdown_label.add_theme_color_override(
			"font_color",
			Color(0.2, 1.0, 0.4)
		)

		_show_countdown_image(
			IMG_WIN,
			reason + "\nKAMU MENANG!",
			WIN_IMAGE_SIZE
		)

	# ======================================
	# PLAYER 2 / MUSUH MENANG
	# ======================================

	else:

		p2_wins += 1

		_light_up_box(
			p2_wins,
			[p2_win_1, p2_win_2]
		)

		countdown_label.add_theme_color_override(
			"font_color",
			Color(1.0, 0.3, 0.3)
		)

		_show_countdown_image(
			IMG_LOSE,
			reason + "\nMUSUH MENANG!",
			LOSE_IMAGE_SIZE
		)

	Audio.play_sfx("round_win", -4.0)

	# DURASI TAMPILAN HASIL RONDE
	await get_tree().create_timer(2.5).timeout

	_hide_countdown()

	# ======================================
	# BACKGROUND FREE BATTLE
	# ======================================

	if not _is_story():

		bg_index += 1

		if bg_index >= list_background.size():
			bg_index = 0

		_set_background()

	# ======================================
	# STORY MODE
	# ======================================

	if _is_story():

		if p1_wins >= _story_wins_required():

			_story_advance()

		elif p2_wins >= _story_wins_required():

			_show_game_over(false)

		else:

			_start_next_round()

		return

	# ======================================
	# FREE BATTLE
	# ======================================

	if p1_wins >= WINS_REQUIRED:

		_show_game_over(true)

	elif p2_wins >= WINS_REQUIRED:

		_show_game_over(false)

	else:

		_start_next_round()


# ==========================================
# POPUP KARAKTER BARU TERBUKA
# ==========================================

func _setup_unlock_popup() -> void:

	if is_instance_valid(_unlock_popup):
		return

	# ======================================
	# CANVAS LAYER PALING DEPAN
	# ======================================

	_unlock_layer = CanvasLayer.new()

	_unlock_layer.name = "CharacterUnlockLayer"

	_unlock_layer.layer = 100

	add_child(_unlock_layer)

	# ======================================
	# ROOT POPUP
	# ======================================

	_unlock_popup = Control.new()

	_unlock_popup.name = "CharacterUnlockPopup"

	_unlock_popup.mouse_filter = Control.MOUSE_FILTER_STOP

	_unlock_popup.process_mode = Node.PROCESS_MODE_ALWAYS

	_unlock_layer.add_child(_unlock_popup)

	_unlock_popup.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	# ======================================
	# BACKGROUND GELAP
	# ======================================

	var dark_overlay := ColorRect.new()

	dark_overlay.color = Color(0, 0, 0, 0.75)

	dark_overlay.mouse_filter = Control.MOUSE_FILTER_STOP

	_unlock_popup.add_child(dark_overlay)

	dark_overlay.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	# ======================================
	# UKURAN POPUP RESPONSIF
	# ======================================

	var viewport_size := get_viewport_rect().size

	var popup_scale := minf(
		1.0,
		minf(
			viewport_size.x * 0.9 / UNLOCK_POPUP_SIZE.x,
			viewport_size.y * 0.9 / UNLOCK_POPUP_SIZE.y
		)
	)

	var popup_size := UNLOCK_POPUP_SIZE * popup_scale

	# ======================================
	# PANEL UTAMA
	# ======================================

	var panel := Control.new()

	_unlock_popup.add_child(panel)

	panel.set_anchors_and_offsets_preset(
		Control.PRESET_CENTER
	)

	panel.offset_left = -popup_size.x / 2.0
	panel.offset_right = popup_size.x / 2.0

	panel.offset_top = -popup_size.y / 2.0
	panel.offset_bottom = popup_size.y / 2.0

	# ======================================
	# GAMBAR TEMPLATE POPUP
	# ======================================

	var template := TextureRect.new()

	if ResourceLoader.exists(IMG_UNLOCK):

		template.texture = load(IMG_UNLOCK)

	template.expand_mode = TextureRect.EXPAND_IGNORE_SIZE

	template.stretch_mode = TextureRect.STRETCH_SCALE

	template.mouse_filter = Control.MOUSE_FILTER_IGNORE

	panel.add_child(template)

	template.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	# ======================================
	# FOTO KARAKTER BARU
	# ======================================

	_unlock_portrait = TextureRect.new()

	_unlock_portrait.name = "UnlockedCharacterPortrait"

	# POSISI FOTO DI KOTAK SEBELAH KIRI

	_unlock_portrait.position = Vector2(
		115,
		145
	) * popup_scale

	_unlock_portrait.size = Vector2(
		185,
		220
	) * popup_scale

	_unlock_portrait.expand_mode = (
		TextureRect.EXPAND_IGNORE_SIZE
	)

	_unlock_portrait.stretch_mode = (
		TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	)

	_unlock_portrait.texture_filter = (
		CanvasItem.TEXTURE_FILTER_NEAREST
	)

	_unlock_portrait.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	_unlock_portrait.z_index = 2

	panel.add_child(_unlock_portrait)

	# ======================================
	# NAMA KARAKTER BARU
	# ======================================

	_unlock_name = Label.new()

	_unlock_name.name = "UnlockedCharacterName"

	_unlock_name.position = Vector2(
		355,
		320
	) * popup_scale

	_unlock_name.size = Vector2(
		425,
		60
	) * popup_scale

	_unlock_name.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	_unlock_name.vertical_alignment = (
		VERTICAL_ALIGNMENT_CENTER
	)

	_unlock_name.clip_text = true

	_unlock_name.add_theme_font_size_override(
		"font_size",
		maxi(12, roundi(30 * popup_scale))
	)

	_unlock_name.add_theme_color_override(
		"font_color",
		Color("#FFD84A")
	)

	_unlock_name.add_theme_color_override(
		"font_outline_color",
		Color.BLACK
	)

	_unlock_name.add_theme_constant_override(
		"outline_size",
		6
	)

	_unlock_name.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_unlock_name.z_index = 3

	panel.add_child(_unlock_name)

	# ======================================
	# TOMBOL OK TRANSPARAN
	# ======================================
	# Tombol asli sudah tergambar di PNG.
	# Button ini hanya menjadi area klik.

	_unlock_button = Button.new()

	_unlock_button.name = "UnlockOKButton"

	_unlock_button.text = ""

	_unlock_button.position = Vector2(
		320,
		395
	) * popup_scale

	_unlock_button.size = Vector2(
		260,
		65
	) * popup_scale

	_unlock_button.mouse_default_cursor_shape = (
		Control.CURSOR_POINTING_HAND
	)

	_unlock_button.mouse_filter = Control.MOUSE_FILTER_STOP

	_unlock_button.z_index = 5

	# HILANGKAN TAMPILAN BUTTON BAWAAN

	for style_name in [
		"normal",
		"hover",
		"pressed",
		"focus",
		"disabled",
		"hover_pressed"
	]:

		_unlock_button.add_theme_stylebox_override(
			style_name,
			StyleBoxEmpty.new()
		)

	_unlock_button.pressed.connect(
		_on_unlock_popup_ok
	)

	panel.add_child(_unlock_button)

	_unlock_popup.visible = false


# ==========================================
# MENAMPILKAN POPUP KARAKTER
# ==========================================

func _show_unlock_popup(character_id: String) -> void:

	if not ResourceLoader.exists(IMG_UNLOCK):

		push_warning("Gambar popup karakter tidak ditemukan!")

		return

	_setup_unlock_popup()

	# ======================================
	# AMBIL FOTO DARI FOLDER KARAKTER HUD
	# ======================================

	var portrait_path := PORTRAIT_PATH % character_id

	if ResourceLoader.exists(portrait_path):

		_unlock_portrait.texture = load(portrait_path)

	else:

		_unlock_portrait.texture = null

		push_warning(
			"Portrait karakter tidak ditemukan: "
			+ portrait_path
		)

	# ======================================
	# AMBIL NAMA DARI DATA KARAKTER
	# ======================================

	var character_name := character_id.replace(
		"_", " "
	).capitalize()

	var character_path := (
		"res://data/characters/%s.tres"
		% character_id
	)

	if ResourceLoader.exists(character_path):

		var character_data = load(character_path)

		if character_data != null:

			if character_data.get("display_name") != null:

				character_name = str(
					character_data.get("display_name")
				)

	_unlock_name.text = character_name

	# ======================================
	# TAMPILKAN POPUP
	# ======================================

	_unlock_popup_active = true

	_unlock_popup.visible = true

	_unlock_button.grab_focus()


# ==========================================
# TOMBOL OK POPUP KARAKTER
# ==========================================

func _on_unlock_popup_ok() -> void:

	if not _unlock_popup_active:
		return

	Audio.play_sfx("ui_click", -6.0)

	# NONAKTIFKAN POPUP

	_unlock_popup_active = false

	# SEMBUNYIKAN POPUP KARAKTER

	_unlock_popup.visible = false

	# ======================================
	# BARU TAMPILKAN STAGE / CHAPTER SELESAI
	# ======================================

	_show_game_over(
		true,
		_pending_chapter_complete
	)

	btn_go_menu.grab_focus()

# ==========================================
# STORY ADVANCE / UNLOCK KARAKTER
# ==========================================

func _story_advance() -> void:

	var pm = get_node_or_null("/root/ProgressManager")

	var chapter_number := int(
		GameSession.chapter_id.trim_prefix("ch")
	)

	var stage_number := GameSession.stage_index + 1

	var chapter_complete := stage_number >= 4

	var defeated_character := String(
		GameState.p2_character
	)

	var newly_unlocked: bool = false

	if pm != null:

		# CEK STATUS KARAKTER SEBELUM UNLOCK

		var was_unlocked: bool = (
			pm.is_char_unlocked(defeated_character)
		)

		# SIMPAN PROGRES STAGE

		pm.complete_stage(
			chapter_number,
			stage_number
		)

		# BUKA KARAKTER YANG DIKALAHKAN

		pm.unlock_char(defeated_character)

		# CEK KARAKTER BARU

		newly_unlocked = (
			not was_unlocked
			and pm.is_char_unlocked(defeated_character)
		)

	# ======================================
	# HENTIKAN PERTANDINGAN
	# ======================================

	match_over = true
	round_active = false

	fighter_1.can_fight = false
	fighter_2.can_fight = false

	Engine.time_scale = 1.0

	_hide_countdown()

	# SEMBUNYIKAN MENU STAGE SELESAI

	gameover_menu.visible = false

	# SIMPAN STATUS CHAPTER

	_pending_chapter_complete = chapter_complete

	# ======================================
	# JIKA KARAKTER BARU TERBUKA
	# ======================================

	if newly_unlocked and ResourceLoader.exists(IMG_UNLOCK):

		_show_unlock_popup(defeated_character)

		# JANGAN TAMPILKAN GAME OVER DAHULU

		return

	# ======================================
	# JIKA KARAKTER SUDAH PERNAH TERBUKA
	# ======================================

	_show_game_over(
		true,
		chapter_complete
	)


# ==========================================
# NEXT STAGE
# ==========================================

func _start_next_stage() -> void:

	p1_wins = 0

	p2_wins = 0

	GameState.p2_character = _story_opponent_id()

	fighter_2.set_character(
		GameState.p2_character
	)


	# ======================================
	# UPDATE PORTRAIT
	# ======================================

	_update_portraits()

	fighter_2.reset_for_next_round()

	_apply_stage_scaling()

	fighter_1.reset_for_next_round()

	p2_name.text = "%s · %s" % [
		GameState.p2_label(),
		GameState.p2_character.to_upper()
	]

	_apply_boss_ai()

	_start_countdown()

# ==========================================
# MEMBUAT TOMBOL TRANSPARAN
# ==========================================

func _make_stage_button(
	parent: Control,
	button_name: String,
	area: Rect2,
	callback: Callable
) -> Button:

	var button := Button.new()

	button.name = button_name
	button.text = ""

	button.mouse_filter = Control.MOUSE_FILTER_STOP

	button.mouse_default_cursor_shape = (
		Control.CURSOR_POINTING_HAND
	)

	# HILANGKAN TAMPILAN BUTTON GODOT

	for style_name in [
		"normal",
		"hover",
		"pressed",
		"focus",
		"disabled",
		"hover_pressed"
	]:

		button.add_theme_stylebox_override(
			style_name,
			StyleBoxEmpty.new()
		)

	parent.add_child(button)

	# POSISI TOMBOL MENGIKUTI UKURAN GAMBAR

	button.anchor_left = area.position.x
	button.anchor_top = area.position.y

	button.anchor_right = (
		area.position.x + area.size.x
	)

	button.anchor_bottom = (
		area.position.y + area.size.y
	)

	button.offset_left = 0
	button.offset_top = 0
	button.offset_right = 0
	button.offset_bottom = 0

	button.pressed.connect(callback)

	return button


# ==========================================
# MEMBUAT POPUP STAGE SELESAI
# ==========================================

func _setup_stage_popup() -> void:

	if is_instance_valid(_stage_popup):
		return


	# ======================================
	# CANVAS LAYER
	# ======================================

	_stage_layer = CanvasLayer.new()

	_stage_layer.name = "StageCompleteLayer"

	_stage_layer.layer = 90

	add_child(_stage_layer)


	# ======================================
	# ROOT POPUP
	# ======================================

	_stage_popup = Control.new()

	_stage_popup.name = "StageCompletePopup"

	_stage_popup.mouse_filter = (
		Control.MOUSE_FILTER_STOP
	)

	_stage_popup.process_mode = (
		Node.PROCESS_MODE_ALWAYS
	)

	_stage_layer.add_child(_stage_popup)

	_stage_popup.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)


	# ======================================
	# BACKGROUND GELAP
	# ======================================

	var dark_overlay := ColorRect.new()

	dark_overlay.color = STAGE_OVERLAY_COLOR

	dark_overlay.mouse_filter = (
		Control.MOUSE_FILTER_STOP
	)

	_stage_popup.add_child(dark_overlay)

	dark_overlay.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)


	# ======================================
	# GAMBAR TEMPLATE STAGE
	# ======================================

	_stage_template = TextureRect.new()

	_stage_template.name = "StageTemplate"

	_stage_template.expand_mode = (
		TextureRect.EXPAND_IGNORE_SIZE
	)

	_stage_template.stretch_mode = (
		TextureRect.STRETCH_SCALE
	)

	_stage_template.texture_filter = (
		CanvasItem.TEXTURE_FILTER_LINEAR
	)

	_stage_template.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	_stage_popup.add_child(_stage_template)

	_stage_template.set_anchors_preset(
		Control.PRESET_CENTER
	)


	# ======================================
	# TOMBOL MAIN LAGI
	# ======================================

	_stage_restart_button = _make_stage_button(
		_stage_template,
		"StageRestartButton",
		Rect2(0.25, 0.55, 0.50, 0.15),
		_on_stage_restart
	)


	# ======================================
	# TOMBOL PILIH STAGE
	# ======================================

	_stage_select_button = _make_stage_button(
		_stage_template,
		"StageSelectButton",
		Rect2(0.25, 0.715, 0.50, 0.15),
		_on_stage_select
	)

	_stage_popup.visible = false



# ==========================================
# MENAMPILKAN POPUP STAGE SELESAI
# ==========================================

func _show_stage_popup(stage_number: int) -> bool:

	var image_path: String = ""

	# ======================================
	# PILIH GAMBAR SESUAI CHAPTER
	# ======================================

	match GameSession.chapter_id:

		"ch1":

			image_path = (
				IMG_STAGE_COMPLETE_CH1 % stage_number
			)

		"ch2":

			image_path = (
				IMG_STAGE_COMPLETE_CH2 % stage_number
			)

		_:

			push_warning("Desain stage chapter belum tersedia")
			return false


	# ======================================
	# VALIDASI GAMBAR
	# ======================================

	if not ResourceLoader.exists(image_path):

		push_warning(
			"Gambar stage tidak ditemukan: "
			+ image_path
		)

		return false

	var texture := load(image_path) as Texture2D

	if texture == null:
		return false


	# ======================================
	# MEMBUAT POPUP
	# ======================================

	_setup_stage_popup()

	_stage_template.texture = texture


	# ======================================
	# UKURAN RESPONSIF
	# ======================================

	var viewport_size := get_viewport_rect().size

	var texture_size := texture.get_size()

	var max_size := Vector2(
		minf(
			STAGE_POPUP_SIZE.x,
			viewport_size.x * 0.90
		),
		minf(
			STAGE_POPUP_SIZE.y,
			viewport_size.y * 0.90
		)
	)

	var image_scale := minf(
		max_size.x / texture_size.x,
		max_size.y / texture_size.y
	)

	var popup_size := texture_size * image_scale


	# ======================================
	# POSISI TENGAH LAYAR
	# ======================================

	_stage_template.offset_left = (
		-popup_size.x / 2.0
		+ STAGE_POPUP_OFFSET.x
	)

	_stage_template.offset_right = (
		popup_size.x / 2.0
		+ STAGE_POPUP_OFFSET.x
	)

	_stage_template.offset_top = (
		-popup_size.y / 2.0
		+ STAGE_POPUP_OFFSET.y
	)

	_stage_template.offset_bottom = (
		popup_size.y / 2.0
		+ STAGE_POPUP_OFFSET.y
	)


	# ======================================
	# SESUAIKAN AREA KLIK TOMBOL
	# ======================================

	if GameSession.chapter_id == "ch2":

		# TOMBOL MAIN LAGI CHAPTER 2

		_set_stage_button_area(
			_stage_restart_button,
			Rect2(0.235, 0.535, 0.53, 0.13)
		)

		# TOMBOL PILIH STAGE CHAPTER 2

		_set_stage_button_area(
			_stage_select_button,
			Rect2(0.235, 0.685, 0.53, 0.13)
		)

	else:

		# TOMBOL MAIN LAGI CHAPTER 1

		_set_stage_button_area(
			_stage_restart_button,
			Rect2(0.25, 0.55, 0.50, 0.15)
		)

		# TOMBOL PILIH STAGE CHAPTER 1

		_set_stage_button_area(
			_stage_select_button,
			Rect2(0.25, 0.715, 0.50, 0.15)
		)


	# ======================================
	# SEMBUNYIKAN GAME OVER LAMA
	# ======================================

	gameover_menu.visible = false

	_hide_countdown()


	# ======================================
	# TAMPILKAN POPUP STAGE
	# ======================================

	_stage_popup_active = true

	_stage_popup.visible = true

	_stage_restart_button.grab_focus()


	# ======================================
	# DEBUG
	# ======================================

	print("===================================")
	print("CHAPTER: ", GameSession.chapter_id)
	print("STAGE SELESAI: ", stage_number)
	print("GAMBAR: ", image_path)
	print("===================================")

	return true


# ==========================================
# MENGATUR AREA KLIK TOMBOL STAGE
# ==========================================

func _set_stage_button_area(
	button: Button,
	area: Rect2
) -> void:

	button.anchor_left = area.position.x
	button.anchor_top = area.position.y

	button.anchor_right = (
		area.position.x + area.size.x
	)

	button.anchor_bottom = (
		area.position.y + area.size.y
	)

	button.offset_left = 0
	button.offset_top = 0
	button.offset_right = 0
	button.offset_bottom = 0


# ==========================================
# TOMBOL MAIN LAGI
# ==========================================

func _on_stage_restart() -> void:

	_stage_popup_active = false

	if is_instance_valid(_stage_popup):
		_stage_popup.visible = false

	_on_restart()


# ==========================================
# TOMBOL PILIH STAGE
# ==========================================

func _on_stage_select() -> void:

	_stage_popup_active = false

	if is_instance_valid(_stage_popup):
		_stage_popup.visible = false

	Audio.play_sfx("ui_click", -6.0)

	is_paused = false
	get_tree().paused = false
	Engine.time_scale = 1.0

	var chapter_id := String(GameSession.chapter_id)
	var chapter_number := int(chapter_id.trim_prefix("ch"))

	var target_scene := (
		"res://scenes/main_menu/pilih_chapter/chapter%d/chapter%d.tscn"
		% [chapter_number, chapter_number]
	)

	print("========== DEBUG CHAPTER ==========")
	print("CHAPTER ID: ", chapter_id)
	print("CHAPTER NUMBER: ", chapter_number)
	print("TARGET SCENE: ", target_scene)
	print("SCENE TERSEDIA: ", ResourceLoader.exists(target_scene))
	print("===================================")

	if ResourceLoader.exists(target_scene):
		SceneManager.change_scene(target_scene)
	else:
		push_error("Scene chapter tidak ditemukan!")
		_stage_popup_active = true
		_stage_popup.visible = true

# ==========================================
# GAME OVER
# ==========================================


# ==========================================
# GAME OVER / STAGE SELESAI
# ==========================================

func _show_game_over(
	p1_won: bool,
	chapter_complete: bool = false
) -> void:

	match_over = true

	round_active = false

	fighter_1.can_fight = false
	fighter_2.can_fight = false

	Engine.time_scale = 1.0

	_hide_countdown()

	gameover_menu.visible = false

	ko_label.visible = false


	# ======================================
	# SOUND EFFECT
	# ======================================

	if p1_won:

		Audio.play_sfx("you_win", -1.0)

	else:

		Audio.play_sfx("you_lose", -1.0)


	# ======================================
	# STORY MODE MENANG
	# ======================================

	if _is_story() and p1_won:

		var stage_number := (
			GameSession.stage_index + 1
		)

		_story_chapter_done = chapter_complete


		# ==================================
		# TAMPILKAN GAMBAR STAGE SELESAI
		# ==================================

		if _show_stage_popup(stage_number):

			return


		# ==================================
		# CADANGAN JIKA GAMBAR TIDAK ADA
		# ==================================

		if chapter_complete:

			var chapter_number := int(
				GameSession.chapter_id.trim_prefix("ch")
			)

			winner_label.text = (
				"CHAPTER %d SELESAI!"
				% chapter_number
			)

			btn_go_menu.text = "PETA CHAPTER (M)"

		else:

			winner_label.text = (
				"STAGE %d SELESAI!"
				% stage_number
			)

			btn_go_menu.text = "PILIH STAGE"

		winner_label.add_theme_color_override(
			"font_color",
			Color.GREEN
		)

		gameover_menu.visible = true

		return


	# ======================================
	# KALAH / FREE BATTLE
	# ======================================

	winner_label.text = (
		GameState.winner_text(p1_won)
	)

	btn_go_menu.text = "MENU"

	winner_label.add_theme_color_override(
		"font_color",
		Color.GREEN if p1_won else Color.RED
	)

	gameover_menu.visible = true


# ==========================================
# NEXT ROUND
# ==========================================

func _start_next_round() -> void:

	_hide_countdown()

	fighter_1.reset_for_next_round()

	fighter_2.reset_for_next_round()

	_start_countdown()


# ==========================================
# WIN BOXES
# ==========================================

func _reset_win_boxes() -> void:

	for box in [
		p1_win_1,
		p1_win_2,
		p2_win_1,
		p2_win_2
	]:

		if box:

			box.color = Color(
				0.25,
				0.25,
				0.25,
				1
			)


func _light_up_box(
	wins: int,
	boxes: Array
) -> void:

	for i in range(wins):

		if i < boxes.size() and boxes[i] != null:

			boxes[i].color = Color(
				1.0,
				0.8,
				0.0
			)


# ==========================================
# HEALTH BAR
# ==========================================

func _setup_bar(
	fighter,
	bar: ProgressBar
) -> void:

	bar.max_value = fighter.max_health

	bar.value = fighter.health

	fighter.health_changed.connect(

		func(current: int, maximum: int) -> void:

			bar.max_value = maximum

			bar.value = current
	)


# ==========================================
# EFFECTS
# ==========================================

func _on_fighter_got_hit(
	_amount: int,
	fighter
) -> void:

	_spawn_hit_particles(
		fighter.global_position
		+ Vector2(0, -110),
		false
	)

	_add_shake(0.45)

	_hit_stop()


func _on_fighter_blocked(fighter) -> void:

	_spawn_hit_particles(
		fighter.global_position
		+ Vector2(0, -110),
		true
	)

	_add_shake(0.2)


func _add_shake(amount: float) -> void:

	shake = minf(
		1.0,
		shake + amount
	)


# ==========================================
# HIT STOP
# ==========================================

func _hit_stop() -> void:

	Engine.time_scale = 0.05

	await get_tree().create_timer(
		0.05,
		true,
		false,
		true
	).timeout

	if not is_paused and not match_over and not ko_active:

		Engine.time_scale = 1.0


# ==========================================
# HIT PARTICLES
# ==========================================

func _spawn_hit_particles(
	pos: Vector2,
	blocked: bool
) -> void:

	var p := CPUParticles2D.new()

	p.amount = 14

	p.lifetime = 0.45

	p.one_shot = true

	p.explosiveness = 1.0

	p.emission_shape = (
		CPUParticles2D.EMISSION_SHAPE_SPHERE
	)

	p.emission_sphere_radius = 12.0

	p.direction = Vector2(0, -1)

	p.spread = 65.0

	p.initial_velocity_min = 250.0

	p.initial_velocity_max = 550.0

	p.gravity = Vector2(0, 900)

	p.scale_amount_min = 3.0

	p.scale_amount_max = 6.0

	p.color = (
		Color(1.0, 0.85, 0.3)
		if not blocked
		else Color(0.55, 0.8, 1.0)
	)

	p.position = pos

	p.z_index = 50

	add_child(p)

	p.emitting = true

	get_tree().create_timer(
		1.0
	).timeout.connect(
		p.queue_free
	)


# ==========================================
# PAUSE
# ==========================================

func _toggle_pause() -> void:

	if match_over:

		return

	is_paused = not is_paused

	get_tree().paused = is_paused

	pause_menu.visible = is_paused

	Audio.play_sfx(
		"ui_click",
		-6.0
	)


# ==========================================
# RESTART
# ==========================================

func _on_restart() -> void:

	Audio.play_sfx(
		"ui_click",
		-6.0
	)

	is_paused = false

	get_tree().paused = false

	Engine.time_scale = 1.0

	_hide_countdown()

	get_tree().reload_current_scene()


# ==========================================
# BACK TO MENU
# ==========================================

func _on_quit_to_menu() -> void:

	Audio.play_sfx(
		"ui_click",
		-6.0
	)

	is_paused = false

	get_tree().paused = false

	Engine.time_scale = 1.0

	_hide_countdown()

	if _is_story():

		if _story_chapter_done:

			SceneManager.change_scene(
				"res://scenes/main_menu/pilih_chapter/pilih_chapter.tscn"
			)

		else:

			var chapter_number := ProgressManager.get_chapter_number(
			GameSession.chapter_id
			)

			SceneManager.change_scene(
				"res://scenes/main_menu/pilih_chapter/chapter%d/chapter%d.tscn"
				% [chapter_number, chapter_number]	
			)

	else:

		SceneManager.change_scene(
			"res://scenes/main_menu/menu.tscn"
		)
