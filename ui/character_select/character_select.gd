
extends Control

## Pilih Karakter
## Potret, nama, gaya bertarung, bio, dan statistik.
## Data karakter berasal dari data/characters/*.tres.

const GOLD := Color(1.0, 0.84, 0.2)

const INFO_TEMPLATE := "res://assets/image/caracter/kartu.png"

const CHARACTER_CARD_SCENE := preload(
	"res://scenes/character_select/character_card.tscn"
)

const BUTTON_BACK := "res://assets/ui/buttons/tombol_kembali.png"
const BUTTON_CONTINUE := "res://assets/ui/buttons/tombol_lanjut_pilih_lawan.png"
const BUTTON_START := "res://assets/ui/buttons/tombol_mulai.png"
const BUTTON_FIGHT := "res://assets/ui/buttons/tombol_mulai_bertarung.png"


# =========================================================
# PENGATURAN STATISTIK
# =========================================================

const STAT_BAR_X := 147.0
const STAT_BAR_WIDTH := 176.0
const STAT_BAR_HEIGHT := 18.0

const STAT_HP_Y := 434.0
const STAT_DMG_Y := 467.0
const STAT_SPD_Y := 500.0

const STAT_BAR_COLOR := Color("#FFB20D")

const MAX_HP := 200.0
const MAX_DMG := 2.0
const MAX_SPD := 2.0

# TRUE = tampilkan angka persentase
# FALSE = hanya tampilkan bar kuning

const SHOW_STAT_PERCENTAGE := true


# =========================================================
# SEMUA KARAKTER
# =========================================================

const PROTAGONISTS: Array[String] = [
	"samurai", "shinobi", "arga", "marco",
	"dmitri", "lin", "nok", "sora",
	"tyrone", "han", "valeria", "anika",
]

const ENEMIES: Array[String] = [
	"buruh_bayaran", "penyelundup", "geng_jalanan",
	"akrobat", "murid_dojo", "pengawal_elit",
	"kapten_brak", "ular_neon", "guru_sunyi",
	"alaric_voss",
]

const ALL_CHARACTERS: Array[String] = [
	"samurai", "shinobi", "arga", "marco",
	"dmitri", "lin", "nok", "sora",
	"tyrone", "han", "valeria", "anika",

	"buruh_bayaran", "penyelundup", "geng_jalanan",
	"akrobat", "murid_dojo", "pengawal_elit",
	"kapten_brak", "ular_neon", "guru_sunyi",
	"alaric_voss",
]


# =========================================================
# VARIABLES
# =========================================================

var _step: int = 1
var _selected: String = ""

var _grid: GridContainer

var _info_portrait: TextureRect
var _info_name: Label
var _info_style: Label
var _info_bio: Label

var _stat_layer: Control

var _hp_bar: Panel
var _dmg_bar: Panel
var _spd_bar: Panel

var _hp_value: Label
var _dmg_value: Label
var _spd_value: Label

var _start_btn: TextureButton

var _cells: Dictionary = {}


# =========================================================
# READY
# =========================================================

func _ready() -> void:

	Audio.stop_music()

	print("========== CEK CHARACTER SELECT ==========")
	print("MODE GAME: ", GameSession.mode)
	print("MODE STORY: ", GameSession.Mode.STORY)

	var pm = get_node_or_null("/root/ProgressManager")

	if pm != null:
		print("PROGRESS MANAGER: DITEMUKAN")
		print("KARAKTER TERBUKA: ", pm.unlocked_chars)
	else:
		print("PROGRESS MANAGER: TIDAK DITEMUKAN!")

	print("==========================================")

	Audio.play_sfx("choose_your_character", -2.0)

	_build()


# =========================================================
# MEMBANGUN TAMPILAN UTAMA
# =========================================================

func _build() -> void:

	# =====================================================
	# VIDEO BACKGROUND
	# =====================================================

	var video_bg := VideoStreamPlayer.new()
	video_bg.set_script(load("res://scripts/ui/video_cover.gd"))
	video_bg.fit_mode = 1

	video_bg.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	video_bg.stream = load(
		"res://assets/backgrounds/video/bacground_pilih_karakter.ogv"
	)

	video_bg.expand = true
	video_bg.autoplay = false
	video_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	video_bg.z_index = -10

	add_child(video_bg)

	video_bg.finished.connect(video_bg.play)

	if video_bg.stream != null:
		video_bg.play()
	else:
		push_warning("Video background tidak ditemukan!")


	# =====================================================
	# OVERLAY GELAP
	# =====================================================

	var overlay := ColorRect.new()

	overlay.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	overlay.color = Color(0.02, 0.01, 0.04, 0.0)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.z_index = -5

	add_child(overlay)


	# =====================================================
	# MARGIN UTAMA
	# =====================================================

	var margin := MarginContainer.new()

	margin.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)

	add_child(margin)


	# =====================================================
	# LAYOUT KIRI DAN KANAN
	# =====================================================

	var main := HBoxContainer.new()

	main.add_theme_constant_override("separation", 24)

	margin.add_child(main)


	# =====================================================
	# BAGIAN KIRI
	# =====================================================

	var left := VBoxContainer.new()

	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL

	main.add_child(left)

	var top_space := Control.new()

	top_space.custom_minimum_size = Vector2(0, 85)

	left.add_child(top_space)


	# =====================================================
	# SCROLL DAFTAR KARAKTER
	# =====================================================

	var scroll := ScrollContainer.new()

	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL

	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO

	left.add_child(scroll)
	_scroll = scroll


	# =====================================================
	# GRID KARAKTER
	# =====================================================

	_grid = GridContainer.new()

	_grid.columns = _responsive_columns()
	get_viewport().size_changed.connect(_on_viewport_resized)

	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 10)

	_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_grid.size_flags_vertical = Control.SIZE_SHRINK_BEGIN

	scroll.add_child(_grid)


	# =====================================================
	# BAGIAN KANAN
	# =====================================================

	var right := VBoxContainer.new()

	right.custom_minimum_size = Vector2(440, 0)
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL

	right.add_theme_constant_override("separation", 8)

	main.add_child(right)


	# =====================================================
	# SCROLL INFORMASI
	# =====================================================

	var info_scroll := ScrollContainer.new()

	info_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	info_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	right.add_child(info_scroll)


	# =====================================================
	# KARTU INFORMASI
	# =====================================================

	var card_root := Control.new()

	card_root.custom_minimum_size = Vector2(380, 570)

	card_root.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	card_root.size_flags_vertical = Control.SIZE_SHRINK_BEGIN

	info_scroll.add_child(card_root)


	# =====================================================
	# BACKGROUND TEMPLATE
	# =====================================================

	var card_bg := TextureRect.new()

	card_bg.name = "CharacterDetailTemplate"

	if ResourceLoader.exists(INFO_TEMPLATE):
		card_bg.texture = load(INFO_TEMPLATE)
	else:
		push_error("Gambar detail_card.png tidak ditemukan!")

	card_bg.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	card_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card_bg.stretch_mode = TextureRect.STRETCH_SCALE

	card_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# LAYER BACKGROUND
	card_bg.z_index = 2

	card_root.add_child(card_bg)


	# =====================================================
	# NAMA KARAKTER
	# =====================================================

	_info_name = Label.new()

	_info_name.position = Vector2(25, 26)
	_info_name.size = Vector2(330, 55)

	_info_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	_info_name.autowrap_mode = TextServer.AUTOWRAP_OFF
	_info_name.clip_text = true

	_info_name.add_theme_font_size_override("font_size", 23)
	_info_name.add_theme_color_override("font_color", GOLD)

	_info_name.add_theme_color_override(
		"font_shadow_color",
		Color.BLACK
	)

	_info_name.add_theme_constant_override("shadow_offset_x", 2)
	_info_name.add_theme_constant_override("shadow_offset_y", 2)

	_info_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_info_name.z_index = 2

	card_root.add_child(_info_name)


	# =====================================================
	# GAYA BERTARUNG DAN NEGARA
	# =====================================================

	_info_style = Label.new()

	_info_style.position = Vector2(20, 88)
	_info_style.size = Vector2(340, 32)

	_info_style.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info_style.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	_info_style.autowrap_mode = TextServer.AUTOWRAP_OFF
	_info_style.clip_text = true

	_info_style.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS

	_info_style.add_theme_font_size_override("font_size", 10)

	_info_style.add_theme_color_override(
		"font_color",
		Color(0.95, 0.95, 0.95, 1.0)
	)

	_info_style.add_theme_color_override(
		"font_shadow_color",
		Color.BLACK
	)

	_info_style.add_theme_constant_override("shadow_offset_x", 1)
	_info_style.add_theme_constant_override("shadow_offset_y", 1)

	_info_style.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_info_style.z_index = 2

	card_root.add_child(_info_style)


	# =====================================================
	# POTRET KARAKTER
	# =====================================================

	_info_portrait = TextureRect.new()

	_info_portrait.position = Vector2(75, 125)
	_info_portrait.size = Vector2(230, 165)

	_info_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_info_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE

	_info_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_info_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_info_portrait.z_index = 2

	card_root.add_child(_info_portrait)


	# =====================================================
	# BIO KARAKTER
	# =====================================================

	_info_bio = Label.new()

	_info_bio.position = Vector2(35, 291)
	_info_bio.size = Vector2(310, 115)

	_info_bio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	_info_bio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info_bio.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	_info_bio.clip_text = true

	_info_bio.add_theme_font_size_override("font_size", 11)
	_info_bio.add_theme_constant_override("line_spacing", 2)
	_info_bio.add_theme_color_override("font_color", Color.WHITE)

	_info_bio.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_info_bio.z_index = 2

	card_root.add_child(_info_bio)


	# =====================================================
	# LAYER STATISTIK
	# =====================================================
	# Progress berada di depan PNG agar tidak tertutup.

	_stat_layer = Control.new()

	_stat_layer.name = "StatisticsLayer"

	_stat_layer.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	_stat_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_stat_layer.z_index = 0

	card_root.add_child(_stat_layer)


	# =====================================================
	# PROGRESS HP, DMG, SPD
	# =====================================================

	_hp_bar = _stat_bar(
		_stat_layer,
		STAT_HP_Y
	)

	_dmg_bar = _stat_bar(
		_stat_layer,
		STAT_DMG_Y
	)

	_spd_bar = _stat_bar(
		_stat_layer,
		STAT_SPD_Y
	)


	# =====================================================
	# LABEL PERSENTASE STATISTIK
	# =====================================================

	_hp_value = _stat_value(
		_stat_layer,
		STAT_HP_Y
	)

	_dmg_value = _stat_value(
		_stat_layer,
		STAT_DMG_Y
	)

	_spd_value = _stat_value(
		_stat_layer,
		STAT_SPD_Y
	)


	# =====================================================
	# TOMBOL AKSI
	# =====================================================

	var btn_row := HBoxContainer.new()

	btn_row.add_theme_constant_override("separation", 8)

	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER

	right.add_child(btn_row)


	# =====================================================
	# TOMBOL KEMBALI
	# =====================================================

	var back := _make_image_button(
		BUTTON_BACK,
		Vector2(155, 82)
	)

	back.pressed.connect(_on_back)

	btn_row.add_child(back)


	# =====================================================
	# TOMBOL UTAMA
	# =====================================================

	_start_btn = _make_image_button(
		BUTTON_START,
		Vector2(265, 82)
	)

	_start_btn.disabled = true

	_start_btn.pressed.connect(_on_start)

	btn_row.add_child(_start_btn)

	_rebuild_grid()


# =========================================================
# MEMBUAT IMAGE BUTTON
# =========================================================


# Kolom grid karakter mengikuti lebar layar HP.
func _responsive_columns() -> int:
	var vp := get_viewport_rect().size
	var available := vp.x - 440.0 - 48.0 - 24.0 - 24.0
	return clampi(int(available / 180.0), 3, 6)


func _on_viewport_resized() -> void:
	if _grid != null:
		_grid.columns = _responsive_columns()


func _make_image_button(
	path: String,
	minimum_size: Vector2
) -> TextureButton:

	var button := TextureButton.new()

	button.custom_minimum_size = minimum_size

	button.ignore_texture_size = true

	button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED

	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	button.texture_normal = load(path)

	button.tooltip_text = ""

	return button


# =========================================================
# MEMBUAT BAR STATISTIK
# =========================================================

func _stat_bar(
	parent: Control,
	y_position: float
) -> Panel:

	var fill := Panel.new()

	fill.position = Vector2(
		STAT_BAR_X,
		y_position
	)

	fill.size = Vector2(
		0,
		STAT_BAR_HEIGHT
	)

	fill.z_index = 0
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.visible = false

	var style := StyleBoxFlat.new()

	style.bg_color = STAT_BAR_COLOR
	style.set_corner_radius_all(5)
	style.set_content_margin_all(0)

	fill.add_theme_stylebox_override("panel", style)

	parent.add_child(fill)

	return fill

# =========================================================
# LABEL PERSENTASE STATISTIK
# =========================================================

func _stat_value(
	parent: Control,
	y_position: float
) -> Label:

	var value_label := Label.new()

	value_label.text = "0%"

	value_label.visible = false

	# POSISI LABEL DI TENGAH SLOT

	value_label.position = Vector2(
	STAT_BAR_X,
	y_position
	)

	value_label.size = Vector2(
		STAT_BAR_WIDTH,
		STAT_BAR_HEIGHT
	)

	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	value_label.add_theme_font_size_override(
		"font_size",
		10
	)

	value_label.add_theme_color_override(
		"font_color",
		Color.WHITE
	)

	# OUTLINE AGAR ANGKA TETAP TERBACA

	value_label.add_theme_color_override(
		"font_outline_color",
		Color.BLACK
	)

	value_label.add_theme_constant_override(
		"outline_size",
		3
	)

	value_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# LABEL DI DEPAN PROGRESS

	value_label.z_index = 1

	parent.add_child(value_label)

	return value_label


# =========================================================
# MENGATUR NILAI STATISTIK
# =========================================================

func _set_stat_value(
	bar: Panel,
	value_label: Label,
	value: float,
	max_value: float
) -> void:

	var percentage := 0.0

	if max_value > 0.0:

		percentage = clampf(
			value / max_value,
			0.0,
			1.0
		)


	# =====================================================
	# MENGATUR LEBAR PROGRESS
	# =====================================================

	bar.size = Vector2(
		STAT_BAR_WIDTH * percentage,
		STAT_BAR_HEIGHT
	)


	# =====================================================
	# MENAMPILKAN PROGRESS
	# =====================================================

	bar.visible = percentage > 0.0


	# =====================================================
	# MENGATUR ANGKA PERSENTASE
	# =====================================================

	var percentage_number := roundi(
		percentage * 100.0
	)

	value_label.text = "%d%%" % percentage_number

	value_label.visible = (
		SHOW_STAT_PERCENTAGE
		and percentage > 0.0
	)


# =========================================================
# MENGAMBIL DATA KARAKTER
# =========================================================

func _char_data(char_id: String):

	var path := "res://data/characters/%s.tres" % char_id

	if not ResourceLoader.exists(path):

		push_error("DATA KARAKTER TIDAK DITEMUKAN: " + path)

		return null

	var data = load(path)

	if data == null:

		push_error("GAGAL LOAD DATA: " + char_id)

	return data


# =========================================================
# MENYESUAIKAN UKURAN NAMA KARAKTER
# =========================================================

func _set_character_name(char_name: String) -> void:

	_info_name.text = char_name

	var font_size := 23

	if char_name.length() > 17:

		font_size = 17

	elif char_name.length() > 14:

		font_size = 19

	elif char_name.length() > 11:

		font_size = 21

	_info_name.add_theme_font_size_override(
		"font_size",
		font_size
	)


# =========================================================
# MEMBANGUN GRID KARAKTER
# =========================================================

func _rebuild_grid() -> void:

	for c in _grid.get_children():

		_grid.remove_child(c)

		c.queue_free()

	_cells.clear()

	_selected = ""

	_start_btn.disabled = true


	# =====================================================
	# RESET INFORMASI
	# =====================================================

	_info_portrait.texture = null

	_set_character_name("Pilih karakter")

	_info_style.text = ""

	_info_bio.text = "Pilih karakter untuk melihat informasinya."


	# =====================================================
	# RESET STATISTIK
	# =====================================================

	_set_stat_value(
		_hp_bar,
		_hp_value,
		0.0,
		MAX_HP
	)

	_set_stat_value(
		_dmg_bar,
		_dmg_value,
		0.0,
		MAX_DMG
	)

	_set_stat_value(
		_spd_bar,
		_spd_value,
		0.0,
		MAX_SPD
	)


	# =====================================================
	# TOMBOL SESUAI MODE
	# =====================================================

	if _step == 1:

		_start_btn.texture_normal = load(
			BUTTON_START if GameSession.mode == GameSession.Mode.STORY
			else BUTTON_CONTINUE
		)

	else:

		_start_btn.texture_normal = load(BUTTON_FIGHT)


	# =====================================================
	# PROGRESS MANAGER
	# =====================================================

	var pm = get_node_or_null("/root/ProgressManager")


	# =====================================================
	# TAMPILKAN SEMUA KARAKTER
	# =====================================================

	var character_list: Array[String] = ALL_CHARACTERS

	print("========== STATUS UNLOCK ==========")
	print("MODE: ", GameSession.mode)
	print("STEP: ", _step)
	print("JUMLAH DATA: ", character_list.size())

	for char_id in character_list:

		_add_character_card(char_id, pm)

	print(
		"JUMLAH CARD BERHASIL DIBUAT: ",
		_grid.get_child_count()
	)

	print("===================================")


# =========================================================
# MEMBUAT CARD KARAKTER
# =========================================================

func _add_character_card(
	char_id: String,
	pm
) -> void:

	var cd = _char_data(char_id)

	if cd == null:

		return


	# =====================================================
	# FREE BATTLE: SEMUA KARAKTER TERBUKA
	# STORY: MENGIKUTI SISTEM UNLOCK
	# =====================================================

	var unlocked: bool = true

	if GameSession.mode == GameSession.Mode.STORY:

		unlocked = false

		if pm != null:

			unlocked = pm.is_char_unlocked(char_id)

		else:

			push_error("ProgressManager tidak ditemukan!")


	print(
		"Karakter: ", char_id,
		" | Mode: ", GameSession.mode,
		" | Terbuka: ", unlocked
	)


	# =====================================================
	# MEMBUAT CARD
	# =====================================================

	var card = CHARACTER_CARD_SCENE.instantiate()

	_grid.add_child(card)

	card.custom_minimum_size = Vector2(170, 255)

	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	card.setup(
		char_id,
		cd,
		unlocked
	)

	card.selected.connect(_on_pick)

	_cells[char_id] = card


# =========================================================
# MEMILIH KARAKTER
# =========================================================


# =====================================================
# SCROLL SENTUH: geser di mana pun untuk menggulir grid
# =====================================================

var _scroll: ScrollContainer
var _dragging := false
var _pressing := false
var _press_pos := Vector2.ZERO


func _input(event: InputEvent) -> void:
	if _scroll == null:
		return
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			_pressing = true
			_dragging = false
			_press_pos = t.position
		else:
			if _dragging:
				get_viewport().set_input_as_handled()
			_pressing = false
			_dragging = false
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if _pressing and not _dragging and d.position.distance_to(_press_pos) > 14.0:
			_dragging = true
		if _dragging:
			_scroll.scroll_vertical -= int(d.relative.y)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_pressing = true
				_dragging = false
				_press_pos = mb.position
			else:
				if _dragging:
					get_viewport().set_input_as_handled()
				_pressing = false
				_dragging = false
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _pressing and (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			if not _dragging and mm.position.distance_to(_press_pos) > 14.0:
				_dragging = true
			if _dragging:
				_scroll.scroll_vertical -= int(mm.relative.y)
				get_viewport().set_input_as_handled()

func _on_pick(char_id: String) -> void:

	if not _cells.has(char_id):

		return

	var pm = get_node_or_null("/root/ProgressManager")


	# =====================================================
	# VALIDASI UNLOCK STORY MODE
	# =====================================================

	if GameSession.mode == GameSession.Mode.STORY:

		if pm == null:

			return

		if not pm.is_char_unlocked(char_id):

			print("Karakter masih terkunci: ", char_id)

			return


	# =====================================================
	# AMBIL DATA KARAKTER
	# =====================================================

	var cd = _char_data(char_id)

	if cd == null:

		return


	Audio.play_sfx("ui_click", -6.0)

	# Announcer menyebut nama karakter yang dipilih.
	var name_vocal := "res://assets/audio/character_name/name_%s.ogg" % char_id
	if ResourceLoader.exists(name_vocal):
		Audio.play_sfx(name_vocal, -2.0)

	_selected = char_id

	_start_btn.disabled = false


	# =====================================================
	# HIGHLIGHT CARD
	# =====================================================

	for cid in _cells:

		var card = _cells[cid]

		if card.has_method("set_selected"):

			card.set_selected(cid == char_id)


	# =====================================================
	# POTRET
	# =====================================================

	var portrait_path := "res://assets/ui/portraits/%s.png" % char_id

	if ResourceLoader.exists(portrait_path):

		_info_portrait.texture = load(portrait_path)

	else:

		_info_portrait.texture = null


	# =====================================================
	# NAMA KARAKTER
	# =====================================================

	var char_name := String(
		cd.get("display_name")
	)

	_set_character_name(char_name)


	# =====================================================
	# GAYA BERTARUNG DAN NEGARA
	# =====================================================

	_info_style.text = "%s · %s" % [
		String(cd.get("style")),
		String(cd.get("country"))
	]

	var style_font_size := 10

	if _info_style.text.length() > 30:

		style_font_size = 9

	elif _info_style.text.length() > 24:

		style_font_size = 10

	_info_style.add_theme_font_size_override(
		"font_size",
		style_font_size
	)


	# =====================================================
	# BIO KARAKTER
	# =====================================================

	_info_bio.text = String(cd.get("bio"))


	# =====================================================
	# STATISTIK HP
	# =====================================================

	var hp := float(cd.get("hp"))

	_set_stat_value(
		_hp_bar,
		_hp_value,
		hp,
		MAX_HP
	)


	# =====================================================
	# STATISTIK DMG
	# =====================================================

	var dmg := float(cd.get("dmg"))

	_set_stat_value(
		_dmg_bar,
		_dmg_value,
		dmg,
		MAX_DMG
	)


	# =====================================================
	# STATISTIK SPD
	# =====================================================

	var spd := float(cd.get("spd"))

	_set_stat_value(
		_spd_bar,
		_spd_value,
		spd,
		MAX_SPD
	)


	# =====================================================
	# DEBUG STATISTIK
	# =====================================================

	print("========== STATISTIK KARAKTER ==========")
	print("KARAKTER: ", char_name)
	print("HP: ", hp)
	print("DMG: ", dmg)
	print("SPD: ", spd)
	print("========================================")


# =========================================================
# TOMBOL MULAI
# =========================================================

func _on_start() -> void:

	if _selected == "":

		return

	Audio.play_sfx("ui_select", -2.0)


	# =====================================================
	# VALIDASI ULANG STORY MODE
	# =====================================================

	if GameSession.mode == GameSession.Mode.STORY:

		var pm = get_node_or_null("/root/ProgressManager")

		if pm == null:

			push_error("ProgressManager tidak ditemukan!")

			return

		if not pm.is_char_unlocked(_selected):

			push_warning("Karakter belum terbuka!")

			return


	# =====================================================
	# PEMILIHAN KARAKTER PEMAIN
	# =====================================================

	if _step == 1:

		GameSession.player_id = _selected

		GameState.p1_character = _selected


		# STORY MODE LANGSUNG KE ARENA

		if GameSession.mode == GameSession.Mode.STORY:

			_go_arena()


		# FREE BATTLE MEMILIH LAWAN

		else:

			_step = 2

			_rebuild_grid()


	# =====================================================
	# PEMILIHAN KARAKTER LAWAN
	# =====================================================

	else:

		GameSession.opponent_id = _selected

		GameState.p2_character = _selected

		GameSession.arena_id = ""

		_go_arena()



# =========================================================
# PINDAH KE ARENA SESUAI CHAPTER
# =========================================================

func _go_arena() -> void:

	var target_scene: String = ""

	# =====================================================
	# STORY MODE
	# =====================================================

	if GameSession.mode == GameSession.Mode.STORY:

		match GameSession.chapter_id:

			"ch1":
				target_scene = "res://arenas/chapter1/arena_ch1.tscn"

			"ch2":
				target_scene = "res://arenas/chapter2/arena_ch2.tscn"

			"ch3":
				target_scene = "res://arenas/chapter3/arena_ch3.tscn"

			"ch4":
				target_scene = "res://arenas/chapter4/arena_ch4.tscn"

			_:
				push_error("Chapter tidak dikenali!")
				return

	# =====================================================
	# FREE BATTLE
	# =====================================================

	else:

		target_scene = "res://arenas/free_battle/arena_free.tscn"

	# =====================================================
	# VALIDASI SCENE
	# =====================================================

	if not ResourceLoader.exists(target_scene):

		push_warning("Arena belum tersedia: " + target_scene)

		return

	# =====================================================
	# DEBUG ARENA
	# =====================================================

	print("========== MASUK ARENA ==========")
	print("MODE: ", GameSession.mode)
	print("CHAPTER: ", GameSession.chapter_id)
	print("STAGE: ", GameSession.stage_index + 1)
	print("PLAYER: ", GameSession.player_id)
	print("TARGET SCENE: ", target_scene)
	print("=================================")

	# =====================================================
	# PINDAH SCENE
	# =====================================================

	SceneManager.change_scene(target_scene)


# =========================================================
# TOMBOL KEMBALI
# =========================================================

func _on_back() -> void:

	Audio.play_sfx("ui_click", -6.0)


	# =====================================================
	# KEMBALI KE PEMILIHAN KARAKTER PEMAIN
	# =====================================================

	if _step == 2:

		_step = 1

		var previous_player: String = GameSession.player_id

		GameSession.opponent_id = ""

		GameState.p2_character = "shinobi"

		_rebuild_grid()

		if previous_player != "" and _cells.has(previous_player):

			_on_pick(previous_player)

		return


	# =====================================================
	# KEMBALI KE HALAMAN SEBELUMNYA
	# =====================================================

	if GameSession.mode == GameSession.Mode.STORY:

		SceneManager.change_scene(
			"res://scenes/main_menu/pilih_chapter/pilih_chapter.tscn"
		)

	else:

		SceneManager.change_scene(
			"res://scenes/main_menu/menu.tscn"
		)
