extends SceneTree
## Run after import: godot --headless --script res://tests/chapter3_wells_smoke.gd

var game
var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func expect(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + message)

func tap(code: Key) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	key.pressed = true
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	key = key.duplicate()
	key.pressed = false
	Input.parse_input_event(key)
	Input.flush_buffered_events()

func finish_dialogue() -> void:
	if is_instance_valid(game.story_interlude):
		tap(KEY_ESCAPE)
	for i in range(36):
		if game.dialogue.is_empty():
			return
		tap(KEY_E)
	expect(false, "dialogue finished")

func use_at(point: Vector2) -> void:
	game.ray = point
	tap(KEY_E)

func check_atlas() -> void:
	var img: Image = game.WELL_SHEET.get_image()
	expect(img.get_size() == Vector2i(256, 192), "chapter 3 atlas is four by three at 64px")
	for row in range(3):
		for col in range(4):
			var bounds := img.get_region(Rect2i(col * 64, row * 64, 64, 64)).get_used_rect()
			expect(bounds.has_area() and bounds.position.x > 0 and bounds.end.x < 64, "atlas piece padded %d:%d" % [col, row])

func ease_intro() -> void:
	# Integrated builds may show an overlay before dialogue; standalone ch3 has no shared cinematic.
	if game.dialogue.is_empty():
		tap(KEY_ESCAPE)
		await process_frame

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	check_atlas()
	for room in game.WELL_ART:
		expect(game.WELL_ART[room].get_size() == Vector2(384, 216), "authored native geometry preserved: " + room)
	tap(KEY_3)
	finish_dialogue()
	expect(game.chapter_three and game.room == "empty_wells", "chapter select opens Empty Wells")
	expect(game.scene_lines("capital_arrival").size() == 6, "paced capital entrance")
	use_at(game.RATION_RECEIPT)
	expect(game.story_scene == "well_ration_receipt", "optional receipt story")
	finish_dialogue()
	expect(game.step == "city_bridge" and game.blocked(Vector2(195, 123)), "sign doesn't advance the bridge")
	game.ray = Vector2(139, 123)
	game.facing = Vector2.RIGHT
	tap(KEY_B)
	expect(game.city_bridge and game.step == "enter_waterworks", "bridge trigger preserved")
	expect(not game.blocked(Vector2(195, 123)) and game.blocked(Vector2(195, 145)), "same crossing band")
	use_at(game.CAPITAL_EXIT)
	finish_dialogue()
	expect(game.room == "old_waterworks", "street exit preserved")
	game.ray = game.PIPE_CART - Vector2(34, 0)
	game.facing = Vector2.RIGHT
	tap(KEY_V)
	expect(game.pipe_clear, "steam moves the same cart")
	game.hook_time = 0.0
	game.ray = Vector2(163, 122)
	tap(KEY_B)
	expect(game.sluice_bridge, "sluice hook unlock unchanged")
	use_at(game.GUILD_EXIT)
	finish_dialogue()
	expect(game.room == "guildhall", "sluice exit preserved")
	use_at(game.CELL)
	await ease_intro()
	expect(game.dama_free and game.step == "enter_court", "Dama released at existing cell")
	expect(game.scene_lines("dama_freed").size() == 9, "the reveal and reunion have room to breathe")
	finish_dialogue()
	use_at(game.COURT_EXIT)
	use_at(game.KRAKEN_INTRO)
	await ease_intro()
	finish_dialogue()
	expect(game.kraken_hp == 3 and game.step == "kraken_fight", "Kraken encounter unchanged")
	for i in range(3):
		var at: Vector2 = game.active_well()
		game.kraken_state = "open"
		game.ray = at - Vector2(11, 0)
		game.facing = Vector2.RIGHT
		game.attack_time = 0.0
		tap(KEY_Z)
	expect(game.step == "kraken_loot", "three hits still defeat the Kraken")
	game.ray = game.active_well()
	game._physics_process(0.0)
	expect(game.pearl, "new pearl art does not change collection")
	use_at(game.CISTERN_EXIT)
	finish_dialogue()
	use_at(game.INK_BENCH)
	finish_dialogue()
	expect(game.ink_guard and game.room == "memory_cistern", "pearl crafting unchanged")
	game.ray = game.INK_MARK
	tap(KEY_C)
	expect(game.mark_revealed and not game.blocked(Vector2(270, 125)), "survey mark opens the same path")
	use_at(game.VIEWPORT)
	await ease_intro()
	expect(game.story_scene == "first_window" and game.step == "wells_complete", "flooded Melaka reveal still opens at viewport")
	expect(game.scene_lines("first_window").size() == 9, "reveal holds before pressure-regulator setup")
	finish_dialogue()
	game._physics_process(0.0)
	expect(game.room == "ledger_registry", "continues into Chapter 4")
	game.queue_free()
	await create_timer(0.55).timeout
	print("Chapter 3 Wells checks: %d, failures: %d" % [checks, failures])
	quit(int(failures > 0))
