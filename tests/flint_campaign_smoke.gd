extends SceneTree
## godot --headless --script res://tests/flint_campaign_smoke.gd

var game
var checks := 0
var failed := 0

func _initialize() -> void:
	run.call_deferred()

func expect(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failed += 1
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

func click_use(at: Vector2) -> void:
	game.ray = at
	tap(KEY_E)

func finish_dialogue() -> void:
	if is_instance_valid(game.story_interlude):
		tap(KEY_ESCAPE)
	for i in range(40):
		if game.dialogue.is_empty():
			return
		tap(KEY_E)
	expect(false, "dialogue completed")

func run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	tap(KEY_5)
	finish_dialogue()
	expect(game.room == "flint_intake" and game.step == "fit_regulator", "Chapter Select enters Flint Keep")
	click_use(game.FITTING)
	expect(game.regulator_fitted, "regulator fits normally")
	click_use(game.FLINT_GATE)
	expect(not game.keep_gate_open, "cannot bypass counterweight anchor")
	Input.action_press("anchor")
	click_use(game.FLINT_GATE)
	Input.action_release("anchor")
	expect(game.keep_gate_open, "anchor unlocks the sluice")
	click_use(game.FLINT_COURT_DOOR)
	click_use(game.CRUMBS_INTRO)
	expect(game.story_scene == "crumbs_intro", "boss still challenges Ray")
	finish_dialogue()
	for hit in 3:
		game.crumbs_state = "tell"
		game.crumbs_time = 1.0
		click_use(game.LAUNCHER)
		expect(game.crumbs_state == "bait", "toast interrupts each windup")
		game._physics_process(0.36)
		expect(game.crumbs_state == "landed", "toast leaves the boss vulnerable")
		game.attack_time = 0
		game.ray = game.TOAST_SPOT - Vector2(18, 0)
		game.facing = Vector2.RIGHT
		tap(KEY_Z)
		expect(game.crumbs_hp == 2 - hit, "the original strike damage still applies")
	expect(game.step == "feather_loot", "pinion feather becomes collectible")
	game.ray = game.TOAST_SPOT
	game._physics_process(0.01)
	click_use(game.FEATHER_BENCH)
	finish_dialogue()
	expect(game.feather_spring and game.step == "enter_rampart", "feather becomes a fitting")
	click_use(game.RAMPART_DOOR)
	game.ray = game.SPRING_SWITCH - Vector2(48, 0)
	game.facing = Vector2.RIGHT
	game.attack_time = 0
	game.evade_time = 0
	game.evade_recovery = 0
	tap(KEY_Z)
	expect(not game.rampart_open, "standing strike is not enough")
	game.attack_time = 0
	tap(KEY_X)
	tap(KEY_Z)
	expect(game.rampart_open and game.step == "flint_window", "dodge strike opens the rampart")
	click_use(game.FLINT_WINDOW)
	expect(game.story_scene == "second_window" and is_instance_valid(game.story_interlude),
		"return to Melaka is a visible story beat")
	finish_dialogue()
	game._physics_process(0.01)
	expect(game.chapter_six and game.room == "clock_approach", "hands over to Side B")
	game.queue_free()
	await create_timer(0.55).timeout
	print("Flint gameplay checks: %d, failures: %d" % [checks, failed])
	quit(int(failed > 0))
