extends SceneTree
## Run after import: godot --headless --script res://tests/chapter1_art_smoke.gd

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

func use_at(point: Vector2) -> void:
	game.ray = point
	tap(KEY_E)

func finish_dialogue() -> void:
	for i in range(40):
		if game.dialogue.is_empty():
			return
		tap(KEY_E)
	expect(false, "dialogue cleared")

func atlas(texture: Texture2D, dim: int, rows: int) -> void:
	var image := texture.get_image()
	expect(image.get_size() == Vector2i(4 * dim, rows * dim), texture.resource_path + " grid")
	for row in rows:
		for col in 4:
			var region := image.get_region(Rect2i(col * dim, row * dim, dim, dim))
			var used := region.get_used_rect()
			expect(used.has_area() and used.position.x > 0 and used.end.x < dim, "atlas cell fits %d,%d" % [col, row])

func render_all(rooms: Array) -> void:
	# Queue actual scene draws at the native geometry while freezing gameplay.
	for location: String in rooms:
		game.go_cinder(location, Vector2(67, 154))
		game.queue_redraw()
		await process_frame
		expect(game.chapter_one_art(), location + " receives the Chapter 1 art")

func run() -> void:
	var scene := load("res://scenes/main.tscn") as PackedScene
	game = scene.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	atlas(game.CHAPTER_ONE_PROPS, 48, 8)
	atlas(game.CHAPTER_ONE_PEOPLE, 36, 2)
	for backdrop: Texture2D in game.ADVENTURE_BACKDROPS.values():
		expect(backdrop.get_size() == Vector2(384, 216), backdrop.resource_path + " room dimensions")
	tap(KEY_1)
	finish_dialogue()
	game.begin_cinder_adventure()
	finish_dialogue()
	use_at(Vector2(145, 111))
	expect(game.dialogue.front()[0] == "RATION VENDOR" and game.chapter_one_portrait("RATION VENDOR") == 3,
		"vendor dialogue uses their own portrait")
	game.queue_redraw()
	await process_frame
	finish_dialogue()
	await render_all(["cinder_square", "pump_steps", "old_pump", "f_hall", "f_stores",
		"f_cooling", "f_pressure", "f_gantry", "f_dispatch", "boss"])
	game.go_cinder("f_stores", Vector2(294, 105))
	use_at(Vector2(294, 105))
	expect(game.stores_key and game.canteen_loot and game.chapter_reward_icon(game.details) == game.Art.KEY,
		"stores loot and key icon")
	game.go_cinder("f_cooling", Vector2(137, 141))
	use_at(Vector2(137, 141))
	use_at(Vector2(280, 104))
	expect(game.cooling_blocked and game.cooling_valve, "trolley and supply valve use original interaction points")
	game.go_cinder("f_pressure", Vector2(184, 123))
	game.cage_cleared = true
	use_at(Vector2(311, 100))
	finish_dialogue()
	use_at(Vector2(296, 167))
	expect(game.tool_loan and game.service_hatch, "pressure-tool chest and hatch work")
	game.go_cinder("f_gantry", Vector2(188, 126))
	game.facing = Vector2.RIGHT
	tap(KEY_V)
	use_at(Vector2(299, 124))
	expect(game.gantry_clear and game.pending_hearts == 1 and game.chapter_reward_icon(game.details) == game.Art.SHARD,
		"trolley clears and shard icon appears")
	game.go_cinder("boss", Vector2(308, 140))
	game.step = "return"
	use_at(Vector2(308, 140))
	expect(game.clock_identified, "fragment art stays at the original interaction point")
	finish_dialogue()
	game.go_cinder("cinder_square", Vector2(145, 111))
	use_at(Vector2(145, 111))
	expect(game.lunch_returned, "vendor accepts lunch tin")
	finish_dialogue()
	game.forged = true
	game.depot_clear = true
	use_at(Vector2(338, 171))
	finish_dialogue()
	use_at(Vector2(338, 171))
	expect(game.room == "ironwood" and not game.chapter_one_art(), "tram hands off to Chapter 2")
	game.queue_free()
	await create_timer(0.20).timeout
	print("Chapter 1 art integration checks: %d, failures: %d" % [checks, failures])
	quit(int(failures > 0))
