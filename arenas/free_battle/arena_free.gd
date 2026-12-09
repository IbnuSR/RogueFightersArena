extends Node2D

# =========================================================
# FREE BATTLE (PLAYER VS AI)
# =========================================================
const MENU_SCENE := "res://scenes/main_menu/menu.tscn"
@export_file("*.jpg", "*.png", "*.webp") var free_background_path: String = ""
@export_file("*.ogv") var free_video_path: String = ""
@export var music_chapter_id: String = "ch1"
var player_spawn: Vector2
var enemy_spawn: Vector2
const ROUND_TIME := 60.0
const WINS_REQUIRED := 2
const PORTRAIT_PATH := "res://assets/image/HUD/karakter_HUD/%s.png"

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
func _enter_tree() -> void:
	# Character Select sudah menyimpan kedua pilihan sebelum pindah scene.
	if GameSession.player_id != "":
		GameState.p1_character = GameSession.player_id
	if GameSession.opponent_id != "":
		GameState.p2_character = GameSession.opponent_id
	enemy_id = GameState.p2_character
	$Fighter.character_id = GameState.p1_character
	$Fighter2.character_id = enemy_id

func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	fighter_1.process_mode = Node.PROCESS_MODE_PAUSABLE
	fighter_2.process_mode = Node.PROCESS_MODE_PAUSABLE
	fighter_1.set_character(GameState.p1_character)
	fighter_2.set_character(enemy_id)
	fighter_1.health = fighter_1.max_health
	fighter_2.health = fighter_2.max_health
	for fighter in [fighter_1, fighter_2]:
		fighter._update_facing()
		fighter.sprite.flip_h = (fighter.facing == -1)
	player_spawn = fighter_1.global_position
	enemy_spawn = fighter_2.global_position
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
	print("=====================================")
	_start_countdown()

# =========================================================
func _set_background() -> void:
	# Jika path kosong, pilih secara acak dari 4 chapter background.
	var bg_paths := [
		"res://assets/backgrounds/terrace.png",
		"res://assets/backgrounds/lorong_neon.png",
		"res://assets/backgrounds/main_menu.png",
		"res://assets/backgrounds/menara_voss.png",
	]
	var bg_video_paths := [
		"res://assets/backgrounds/chapter1/stage1.ogv",
		"res://assets/backgrounds/chapter2/stage1.ogv",
		"res://assets/backgrounds/chapter3/stage1.ogv",
		"res://assets/backgrounds/chapter4/stage1.ogv",
	]

	var chosen_idx := randi_range(0, 3)

	video_background.stop()
	video_background.paused = false

	# Pilih background secara acak dari chapter 1-4.
	var selected_bg: String := bg_paths[chosen_idx]
	var selected_video: String := bg_video_paths[chosen_idx]

	if ResourceLoader.exists(selected_bg):
		background.texture = load(selected_bg) as Texture2D
	else:
		push_warning("Background Free Battle tidak ditemukan: " + selected_bg)

	if ResourceLoader.exists(selected_video):
		video_background.stream = load(selected_video) as VideoStream
	else:
		push_warning("Video Free Battle tidak ditemukan: " + selected_video)

	if video_background.stream != null:
		video_background.loop = true
		video_background.show()
		background.hide()
		video_background.play()
	else:
		video_background.hide()
		background.show()

# =========================================================
# FIGHTER, HUD, AI
# =========================================================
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

func _setup_bar(fighter, bar: ProgressBar) -> void:
	bar.max_value = fighter.max_health
	bar.value = fighter.health
	fighter.health_changed.connect(func(current: int, maximum: int) -> void:
		bar.max_value = maximum
		bar.value = current
	)

func _update_portraits() -> void:
	var path_p1 := PORTRAIT_PATH % GameState.p1_character
	var path_p2 := PORTRAIT_PATH % enemy_id
	p1_portrait.texture = load(path_p1) if ResourceLoader.exists(path_p1) else null
	p2_portrait.texture = load(path_p2) if ResourceLoader.exists(path_p2) else null
	p1_portrait.flip_h = false
	p2_portrait.flip_h = true

func _get_character_name(character_id: String) -> String:
	var path := "res://data/characters/%s.tres" % character_id
	if ResourceLoader.exists(path):
		var data = load(path)
		if data != null and data.get("display_name") != null:
			return str(data.get("display_name"))
	return character_id.replace("_", " ").capitalize()

func _update_fighter_names() -> void:
	p1_name.text = _get_character_name(GameState.p1_character).to_upper()
	p2_name.text = _get_character_name(enemy_id).to_upper()

func _setup_ai() -> void:
	# Versus mode: P2 adalah manusia (HumanController), bukan AI.
	if GameState.mode == GameState.MODE_VERSUS:
		var ai := fighter_2.get_node_or_null("AIController")
		if ai:
			ai.queue_free()
		var hc := fighter_2.get_node_or_null("HumanController")
		if not hc:
			hc = load("res://HumanController.gd").new()
			hc.name = "HumanController"
			hc.input_prefix = "p2"
			fighter_2.add_child(hc)
		return

	_boss_phase2 = false
	var ai := fighter_2.get_node_or_null("AIController")
	if ai == null:
		return
	GameState.apply_difficulty(ai)
	var pattern := ""
	var path := "res://data/characters/%s.tres" % enemy_id
	if ResourceLoader.exists(path):
		var data = load(path)
		if data != null:
			match str(data.get("trait_id")):
				"boss_charge": pattern = "charge"
				"boss_hitrun": pattern = "hitrun"
				"boss_counter": pattern = "counter"
				"boss_voss": pattern = "charge"
	if enemy_id == "alaric_voss" and pattern == "":
		pattern = "charge"
	ai.set("boss_pattern", pattern)
	ai.set("phase2", false)

func _setup_mobile_controls() -> void:
	var path := "res://ui/touch_controls/touch_controls.tscn"
	if OS.has_feature("mobile") and ResourceLoader.exists(path):
		var touch_scene = load(path)
		if touch_scene != null:
			var controls = touch_scene.instantiate()
			controls.process_mode = Node.PROCESS_MODE_PAUSABLE
			add_child(controls)

func _setup_menu_buttons() -> void:
	btn_resume.pressed.connect(_toggle_pause)
	btn_restart.pressed.connect(_on_restart)
	btn_menu.pressed.connect(_on_quit_to_menu)
	btn_rematch.pressed.connect(_on_restart)
	btn_go_menu.pressed.connect(_on_quit_to_menu)
	for button in [btn_resume, btn_restart, btn_menu, btn_rematch, btn_go_menu]:
		UIButtonEffects.apply(button)
	pause_menu.process_mode = Node.PROCESS_MODE_ALWAYS

func _reset_win_boxes() -> void:
	for box in [p1_win_1, p1_win_2, p2_win_1, p2_win_2]:
		box.color = Color(0.25, 0.25, 0.25, 1.0)

func _light_up_box(wins: int, boxes: Array) -> void:
	for i in range(mini(wins, boxes.size())):
		boxes[i].color = Color(1.0, 0.8, 0.0)

# =========================================================
# TIMER, CAMERA, INPUT
# =========================================================
func _process(delta: float) -> void:
	if is_paused or _scene_transitioning:
		return
	if round_active and not match_over:
		_check_boss_phase2()
		time_left = maxf(0.0, time_left - delta)
		_update_timer_label()
		if time_left <= 0.0:
			_on_timeout()
	if shake > 0.0:
		shake = maxf(0.0, shake - delta * 2.5)
		camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake * 22.0
	else:
		camera.offset = Vector2.ZERO

# Alaric Voss memasuki fase kedua saat HP tersisa 50% atau kurang.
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

func _update_timer_label() -> void:
	timer_label.text = str(ceili(maxf(time_left, 0.0)))

func _input(event: InputEvent) -> void:
	if _scene_transitioning:
		return
	if event.is_action_pressed("pause"):
		if round_active and not match_over:
			get_viewport().set_input_as_handled()
			_toggle_pause()
		return
	if match_over and gameover_menu.visible:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_R:
				get_viewport().set_input_as_handled()
				_on_restart()
			elif event.keycode == KEY_M:
				get_viewport().set_input_as_handled()
				_on_quit_to_menu()

# =========================================================
# COUNTDOWN DAN HASIL RONDE
# =========================================================
func _setup_countdown_image() -> void:
	var existing = get_node_or_null("CanvasLayer/CountdownImage")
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
	countdown_image.set_anchors_preset(Control.PRESET_CENTER)
	_hide_countdown()

func _show_countdown_image(image_path: String, fallback_text: String, image_size: Vector2) -> void:
	_hide_countdown()
	if ResourceLoader.exists(image_path):
		var texture := load(image_path) as Texture2D
		if texture != null:
			countdown_image.texture = texture
			var viewport_size := get_viewport_rect().size
			var fit_scale := minf(1.0, minf(viewport_size.x * 0.9 / image_size.x, viewport_size.y * 0.9 / image_size.y))
			_center_popup(countdown_image, image_size * fit_scale)
			countdown_image.show()
			return
	countdown_label.text = fallback_text
	countdown_label.show()

func _hide_countdown() -> void:
	if is_instance_valid(countdown_image):
		countdown_image.hide()
	if is_instance_valid(countdown_label):
		countdown_label.hide()

func _start_countdown() -> void:
	if _scene_transitioning:
		return
	round_active = false
	time_left = ROUND_TIME
	_update_timer_label()
	_freeze_fighters()
	countdown_label.add_theme_font_size_override("font_size", 120)
	countdown_label.add_theme_color_override("font_color", Color.YELLOW)
	if p1_wins == 1 and p2_wins == 1:
		_show_countdown_image(IMG_FINAL_ROUND, "FINAL ROUND", ROUND_IMAGE_SIZE)
		Audio.play_sfx("final_round", -2.0)
	elif p1_wins + p2_wins == 0:
		_show_countdown_image(IMG_ROUND_1, "ROUND 1", ROUND_IMAGE_SIZE)
		Audio.play_sfx("round_1", -2.0)
	else:
		_show_countdown_image(IMG_ROUND_2, "ROUND 2", ROUND_IMAGE_SIZE)
		Audio.play_sfx("round_2", -2.0)
	await get_tree().create_timer(ROUND_DURATION, false).timeout
	if _scene_transitioning:
		return
	_show_countdown_image(IMG_READY, "READY", READY_IMAGE_SIZE)
	Audio.play_sfx("ready", -2.0)
	await get_tree().create_timer(READY_DURATION, false).timeout
	if _scene_transitioning:
		return
	_show_countdown_image(IMG_FIGHT, "FIGHT!", FIGHT_IMAGE_SIZE)
	Audio.play_sfx("fight", -1.0)
	Audio.play_sfx("bell", -2.0)
	await get_tree().create_timer(FIGHT_DURATION, false).timeout
	if _scene_transitioning:
		return
	_hide_countdown()
	fighter_1.start_fighting()
	fighter_2.start_fighting()
	round_active = true

func _freeze_fighters() -> void:
	fighter_1.can_fight = false
	fighter_2.can_fight = false

func _on_fighter_died(fighter) -> void:
	if match_over or not round_active:
		return
	round_active = false
	ko_active = true
	_freeze_fighters()
	_show_countdown_image(IMG_KO, "K.O.!", KO_IMAGE_SIZE)
	Audio.play_sfx("ko")
	Engine.time_scale = 0.25
	await get_tree().create_timer(1.4, true, false, true).timeout
	Engine.time_scale = 1.0
	ko_active = false
	if _scene_transitioning:
		return
	_hide_countdown()
	_resolve_round(fighter == fighter_2, "K.O.!")

func _on_timeout() -> void:
	if match_over or not round_active:
		return
	round_active = false
	_freeze_fighters()
	# Bandingkan persentase HP agar adil untuk karakter dengan HP maksimum berbeda.
	var hp_p1 := float(fighter_1.health) / maxf(1.0, float(fighter_1.max_health))
	var hp_p2 := float(fighter_2.health) / maxf(1.0, float(fighter_2.max_health))
	if is_equal_approx(hp_p1, hp_p2):
		countdown_label.text = "SERI! RONDE DIULANG"
		countdown_label.show()
		await get_tree().create_timer(2.0, false).timeout
		if _scene_transitioning:
			return
		_hide_countdown()
		_start_next_round()
	else:
		_resolve_round(hp_p1 > hp_p2, "WAKTU HABIS!")

func _resolve_round(p1_won: bool, reason: String) -> void:
	round_active = false
	_freeze_fighters()
	if p1_won:
		p1_wins += 1
		_light_up_box(p1_wins, [p1_win_1, p1_win_2])
		_show_countdown_image(IMG_WIN, reason + "\nKAMU MENANG!", WIN_IMAGE_SIZE)
	else:
		p2_wins += 1
		_light_up_box(p2_wins, [p2_win_1, p2_win_2])
		_show_countdown_image(IMG_LOSE, reason + "\nMUSUH MENANG!", LOSE_IMAGE_SIZE)
	Audio.play_sfx("round_win", -4.0)
	await get_tree().create_timer(2.5, false).timeout
	if _scene_transitioning:
		return
	_hide_countdown()
	if p1_wins >= WINS_REQUIRED:
		_show_game_over(true)
	elif p2_wins >= WINS_REQUIRED:
		_show_game_over(false)
	else:
		_start_next_round()

func _start_next_round() -> void:
	fighter_1.reset_for_next_round()
	fighter_2.reset_for_next_round()
	fighter_1.global_position = player_spawn
	fighter_2.global_position = enemy_spawn
	fighter_1.velocity = Vector2.ZERO
	fighter_2.velocity = Vector2.ZERO
	# Perbarui arah hadap setelah kedua posisi spawn dikembalikan.
	for fighter in [fighter_1, fighter_2]:
		fighter._update_facing()
		fighter.sprite.flip_h = (fighter.facing == -1)
	_setup_ai()
	_start_countdown()

# =========================================================
# HELPER POPUP
# =========================================================
func _center_popup(control: Control, popup_size: Vector2, offset: Vector2 = Vector2.ZERO) -> void:
	control.set_anchors_preset(Control.PRESET_CENTER)
	control.offset_left = -popup_size.x / 2.0 + offset.x
	control.offset_right = popup_size.x / 2.0 + offset.x
	control.offset_top = -popup_size.y / 2.0 + offset.y
	control.offset_bottom = popup_size.y / 2.0 + offset.y

# =========================================================
# POPUP KARAKTER TERBUKA
# =========================================================
func _show_game_over(p1_won: bool) -> void:
	match_over = true
	round_active = false
	_freeze_fighters()
	_hide_countdown()
	Engine.time_scale = 1.0
	ko_label.hide()
	if p1_won:
		Audio.play_sfx("you_win", -1.0)
		winner_label.text = "KAMU MENANG!"
		winner_label.add_theme_color_override("font_color", Color.GREEN)
	else:
		Audio.play_sfx("you_lose", -1.0)
		winner_label.text = "MUSUH MENANG!"
		winner_label.add_theme_color_override("font_color", Color.RED)
	btn_rematch.text = "MAIN LAGI (R)"
	btn_go_menu.text = "MENU UTAMA (M)"
	gameover_menu.show()
	btn_rematch.grab_focus()

# =========================================================
# EFEK PUKULAN DAN HIT STOP
# =========================================================
func _on_fighter_got_hit(_amount: int, fighter) -> void:
	if not round_active:
		return
	_spawn_hit_particles(fighter.global_position + Vector2(0, -110), false)
	shake = minf(1.0, shake + 0.45)
	_hit_stop()

func _on_fighter_blocked(fighter) -> void:
	if not round_active:
		return
	_spawn_hit_particles(fighter.global_position + Vector2(0, -110), true)
	shake = minf(1.0, shake + 0.2)

func _hit_stop() -> void:
	_hit_stop_version += 1
	var version := _hit_stop_version
	Engine.time_scale = 0.05
	await get_tree().create_timer(0.05, true, false, true).timeout
	if version == _hit_stop_version and not match_over and not ko_active and not _scene_transitioning:
		Engine.time_scale = 1.0

func _spawn_hit_particles(pos: Vector2, blocked: bool) -> void:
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
	particle.color = Color(0.55, 0.8, 1.0) if blocked else Color(1.0, 0.85, 0.3)
	particle.z_index = 50
	particle.emitting = false
	particle.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(particle)
	particle.global_position = pos
	particle.finished.connect(particle.queue_free)
	particle.emitting = true

# =========================================================
func _toggle_pause() -> void:
	if match_over or not round_active:
		return
	is_paused = not is_paused
	get_tree().paused = is_paused
	pause_menu.visible = is_paused
	video_background.paused = is_paused
	Audio.play_sfx("ui_click", -6.0)

func _prepare_scene_change() -> void:
	_scene_transitioning = true
	round_active = false
	is_paused = false
	get_tree().paused = false
	Engine.time_scale = 1.0
	_freeze_fighters()
	_hide_countdown()
	gameover_menu.hide()
	pause_menu.hide()
	GameSession.player_id = GameState.p1_character
	GameSession.opponent_id = GameState.p2_character

func _on_restart() -> void:
	if _scene_transitioning:
		return
	Audio.play_sfx("ui_click", -6.0)
	_prepare_scene_change()
	var error := get_tree().reload_current_scene()
	if error != OK:
		push_error("Gagal reload Arena Free Battle: " + str(error))
		SceneManager.change_scene(MENU_SCENE)

func _on_quit_to_menu() -> void:
	if _scene_transitioning:
		return
	if not ResourceLoader.exists(MENU_SCENE):
		push_error("Menu utama tidak ditemukan: " + MENU_SCENE)
		return
	Audio.play_sfx("ui_click", -6.0)
	_prepare_scene_change()
	SceneManager.change_scene(MENU_SCENE)

func _exit_tree() -> void:
	Engine.time_scale = 1.0
