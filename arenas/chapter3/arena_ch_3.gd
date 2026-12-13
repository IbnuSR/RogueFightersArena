extends Node2D

# =========================================================
# CHAPTER 3 (STAGE 1-4)
# =========================================================
const CHAPTER_ID := "ch3"
const CHAPTER_NUMBER := 3
const TOTAL_STAGES := 4
const ROUND_TIME := 60.0
const WINS_REQUIRED := 2
const CHAPTER_DATA := "res://data/chapters/%s.tres" % CHAPTER_ID
const STAGE_SELECT_SCENE := "res://scenes/main_menu/pilih_chapter/chapter3/chapter3.tscn"
const NEXT_CHAPTER_ID := "ch4"
const NEXT_STAGE_SELECT_SCENE := "res://scenes/main_menu/pilih_chapter/chapter4/chapter4.tscn"
const BACKGROUND_PATH := "res://assets/backgrounds/chapter3/stage%d.jpg"
const VIDEO_PATH := "res://assets/backgrounds/chapter3/stage%d.ogv"
const PORTRAIT_PATH := "res://assets/image/HUD/karakter_HUD/%s.png"

const IMG_ROUND_1 := "res://assets/image/round/round1.png"
const IMG_ROUND_2 := "res://assets/image/round/round2.png"
const IMG_FINAL_ROUND := "res://assets/image/round/final_round.png"
const IMG_READY := "res://assets/image/round/ready.png"
const IMG_FIGHT := "res://assets/image/round/fight.png"
const IMG_KO := "res://assets/image/round/KO.png"
const IMG_WIN := "res://assets/image/round/kamu_menang.png"
const IMG_LOSE := "res://assets/image/round/musuh_menang.png"
const IMG_UNLOCK := "res://assets/image/round/karakter_terbuka.png"
const IMG_STAGE_COMPLETE := "res://assets/image/round/chapter3/stage%d.png"

const ROUND_IMAGE_SIZE := Vector2(650, 200)
const READY_IMAGE_SIZE := Vector2(600, 180)
const FIGHT_IMAGE_SIZE := Vector2(700, 220)
const KO_IMAGE_SIZE := Vector2(750, 400)
const WIN_IMAGE_SIZE := Vector2(850, 300)
const LOSE_IMAGE_SIZE := Vector2(850, 300)
const ROUND_DURATION := 1.1
const READY_DURATION := 0.8
const FIGHT_DURATION := 0.8

const UNLOCK_POPUP_SIZE := Vector2(900, 492)
const UNLOCK_PORTRAIT_POSITION := Vector2(115, 145)
const UNLOCK_PORTRAIT_SIZE := Vector2(185, 220)
const UNLOCK_NAME_POSITION := Vector2(355, 320)
const UNLOCK_NAME_SIZE := Vector2(425, 60)
const UNLOCK_BUTTON_POSITION := Vector2(320, 395)
const UNLOCK_BUTTON_SIZE := Vector2(260, 65)

# Sesuaikan area klik dengan gambar Chapter 3 jika diperlukan.
const STAGE_POPUP_SIZE := Vector2(900, 510)
const STAGE_POPUP_OFFSET := Vector2.ZERO
const STAGE_OVERLAY_COLOR := Color(0, 0, 0, 0.75)
const STAGE_RESTART_AREA := Rect2(0.25, 0.55, 0.50, 0.15)
const STAGE_SELECT_AREA := Rect2(0.25, 0.715, 0.50, 0.15)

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

var stage_index: int = 0
var stage_number: int = 1
var enemy_id: String = ""
var chapter_data: Resource
var p1_wins: int = 0
var p2_wins: int = 0
var time_left: float = ROUND_TIME
var round_active: bool = false
var match_over: bool = false
var is_paused: bool = false
var ko_active: bool = false
var chapter_complete: bool = false
var shake: float = 0.0
var _scene_transitioning: bool = false
var _hit_stop_version: int = 0
var _enemy_max_hp: int = 0
var countdown_image: TextureRect
var _unlock_layer: CanvasLayer
var _unlock_popup: Control
var _unlock_portrait: TextureRect
var _unlock_name: Label
var _unlock_button: Button
var _unlock_popup_active: bool = false
var _stage_layer: CanvasLayer
var _stage_popup: Control
var _stage_template: TextureRect
var _stage_restart_button: Button
var _stage_select_button: Button
var _stage_next_button: Button
var _last_p1_won: bool = false
var _stage_next_chapter_button: Button
var _stage_popup_active: bool = false

# =========================================================
# DATA MUSUH: 3 STAGE BIASA + 1 BOSS DARI CH3.TRES
# =========================================================
func _enter_tree() -> void:
	GameSession.mode = GameSession.Mode.STORY
	GameSession.chapter_id = CHAPTER_ID
	GameSession.arena_id = CHAPTER_ID
	stage_index = clampi(GameSession.stage_index, 0, TOTAL_STAGES - 1)
	stage_number = stage_index + 1
	GameSession.stage_index = stage_index
	if not ResourceLoader.exists(CHAPTER_DATA):
		push_error("Data Chapter 3 tidak ditemukan: " + CHAPTER_DATA)
		return
	chapter_data = load(CHAPTER_DATA)
	if chapter_data == null:
		push_error("Gagal memuat ch3.tres")
		return
	var stages = chapter_data.get("stages")
	var boss_id = chapter_data.get("boss_id")
	if not (stages is Array or stages is PackedStringArray) or stages.size() != 3:
		push_error("ch3.tres harus berisi 3 musuh biasa pada stages dan 1 boss_id.")
		return
	if stage_number == TOTAL_STAGES:
		enemy_id = str(boss_id) if boss_id != null else ""
	else:
		enemy_id = str(stages[stage_index])
	if enemy_id.is_empty() or not ResourceLoader.exists("res://data/characters/%s.tres" % enemy_id):
		push_error("Data musuh Chapter 3 tidak valid: " + enemy_id)
		enemy_id = ""
		return
	if GameSession.player_id != "":
		GameState.p1_character = GameSession.player_id
	GameState.p2_character = enemy_id
	GameSession.opponent_id = enemy_id
	$Fighter.character_id = GameState.p1_character
	$Fighter2.character_id = enemy_id

func _ready() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	fighter_1.process_mode = Node.PROCESS_MODE_PAUSABLE
	fighter_2.process_mode = Node.PROCESS_MODE_PAUSABLE
	if enemy_id.is_empty():
		_freeze_fighters()
		push_error("Arena Chapter 3 dibatalkan karena data musuh tidak valid.")
		SceneManager.call_deferred("change_scene", STAGE_SELECT_SCENE)
		return
	fighter_1.set_character(GameState.p1_character)
	fighter_2.set_character(enemy_id)
	fighter_1.health = fighter_1.max_health
	fighter_2.health = fighter_2.max_health
	for fighter in [fighter_1, fighter_2]:
		fighter._update_facing()
		fighter.sprite.flip_h = (fighter.facing == -1)
	_setup_fighter_signals()
	_setup_bar(fighter_1, p1_bar)
	_setup_bar(fighter_2, p2_bar)
	_update_portraits()
	_update_fighter_names()
	_reset_win_boxes()
	_setup_ai()
	_apply_stage_scaling()
	_setup_menu_buttons()
	_setup_countdown_image()
	_setup_mobile_controls()
	_set_background()
	_update_timer_label()
	pause_menu.hide()
	gameover_menu.hide()
	ko_label.hide()
	Audio.play_chapter_music(CHAPTER_ID)
	print("========== ARENA CHAPTER 3 ==========")
	print("SCENE AKTIF: ", scene_file_path)
	print("CHAPTER: ", GameSession.chapter_id)
	print("STAGE: ", stage_number)
	print("PLAYER: ", GameState.p1_character)
	print("MUSUH: ", enemy_id)
	print("=====================================")
	_start_countdown()

# =========================================================
# BACKGROUND CHAPTER 3
# =========================================================
func _set_background() -> void:
	video_background.stop()
	video_background.hide()
	background.show()
	var image_path := BACKGROUND_PATH % stage_number
	var video_path := VIDEO_PATH % stage_number
	# Prioritaskan video bila tersedia.
	if ResourceLoader.exists(video_path):
		var stream := load(video_path) as VideoStream
		if stream != null:
			video_background.stream = stream
			video_background.loop = true
			video_background.show()
			video_background.play()
			background.hide()
			return
	if ResourceLoader.exists(image_path):
		background.texture = load(image_path)
		return
	# Jangan menampilkan background Chapter 1 yang terbawa dari copy scene.
	background.texture = null
	var fallback = chapter_data.get("arena_bg") if chapter_data != null else null
	if fallback is Texture2D:
		background.texture = fallback
	elif fallback is String and not fallback.is_empty() and ResourceLoader.exists(fallback):
		background.texture = load(fallback) as Texture2D
	if background.texture == null:
		push_warning("Background Chapter 3 tidak ditemukan: " + image_path)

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
	var ai = fighter_2.get_node_or_null("AIController")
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
	# Cadangan untuk boss Chapter 3 bila trait tidak ditentukan.
	if stage_number == TOTAL_STAGES and pattern == "":
		pattern = "counter"
	ai.set("boss_pattern", pattern)
	ai.set("phase2", false)

func _apply_stage_scaling() -> void:
	_enemy_max_hp = int(fighter_2.max_health)
	if stage_number != TOTAL_STAGES:
		_enemy_max_hp = roundi(_enemy_max_hp * (1.0 + 0.1 * stage_index))
	_restore_enemy_hp()

func _restore_enemy_hp() -> void:
	fighter_2.max_health = _enemy_max_hp
	fighter_2.health = _enemy_max_hp
	fighter_2.health_changed.emit(_enemy_max_hp, _enemy_max_hp)

func _setup_mobile_controls() -> void:
	var path := "res://ui/touch_controls/touch_controls.tscn"
	if (OS.has_feature("mobile") or OS.has_feature("editor")) and ResourceLoader.exists(path):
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
		time_left = maxf(0.0, time_left - delta)
		_update_timer_label()
		if time_left <= 0.0:
			_on_timeout()
	if shake > 0.0:
		shake = maxf(0.0, shake - delta * 2.5)
		camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake * 22.0
	else:
		camera.offset = Vector2.ZERO

func _update_timer_label() -> void:
	timer_label.text = str(ceili(maxf(time_left, 0.0)))

func _input(event: InputEvent) -> void:
	if _scene_transitioning:
		return
	if _unlock_popup_active:
		if event is InputEventKey and event.pressed and event.keycode in [KEY_R, KEY_M]:
			get_viewport().set_input_as_handled()
		return
	if _stage_popup_active:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode in [KEY_N, KEY_ENTER, KEY_KP_ENTER]:
				get_viewport().set_input_as_handled()
				_on_stage_next()
			elif event.keycode == KEY_R:
				get_viewport().set_input_as_handled()
				_on_stage_restart()
			elif event.keycode == KEY_M:
				get_viewport().set_input_as_handled()
				_on_stage_select()
		return
	if event.is_action_pressed("pause"):
		if round_active and not match_over:
			get_viewport().set_input_as_handled()
			_toggle_pause()
		return
	if match_over and gameover_menu.visible:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_N and _last_p1_won:
				get_viewport().set_input_as_handled()
				_on_stage_next()
			elif event.keycode == KEY_R:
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
	# Bandingkan HP tersisa seperti pada arena_ch1.gd.
	var hp_p1: int = fighter_1.health
	var hp_p2: int = fighter_2.health
	if hp_p1 == hp_p2:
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
		_complete_stage()
	elif p2_wins >= WINS_REQUIRED:
		_show_game_over(false)
	else:
		_start_next_round()

func _start_next_round() -> void:
	fighter_1.reset_for_next_round()
	fighter_2.reset_for_next_round()
	# Perbarui arah hadap setelah kedua posisi spawn dikembalikan.
	for fighter in [fighter_1, fighter_2]:
		fighter._update_facing()
		fighter.sprite.flip_h = (fighter.facing == -1)
	_restore_enemy_hp()
	_setup_ai()
	_start_countdown()

# =========================================================
# SIMPAN PROGRESS CHAPTER 3 DAN UNLOCK KARAKTER
# =========================================================
func _complete_stage() -> void:
	if match_over:
		return
	match_over = true
	round_active = false
	_freeze_fighters()
	Engine.time_scale = 1.0
	_hide_countdown()
	gameover_menu.hide()
	chapter_complete = stage_number == TOTAL_STAGES
	var was_unlocked: bool = ProgressManager.is_char_unlocked(enemy_id)
	ProgressManager.complete_stage(CHAPTER_NUMBER, stage_number)
	ProgressManager.unlock_char(enemy_id)
	var newly_unlocked: bool = not was_unlocked and ProgressManager.is_char_unlocked(enemy_id)
	print("CHAPTER 3 - STAGE SELESAI: ", stage_number)
	print("KARAKTER: ", enemy_id)
	print("UNLOCK BARU: ", newly_unlocked)
	if newly_unlocked and _show_unlock_popup(enemy_id):
		return
	_show_game_over(true)

# =========================================================
# HELPER POPUP
# =========================================================
func _make_transparent_button(parent: Control, button_name: String, callback: Callable) -> Button:
	var button := Button.new()
	button.name = button_name
	button.text = ""
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for style_name in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	parent.add_child(button)
	button.pressed.connect(callback)
	return button

func _make_popup_overlay(parent: Control, overlay_color: Color) -> void:
	var overlay := ColorRect.new()
	overlay.color = overlay_color
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _center_popup(control: Control, popup_size: Vector2, offset: Vector2 = Vector2.ZERO) -> void:
	control.set_anchors_preset(Control.PRESET_CENTER)
	control.offset_left = -popup_size.x / 2.0 + offset.x
	control.offset_right = popup_size.x / 2.0 + offset.x
	control.offset_top = -popup_size.y / 2.0 + offset.y
	control.offset_bottom = popup_size.y / 2.0 + offset.y

# =========================================================
# POPUP KARAKTER TERBUKA
# =========================================================
func _setup_unlock_popup() -> void:
	if is_instance_valid(_unlock_popup):
		return
	_unlock_layer = CanvasLayer.new()
	_unlock_layer.name = "CharacterUnlockLayer"
	_unlock_layer.layer = 100
	add_child(_unlock_layer)
	_unlock_popup = Control.new()
	_unlock_popup.name = "CharacterUnlockPopup"
	_unlock_popup.process_mode = Node.PROCESS_MODE_ALWAYS
	_unlock_layer.add_child(_unlock_popup)
	_unlock_popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_make_popup_overlay(_unlock_popup, Color(0, 0, 0, 0.75))
	var viewport_size := get_viewport_rect().size
	var popup_scale := minf(1.0, minf(viewport_size.x * 0.9 / UNLOCK_POPUP_SIZE.x, viewport_size.y * 0.9 / UNLOCK_POPUP_SIZE.y))
	var panel := Control.new()
	_unlock_popup.add_child(panel)
	_center_popup(panel, UNLOCK_POPUP_SIZE * popup_scale)
	var template := TextureRect.new()
	template.texture = load(IMG_UNLOCK)
	template.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	template.stretch_mode = TextureRect.STRETCH_SCALE
	template.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(template)
	template.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_unlock_portrait = TextureRect.new()
	_unlock_portrait.name = "UnlockedCharacterPortrait"
	_unlock_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_unlock_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_unlock_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(_unlock_portrait)
	_unlock_portrait.position = UNLOCK_PORTRAIT_POSITION * popup_scale
	_unlock_portrait.size = UNLOCK_PORTRAIT_SIZE * popup_scale
	_unlock_portrait.z_index = 2
	_unlock_name = Label.new()
	_unlock_name.name = "UnlockedCharacterName"
	panel.add_child(_unlock_name)
	_unlock_name.position = UNLOCK_NAME_POSITION * popup_scale
	_unlock_name.size = UNLOCK_NAME_SIZE * popup_scale
	_unlock_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_unlock_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_unlock_name.clip_text = true
	_unlock_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_unlock_name.add_theme_font_size_override("font_size", maxi(12, roundi(30 * popup_scale)))
	_unlock_name.add_theme_color_override("font_color", Color("#FFD84A"))
	_unlock_name.add_theme_color_override("font_outline_color", Color.BLACK)
	_unlock_name.add_theme_constant_override("outline_size", 6)
	_unlock_name.z_index = 3
	_unlock_button = _make_transparent_button(panel, "UnlockOKButton", _on_unlock_popup_ok)
	_unlock_button.position = UNLOCK_BUTTON_POSITION * popup_scale
	_unlock_button.size = UNLOCK_BUTTON_SIZE * popup_scale
	_unlock_button.z_index = 5
	_unlock_popup.hide()

func _show_unlock_popup(character_id: String) -> bool:
	if not ResourceLoader.exists(IMG_UNLOCK):
		push_warning("Gambar popup unlock tidak ditemukan")
		return false
	_setup_unlock_popup()
	gameover_menu.hide()
	_hide_countdown()
	var portrait_path := PORTRAIT_PATH % character_id
	_unlock_portrait.texture = load(portrait_path) if ResourceLoader.exists(portrait_path) else null
	_unlock_name.text = _get_character_name(character_id)
	_unlock_popup_active = true
	_unlock_popup.show()
	_unlock_button.grab_focus()
	return true

func _on_unlock_popup_ok() -> void:
	if not _unlock_popup_active:
		return
	Audio.play_sfx("ui_click", -6.0)
	_unlock_popup_active = false
	_unlock_popup.hide()
	_show_game_over(true)

# =========================================================
# POPUP STAGE SELESAI - CHAPTER 3
# =========================================================
func _set_stage_button_area(button: Button, area: Rect2) -> void:
	button.anchor_left = area.position.x
	button.anchor_top = area.position.y
	button.anchor_right = area.end.x
	button.anchor_bottom = area.end.y
	button.offset_left = 0
	button.offset_top = 0
	button.offset_right = 0
	button.offset_bottom = 0

func _setup_stage_popup() -> void:
	if is_instance_valid(_stage_popup):
		return
	_stage_layer = CanvasLayer.new()
	_stage_layer.name = "StageCompleteLayer"
	_stage_layer.layer = 90
	add_child(_stage_layer)
	_stage_popup = Control.new()
	_stage_popup.name = "StageCompletePopup"
	_stage_popup.process_mode = Node.PROCESS_MODE_ALWAYS
	_stage_layer.add_child(_stage_popup)
	_stage_popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_make_popup_overlay(_stage_popup, STAGE_OVERLAY_COLOR)
	_stage_template = TextureRect.new()
	_stage_template.name = "StageTemplate"
	_stage_template.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_stage_template.stretch_mode = TextureRect.STRETCH_SCALE
	_stage_template.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_popup.add_child(_stage_template)
	_stage_restart_button = _make_transparent_button(_stage_template, "StageRestartButton", _on_stage_restart)
	_stage_select_button = _make_transparent_button(_stage_template, "StageSelectButton", _on_stage_select)
	_stage_next_button = _make_next_stage_button()
	_stage_popup.add_child(_stage_next_button)
	# Tombol khusus: hanya muncul di stage terakhir untuk lanjut ke chapter berikutnya.
	_stage_next_chapter_button = _make_transparent_button(_stage_template, "StageNextChapterButton", _on_stage_next_chapter)
	_stage_next_chapter_button.hide()
	_stage_popup.hide()

func _show_stage_popup() -> bool:
	var image_path := IMG_STAGE_COMPLETE % stage_number
	# Mendukung PNG maupun WebP (nama file stage1 sampai stage4).
	if not ResourceLoader.exists(image_path):
		image_path = image_path.get_basename() + ".webp"
	if not ResourceLoader.exists(image_path):
		push_warning("Gambar stage Chapter 3 tidak ditemukan: " + image_path)
		return false
	var texture := load(image_path) as Texture2D
	if texture == null:
		return false
	_setup_stage_popup()
	_stage_template.texture = texture
	var viewport_size := get_viewport_rect().size
	var texture_size := texture.get_size()
	var max_size := Vector2(minf(STAGE_POPUP_SIZE.x, viewport_size.x * 0.9), minf(STAGE_POPUP_SIZE.y, viewport_size.y * 0.9))
	var image_scale := minf(max_size.x / texture_size.x, max_size.y / texture_size.y)
	_center_popup(_stage_template, texture_size * image_scale, STAGE_POPUP_OFFSET)
	# Hitung area tombol berdasarkan posisi relative di gambar popup.
	# Gambar stage N (1448x1086): tombol "MAIN LAGI" di bagian atas,
	# tombol "PILIH STAGE" di bagian bawah.
	var restart_area := Rect2(0.25, 0.55, 0.50, 0.15)
	var select_area := Rect2(0.25, 0.715, 0.50, 0.15)
	_set_stage_button_area(_stage_restart_button, restart_area)
	_set_stage_button_area(_stage_select_button, select_area)
	# Stage terakhir: tampilkan tombol lanjut ke Chapter 4.
	if stage_number == TOTAL_STAGES:
		_stage_next_chapter_button.hide()  # digantikan tombol StageNextButton yang terlihat
		var next_chapter_area := Rect2(0.25, 0.85, 0.50, 0.11)
		_set_stage_button_area(_stage_next_chapter_button, next_chapter_area)
	else:
		_stage_next_chapter_button.hide()
	gameover_menu.hide()
	_stage_popup_active = true
	_stage_popup.show()
	_position_next_stage_button(texture_size * image_scale)
	_stage_next_button.grab_focus()
	print("POPUP CHAPTER 3: ", image_path)
	return true

func _show_game_over(p1_won: bool) -> void:
	_last_p1_won = p1_won
	match_over = true
	round_active = false
	_freeze_fighters()
	_hide_countdown()
	Engine.time_scale = 1.0
	ko_label.hide()
	gameover_menu.hide()
	if p1_won:
		Audio.play_sfx("you_win", -1.0)
		if _show_stage_popup():
			return
		winner_label.text = "STAGE %d SELESAI!" % stage_number
		winner_label.add_theme_color_override("font_color", Color.GREEN)
	else:
		Audio.play_sfx("you_lose", -1.0)
		winner_label.text = "MUSUH MENANG!"
		winner_label.add_theme_color_override("font_color", Color.RED)
	btn_go_menu.text = "PILIH STAGE"
	btn_rematch.text = "STAGE SELANJUTNYA (N)" if p1_won else "MAIN LAGI (R)"
	if btn_rematch.pressed.is_connected(_on_restart):
		btn_rematch.pressed.disconnect(_on_restart)
	if btn_rematch.pressed.is_connected(_on_stage_next):
		btn_rematch.pressed.disconnect(_on_stage_next)
	btn_rematch.pressed.connect(_on_stage_next if p1_won else _on_restart)
	gameover_menu.show()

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
# PAUSE, MAIN LAGI, KEMBALI KE CHAPTER 3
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
	_stage_popup_active = false
	_unlock_popup_active = false
	if is_instance_valid(_stage_popup):
		_stage_popup.hide()
	if is_instance_valid(_unlock_popup):
		_unlock_popup.hide()
	gameover_menu.hide()
	pause_menu.hide()
	GameSession.mode = GameSession.Mode.STORY
	GameSession.chapter_id = CHAPTER_ID
	GameSession.arena_id = CHAPTER_ID
	GameSession.stage_index = stage_index
	GameSession.opponent_id = enemy_id

func _make_next_stage_button() -> Button:
	var button := Button.new()
	button.name = "StageNextButton"
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 20)
	button.add_theme_color_override("font_color", Color(1.0, 0.95, 0.75))
	button.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.9))
	var normal_tex = load("res://assets/ui/settings/btn_difficulty_selected.png")
	var hover_tex = load("res://assets/ui/settings/btn_difficulty.png")
	if normal_tex != null:
		var normal := StyleBoxTexture.new()
		normal.texture = normal_tex
		normal.texture_margin_left = 24.0
		normal.texture_margin_right = 24.0
		normal.texture_margin_top = 24.0
		normal.texture_margin_bottom = 24.0
		normal.content_margin_left = 10.0
		normal.content_margin_right = 10.0
		normal.content_margin_top = 6.0
		normal.content_margin_bottom = 6.0
		button.add_theme_stylebox_override("normal", normal)
		button.add_theme_stylebox_override("pressed", normal)
		button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if hover_tex != null:
		var hover := StyleBoxTexture.new()
		hover.texture = hover_tex
		hover.texture_margin_left = 24.0
		hover.texture_margin_right = 24.0
		hover.texture_margin_top = 24.0
		hover.texture_margin_bottom = 24.0
		hover.content_margin_left = 10.0
		hover.content_margin_right = 10.0
		hover.content_margin_top = 6.0
		hover.content_margin_bottom = 6.0
		button.add_theme_stylebox_override("hover", hover)
	button.pressed.connect(_on_stage_next)
	return button


func _position_next_stage_button(image_size: Vector2) -> void:
	if _stage_next_button == null:
		return
	if stage_number < TOTAL_STAGES:
		_stage_next_button.text = "STAGE SELANJUTNYA (N)"
	elif NEXT_CHAPTER_ID != "":
		_stage_next_button.text = "CHAPTER SELANJUTNYA (N)"
	else:
		_stage_next_button.text = "KEMBALI KE PILIH CHAPTER (N)"
	_stage_next_button.set_anchors_preset(Control.PRESET_CENTER)
	_stage_next_button.offset_left = -200.0
	_stage_next_button.offset_right = 200.0
	_stage_next_button.offset_top = image_size.y / 2.0 + STAGE_POPUP_OFFSET.y + 12.0
	_stage_next_button.offset_bottom = _stage_next_button.offset_top + 56.0


func _on_stage_next() -> void:
	if _scene_transitioning or _unlock_popup_active:
		return
	Audio.play_sfx("ui_click", -6.0)
	_prepare_scene_change()
	if stage_number < TOTAL_STAGES:
		# Lanjut ke stage berikutnya di chapter yang sama.
		GameSession.stage_index = stage_index + 1
		SceneManager.change_scene(get_tree().current_scene.scene_file_path)
	elif NEXT_CHAPTER_ID != "":
		# Stage terakhir selesai: masuk chapter berikutnya dari stage 1.
		GameSession.chapter_id = NEXT_CHAPTER_ID
		GameSession.arena_id = NEXT_CHAPTER_ID
		GameSession.stage_index = 0
		SceneManager.change_scene(NEXT_STAGE_SELECT_SCENE)
	else:
		# Chapter terakhir selesai: kembali ke pilih chapter.
		GameSession.stage_index = 0
		SceneManager.change_scene(NEXT_STAGE_SELECT_SCENE)


func _on_stage_restart() -> void:
	_on_restart()

func _on_restart() -> void:
	if _scene_transitioning or _unlock_popup_active:
		return
	Audio.play_sfx("ui_click", -6.0)
	_prepare_scene_change()
	var error := get_tree().reload_current_scene()
	if error != OK:
		push_error("Gagal reload Arena Chapter 3: " + str(error))
		SceneManager.change_scene(STAGE_SELECT_SCENE)

func _on_stage_select() -> void:
	if _scene_transitioning or _unlock_popup_active:
		return
	if not ResourceLoader.exists(STAGE_SELECT_SCENE):
		push_error("Scene pilih stage Chapter 3 tidak ditemukan: " + STAGE_SELECT_SCENE)
		return
	Audio.play_sfx("ui_click", -6.0)
	_prepare_scene_change()
	SceneManager.change_scene(STAGE_SELECT_SCENE)


func _on_stage_next_chapter() -> void:
	# Panggilan lanjut dari stage terakhir chapter 3: menuju scene pilih
	# stage chapter 4 dengan stage_index 0 agar langsung masuk stage 1.
	if _scene_transitioning or _unlock_popup_active:
		return
	var next_scene := "res://scenes/main_menu/pilih_chapter/chapter4/chapter4.tscn"
	if not ResourceLoader.exists(next_scene):
		push_error("Scene pilih stage Chapter 4 tidak ditemukan: " + next_scene)
		return
	Audio.play_sfx("ui_click", -6.0)
	_prepare_scene_change()
	# Sengaja set stage_index 0 agar chapter 4 dimulai dari stage 1.
	GameSession.chapter_id = "ch4"
	GameSession.arena_id = "ch4"
	GameSession.stage_index = 0
	SceneManager.change_scene(next_scene)

func _on_quit_to_menu() -> void:
	_on_stage_select()

func _exit_tree() -> void:
	Engine.time_scale = 1.0
