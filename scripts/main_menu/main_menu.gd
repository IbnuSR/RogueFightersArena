extends Control

const CHARACTER_SELECT := "res://ui/character_select/character_select.tscn"
const CHAPTER_MAP := "res://scenes/main_menu/pilih_chapter/pilih_chapter.tscn"
const SETTINGS := "res://ui/settings/settings.tscn"
const CHARACTER_GALLERY := "res://scenes/main_menu/character/character_gallery.tscn"

@onready var story_btn: TextureButton = $Button/storymode
@onready var free_btn: TextureButton = $Button/freebattle
@onready var char_btn: TextureButton = $Button/character
@onready var settings_btn: TextureButton = $Button/settings
@onready var exit_btn: TextureButton = $Button/exit
@onready var menu_box: VBoxContainer = $Button

func _ready() -> void:
	Audio.play_music("bgm_menu")
	exit_btn.visible = not OS.has_feature("web")
	
	story_btn.pressed.connect(_on_story_pressed)
	free_btn.pressed.connect(_on_freebattle_pressed)
	char_btn.pressed.connect(_on_character_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	exit_btn.pressed.connect(_on_exit_pressed)

	for btn in [story_btn, free_btn, char_btn, settings_btn, exit_btn]:
		UIButtonEffects.apply(btn)

	get_viewport().size_changed.connect(_apply_menu_layout)
	_apply_menu_layout.call_deferred()


# Tombol menu diposisikan mengikuti frame video (mode contain):
# tengah kolom tombol sedikit di kiri huruf E pada kata ARENA (x 26.5% frame),
# mulai tepat di bawah teks ARENA (y 37% frame).
func _apply_menu_layout() -> void:
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var design := Vector2(1280.0, 720.0)
	var s := minf(vp.x / design.x, vp.y / design.y)
	var frame_size := design * s
	var frame_pos := (vp - frame_size) * 0.5
	var box_size := Vector2(frame_size.x * 0.234, frame_size.y * 0.57)
	menu_box.set_anchors_preset(Control.PRESET_TOP_LEFT)
	menu_box.size = box_size
	menu_box.position = Vector2(
		frame_pos.x + frame_size.x * 0.265 - box_size.x * 0.5,
		frame_pos.y + frame_size.y * 0.37
	)


func _on_story_pressed() -> void:
	Audio.play_sfx("ui_click", -4.0)
	if has_node("/root/GameSession"):
		GameSession.reset()
		GameSession.mode = GameSession.Mode.STORY
	_go(CHAPTER_MAP)

func _on_freebattle_pressed() -> void:
	Audio.play_sfx("ui_click", -4.0)
	if has_node("/root/GameSession"):
		GameSession.reset()
		GameSession.mode = GameSession.Mode.FREE_FIGHT
	_go(CHARACTER_SELECT)

func _on_character_pressed() -> void:
	Audio.play_sfx("ui_click", -4.0)
	get_tree().change_scene_to_file(CHARACTER_GALLERY)

func _on_settings_pressed() -> void:
	Audio.play_sfx("ui_click", -4.0)
	_go(SETTINGS)

func _on_exit_pressed() -> void:
	Audio.play_sfx("ui_click", -4.0)
	if has_node("/root/SceneManager"):
		SceneManager.quit_game()
	else:
		get_tree().quit()

func _go(path: String) -> void:
	if ResourceLoader.exists(path):
		if has_node("/root/SceneManager"):
			SceneManager.change_scene(path)
		else:
			get_tree().change_scene_to_file(path)
	else:
		print("Scene belum ada: ", path)
