extends SceneTree
var failures: Array[String] = []
func _init() -> void: _run()
func _check(ok: bool, msg: String) -> void:
	if ok: print("[SAMURAI] OK: ", msg)
	else: failures.append(msg); printerr("[SAMURAI] FAIL: ", msg)
func _run() -> void:
	await process_frame
	var scene: PackedScene = load("res://fighters/characters/samurai.tscn")
	_check(scene != null, "scene Samurai ke-load")
	if scene == null: _finish(); return
	var f = scene.instantiate(); root.add_child(f); await process_frame
	var s: AnimatedSprite2D = f.get_node("Sprite")
	_check(s.sprite_frames.get_animation_names().size() == 10, "10 animasi terbangun")
	var all4 := true
	for n in s.sprite_frames.get_animation_names():
		if s.sprite_frames.get_frame_count(n) != 4: all4 = false
	_check(all4, "semua animasi tepat 4 frame")
	_check(absf(s.sprite_frames.get_animation_speed("attack_1") - 12.0) < .01, "attack_1 12 fps")
	f._apply_anim_fix("idle")
	_check(s.scale == Vector2.ONE, "scale normal = 1x1")
	f._apply_anim_fix("attack_3")
	_check(s.scale == Vector2(1.25, 1.25), "attack_3 scale = 1.25x1.25")
	f._apply_anim_fix("idle")
	_check(s.scale == Vector2.ONE, "scale kembali normal setelah attack_3")
	_check(not s.sprite_frames.get_animation_loop("dead"), "dead tidak looping")
	f.queue_free(); await process_frame; _finish()
func _finish() -> void:
	if failures.is_empty(): print("[SAMURAI] SEMUA TES LOLOS"); quit(0)
	else: printerr("[SAMURAI] %d TES GAGAL" % failures.size()); quit(1)