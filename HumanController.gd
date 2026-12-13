extends Node

# Pastikan nama aksi di Project Settings -> Input Map sesuai dengan prefix ini
@export var input_prefix: String = "p1"

# Input sekali tekan (lompat & serangan) ditangkap lewat event agar tidak
# hilang/terlambat akibat perbedaan frame _process dan _physics_process.
# Buffer singkat membuat tekanan yang sedikit terlalu awal tetap terbaca.
const ONE_SHOT_ACTIONS := ["jump", "attack_1", "attack_2", "attack_3", "throw"]
const BUFFER_TIME := 0.12

var _buffer: Dictionary = {}

func _input(event: InputEvent) -> void:
	var fighter = get_parent()
	if not fighter: return
	for action_name in ONE_SHOT_ACTIONS:
		if event.is_action_pressed(input_prefix + "_" + action_name):
			fighter.input_state[action_name] = true
			_buffer[action_name] = BUFFER_TIME

func _physics_process(delta: float) -> void:
	var fighter = get_parent()
	if not fighter: return

	# Gerakan & Block (Ditekan terus-menerus / Pressed)
	fighter.input_state["left"] = Input.is_action_pressed(input_prefix + "_left")
	fighter.input_state["right"] = Input.is_action_pressed(input_prefix + "_right")
	fighter.input_state["block"] = Input.is_action_pressed(input_prefix + "_block")

	# Tegaskan ulang input sekali tekan selama buffer masih hidup, supaya
	# tekanan yang masuk saat animasi serangan sebelumnya hampir selesai
	# tetap memicu serangan berikutnya tanpa jeda.
	for action_name in _buffer.keys():
		_buffer[action_name] -= delta
		if _buffer[action_name] > 0.0:
			fighter.input_state[action_name] = true
		else:
			_buffer.erase(action_name)
