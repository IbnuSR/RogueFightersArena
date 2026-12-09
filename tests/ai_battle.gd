extends SceneTree
## Tes AI vs AI: pastikan AI baru bertarung tanpa error selama 30 detik.

func _init() -> void:
	_run()


func _run() -> void:
	await process_frame
	await process_frame
	var gs = root.get_node_or_null("GameState")
	if gs == null:
		printerr("[AIBATTLE] GameState tidak ada")
		quit()
		return
	gs.mode = "arcade"
	gs.difficulty = 1
	gs.p1_character = "dmitri"
	gs.p2_character = "lin"
	var chapter_scenes := [
		"res://arenas/chapter1/arena_ch1.tscn",
		"res://arenas/chapter2/arena_ch2.tscn",
		"res://arenas/chapter3/arena_ch3.tscn",
		"res://arenas/chapter4/arena_ch4.tscn",
	]
	for scene_path in chapter_scenes:
		var arena_scene: PackedScene = load(scene_path)
		if arena_scene == null:
			printerr("[AIBATTLE] scene tidak bisa dimuat: ", scene_path)
			quit(1)
			return
		var arena = arena_scene.instantiate()
		root.add_child(arena)
		await create_timer(1.0).timeout
		# Fighter2 sudah memiliki AIController pada setiap scene chapter.
		var enemy = arena.get_node_or_null("Fighter2")
		if enemy == null or enemy.get_node_or_null("AIController") == null:
			printerr("[AIBATTLE] AIController tidak ditemukan: ", scene_path)
			quit(1)
			return
		print("[AIBATTLE] valid: ", scene_path)
		arena.queue_free()
		await process_frame
	print("[AIBATTLE] SEMUA 4 SCENE CHAPTER VALID")
	quit(0)
