extends SceneTree
## Tes regresi bugfix 13 Des 2026:
## 1. Unlock progres chapter (Akrobat setelah ch2 s4, Pengawal Elit setelah ch4 s3).
## 2. Keadilan arena chapter: timeout persen HP (seri bila persen sama)
##    + posisi spawn direset antar ronde.
## Jalankan: godot --headless --path . --script res://tests/bugfix_unlock_fairness.gd

var failures: Array[String] = []


func _init() -> void:
	_run()


func _check(cond: bool, msg: String) -> void:
	if cond:
		print("[BUGFIX] OK: ", msg)
	else:
		failures.append(msg)
		printerr("[BUGFIX] FAIL: ", msg)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _finish() -> void:
	if failures.is_empty():
		print("[BUGFIX] SEMUA TES LOLOS")
	else:
		printerr("[BUGFIX] %d TES GAGAL" % failures.size())
	quit(1 if not failures.is_empty() else 0)


func _run() -> void:
	print("[BUGFIX] mulai")
	_delayed_watchdog()
	await process_frame

	var pm = root.get_node_or_null("ProgressManager")
	_check(pm != null, "autoload ProgressManager ada")
	if pm == null:
		_finish()
		return

	# Simpan progres asli supaya tes tidak merusak simpanan pemain.
	var orig_stage: Array = pm.stage_progress.duplicate(true)
	var orig_done: Array = pm.completed_chapters.duplicate()
	var orig_chars: Array = pm.unlocked_chars.duplicate()
	var orig_high: int = pm.highest_chapter
	var orig_music: float = pm.music_volume
	var orig_sfx: float = pm.sfx_volume
	var orig_diff: int = pm.difficulty

	# --- 1. Unlock progres chapter ---
	pm.stage_progress = [
		[false, false, false, false],
		[false, false, false, false],
		[false, false, false, false],
		[false, false, false, false]
	]
	pm.completed_chapters = []
	pm.unlocked_chars = pm.START_UNLOCKED.duplicate()
	pm.highest_chapter = 0

	_check(not pm.is_char_unlocked("akrobat"), "akrobat terkunci di awal")
	_check(not pm.is_char_unlocked("pengawal_elit"), "pengawal_elit terkunci di awal")
	_check(pm.complete_chapter("ch1"), "complete ch1 berhasil")
	_check(not pm.is_char_unlocked("akrobat"), "akrobat masih terkunci setelah ch1")
	_check(pm.complete_stage(2, 1), "complete ch2 stage 1 berhasil")
	_check(pm.complete_stage(2, 2), "complete ch2 stage 2 berhasil")
	_check(pm.complete_stage(2, 3), "complete ch2 stage 3 berhasil")
	_check(not pm.is_char_unlocked("akrobat"), "akrobat terkunci sebelum ch2 stage 4")
	_check(pm.complete_stage(2, 4), "complete ch2 stage 4 berhasil")
	_check(pm.is_char_unlocked("akrobat"), "akrobat terbuka setelah ch2 stage 4")
	_check(pm.unlocked_chars.count("akrobat") == 1, "akrobat tidak duplikat")
	_check(pm.complete_chapter("ch3"), "complete ch3 berhasil")
	_check(not pm.is_char_unlocked("pengawal_elit"), "pengawal_elit terkunci sebelum ch4 stage 3")
	_check(pm.complete_stage(4, 3), "complete ch4 stage 3 berhasil")
	_check(pm.is_char_unlocked("pengawal_elit"), "pengawal_elit terbuka setelah ch4 stage 3")
	# Save lama retroaktif: hapus dari unlocked, load ulang, harus terbuka lagi.
	pm.unlocked_chars.erase("akrobat")
	pm.unlocked_chars.erase("pengawal_elit")
	pm.save_progress()
	pm.load_progress()
	_check(pm.is_char_unlocked("akrobat"), "save lama: akrobat terbuka retroaktif saat load")
	_check(pm.is_char_unlocked("pengawal_elit"), "save lama: pengawal_elit terbuka retroaktif saat load")

	# --- 2. Keadilan arena Chapter 1 stage 3 (HP musuh diskalakan 120%) ---
	var gs = root.get_node_or_null("GameSession")
	_check(gs != null, "autoload GameSession ada")
	gs.reset()
	gs.mode = gs.Mode.STORY
	gs.chapter_id = "ch1"
	gs.arena_id = "ch1"
	gs.stage_index = 2
	gs.player_id = "arga"
	var arena_scene: PackedScene = load("res://arenas/chapter1/arena_ch1.tscn")
	_check(arena_scene != null, "arena_ch1.tscn ke-load")
	var arena = arena_scene.instantiate()
	root.add_child(arena)
	await _frames(10)
	var f1 = arena.get("fighter_1")
	var f2 = arena.get("fighter_2")
	_check(f1 != null and f2 != null, "fighter_1 & fighter_2 ada")
	# Skenario A: HP penuh dua-duanya (persen sama) -> SERI, bukan musuh menang.
	# Max HP musuh dibuat lebih besar (seperti scaling stage) supaya tes ini
	# gagal pada kode lama yang membandingkan HP mentah.
	f2.max_health = int(f1.max_health) + 20
	f1.global_position = Vector2(60.0, f1.global_position.y)
	f2.global_position = Vector2(1220.0, f2.global_position.y)
	f1.health = f1.max_health
	f2.health = f2.max_health
	_check(int(f2.max_health) > int(f1.max_health), "skenario A: max HP musuh > pemain (%d vs %d)" % [int(f2.max_health), int(f1.max_health)])
	arena.set("round_active", true)
	arena.set("match_over", false)
	arena.call("_on_timeout")
	await create_timer(2.6).timeout
	_check(int(arena.get("p1_wins")) == 0 and int(arena.get("p2_wins")) == 0,
		"timeout HP penuh dua-duanya: seri (p1_wins=%d p2_wins=%d)" % [int(arena.get("p1_wins")), int(arena.get("p2_wins"))])
	# Posisi X harus kembali ke spawn (Y berubah karena gravitasi ke lantai,
	# dan musuh bisa mulai bergerak setelah countdown selesai).
	print("[BUGFIX] posisi p1=", f1.global_position, " spawn=", arena.get("player_spawn"))
	print("[BUGFIX] posisi p2=", f2.global_position, " spawn=", arena.get("enemy_spawn"))
	_check(absf(f1.global_position.x - arena.get("player_spawn").x) < 2.0, "setelah seri: pemain kembali ke spawn X")
	_check(absf(f2.global_position.x - arena.get("enemy_spawn").x) < 80.0 and f2.global_position.x < 1180.0, "setelah seri: musuh kembali ke area spawn X (bukan sudut 1220)")
	# Cek langsung: pindahkan ke sudut, mulai ronde berikutnya, X harus persis spawn.
	f1.global_position = Vector2(60.0, f1.global_position.y)
	f2.global_position = Vector2(1220.0, f2.global_position.y)
	arena.call("_start_next_round")
	await _frames(3)
	_check(absf(f1.global_position.x - arena.get("player_spawn").x) < 2.0, "start_next_round: pemain persis di spawn X")
	_check(absf(f2.global_position.x - arena.get("enemy_spawn").x) < 2.0, "start_next_round: musuh persis di spawn X")

	# Skenario B: persen HP musuh lebih tinggi -> musuh menang ronde.
	f1.health = int(f1.max_health) / 2
	f2.health = int(float(f2.max_health) * 0.6)
	arena.set("round_active", true)
	arena.set("match_over", false)
	arena.call("_on_timeout")
	await _frames(5)
	_check(int(arena.get("p2_wins")) == 1 and int(arena.get("p1_wins")) == 0,
		"timeout persen musuh lebih tinggi: musuh menang ronde (p1_wins=%d p2_wins=%d)" % [int(arena.get("p1_wins")), int(arena.get("p2_wins"))])
	# Ronde berikutnya: posisi spawn direset lagi.
	f1.global_position = Vector2(60.0, f1.global_position.y)
	await create_timer(3.2).timeout
	print("[BUGFIX] ronde2 posisi p1=", f1.global_position, " spawn=", arena.get("player_spawn"))
	_check(absf(f1.global_position.x - arena.get("player_spawn").x) < 2.0, "ronde 2: pemain mulai dari spawn X")
	arena.queue_free()
	await _frames(5)

	# --- 3. Arena Chapter 2-4: timeout persen HP juga seri saat HP penuh ---
	var chapter_scenes: Array = [
		["ch2", "res://arenas/chapter2/arena_ch2.tscn"],
		["ch3", "res://arenas/chapter3/arena_ch3.tscn"],
		["ch4", "res://arenas/chapter4/arena_ch4.tscn"]
	]
	for entry in chapter_scenes:
		var cid: String = entry[0]
		var spath: String = entry[1]
		gs.reset()
		gs.mode = gs.Mode.STORY
		gs.chapter_id = cid
		gs.arena_id = cid
		gs.stage_index = 2
		gs.player_id = "arga"
		var sc: PackedScene = load(spath)
		_check(sc != null, "%s: scene ke-load" % spath)
		if sc == null:
			continue
		var ar = sc.instantiate()
		root.add_child(ar)
		await _frames(10)
		var cf1 = ar.get("fighter_1")
		var cf2 = ar.get("fighter_2")
		cf2.max_health = int(cf1.max_health) + 20
		cf1.health = cf1.max_health
		cf2.health = cf2.max_health
		ar.set("round_active", true)
		ar.set("match_over", false)
		ar.call("_on_timeout")
		await create_timer(2.6).timeout
		_check(int(ar.get("p1_wins")) == 0 and int(ar.get("p2_wins")) == 0,
			"%s timeout HP penuh: seri (p1_wins=%d p2_wins=%d)" % [cid, int(ar.get("p1_wins")), int(ar.get("p2_wins"))])
		ar.queue_free()
		await _frames(5)

	# Kembalikan progres asli pemain.
	pm.stage_progress = orig_stage
	pm.completed_chapters = orig_done
	pm.unlocked_chars = orig_chars
	pm.highest_chapter = orig_high
	pm.music_volume = orig_music
	pm.sfx_volume = orig_sfx
	pm.difficulty = orig_diff
	pm.save_progress()
	gs.reset()
	_finish()


func _delayed_watchdog() -> void:
	var t := create_timer(90.0)
	await t.timeout
	printerr("[BUGFIX] TIMEOUT 90 detik")
	quit(1)
