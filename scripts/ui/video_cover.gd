extends VideoStreamPlayer
## Video background responsif untuk semua ukuran layar HP.
##
## fit_mode 0 (cover): video di-zoom menutupi seluruh layar, sisi berlebih
## dipotong. Cocok untuk arena (tidak ada teks penting di tepi).
##
## fit_mode 1 (contain): seluruh frame video selalu terlihat utuh (teks/judul
## yang tergambar di video tidak pernah kepotong). Area sisa di kiri-kanan
## atau atas-bawah diisi salinan video yang sama dalam mode cover yang
## digelapkan, jadi tidak ada bar hitam polos.

# true untuk arena (induk Node2D dengan kamera di tengah dunia 1280x720).
@export var use_world_center: bool = false
@export var fit_mode: int = 0

const DESIGN_SIZE := Vector2(1280.0, 720.0)
const WORLD_CENTER := Vector2(640.0, 360.0)

var _backdrop: VideoStreamPlayer = null


func _ready() -> void:
	expand = true
	if fit_mode == 1 and not use_world_center:
		_make_backdrop.call_deferred()
	get_viewport().size_changed.connect(_apply)
	_apply.call_deferred()


func _make_backdrop() -> void:
	_backdrop = VideoStreamPlayer.new()
	_backdrop.stream = stream
	_backdrop.expand = true
	_backdrop.loop = loop
	_backdrop.speed_scale = speed_scale
	_backdrop.modulate = Color(0.35, 0.35, 0.35)
	_backdrop.z_index = z_index
	_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var blur := Shader.new()
	blur.code = "shader_type canvas_item;\nvoid fragment() {\n\tvec2 px = TEXTURE_PIXEL_SIZE * 6.0;\n\tvec4 c = vec4(0.0);\n\tfor (int x = -2; x <= 2; x++) {\n\t\tfor (int y = -2; y <= 2; y++) {\n\t\t\tc += texture(TEXTURE, UV + vec2(float(x), float(y)) * px);\n\t\t}\n\t}\n\tCOLOR = c / 25.0;\n}\n"
	var mat := ShaderMaterial.new()
	mat.shader = blur
	_backdrop.material = mat
	var parent := get_parent()
	if parent != null:
		parent.add_child(_backdrop)
		parent.move_child(_backdrop, get_index())
		_backdrop.play()


func _apply() -> void:
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var tex_size := DESIGN_SIZE
	var tex := get_video_texture()
	if tex != null and tex.get_size().x > 0.0:
		tex_size = tex.get_size()
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	if fit_mode == 1 and not use_world_center:
		# Backdrop: cover, digelapkan.
		if _backdrop != null:
			var bs := maxf(vp.x / tex_size.x, vp.y / tex_size.y)
			var bsize := tex_size * bs
			_backdrop.set_anchors_preset(Control.PRESET_TOP_LEFT)
			_backdrop.position = (vp - bsize) * 0.5
			_backdrop.size = bsize
		# Video utama: contain, seluruh frame terlihat.
		var s := minf(vp.x / tex_size.x, vp.y / tex_size.y)
		var fit_size := tex_size * s
		position = (vp - fit_size) * 0.5
		size = fit_size
	else:
		var s := maxf(vp.x / tex_size.x, vp.y / tex_size.y)
		var cover_size := tex_size * s
		if use_world_center:
			position = WORLD_CENTER - cover_size * 0.5
		else:
			position = (vp - cover_size) * 0.5
		size = cover_size
