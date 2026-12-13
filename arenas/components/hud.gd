extends CanvasLayer
## HUD responsif: seluruh HUD (desain 1280) digeser agar selalu
## tepat di tengah layar, berapa pun lebar layar HP.

const DESIGN_WIDTH := 1280.0

var _base_positions: Dictionary = {}


func _ready() -> void:
	for child in get_children():
		if child is Control:
			_base_positions[child] = child.position
	get_viewport().size_changed.connect(_apply_layout)
	_apply_layout.call_deferred()


func _apply_layout() -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var shift_x := (vp.x - DESIGN_WIDTH) * 0.5
	for child in _base_positions:
		if is_instance_valid(child):
			child.position = Vector2(_base_positions[child].x + shift_x, _base_positions[child].y)
