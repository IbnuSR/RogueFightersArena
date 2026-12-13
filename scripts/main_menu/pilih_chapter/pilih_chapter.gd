
extends Control

@onready var card_dermaga: TextureButton = $Chapter1
@onready var card_neon: TextureButton = $Chapter2
@onready var card_dojo: TextureButton = $Chapter3
@onready var card_menara: TextureButton = $Chapter4
@onready var button_kembali: TextureButton = $Kembali


# ==================================
# ASET CARD CHAPTER
# ==================================

const CHAPTER_NORMAL = [
	preload("res://assets/chapter/buka/chapter1.png"),
	preload("res://assets/chapter/buka/chapter2.png"),
	preload("res://assets/chapter/buka/chapter3.png"),
	preload("res://assets/chapter/buka/chapter4.png")
]

const CHAPTER_LOCKED = [
	null,
	preload("res://assets/chapter/kunci/chapter2.png"),
	preload("res://assets/chapter/kunci/chapter3.png"),
	preload("res://assets/chapter/kunci/chapter4.png")
]


# ==================================
# LOKASI SCENE MAIN MENU
# ==================================

@export_file("*.tscn") var main_menu_scene: String = "res://scenes/main_menu/menu.tscn"


# ==================================
# LOKASI SCENE SETIAP CHAPTER
# ==================================

const CHAPTER_SCENES: Dictionary = {

	"ch1": "res://scenes/main_menu/pilih_chapter/chapter1/chapter1.tscn",

	"ch2": "res://scenes/main_menu/pilih_chapter/chapter2/chapter2.tscn",

	"ch3": "res://scenes/main_menu/pilih_chapter/chapter3/chapter3.tscn",

	"ch4": "res://scenes/main_menu/pilih_chapter/chapter4/chapter4.tscn"
}


# ==================================
# NAMA SETIAP CHAPTER
# ==================================

const CHAPTER_NAMES: Dictionary = {
	"ch1": "Dermaga",
	"ch2": "Lorong Neon",
	"ch3": "Dojo Bayangan",
	"ch4": "Menara Vogs"
}


# ==================================
# VARIABEL
# ==================================

var sedang_diklik: bool = false

var chapter_cards: Array[TextureButton] = []


# ==================================
# READY
# ==================================

func _ready() -> void:

	# HENTIKAN MUSIK MAIN MENU

	Audio.stop_music()

	GameSession.mode = GameSession.Mode.STORY

	print("MODE SAAT PILIH CHAPTER: ", GameSession.mode)


	# ==================================
	# DAFTAR CARD CHAPTER
	# ==================================

	chapter_cards = [
		card_dermaga,
		card_neon,
		card_dojo,
		card_menara
	]

	_apply_responsive()
	get_viewport().size_changed.connect(_on_viewport_resized)


	# ==================================
	# ATUR TITIK TENGAH CARD
	# ==================================

	for card in chapter_cards:

		card.pivot_offset = card.size / 2.0

	button_kembali.pivot_offset = (
		button_kembali.size / 2.0
	)


	# ==================================
	# HUBUNGKAN TOMBOL CHAPTER
	# ==================================

	card_dermaga.pressed.connect(
		animasi_card.bind(card_dermaga, "ch1")
	)

	card_neon.pressed.connect(
		animasi_card.bind(card_neon, "ch2")
	)

	card_dojo.pressed.connect(
		animasi_card.bind(card_dojo, "ch3")
	)

	card_menara.pressed.connect(
		animasi_card.bind(card_menara, "ch4")
	)


	# ==================================
	# EFEK INTERAKSI TOMBOL
	# ==================================

	for card in chapter_cards:

		UIButtonEffects.apply(card)

	UIButtonEffects.apply(button_kembali)


	# ==================================
	# TOMBOL KEMBALI
	# ==================================

	button_kembali.pressed.connect(
		animasi_kembali
	)


	# ==================================
	# ANIMASI FLOATING
	# ==================================

	animasi_floating(card_dermaga, 0.0)

	animasi_floating(card_neon, 0.3)

	animasi_floating(card_dojo, 0.6)

	animasi_floating(card_menara, 0.9)


	# ==================================
	# UPDATE STATUS CHAPTER
	# ==================================

	update_chapter_cards()

	await get_tree().process_frame

	update_chapter_cards()


# ==================================
# UPDATE STATUS CHAPTER
# ==================================

func update_chapter_cards() -> void:

	for i in range(chapter_cards.size()):

		var chapter_number := i + 1

		var terbuka: bool = (
			ProgressManager.is_chapter_unlocked(
				chapter_number
			)
		)

		_set_chapter_card_state(
			chapter_cards[i],
			i,
			terbuka
		)

		print(
			"CHAPTER ",
			chapter_number,
			" | TERBUKA: ",
			terbuka
		)


# ==================================
# MENGATUR GAMBAR DAN STATUS CARD
# ==================================

func _set_chapter_card_state(
	card: TextureButton,
	index: int,
	terbuka: bool
) -> void:

	var texture: Texture2D = (
		CHAPTER_NORMAL[index]
		if terbuka
		else CHAPTER_LOCKED[index]
	)

	if texture != null:

		card.texture_normal = texture

		card.texture_hover = texture

		card.texture_pressed = texture

		card.texture_disabled = texture

	card.self_modulate = Color.WHITE

	card.disabled = (
		not terbuka
		or sedang_diklik
	)


# Responsif: geser card chapter dan tombol kembali ke tengah layar.
var _base_positions: Dictionary = {}
var _float_tweens: Dictionary = {}


func _apply_responsive() -> void:
	var vp := get_viewport_rect().size
	var shift := Vector2((vp.x - 1280.0) * 0.5, (vp.y - 720.0) * 0.5)
	for card in chapter_cards:
		if not _base_positions.has(card):
			_base_positions[card] = card.position
		card.position = _base_positions[card] + shift
	if not _base_positions.has(button_kembali):
		_base_positions[button_kembali] = button_kembali.position
	button_kembali.position = _base_positions[button_kembali] + shift
	for i in range(chapter_cards.size()):
		var card := chapter_cards[i]
		if _float_tweens.has(card) and _float_tweens[card] != null:
			_float_tweens[card].kill()
			animasi_floating(card, i * 0.3)


func _on_viewport_resized() -> void:
	_apply_responsive()

# ==================================
# ANIMASI FLOATING CARD
# ==================================

func animasi_floating(
	card: TextureButton,
	delay: float
) -> void:

	var posisi_awal := card.position

	var tween := create_tween()
	_float_tweens[card] = tween

	tween.set_loops()

	tween.set_trans(Tween.TRANS_SINE)

	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_interval(delay)

	tween.tween_property(
		card,
		"position",
		posisi_awal + Vector2(0, -8),
		1.2
	)

	tween.tween_property(
		card,
		"position",
		posisi_awal,
		1.2
	)


# ==================================
# ANIMASI CARD SAAT DITEKAN
# ==================================

func animasi_card(
	card: TextureButton,
	chapter_id: String
) -> void:

	if sedang_diklik:
		return


	# ==================================
	# VALIDASI CHAPTER ID
	# ==================================

	if not CHAPTER_SCENES.has(chapter_id):

		push_warning(
			"Chapter tidak ditemukan: "
			+ chapter_id
		)

		return


	# ==================================
	# CEK STATUS UNLOCK
	# ==================================

	var chapter_number := (
		ProgressManager.get_chapter_number(
			chapter_id
		)
	)

	if not ProgressManager.is_chapter_unlocked(
		chapter_number
	):

		print(
			"Chapter masih terkunci: ",
			chapter_id
		)

		return


	# ==================================
	# AMBIL SCENE SESUAI CHAPTER
	# ==================================

	var target_scene: String = (
		CHAPTER_SCENES[chapter_id]
	)


	# ==================================
	# CEK APAKAH SCENE SUDAH TERSEDIA
	# ==================================

	if not ResourceLoader.exists(target_scene):

		push_warning(
			"Scene chapter belum tersedia: "
			+ target_scene
		)

		return


	# ==================================
	# NONAKTIFKAN SEMUA TOMBOL
	# ==================================

	sedang_diklik = true

	update_card_input(false)

	button_kembali.disabled = true


	# ==================================
	# ANIMASI CARD DIPILIH
	# ==================================

	var tween := create_tween()

	tween.set_trans(Tween.TRANS_BACK)

	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(
		card,
		"scale",
		Vector2(1.12, 1.12),
		0.15
	)

	tween.tween_property(
		card,
		"scale",
		Vector2(1.0, 1.0),
		0.20
	)

	await tween.finished


	# ==================================
	# SIMPAN DATA CHAPTER
	# ==================================

	GameSession.reset()

	GameSession.mode = GameSession.Mode.STORY

	GameSession.chapter_id = chapter_id

	GameSession.arena_id = chapter_id

	GameSession.stage_index = 0


	# ==================================
	# DEBUG
	# ==================================

	print("===================================")

	print(
		"CHAPTER DIPILIH: ",
		CHAPTER_NAMES[chapter_id]
	)

	print(
		"CHAPTER ID: ",
		GameSession.chapter_id
	)

	print(
		"ARENA ID: ",
		GameSession.arena_id
	)

	print(
		"TARGET SCENE: ",
		target_scene
	)

	print("===================================")


	# ==================================
	# PINDAH KE SCENE CHAPTER
	# ==================================

	transisi_ke_chapter(target_scene)


# ==================================
# AKTIF / NONAKTIF CARD
# ==================================

func update_card_input(
	aktif: bool
) -> void:

	for i in range(chapter_cards.size()):

		var terbuka: bool = (
			ProgressManager.is_chapter_unlocked(
				i + 1
			)
		)

		chapter_cards[i].disabled = (
			not aktif
			or not terbuka
		)


# ==================================
# ANIMASI TOMBOL KEMBALI
# ==================================

func animasi_kembali() -> void:

	if sedang_diklik:
		return

	sedang_diklik = true

	button_kembali.disabled = true

	update_card_input(false)


	# ==================================
	# ANIMASI TOMBOL
	# ==================================

	var tween := create_tween()

	tween.set_trans(Tween.TRANS_BACK)

	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(
		button_kembali,
		"scale",
		Vector2(1.10, 1.10),
		0.15
	)

	tween.tween_property(
		button_kembali,
		"scale",
		Vector2(1.0, 1.0),
		0.15
	)

	await tween.finished


	# ==================================
	# KEMBALI KE MAIN MENU
	# ==================================

	transisi_ke_menu(main_menu_scene)


# ==================================
# TRANSISI KE MAIN MENU
# ==================================

func transisi_ke_menu(
	target_scene: String
) -> void:

	SceneManager.change_scene(target_scene)


# ==================================
# TRANSISI KE CHAPTER
# ==================================

func transisi_ke_chapter(
	target_scene: String
) -> void:

	SceneManager.change_scene(target_scene)
