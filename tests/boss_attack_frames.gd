extends SceneTree

var failures: Array[String] = []

func _init() -> void:
	_run()

func _check(ok: bool, msg: String) -> void:
	if ok:
		print("[BOSSATTACK] OK: ", msg)
	else:
		failures.append(msg)
		printerr("[BOSSATTACK] FAIL: ", msg)

func _run() -> void:
	await process_frame
	for data in [{"id": "ular_neon", "scene": "BossUlarNeon"}, {"id": "kapten_brak", "scene": "BossKaptenBrak"}]:
		var scene: PackedScene = load("res://fighters/%s.tscn" % data.scene)
		_check(scene != null, "%s scene ke-load" % data.id)
		if scene == null:
			continue
		var fighter = scene.instantiate()
		root.add_child(fighter)
		await process_frame
		var sprite: AnimatedSprite2D = fighter.get_node("Sprite")
		for anim in ["attack_1", "attack_2", "attack_3"]:
			_check(sprite.sprite_frames.get_frame_count(anim) == 4, "%s %s = 4 frame" % [data.id, anim])
			var tex: Texture2D = sprite.sprite_frames.get_frame_texture(anim, 0)
			_check(tex != null, "%s %s texture tersedia" % [data.id, anim])
		fighter.queue_free()
		await process_frame
	_finish()

func _finish() -> void:
	if failures.is_empty():
		print("[BOSSATTACK] SEMUA TES LOLOS")
		quit(0)
	else:
		printerr("[BOSSATTACK] %d TES GAGAL" % failures.size())
		quit(1)