extends Node2D

# =========================================================
# FREE BATTLE (PLAYER VS AI)
# =========================================================

const MENU_SCENE := "res://scenes/main_menu/menu.tscn"

@export_file("*.jpg", "*.png", "*.webp") var free_background_path: String = ""

const FREE_VIDEO_PATHS: Array[String] = [
	"res://assets/backgrounds/free_battle/arena1.ogv",
	"res://assets/backgrounds/free_battle/arena2.ogv",
	"res://assets/backgrounds/free_battle/arena3.ogv",
	"res://assets/backgrounds/free_battle/arena4.ogv"
]

static var last_video_path: String = ""

# Pasangan video background dengan popup kemenangan.
const FREE_WIN_POPUPS := {
	"res://assets/backgrounds/free_battle/arena1.ogv": "res://assets/backgrounds/pop_free/arena1.png",
	"res://assets/backgrounds/free_battle/arena2.ogv": "res://assets/backgrounds/pop_free/arena2.png",
	"res://assets/backgrounds/free_battle/arena3.ogv": "res://assets/backgrounds/pop_free/arena3.png",
	"res://assets/backgrounds/free_battle/arena4.ogv": "res://assets/backgrounds/pop_free/arena4.png"
}

# Area klik relatif terhadap ukuran gambar (x, y, lebar, tinggi).
# Arena 1: bambu, 2: cyberpunk, 3: sakura, 4: lava.
const FREE_POPUP_BUTTONS := {
	"res://assets/backgrounds/free_battle/arena1.ogv": [
		Rect2(0.253, 0.540, 0.497, 0.116),
		Rect2(0.253, 0.678, 0.497, 0.115)
	],
	"res://assets/backgrounds/free_battle/arena2.ogv": [
		Rect2(0.243, 0.474, 0.514, 0.135),
		Rect2(0.243, 0.632, 0.514, 0.135)
	],
	"res://assets/backgrounds/free_battle/arena3.ogv": [
		Rect2(0.255, 0.524, 0.492, 0.128),
		Rect2(0.255, 0.678, 0.492, 0.115)
	],
	"res://assets/backgrounds/free_battle/arena4.ogv": [
		Rect2(0.280, 0.562, 0.444, 0.120),
		Rect2(0.280, 0.704, 0.444, 0.115)
	]
}

# Menyimpan video yang sedang digunakan.
var current_video_path: String = ""

# Node popup kemenangan.
var victory_popup: TextureRect
var victory_rematch: Button
var victory_menu: Button

@export var music_chapter_id: String = "ch1"

# Kecepatan animasi selama persiapan dan pertarungan.
@export_range(0.0, 1.0, 0.1) var countdown_idle_speed: float = 0.5
@export_range(0.0, 1.0, 0.1) var winner_idle_speed: float = 0.5

var player_spawn: Vector2
var enemy_spawn: Vector2

const ROUND_TIME := 60.0
const WINS_REQUIRED := 2

const PORTRAIT_PATH := "res://assets/image/HUD/karakter_HUD/%s.png"

# =========================================================
# GAMBAR ROUND DAN HASIL PERTARUNGAN
# =========================================================

const IMG_ROUND_1 := "res://assets/image/round/round1.png"
const IMG_ROUND_2 := "res://assets/image/round/round2.png"
const IMG_FINAL_ROUND := "res://assets/image/round/final_round.png"
const IMG_READY := "res://assets/image/round/ready.png"
const IMG_FIGHT := "res://assets/image/round/fight.png"
const IMG_KO := "res://assets/image/round/KO.png"
const IMG_WIN := "res://assets/image/round/kamu_menang.png"
const IMG_LOSE := "res://assets/image/round/musuh_menang.png"

const ROUND_IMAGE_SIZE := Vector2(650, 200)
const READY_IMAGE_SIZE := Vector2(600, 180)
const FIGHT_IMAGE_SIZE := Vector2(700, 220)
const KO_IMAGE_SIZE := Vector2(750, 400)
const WIN_IMAGE_SIZE := Vector2(850, 300)
const LOSE_IMAGE_SIZE := Vector2(850, 300)

const ROUND_DURATION := 1.1
const READY_DURATION := 0.8
const FIGHT_DURATION := 0.8

# =========================================================
# NODE ARENA DAN SUBSCENE
# =========================================================

@onready var fighter_1 = $Fighter
@onready var fighter_2 = $Fighter2

@onready var p1_bar: ProgressBar = $HUD/P1Bar
@onready var p2_bar: ProgressBar = $HUD/P2Bar

@onready var p1_name: Label = $HUD/P1Name
@onready var p2_name: Label = $HUD/P2Name

@onready var p1_portrait: TextureRect = $HUD/P1Portrait
@onready var p2_portrait: TextureRect = $HUD/P2Portrait

@onready var p1_win_1: ColorRect = $HUD/P1Win1
@onready var p1_win_2: ColorRect = $HUD/P1Win2

@onready var p2_win_1: ColorRect = $HUD/P2Win1
@onready var p2_win_2: ColorRect = $HUD/P2Win2

@onready var timer_label: Label = $HUD/TimerLabel

@onready var countdown_label: Label = $CanvasLayer/CountdownLabel

@onready var background: Sprite2D = $Background
@onready var video_background: VideoStreamPlayer = $VideoBackground

@onready var camera: Camera2D = $Camera2D

@onready var ko_label: Label = $OverlayLayer/KOLabel
@onready var pause_menu: Control = $OverlayLayer/PauseMenu
@onready var gameover_menu: Control = $OverlayLayer/GameOverMenu

@onready var winner_label: Label = $OverlayLayer/GameOverMenu/Center/Panel/VBox/WinnerLabel

@onready var btn_rematch: Button = $OverlayLayer/GameOverMenu/Center/Panel/VBox/BtnRematch
@onready var btn_go_menu: Button = $OverlayLayer/GameOverMenu/Center/Panel/VBox/BtnGoMenu

@onready var btn_resume: Button = $OverlayLayer/PauseMenu/Center/Panel/VBox/BtnResume
@onready var btn_restart: Button = $OverlayLayer/PauseMenu/Center/Panel/VBox/BtnRestart
@onready var btn_menu: Button = $OverlayLayer/PauseMenu/Center/Panel/VBox/BtnMenu

# =========================================================
# VARIABEL PERTARUNGAN
# =========================================================

var enemy_id: String = ""

var p1_wins: int = 0
var p2_wins: int = 0

var time_left: float = ROUND_TIME

var round_active: bool = false
var match_over: bool = false
var is_paused: bool = false
var ko_active: bool = false

var shake: float = 0.0

var _scene_transitioning: bool = false
var _hit_stop_version: int = 0
var _boss_phase2: bool = false

var countdown_image: TextureRect


# =========================================================
# INISIALISASI KARAKTER
# =========================================================

func _enter_tree() -> void:

	if GameSession.player_id != "":
		GameState.p1_character = GameSession.player_id

	if GameSession.opponent_id != "":
		GameState.p2_character = GameSession.opponent_id

	enemy_id = GameState.p2_character

	$Fighter.character_id = GameState.p1_character
	$Fighter2.character_id = enemy_id


func _ready() -> void:
	get_viewport().size_changed.connect(_on_viewport_resized)
	_apply_responsive_background.call_deferred()

	Engine.time_scale = 1.0
	get_tree().paused = false

	process_mode = Node.PROCESS_MODE_ALWAYS

	fighter_1.process_mode = Node.PROCESS_MODE_PAUSABLE
	fighter_2.process_mode = Node.PROCESS_MODE_PAUSABLE

	# Atur karakter player dan NPC.
	fighter_1.set_character(GameState.p1_character)
	fighter_2.set_character(enemy_id)

	fighter_1.health = fighter_1.max_health
	fighter_2.health = fighter_2.max_health

	# Simpan posisi spawn.
	player_spawn = fighter_1.global_position
	enemy_spawn = fighter_2.global_position

	# Nonaktifkan pertarungan.
	_freeze_fighters()

	# Hadapkan kedua karakter satu sama lain.
	_face_fighters()

	# Setup seluruh kebutuhan arena.
	_setup_fighter_signals()

	_setup_bar(fighter_1, p1_bar)
	_setup_bar(fighter_2, p2_bar)

	_update_portraits()
	_update_fighter_names()

	_reset_win_boxes()

	_setup_ai()
	_setup_menu_buttons()
	_setup_countdown_image()
	_setup_mobile_controls()

	_set_background()
	_update_timer_label()

	pause_menu.hide()
	gameover_menu.hide()
	ko_label.hide()

	Audio.play_chapter_music(music_chapter_id)

	print("========== ARENA FREE BATTLE ==========")
	print("SCENE AKTIF: ", scene_file_path)
	print("PLAYER: ", GameState.p1_character)
	print("MUSUH: ", enemy_id)
	print("======================================")

	_start_countdown()


# =========================================================
# BACKGROUND FREE BATTLE
# =========================================================

func _set_background() -> void:
	current_video_path = ""

	video_background.stop()
	video_background.paused = false
	video_background.stream = null

	if (
		not free_background_path.is_empty()
		and ResourceLoader.exists(free_background_path)
	):
		background.texture = load(free_background_path) as Texture2D

	var available: Array[String] = []

	for path in FREE_VIDEO_PATHS:

		if ResourceLoader.exists(path):
			available.append(path)

		else:
			push_warning(
				"Video Free Battle tidak ditemukan: " + path
			)

	# Hindari video sama secara berturut-turut.
	if available.size() > 1:
		available.erase(last_video_path)

	while not available.is_empty():

		var selected_path: String = available.pick_random()

		available.erase(selected_path)

		var stream := load(selected_path) as VideoStream

		if stream == null:
			continue

		video_background.stream = stream
		video_background.loop = true

		video_background.show()
		background.hide()

		video_background.play()

		last_video_path = selected_path
		current_video_path = selected_path

		print("FREE BATTLE BACKGROUND: ", selected_path)

		return

	video_background.hide()
	background.show()

	push_warning(
		"Tidak ada video Free Battle yang bisa diputar; menggunakan gambar cadangan."
	)


# =========================================================
# ARAH HADAP KARAKTER
# =========================================================

func _face_fighters() -> void:

	var direction: int = 1

	if fighter_2.global_position.x < fighter_1.global_position.x:
		direction = -1

	# Kedua karakter saling berhadapan.
	fighter_1.facing = direction
	fighter_2.facing = -direction

	fighter_1._apply_facing()
	fighter_2._apply_facing()

	fighter_1.sprite.flip_h = (fighter_1.facing == -1)
	fighter_2.sprite.flip_h = (fighter_2.facing == -1)


# =========================================================
# SIGNAL FIGHTER
# =========================================================

# Background gambar menutupi seluruh layar (cover) di semua ukuran HP.
func _apply_responsive_background() -> void:
	if background == null or background.texture == null:
		return
	var vp := get_viewport_rect().size
	var tex_size := background.texture.get_size()
	if tex_size.x <= 0.0 or tex_size.y <= 0.0:
		return
	var s := maxf(vp.x / tex_size.x, vp.y / tex_size.y)
	background.scale = Vector2(s, s)
	background.position = Vector2(640.0, 360.0)


func _on_viewport_resized() -> void:
	_apply_responsive_background()

func _setup_fighter_signals() -> void:

	for fighter in [fighter_1, fighter_2]:

		var died_callback := _on_fighter_died.bind(fighter)
		var hit_callback := _on_fighter_got_hit.bind(fighter)
		var block_callback := _on_fighter_blocked.bind(fighter)

		if not fighter.died.is_connected(died_callback):
			fighter.died.connect(died_callback)

		if not fighter.got_hit.is_connected(hit_callback):
			fighter.got_hit.connect(hit_callback)

		if not fighter.did_block.is_connected(block_callback):
			fighter.did_block.connect(block_callback)


# =========================================================
# HEALTH BAR
# =========================================================

func _setup_bar(fighter, bar: ProgressBar) -> void:

	bar.max_value = fighter.max_health
	bar.value = fighter.health

	fighter.health_changed.connect(
		func(current: int, maximum: int) -> void:

			bar.max_value = maximum
			bar.value = current
	)


# =========================================================
# PORTRAIT KARAKTER
# =========================================================

func _update_portraits() -> void:

	var path_p1 := PORTRAIT_PATH % GameState.p1_character
	var path_p2 := PORTRAIT_PATH % enemy_id

	p1_portrait.texture = (
		load(path_p1)
		if ResourceLoader.exists(path_p1)
		else null
	)

	p2_portrait.texture = (
		load(path_p2)
		if ResourceLoader.exists(path_p2)
		else null
	)

	p1_portrait.flip_h = false
	p2_portrait.flip_h = true


# =========================================================
# NAMA KARAKTER
# =========================================================

func _get_character_name(character_id: String) -> String:

	var path := "res://data/characters/%s.tres" % character_id

	if ResourceLoader.exists(path):

		var data = load(path)

		if data != null and data.get("display_name") != null:
			return str(data.get("display_name"))

	return character_id.replace("_", " ").capitalize()


func _update_fighter_names() -> void:

	p1_name.text = _get_character_name(
		GameState.p1_character
	).to_upper()

	p2_name.text = _get_character_name(
		enemy_id
	).to_upper()


# =========================================================
# SETUP AI NPC
# =========================================================

func _setup_ai() -> void:

	_boss_phase2 = false

	var ai = fighter_2.get_node_or_null("AIController")

	if ai == null:
		return

	ai.set_process(false)
	ai.set_physics_process(false)

	GameState.apply_difficulty(ai)

	var pattern := ""

	var path := "res://data/characters/%s.tres" % enemy_id

	if ResourceLoader.exists(path):

		var data = load(path)

		if data != null:

			match str(data.get("trait_id")):

				"boss_charge":
					pattern = "charge"

				"boss_hitrun":
					pattern = "hitrun"

				"boss_counter":
					pattern = "counter"

				"boss_voss":
					pattern = "charge"

	if enemy_id == "alaric_voss" and pattern == "":
		pattern = "charge"

	ai.set("boss_pattern", pattern)
	ai.set("phase2", false)

	if ai.has_method("_reset_ai"):
		ai._reset_ai()


# =========================================================
# AKTIFKAN DAN NONAKTIFKAN AI
# =========================================================

func _set_ai_active(active: bool) -> void:

	var ai = fighter_2.get_node_or_null("AIController")

	if ai == null:
		return

	ai.set_process(active)
	ai.set_physics_process(active)

	if not active:

		for action in fighter_2.input_state:
			fighter_2.input_state[action] = false

		if ai.has_method("_reset_ai"):
			ai._reset_ai()


# =========================================================
# MOBILE CONTROLS
# =========================================================

func _setup_mobile_controls() -> void:

	var path := "res://ui/touch_controls/touch_controls.tscn"

	if (OS.has_feature("mobile") or OS.has_feature("editor")) and ResourceLoader.exists(path):

		var touch_scene = load(path)

		if touch_scene != null:

			var controls = touch_scene.instantiate()

			controls.process_mode = Node.PROCESS_MODE_PAUSABLE

			add_child(controls)


# =========================================================
# MENU BUTTON
# =========================================================

func _setup_menu_buttons() -> void:

	btn_resume.pressed.connect(_toggle_pause)
	btn_restart.pressed.connect(_on_restart)
	btn_menu.pressed.connect(_on_quit_to_menu)

	btn_rematch.pressed.connect(_on_restart)
	btn_go_menu.pressed.connect(_on_quit_to_menu)

	for button in [
		btn_resume,
		btn_restart,
		btn_menu,
		btn_rematch,
		btn_go_menu
	]:

		UIButtonEffects.apply(button)

	pause_menu.process_mode = Node.PROCESS_MODE_ALWAYS


# =========================================================
# INDIKATOR KEMENANGAN
# =========================================================

func _reset_win_boxes() -> void:

	for box in [
		p1_win_1,
		p1_win_2,
		p2_win_1,
		p2_win_2
	]:

		box.color = Color(0.25, 0.25, 0.25, 1.0)


func _light_up_box(wins: int, boxes: Array) -> void:

	for i in range(mini(wins, boxes.size())):

		boxes[i].color = Color(1.0, 0.8, 0.0)


# =========================================================
# PROCESS ARENA
# =========================================================

func _process(delta: float) -> void:

	if is_paused or _scene_transitioning:
		return

	# Timer hanya aktif saat pertarungan berlangsung.
	if round_active and not match_over:

		_check_boss_phase2()

		time_left = maxf(0.0, time_left - delta)

		_update_timer_label()

		if time_left <= 0.0:
			_on_timeout()

	# Efek camera shake.
	if shake > 0.0:

		shake = maxf(0.0, shake - delta * 2.5)

		camera.offset = Vector2(
			randf_range(-1.0, 1.0),
			randf_range(-1.0, 1.0)
		) * shake * 22.0

	else:

		camera.offset = Vector2.ZERO


# =========================================================
# BOSS PHASE 2
# =========================================================

func _check_boss_phase2() -> void:

	if _boss_phase2 or enemy_id != "alaric_voss":
		return

	if fighter_2.health <= 0 or fighter_2.max_health <= 0:
		return

	if float(fighter_2.health) / float(fighter_2.max_health) > 0.5:
		return

	var ai = fighter_2.get_node_or_null("AIController")

	if ai == null:
		return

	ai.set("phase2", true)

	_boss_phase2 = true

	print("ALARIC VOSS - PHASE 2 AKTIF")


# =========================================================
# TIMER DAN INPUT
# =========================================================

func _update_timer_label() -> void:

	timer_label.text = str(
		ceili(maxf(time_left, 0.0))
	)


func _input(event: InputEvent) -> void:

	if _scene_transitioning:
		return

	if event.is_action_pressed("pause"):

		if round_active and not match_over:

			get_viewport().set_input_as_handled()

			_toggle_pause()

		return

	if match_over and gameover_menu.visible:

		if (
			event is InputEventKey
			and event.pressed
			and not event.echo
		):

			if event.keycode == KEY_R:

				get_viewport().set_input_as_handled()

				_on_restart()

			elif event.keycode == KEY_M:

				get_viewport().set_input_as_handled()

				_on_quit_to_menu()


# =========================================================
# COUNTDOWN IMAGE
# =========================================================

func _setup_countdown_image() -> void:

	var existing = get_node_or_null(
		"CanvasLayer/CountdownImage"
	)

	if existing is TextureRect:

		countdown_image = existing

	else:

		countdown_image = TextureRect.new()

		countdown_image.name = "CountdownImage"

		$CanvasLayer.add_child(countdown_image)

	countdown_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE

	countdown_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	countdown_image.mouse_filter = Control.MOUSE_FILTER_IGNORE

	countdown_image.z_index = 10

	countdown_image.set_anchors_preset(
		Control.PRESET_CENTER
	)

	_hide_countdown()


func _show_countdown_image(
	image_path: String,
	fallback_text: String,
	image_size: Vector2
) -> void:

	_hide_countdown()

	if ResourceLoader.exists(image_path):

		var texture := load(image_path) as Texture2D

		if texture != null:

			countdown_image.texture = texture

			var viewport_size := get_viewport_rect().size

			var fit_scale := minf(
				1.0,
				minf(
					viewport_size.x * 0.9 / image_size.x,
					viewport_size.y * 0.9 / image_size.y
				)
			)

			_center_popup(
				countdown_image,
				image_size * fit_scale
			)

			countdown_image.show()

			return

	countdown_label.text = fallback_text

	countdown_label.show()


func _hide_countdown() -> void:

	if is_instance_valid(countdown_image):
		countdown_image.hide()

	if is_instance_valid(countdown_label):
		countdown_label.hide()


# =========================================================
# HENTIKAN KONTROL FIGHTER
# =========================================================

func _freeze_fighters() -> void:

	# Nonaktifkan seluruh proses AI.
	_set_ai_active(false)

	for fighter in [fighter_1, fighter_2]:

		# Karakter tidak boleh bergerak atau menyerang.
		fighter.can_fight = false

		# Hentikan gerakan horizontal.
		fighter.velocity.x = 0.0

		# Gravitasi dan collision tetap aktif.
		fighter.set_physics_process(true)

		# Hentikan serangan.
		fighter.is_attacking = false
		fighter.attack_active = false

		fighter.hitbox.set_deferred("monitoring", false)

		# Reset stun dan knockback.
		fighter.hitstun_timer = 0.0
		fighter.blockstun_timer = 0.0
		fighter.knockback_timer = 0.0

		fighter.is_hurt = false

		# Bersihkan seluruh input.
		for action in fighter.input_state:

			fighter.input_state[action] = false

		# Karakter kalah menggunakan animasi dead.
		if fighter.is_dead:

			fighter.sprite.speed_scale = 1.0

			fighter._play_safe("dead")

		else:

			# Kembalikan posisi berdiri.
			fighter._set_crouch(false)

			fighter._play_safe("idle")

			# Karakter tetap hidup dengan idle perlahan.
			fighter.sprite.speed_scale = winner_idle_speed

			fighter.sprite.play("idle")


# =========================================================
# ANIMASI SELAMA COUNTDOWN
# =========================================================

func _freeze_animation() -> void:

	for fighter in [fighter_1, fighter_2]:

		# Kontrol karakter tetap terkunci.
		fighter.can_fight = false

		# Tidak boleh berjalan.
		fighter.velocity.x = 0.0

		# Fisika tetap aktif agar karakter berpijak di lantai.
		fighter.set_physics_process(true)

		if fighter.sprite:

			fighter._play_safe("idle")

			# Animasi idle berjalan dengan kecepatan 50%.
			fighter.sprite.speed_scale = countdown_idle_speed

			fighter.sprite.play("idle")


# =========================================================
# KEMBALIKAN ANIMASI NORMAL
# =========================================================

func _resume_animation() -> void:

	for fighter in [fighter_1, fighter_2]:

		fighter.velocity.x = 0.0

		fighter.set_physics_process(true)

		if fighter.sprite:

			# Kecepatan animasi kembali 100%.
			fighter.sprite.speed_scale = 1.0

			fighter.sprite.play("idle")


# =========================================================
# COUNTDOWN ROUND
# =========================================================

func _start_countdown() -> void:

	if _scene_transitioning or match_over:
		return

	# =============================================
	# PERSIAPAN RONDE
	# =============================================

	round_active = false

	time_left = ROUND_TIME

	_update_timer_label()

	# Nonaktifkan kontrol Player dan NPC.
	_freeze_fighters()

	# Hadapkan kedua karakter.
	_face_fighters()

	# Aktifkan idle perlahan selama persiapan.
	_freeze_animation()

	# Reset kamera.
	shake = 0.0
	camera.offset = Vector2.ZERO

	countdown_label.add_theme_font_size_override(
		"font_size", 120
	)

	countdown_label.add_theme_color_override(
		"font_color", Color.YELLOW
	)

	print("COUNTDOWN DIMULAI")
	print("KONTROL PLAYER DAN NPC NONAKTIF")
	print("ANIMASI IDLE: ", countdown_idle_speed * 100.0, "%")

	# =============================================
	# ROUND 1 / ROUND 2 / FINAL ROUND
	# =============================================

	if p1_wins == 1 and p2_wins == 1:

		_show_countdown_image(
			IMG_FINAL_ROUND,
			"FINAL ROUND",
			ROUND_IMAGE_SIZE
		)

		Audio.play_sfx("final_round", -2.0)

	elif p1_wins + p2_wins == 0:

		_show_countdown_image(
			IMG_ROUND_1,
			"ROUND 1",
			ROUND_IMAGE_SIZE
		)

		Audio.play_sfx("round_1", -2.0)

	else:

		_show_countdown_image(
			IMG_ROUND_2,
			"ROUND 2",
			ROUND_IMAGE_SIZE
		)

		Audio.play_sfx("round_2", -2.0)

	await get_tree().create_timer(
		ROUND_DURATION, false
	).timeout

	if _scene_transitioning:
		return

	# =============================================
	# READY
	# =============================================

	_show_countdown_image(
		IMG_READY,
		"READY",
		READY_IMAGE_SIZE
	)

	Audio.play_sfx("ready", -2.0)

	await get_tree().create_timer(
		READY_DURATION, false
	).timeout

	if _scene_transitioning:
		return

	# =============================================
	# FIGHT
	# =============================================

	_show_countdown_image(
		IMG_FIGHT,
		"FIGHT!",
		FIGHT_IMAGE_SIZE
	)

	Audio.play_sfx("fight", -1.0)
	Audio.play_sfx("bell", -2.0)

	# Kontrol masih terkunci selama gambar FIGHT tampil.
	await get_tree().create_timer(
		FIGHT_DURATION, false
	).timeout

	if _scene_transitioning:
		return

	# =============================================
	# COUNTDOWN SELESAI
	# =============================================

	_hide_countdown()

	# Bersihkan input sebelum pertarungan.
	for fighter in [fighter_1, fighter_2]:

		fighter.velocity.x = 0.0

		for action in fighter.input_state:

			fighter.input_state[action] = false

	# Pastikan kedua karakter saling berhadapan.
	_face_fighters()

	# Kecepatan animasi kembali normal.
	_resume_animation()

	# Aktifkan kontrol kedua karakter.
	fighter_1.start_fighting()
	fighter_2.start_fighting()

	# Aktifkan timer ronde.
	round_active = true

	# NPC baru boleh bergerak.
	_set_ai_active(true)

	print("FIGHT DIMULAI")
	print("PLAYER DAN NPC AKTIF")
	print("ANIMASI NORMAL: 100%")


# =========================================================
# KARAKTER KO
# =========================================================

func _on_fighter_died(fighter) -> void:

	if match_over or not round_active:
		return

	round_active = false
	ko_active = true

	# Batalkan hit stop sebelumnya.
	_hit_stop_version += 1

	# Hentikan kontrol kedua karakter.
	_freeze_fighters()

	# Hentikan camera shake.
	shake = 0.0
	camera.offset = Vector2.ZERO

	_show_countdown_image(
		IMG_KO,
		"K.O.!",
		KO_IMAGE_SIZE
	)

	Audio.play_sfx("ko")

	Engine.time_scale = 0.25

	await get_tree().create_timer(
		1.4, true, false, true
	).timeout

	Engine.time_scale = 1.0

	ko_active = false

	if _scene_transitioning:
		return

	_hide_countdown()

	_resolve_round(
		fighter == fighter_2,
		"K.O.!"
	)


# =========================================================
# WAKTU HABIS
# =========================================================

func _on_timeout() -> void:

	if match_over or not round_active:
		return

	round_active = false

	_hit_stop_version += 1

	Engine.time_scale = 1.0

	_freeze_fighters()

	shake = 0.0
	camera.offset = Vector2.ZERO

	# Bandingkan persentase HP kedua karakter.
	var hp_p1 := (
		float(fighter_1.health)
		/ maxf(1.0, float(fighter_1.max_health))
	)

	var hp_p2 := (
		float(fighter_2.health)
		/ maxf(1.0, float(fighter_2.max_health))
	)

	# Jika HP sama, ulangi ronde.
	if is_equal_approx(hp_p1, hp_p2):

		_hide_countdown()

		countdown_label.text = "SERI! RONDE DIULANG"

		countdown_label.show()

		await get_tree().create_timer(
			2.0, false
		).timeout

		if _scene_transitioning:
			return

		_hide_countdown()

		_start_next_round()

	else:

		_resolve_round(
			hp_p1 > hp_p2,
			"WAKTU HABIS!"
		)


# =========================================================
# HASIL RONDE
# =========================================================

func _resolve_round(
	p1_won: bool,
	reason: String
) -> void:

	round_active = false

	_freeze_fighters()

	if p1_won:

		p1_wins += 1

		_light_up_box(
			p1_wins,
			[p1_win_1, p1_win_2]
		)

		_show_countdown_image(
			IMG_WIN,
			reason + "\nKAMU MENANG!",
			WIN_IMAGE_SIZE
		)

	else:

		p2_wins += 1

		_light_up_box(
			p2_wins,
			[p2_win_1, p2_win_2]
		)

		_show_countdown_image(
			IMG_LOSE,
			reason + "\nMUSUH MENANG!",
			LOSE_IMAGE_SIZE
		)

	Audio.play_sfx("round_win", -4.0)
	if p1_won:
		Audio.play_sfx("round_won", -3.0)

	await get_tree().create_timer(
		2.5, false
	).timeout

	if _scene_transitioning:
		return

	_hide_countdown()

	if p1_wins >= WINS_REQUIRED:

		_show_game_over(true)

	elif p2_wins >= WINS_REQUIRED:

		_show_game_over(false)

	else:

		_start_next_round()


# =========================================================
# RESET RONDE BERIKUTNYA
# =========================================================

func _start_next_round() -> void:

	if _scene_transitioning or match_over:
		return

	round_active = false

	# Hentikan kontrol kedua karakter.
	_freeze_fighters()

	# Reset status petarung.
	fighter_1.reset_for_next_round()
	fighter_2.reset_for_next_round()

	# Kembalikan posisi awal.
	fighter_1.global_position = player_spawn
	fighter_2.global_position = enemy_spawn

	# Reset velocity.
	fighter_1.velocity = Vector2.ZERO
	fighter_2.velocity = Vector2.ZERO

	# Hadapkan kedua karakter.
	_face_fighters()

	# Reset AI.
	_setup_ai()

	_set_ai_active(false)

	# Atur animasi kembali menjadi idle perlahan.
	_freeze_animation()

	# Reset kamera.
	shake = 0.0
	camera.offset = Vector2.ZERO

	# Mulai persiapan ronde berikutnya.
	_start_countdown()


# =========================================================
# HELPER POPUP
# =========================================================

func _center_popup(
	control: Control,
	popup_size: Vector2,
	offset: Vector2 = Vector2.ZERO
) -> void:

	control.set_anchors_preset(
		Control.PRESET_CENTER
	)

	control.offset_left = (
		-popup_size.x / 2.0 + offset.x
	)

	control.offset_right = (
		popup_size.x / 2.0 + offset.x
	)

	control.offset_top = (
		-popup_size.y / 2.0 + offset.y
	)

	control.offset_bottom = (
		popup_size.y / 2.0 + offset.y
	)


# =========================================================
# GAME OVER
# =========================================================

# =========================================================
# POPUP KEMENANGAN FREE BATTLE SESUAI VIDEO
# =========================================================

func _setup_victory_popup() -> void:
	victory_popup = TextureRect.new()
	victory_popup.name = "VictoryPopup"
	victory_popup.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	victory_popup.stretch_mode = TextureRect.STRETCH_SCALE
	victory_popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	victory_popup.z_index = 20
	gameover_menu.add_child(victory_popup)

	victory_rematch = Button.new()
	victory_rematch.name = "VictoryRematch"
	victory_popup.add_child(victory_rematch)
	_setup_transparent_button(victory_rematch, "MAIN LAGI (R)")
	victory_rematch.pressed.connect(_on_restart)

	victory_menu = Button.new()
	victory_menu.name = "VictoryMenu"
	victory_popup.add_child(victory_menu)
	_setup_transparent_button(victory_menu, "MENU UTAMA (M)")
	victory_menu.pressed.connect(_on_quit_to_menu)

	victory_rematch.focus_neighbor_bottom = victory_rematch.get_path_to(victory_menu)
	victory_menu.focus_neighbor_top = victory_menu.get_path_to(victory_rematch)
	get_viewport().size_changed.connect(_resize_victory_popup)
	gameover_menu.resized.connect(_resize_victory_popup)
	victory_popup.hide()


func _setup_transparent_button(button: Button, hint: String) -> void:
	button.text = ""
	button.tooltip_text = hint
	button.flat = true
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.focus_mode = Control.FOCUS_ALL
	var empty_style := StyleBoxEmpty.new()
	for style in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(style, empty_style)


func _position_victory_button(button: Button, area: Rect2) -> void:
	button.anchor_left = area.position.x
	button.anchor_top = area.position.y
	button.anchor_right = area.end.x
	button.anchor_bottom = area.end.y
	button.offset_left = 0.0
	button.offset_top = 0.0
	button.offset_right = 0.0
	button.offset_bottom = 0.0


func _resize_victory_popup() -> void:
	if not is_instance_valid(victory_popup) or victory_popup.texture == null:
		return
	var available_size: Vector2 = gameover_menu.size
	if available_size.x <= 0.0 or available_size.y <= 0.0:
		available_size = get_viewport_rect().size
	var texture_size: Vector2 = victory_popup.texture.get_size()
	var popup_scale := minf(
		available_size.x * 0.78 / texture_size.x,
		available_size.y * 0.85 / texture_size.y
	)
	_center_popup(victory_popup, texture_size * popup_scale)


func _show_themed_victory() -> bool:
	var popup_path: String = FREE_WIN_POPUPS.get(current_video_path, "")
	if popup_path.is_empty():
		return false
	if not ResourceLoader.exists(popup_path):
		push_warning("Popup kemenangan tidak ditemukan: " + popup_path)
		return false
	var texture := load(popup_path) as Texture2D
	if texture == null:
		return false
	if not is_instance_valid(victory_popup):
		_setup_victory_popup()
	victory_popup.texture = texture
	var button_areas: Array = FREE_POPUP_BUTTONS[current_video_path]
	_position_victory_button(victory_rematch, button_areas[0])
	_position_victory_button(victory_menu, button_areas[1])
	$OverlayLayer/GameOverMenu/Center.hide()
	gameover_menu.show()
	_resize_victory_popup()
	victory_popup.show()
	victory_rematch.grab_focus()
	print("POPUP KEMENANGAN AKTIF: ", popup_path)
	return true


func _play_win_vocal(winner_id: String) -> void:
	# Vokal kemenangan: announcer menyebut nama karakter pemenang.
	await get_tree().create_timer(1.1, true, false, true).timeout
	if _scene_transitioning:
		return
	var path := "res://assets/audio/character_win/win_%s.ogg" % winner_id
	if ResourceLoader.exists(path):
		Audio.play_sfx(path, -2.0)


func _show_game_over(p1_won: bool) -> void:

	match_over = true
	round_active = false

	_freeze_fighters()

	_hide_countdown()

	Engine.time_scale = 1.0

	ko_label.hide()

	# Panel lama dipakai jika kalah atau aset popup tidak tersedia.
	if is_instance_valid(victory_popup):
		victory_popup.hide()
	$OverlayLayer/GameOverMenu/Center.show()

	if p1_won:

		Audio.play_sfx("you_win", -1.0)

		_play_win_vocal(GameState.p1_character)

		if _show_themed_victory():
			return

		winner_label.text = "KAMU MENANG!"

		winner_label.add_theme_color_override(
			"font_color", Color.GREEN
		)

	else:

		Audio.play_sfx("you_lose", -1.0)

		_play_win_vocal(GameState.p2_character)

		winner_label.text = "MUSUH MENANG!"

		winner_label.add_theme_color_override(
			"font_color", Color.RED
		)

	btn_rematch.text = "MAIN LAGI (R)"
	btn_go_menu.text = "MENU UTAMA (M)"

	gameover_menu.show()

	btn_rematch.grab_focus()


# =========================================================
# EFEK PUKULAN
# =========================================================

func _on_fighter_got_hit(_amount: int, fighter) -> void:

	if not round_active:
		return

	_spawn_hit_particles(
		fighter.global_position + Vector2(0, -110),
		false
	)

	shake = minf(1.0, shake + 0.45)

	_hit_stop()


func _on_fighter_blocked(fighter) -> void:

	if not round_active:
		return

	_spawn_hit_particles(
		fighter.global_position + Vector2(0, -110),
		true
	)

	shake = minf(1.0, shake + 0.2)


# =========================================================
# HIT STOP
# =========================================================

func _hit_stop() -> void:

	_hit_stop_version += 1

	var version := _hit_stop_version

	Engine.time_scale = 0.05

	await get_tree().create_timer(
		0.05, true, false, true
	).timeout

	if (
		version == _hit_stop_version
		and not match_over
		and not ko_active
		and not _scene_transitioning
	):

		Engine.time_scale = 1.0


# =========================================================
# PARTICLE EFFECT
# =========================================================

func _spawn_hit_particles(
	pos: Vector2,
	blocked: bool
) -> void:

	var particle := CPUParticles2D.new()

	particle.amount = 14
	particle.lifetime = 0.45
	particle.one_shot = true
	particle.explosiveness = 1.0

	particle.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE

	particle.emission_sphere_radius = 12.0

	particle.direction = Vector2(0, -1)
	particle.spread = 65.0

	particle.initial_velocity_min = 250.0
	particle.initial_velocity_max = 550.0

	particle.gravity = Vector2(0, 900)

	particle.scale_amount_min = 3.0
	particle.scale_amount_max = 6.0

	particle.color = (
		Color(0.55, 0.8, 1.0)
		if blocked
		else Color(1.0, 0.85, 0.3)
	)

	particle.z_index = 50

	particle.emitting = false

	particle.process_mode = Node.PROCESS_MODE_PAUSABLE

	add_child(particle)

	particle.global_position = pos

	particle.finished.connect(particle.queue_free)

	particle.emitting = true


# =========================================================
# PAUSE MENU
# =========================================================

func _toggle_pause() -> void:

	if match_over or not round_active:
		return

	is_paused = not is_paused

	get_tree().paused = is_paused

	pause_menu.visible = is_paused
	if is_paused:
		btn_resume.grab_focus()

	video_background.paused = is_paused

	Audio.play_sfx("ui_click", -6.0)


# =========================================================
# PERSIAPAN PINDAH SCENE
# =========================================================

func _prepare_scene_change() -> void:

	_scene_transitioning = true

	round_active = false
	is_paused = false

	_hit_stop_version += 1

	get_tree().paused = false

	Engine.time_scale = 1.0

	_freeze_fighters()

	_hide_countdown()

	gameover_menu.hide()
	pause_menu.hide()

	GameSession.player_id = GameState.p1_character
	GameSession.opponent_id = enemy_id


# =========================================================
# RESTART / REMATCH
# =========================================================

func _on_restart() -> void:

	if _scene_transitioning:
		return

	Audio.play_sfx("ui_click", -6.0)

	_prepare_scene_change()

	var error := get_tree().reload_current_scene()

	if error != OK:

		push_error(
			"Gagal reload Arena Free Battle: " + str(error)
		)

		SceneManager.change_scene(MENU_SCENE)


# =========================================================
# KEMBALI KE MENU UTAMA
# =========================================================

func _on_quit_to_menu() -> void:

	if _scene_transitioning:
		return

	if not ResourceLoader.exists(MENU_SCENE):

		push_error(
			"Menu utama tidak ditemukan: " + MENU_SCENE
		)

		return

	Audio.play_sfx("ui_click", -6.0)

	_prepare_scene_change()

	SceneManager.change_scene(MENU_SCENE)


# =========================================================
# KELUAR SCENE
# =========================================================

func _exit_tree() -> void:

	Engine.time_scale = 1.0
