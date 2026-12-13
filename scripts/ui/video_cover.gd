extends VideoStreamPlayer
## Video background responsif: selalu menutupi seluruh layar (cover),
## video di-zoom secukupnya dan dipotong di sisi yang berlebih,
## tanpa distorsi, di semua ukuran layar HP.

# true untuk arena (induk Node2D dengan kamera di tengah dunia 1280x720).
@export var use_world_center: bool = false

const DESIGN_SIZE := Vector2(1280.0, 720.0)
const WORLD_CENTER := Vector2(640.0, 360.0)


func _ready() -> void:
	expand = true
	get_viewport().size_changed.connect(_apply_cover)
	_apply_cover.call_deferred()


func _apply_cover() -> void:
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var tex_size := DESIGN_SIZE
	var tex := get_video_texture()
	if tex != null and tex.get_size().x > 0.0:
		tex_size = tex.get_size()
	var s := maxf(vp.x / tex_size.x, vp.y / tex_size.y)
	var cover_size := tex_size * s
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	if use_world_center:
		position = WORLD_CENTER - cover_size * 0.5
	else:
		position = (vp - cover_size) * 0.5
	size = cover_size
