
extends Control

const GOLD := Color(1.0, 0.84, 0.2)

const INFO_TEMPLATE := "res://assets/image/pilih_karakter/character_info_card.png"

const CHARACTER_CARD_SCENE := preload(
	"res://scenes/character_select/character_card.tscn"
)

const BUTTON_BACK := "res://assets/ui/buttons/tombol_kembali.png"

const ALL_CHARACTERS: Array[String] = [
	"samurai",
	"shinobi",
	"arga",
	"marco",
	"dmitri",
	"lin",
	"nok",
	"sora",
	"tyrone",
	"han",
	"valeria",
	"anika",
	"buruh_bayaran",
	"penyelundup",
	"geng_jalanan",
	"akrobat",
	"murid_dojo",
	"pengawal_elit",
	"kapten_brak",
	"ular_neon",
	"guru_sunyi",
	"alaric_voss",
]

# =========================================================
# VARIABEL
# =========================================================

var _grid: GridContainer

var _info_portrait: TextureRect
var _info_name: Label
var _info_style: Label
var _info_bio: Label

var _hp_bar: Panel
var _dmg_bar: Panel
var _spd_bar: Panel

var _cells: Dictionary = {}
var _selected: String = ""


# =========================================================
# READY
# =========================================================

func _ready() -> void:
	_build()


# =========================================================
# MEMBANGUN TAMPILAN
# =========================================================

func _build() -> void:

	# BACKGROUND VIDEO
	var video_bg := VideoStreamPlayer.new()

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

	# OVERLAY
	var overlay := ColorRect.new()

	overlay.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	overlay.color = Color(0.02, 0.01, 0.04, 0.0)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.z_index = -5

	add_child(overlay)

	# MARGIN UTAMA
	var margin := MarginContainer.new()

	margin.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)

	add_child(margin)

	# LAYOUT KIRI DAN KANAN
	var main := HBoxContainer.new()

	main.add_theme_constant_override("separation", 24)

	margin.add_child(main)

	# =====================================================
	# BAGIAN KIRI: DAFTAR KARAKTER
	# =====================================================

	var left := VBoxContainer.new()

	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL

	main.add_child(left)

	# JARAK UNTUK JUDUL
	var top_space := Control.new()

	top_space.custom_minimum_size = Vector2(0, 140)

	left.add_child(top_space)

	# =====================================================
	# SCROLL KARAKTER
	# =====================================================

	var scroll := ScrollContainer.new()

	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL

	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO

	# SEMBUNYIKAN SCROLLBAR TANPA MEMATIKAN SCROLL
	var vertical_bar := scroll.get_v_scroll_bar()

	vertical_bar.visible = false
	vertical_bar.custom_minimum_size.x = 0
	vertical_bar.modulate = Color.TRANSPARENT

	left.add_child(scroll)

	# =====================================================
	# GRID KARAKTER
	# =====================================================

	_grid = GridContainer.new()

	_grid.columns = 4

	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 10)

	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.size_flags_vertical = Control.SIZE_SHRINK_BEGIN

	scroll.add_child(_grid)

	# =====================================================
	# BAGIAN KANAN: DETAIL KARAKTER
	# =====================================================

	var right := VBoxContainer.new()

	right.custom_minimum_size = Vector2(440, 0)
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL

	right.add_theme_constant_override("separation", 8)

	main.add_child(right)

	# SCROLL DETAIL
	var info_scroll := ScrollContainer.new()

	info_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	info_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	info_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	right.add_child(info_scroll)

	# PANEL DETAIL
	var card_root := Control.new()

	card_root.custom_minimum_size = Vector2(380, 570)
	card_root.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	info_scroll.add_child(card_root)

	# BACKGROUND PANEL DETAIL
	var card_bg := TextureRect.new()

	if ResourceLoader.exists(INFO_TEMPLATE):
		card_bg.texture = load(INFO_TEMPLATE)
	else:
		push_warning("Template detail tidak ditemukan: " + INFO_TEMPLATE)

	card_bg.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	card_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card_bg.stretch_mode = TextureRect.STRETCH_SCALE
	card_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE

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
	_info_name.add_theme_color_override("font_shadow_color", Color.BLACK)

	_info_name.add_theme_constant_override("shadow_offset_x", 2)
	_info_name.add_theme_constant_override("shadow_offset_y", 2)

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
		Color.WHITE
	)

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

	card_root.add_child(_info_bio)

	# =====================================================
	# STATISTIK
	# =====================================================

	_hp_bar = _stat_bar(card_root, "HP", 424)
	_dmg_bar = _stat_bar(card_root, "DMG", 452)
	_spd_bar = _stat_bar(card_root, "SPD", 480)

	# =====================================================
	# TOMBOL KEMBALI
	# =====================================================

	var button_row := HBoxContainer.new()

	button_row.add_theme_constant_override("separation", 8)
	button_row.alignment = BoxContainer.ALIGNMENT_CENTER

	right.add_child(button_row)

	var back_button := _make_image_button(
		BUTTON_BACK,
		Vector2(180, 82)
	)

	back_button.pressed.connect(_on_back)

	button_row.add_child(back_button)

	# BUAT SEMUA CARD
	_rebuild_grid()


# =========================================================
# MEMBUAT TOMBOL GAMBAR
# =========================================================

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

	if ResourceLoader.exists(path):
		button.texture_normal = load(path)

	return button


# =========================================================
# MEMBUAT BAR STATISTIK
# =========================================================

func _stat_bar(
	parent: Control,
	label: String,
	y_position: float
) -> Panel:

	var stat_label := Label.new()

	stat_label.text = label

	stat_label.position = Vector2(45, y_position - 3)
	stat_label.size = Vector2(60, 20)

	stat_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stat_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	stat_label.add_theme_font_size_override("font_size", 15)
	stat_label.add_theme_color_override("font_color", GOLD)
	stat_label.add_theme_color_override("font_shadow_color", Color.BLACK)

	stat_label.add_theme_constant_override("shadow_offset_x", 1)
	stat_label.add_theme_constant_override("shadow_offset_y", 1)

	stat_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	parent.add_child(stat_label)

	var fill := Panel.new()

	fill.position = Vector2(125, y_position + 3)
	fill.size = Vector2(0, 16)

	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var style := StyleBoxFlat.new()

	style.bg_color = Color(1.0, 0.68, 0.05, 1.0)
	style.set_corner_radius_all(5)

	fill.add_theme_stylebox_override("panel", style)

	parent.add_child(fill)

	return fill


# =========================================================
# MENGATUR NILAI STATISTIK
# =========================================================

func _set_stat_value(
	bar: Panel,
	value: float,
	max_value: float
) -> void:

	var percentage := clampf(
		value / max_value,
		0.0,
		1.0
	)

	bar.size.x = 220.0 * percentage


# =========================================================
# MENGAMBIL DATA KARAKTER
# =========================================================

func _char_data(char_id: String):

	var path := "res://data/characters/%s.tres" % char_id

	if not ResourceLoader.exists(path):
		push_warning("DATA KARAKTER TIDAK DITEMUKAN: " + path)
		return null

	var data = load(path)

	if data == null:
		push_warning("GAGAL LOAD DATA: " + char_id)

	return data


# =========================================================
# MEMBANGUN GRID KARAKTER
# =========================================================

func _rebuild_grid() -> void:

	for child in _grid.get_children():
		child.queue_free()

	_cells.clear()
	_selected = ""

	# RESET PANEL DETAIL
	_info_portrait.texture = null
	_info_portrait.modulate = Color.WHITE

	_info_name.text = "Pilih karakter"
	_info_style.text = ""
	_info_bio.text = "Pilih karakter untuk melihat informasinya."

	_set_stat_value(_hp_bar, 0, 200)
	_set_stat_value(_dmg_bar, 0, 2)
	_set_stat_value(_spd_bar, 0, 2)

	var pm: Node = get_node_or_null("/root/ProgressManager")

	print("========== GALERI KARAKTER ==========")

	for char_id in ALL_CHARACTERS:

		var data = _char_data(char_id)

		if data == null:
			continue

		var unlocked: bool = false

		if pm != null:
			unlocked = pm.is_char_unlocked(char_id)

		print(
			"Karakter: ",
			char_id,
			" | Terbuka: ",
			unlocked
		)

		var card = CHARACTER_CARD_SCENE.instantiate()

		_grid.add_child(card)

		card.custom_minimum_size = Vector2(170, 255)
		card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

		# MODE GALERI
		card.setup(
			char_id,
			data,
			unlocked,
			true
		)

		card.selected.connect(_on_pick)

		_cells[char_id] = card

	print("JUMLAH KARAKTER: ", _cells.size())
	print("====================================")

	# TAMPILKAN KARAKTER PERTAMA
	if ALL_CHARACTERS.size() > 0:
		if _cells.has(ALL_CHARACTERS[0]):
			_on_pick(ALL_CHARACTERS[0])


# =========================================================
# MEMILIH KARAKTER UNTUK DILIHAT
# =========================================================

func _on_pick(char_id: String) -> void:

	if not _cells.has(char_id):
		return

	_selected = char_id

	Audio.play_sfx("ui_click", -6.0)

	# HIGHLIGHT CARD TERPILIH
	for cid in _cells:

		var card = _cells[cid]

		if card.has_method("set_selected"):
			card.set_selected(cid == char_id)

	var data = _char_data(char_id)

	if data == null:
		return

	var pm: Node = get_node_or_null("/root/ProgressManager")

	var unlocked: bool = false

	if pm != null:
		unlocked = pm.is_char_unlocked(char_id)

	# POTRET
	var portrait_path := "res://assets/ui/portraits/%s.png" % char_id

	if ResourceLoader.exists(portrait_path):
		_info_portrait.texture = load(portrait_path)
	else:
		_info_portrait.texture = null

	# KARAKTER TERKUNCI
	if not unlocked:

		_info_portrait.modulate = Color(0.3, 0.3, 0.3, 1.0)

		_info_name.text = "???"
		_info_style.text = "Karakter terkunci"

		_info_bio.text = "Karakter ini belum terbuka. Kalahkan karakter ini dalam Story Mode untuk membukanya."

		_set_stat_value(_hp_bar, 0, 200)
		_set_stat_value(_dmg_bar, 0, 2)
		_set_stat_value(_spd_bar, 0, 2)

		return

	# KARAKTER TERBUKA
	_info_portrait.modulate = Color.WHITE

	var char_name := str(data.get("display_name"))

	_info_name.text = char_name

	# SESUAIKAN UKURAN NAMA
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

	# GAYA DAN NEGARA
	_info_style.text = "%s · %s" % [
		str(data.get("style")),
		str(data.get("country"))
	]

	# BIO
	_info_bio.text = str(data.get("bio"))

	# HP
	_set_stat_value(
		_hp_bar,
		float(data.get("hp")),
		200.0
	)

	# DMG
	_set_stat_value(
		_dmg_bar,
		float(data.get("dmg")),
		2.0
	)

	# SPD
	_set_stat_value(
		_spd_bar,
		float(data.get("spd")),
		2.0
	)


# =========================================================
# TOMBOL KEMBALI
# =========================================================

func _on_back() -> void:

	Audio.play_sfx("ui_click", -6.0)

	SceneManager.change_scene(
		"res://scenes/main_menu/menu.tscn"
	)
