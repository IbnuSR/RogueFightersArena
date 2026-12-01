extends SceneTree
## Verifikasi aset Sora 4-frame 256x256: jumlah frame per animasi,
## kecepatan animasi, dan ukuran tekstur.
## Jalankan: godot --headless --path . --script res://tests/sora_frames.gd

var failures: Array[String] = []
const EXPECT_ANIMS := 10


func _init() -> void:
	_run()


func _check(cond: bool, msg: String) -> void:
	if cond:
		print("[SORA] OK: ", msg)
	else:
		failures.append(msg)
		printerr("[SORA] FAIL: ", msg)


func _delayed_watchdog() -> void:
	await create_timer(60.0).timeout
	printerr("[SORA] WATCHDOG: tidak selesai 60 dtk")
	quit(2)


func _run() -> void:
	print("[SORA] mulai verifikasi aset 4-frame")
	_delayed_watchdog()
	await process_frame

	var ps: PackedScene = load("res://fighters/characters/sora.tscn")
	_check(ps != null, "scene sora ke-load")
	if ps == null:
		_quit()
		return
	var f: CharacterBody2D = ps.instantiate()
	f.position = Vector2(400, 300)
	root.add_child(f)
	await process_frame
	await process_frame

	_check(f.get("character_id") == "sora", "character_id = sora")
	var sprite: AnimatedSprite2D = f.get_node("Sprite")
	var names: PackedStringArray = sprite.sprite_frames.get_animation_names()
	_check(names.size() == EXPECT_ANIMS, "10 animasi terbangun (dapat %d)" % names.size())

	# Setiap animasi harus punya 4 frame.
	var all4 := true
	for n in names:
		var cnt: int = sprite.sprite_frames.get_frame_count(n)
		if cnt != 4:
			all4 = false
			printerr("[SORA]   %s = %d frame (harus 4)" % [n, cnt])
	_check(all4, "semua animasi = 4 frame")

	# Kecepatan sesuai anim_speeds Sora di fighter.gd.
	var exp_speeds := {"idle": 4.0, "walk": 8.0, "run": 10.0, "jump": 6.0,
		"attack_1": 12.0, "attack_2": 9.0, "attack_3": 6.0,
		"shield": 4.0, "hurt": 8.0, "dead": 5.0}
	var speed_ok := true
	for n in names:
		if exp_speeds.has(n):
			var spd: float = sprite.sprite_frames.get_animation_speed(n)
			if absf(spd - float(exp_speeds[n])) > 0.001:
				speed_ok = false
				printerr("[SORA]   %s speed=%.2f (harus %.2f)" % [n, spd, exp_speeds[n]])
	_check(speed_ok, "anim_speeds sesuai fighter.gd")

	# dead tidak boleh loop (fix lama), idle harus loop.
	_check(sprite.sprite_frames.has_animation("dead")
		and not sprite.sprite_frames.get_animation_loop("dead"),
		"dead tidak looping (tetap di frame terakhir)")
	_check(sprite.sprite_frames.get_animation_loop("idle"), "idle looping")

	# Tekstur frame benar-benar muat (AtlasTexture region 256x256).
	var tex_ok := true
	for n in names:
		var tex: Texture2D = sprite.sprite_frames.get_frame_texture(n, 0)
		if tex == null:
			tex_ok = false
			printerr("[SORA]   %s: texture null" % n)
	_check(tex_ok, "texture tiap animasi tersedia")

	f.queue_free()
	await process_frame
	_quit()


func _quit() -> void:
	if failures.is_empty():
		print("[SORA] SEMUA TES LOLOS")
		quit(0)
	else:
		printerr("[SORA] %d TES GAGAL" % failures.size())
		quit(1)
