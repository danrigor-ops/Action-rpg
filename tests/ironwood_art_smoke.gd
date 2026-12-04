extends SceneTree
## godot --headless --script res://tests/ironwood_art_smoke.gd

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
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func advance_dialogue() -> void:
	if is_instance_valid(game.story_interlude):
		tap(KEY_ESCAPE)
	for i in range(50):
		if game.dialogue.is_empty():
			return
		tap(KEY_E)
	expect(false, "dialogue clears within 50 input events")

func expect_atlas(texture: Texture2D, cell: Vector2i, grid: Vector2i) -> void:
	var image := texture.get_image()
	expect(image.get_size() == cell * grid, texture.resource_path + " matches exact grid")
	for y in grid.y:
		for x in grid.x:
			var frame := image.get_region(Rect2i(Vector2i(x,y)*cell, cell))
			expect(frame.get_used_rect().has_area(), "nonempty frame at %d,%d" % [x,y])

func run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	tap(KEY_2)
	expect(game.room == "ironwood" and game.chapter_two, "Chapter 2 entry uses the existing keyboard shortcut")
	expect(game.scene_lines("ironwood_arrival").size() == 4, "new railway dialogue is available")
	advance_dialogue()
	for location in ["ironwood", "tram", "depot", "signal"]:
		var texture: Texture2D = game.IRONWOOD_BACKGROUNDS[location]
		expect(texture.resource_path.begins_with("res://art/chapter2/") and texture.get_size() == Vector2(384,216),
			"native room art for " + location)
	expect_atlas(game.IRONWOOD_CAST, Vector2i(56,53), Vector2i(4,3))
	expect_atlas(game.IRONWOOD_PROPS, Vector2i(38,34), Vector2i(4,2))
	expect(game.ironwood_imp_frame("idle") == 0 and game.ironwood_imp_frame("tell") == 1
		and game.ironwood_imp_frame("dash") == 2 and game.ironwood_imp_frame("down") == 3, "imp pose map")
	expect(game.ironwood_twins_frame("rest") == 0 and game.ironwood_twins_frame("tell") == 1
		and game.ironwood_twins_frame("swing") == 2 and game.ironwood_twins_frame("open") == 3, "tollkeeper pose map")
	game.ray = Vector2(241, 149)
	game.facing = Vector2.RIGHT
	tap(KEY_V)
	expect(game.cart_pushed, "same cart clears with steam")
	game.ray = game.TRAM_CART
	game._physics_process(1.0 / 60.0)
	expect(game.belt, "physical drive belt is collectible")
	game.ray = game.imp - Vector2(18, 0)
	game.facing = Vector2.RIGHT
	for i in 3:
		game.attack_time = 0.0
		tap(KEY_Z)
	expect(game.imp_state == "down", "three hits still defeat original siding imp")
	game.ray = game.imp
	game._physics_process(1.0 / 60.0)
	expect(game.step == "repair_tram" and game.valve_wheel, "valve wheel and belt still open tram repairs")
	game.ray = game.TRAM_BENCH
	tap(KEY_E)
	expect(game.room == "tram", "repairs lead to the moving tram")
	advance_dialogue()
	game.tram_boarders = 1
	game.imp_state = "down"
	game.imp_hp = 0
	game.imp_time = 0.0
	game._physics_process(1.0 / 60.0)
	expect(game.room == "depot", "tram arrives at depot with passenger scene")
	advance_dialogue()
	game.ray = game.TOLL_START
	tap(KEY_E)
	expect(game.step == "toll_fight", "toll still leads to fight")
	advance_dialogue()
	for round in 2:
		game.twins_state = "tell"
		game.ray = game.TOLL_BELL
		tap(KEY_E)
		expect(game.twins_state == "open" and game.bell_ring_at == game.time, "bell opens buckle and triggers animated ring")
		game.ray = game.twins - Vector2(20,0)
		game.facing = Vector2.RIGHT
		for i in 2:
			game.attack_time = 0.0
			tap(KEY_Z)
	expect(game.step == "toll_loot", "toll combat still awards the hook")
	game.ray = game.twins
	game._physics_process(1.0 / 60.0)
	game.ray = game.DEPOT_BENCH
	tap(KEY_E)
	expect(game.bridgehook and game.step == "leave_depot", "hook can still be installed")
	advance_dialogue()
	game.ray = game.SIGNAL_DOOR
	tap(KEY_E)
	expect(game.room == "signal" and game.blocked(Vector2(200,125)), "gorge collision stays closed until switch")
	advance_dialogue()
	game.ray = Vector2(144,125)
	game.facing = Vector2.RIGHT
	tap(KEY_B)
	expect(game.bridge_open and game.bridge_lowered_at == game.time and not game.blocked(Vector2(200,125))
		and game.blocked(Vector2(200,140)), "bridge hook opens only the original crossing")
	game.ray = game.PLANS
	tap(KEY_E)
	expect(game.story_scene == "reservoir_plans" and game.step == "gorrin", "plan interaction leads to existing Gorrin trigger")
	advance_dialogue()
	game.ray = game.KNIGHT
	tap(KEY_E)
	expect(game.story_scene == "gorrin_meeting" and game.scene_lines("gorrin_meeting").size() == 7,
		"Gorrin preserves the Guildhall plot handoff")
	root.remove_child(game)
	game.free()
	await create_timer(0.4).timeout
	print("Ironwood art and progression checks: %d, failures: %d" % [checks, failures])
	quit(int(failures > 0))
