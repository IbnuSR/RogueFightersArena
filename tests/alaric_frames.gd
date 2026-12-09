extends SceneTree
var failures: Array[String] = []
func _init() -> void: _run()
func _check(ok: bool, msg: String) -> void:
	if ok: print("[ALARIC] OK: ", msg)
	else: failures.append(msg); printerr("[ALARIC] FAIL: ", msg)
func _run() -> void:
	await process_frame
	var scene: PackedScene = load("res://fighters/BossAlaricVoss.tscn")
	_check(scene != null, "scene Alaric Voss ke-load")
	if scene == null: _finish(); return
	var f = scene.instantiate(); root.add_child(f); await process_frame
	var s: AnimatedSprite2D = f.get_node("Sprite")
	_check(s.sprite_frames.get_animation_names().size() == 10, "10 animasi terbangun")
	var all4 := true
	for n in s.sprite_frames.get_animation_names():
		if s.sprite_frames.get_frame_count(n) != 4: all4 = false
	_check(all4, "semua animasi tepat 4 frame")
	_check(absf(s.sprite_frames.get_animation_speed("idle") - 5.0) < .01, "idle 5 fps")
	_check(absf(s.sprite_frames.get_animation_speed("attack_1") - 8.0) < .01, "attack_1 8 fps")
	_check(not s.sprite_frames.get_animation_loop("dead"), "dead tidak looping")
	f.queue_free(); await process_frame; _finish()
func _finish() -> void:
	if failures.is_empty(): print("[ALARIC] SEMUA TES LOLOS"); quit(0)
	else: printerr("[ALARIC] %d TES GAGAL" % failures.size()); quit(1)