extends SceneTree

var failures: Array[String] = []

func _init() -> void:
	_run()

func _check(ok: bool, msg: String) -> void:
	if ok: print("[HAN] OK: ", msg)
	else:
		failures.append(msg)
		printerr("[HAN] FAIL: ", msg)

func _run() -> void:
	await process_frame
	var scene: PackedScene = load("res://fighters/characters/han.tscn")
	_check(scene != null, "scene Han ke-load")
	if scene == null: _finish(); return
	var fighter = scene.instantiate()
	root.add_child(fighter)
	await process_frame
	var sprite: AnimatedSprite2D = fighter.get_node("Sprite")
	_check(sprite.sprite_frames.get_animation_names().size() == 10, "10 animasi terbangun")
	var all4 := true
	for n in sprite.sprite_frames.get_animation_names():
		if sprite.sprite_frames.get_frame_count(n) != 4: all4 = false
	_check(all4, "semua animasi tepat 4 frame")
	_check(absf(sprite.sprite_frames.get_animation_speed("attack_1") - 12.0) < .01, "attack_1 12 fps")
	_check(absf(sprite.sprite_frames.get_animation_speed("attack_2") - 9.0) < .01, "attack_2 9 fps")
	_check(absf(sprite.sprite_frames.get_animation_speed("attack_3") - 6.0) < .01, "attack_3 6 fps")
	_check(absf(sprite.sprite_frames.get_animation_speed("shield") - 8.0) < .01, "shield 8 fps")
	_check(not sprite.sprite_frames.get_animation_loop("dead"), "dead tidak looping")
	fighter.queue_free()
	await process_frame
	_finish()

func _finish() -> void:
	if failures.is_empty():
		print("[HAN] SEMUA TES LOLOS")
		quit(0)
	else:
		printerr("[HAN] %d TES GAGAL" % failures.size())
		quit(1)