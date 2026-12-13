extends CanvasLayer
## Tombol sentuh responsif: cluster kiri menempel tepi kiri,
## cluster kanan menempel tepi kanan, pause di tengah atas,
## semua mengikuti ukuran layar HP.

const BTN := 160.0        # ukuran tombol (500 x 0.32)
const PAUSE_BTN := 100.0  # ukuran tombol pause (1254 x 0.08)
const MARGIN := 30.0
const GAP := 15.0
const BOTTOM := 15.0


func _ready() -> void:
	get_viewport().size_changed.connect(_apply_layout)
	_apply_layout.call_deferred()


func _apply_layout() -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var bottom_y := vp.y - BOTTOM - BTN
	var upper_y := bottom_y - GAP - BTN
	_place("BtnLeft", Vector2(MARGIN, bottom_y))
	_place("BtnRight", Vector2(MARGIN + BTN + GAP, bottom_y))
	_place("BtnJump", Vector2(vp.x - MARGIN - BTN, bottom_y))
	_place("BtnAtk1", Vector2(vp.x - MARGIN - BTN * 2.0 - GAP, bottom_y))
	_place("BtnBlock", Vector2(vp.x - MARGIN - BTN * 3.0 - GAP * 2.0, bottom_y))
	_place("BtnAtk2", Vector2(vp.x - MARGIN - BTN, upper_y))
	_place("BtnAtk3", Vector2(vp.x - MARGIN - BTN * 2.0 - GAP, upper_y))
	_place("BtnPause", Vector2((vp.x - PAUSE_BTN) * 0.5, MARGIN * 0.5))


func _place(btn_name: String, pos: Vector2) -> void:
	var btn := get_node_or_null("Control/" + btn_name) as Node2D
	if btn != null:
		btn.position = pos
