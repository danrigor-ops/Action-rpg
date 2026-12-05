extends SceneTree

var game
var checks := 0
var failures := 0
var save: String
var prefs: String

func _initialize() -> void:
	run.call_deferred()

func expect(passed: bool, note: String) -> void:
	checks += 1
	if not passed:
		failures += 1
		printerr("FAIL: " + note)

func spawn() -> void:
	if is_instance_valid(game):
		game.free()
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	game.save_path = save
	game.prefs_path = prefs
	root.add_child(game)
	game.set_physics_process(false)

func pad(button: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.pressed = true
	event.button_index = button
	game._input(event)

func keyboard(key: Key) -> void:
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = key
	event.physical_keycode = key
	game._input(event)

func run() -> void:
	save = "user://premium-smoke-%d.dat" % OS.get_process_id()
	prefs = save + ".cfg"
	spawn()
	await process_frame
	expect(not game.title_menu.has_checkpoint, "no Continue for first-time players")
	pad(JOY_BUTTON_A)
	expect(is_instance_valid(game.opening_intro) and game.active_gamepad and game.opening_intro.gamepad,
		"controller A starts the intro and uses matching prompts")
	pad(JOY_BUTTON_START)
	expect(game.room == "shop" and not game.title_screen and game.campaign_saves, "controller can skip to the shop")
	while not game.dialogue.is_empty():
		pad(JOY_BUTTON_A)
	game.ray = game.SHOP_TEST_DECK
	pad(JOY_BUTTON_A)
	expect(game.saved_checkpoint.get("id") == "shop" and FileAccess.file_exists(save), "first shop interaction saves to disk")
	spawn()
	expect(game.title_menu.has_checkpoint, "fresh instance reads checkpoint")
	pad(JOY_BUTTON_DPAD_DOWN)
	pad(JOY_BUTTON_A)
	expect(game.title_menu.confirming_restart and game.title_screen, "New Game requires deliberate confirmation")
	pad(JOY_BUTTON_B)
	expect(not game.title_menu.confirming_restart and FileAccess.file_exists(save), "cancel preserves save")
	pad(JOY_BUTTON_DPAD_UP)
	pad(JOY_BUTTON_A)
	expect(game.room == "shop" and game.step == "shop_clock" and not game.title_screen, "continue restores shop progress")
	expect(game.ray != game.SHOP_TEST_DECK and not game.blocked(game.ray), "continue places player on a safe tile")
	game.dialogue.clear()
	game.begin_cinder_adventure()
	game.dialogue.clear()
	game.go_cinder("f_cooling", Vector2(280,104))
	game.cooling_blocked = true
	game.perform_cinder_action("cool_valve")
	expect(game.cooling_valve and game.feed_clank_pending, "valve triggers separate visual trace and deferred clank")
	game._physics_process(0.55)
	expect(not game.feed_clank_pending, "clank coincides with opening")
	game.cage_cleared = true
	game.tool_loan = true
	game.dispatch_valve = true
	game.bulkhead_clear = true
	game.coupling_found = true
	game.take_cinder_link([Vector2(345,123), "boss", Vector2(76,166), "Boiler room"])
	expect(game.saved_checkpoint.get("id") == "boss", "boss entrance replaces the prior checkpoint")
	spawn()
	pad(JOY_BUTTON_A)
	expect(game.room == "boss" and game.step == "boss" and game.boss_health == 3 and not game.bypass_used,
		"continue cleanly restarts boss")
	expect(game.furnace_lift_ready() and game.coupling_found and game.tool_loan, "checkpoint preserves puzzle and gear state")
	game.dialogue.clear()
	game.boss_time = 15.0
	game.attack_time = 0.32
	pad(JOY_BUTTON_X)
	expect(game.strike_buffer == 0.0, "early random press does not queue")
	game.attack_time = 0.07
	pad(JOY_BUTTON_X)
	expect(game.strike_buffer > 0.0, "end-of-swing press queues")
	for index in 6:
		game._physics_process(1.0 / 60.0)
	expect(game.attack_time > 0.12 and game.strike_buffer == 0.0, "queued swing executes exactly as recovery ends")
	game.attack_time = 0.07
	pad(JOY_BUTTON_X)
	pad(JOY_BUTTON_START)
	expect(game.strike_buffer == 0.0 and game.paused, "pause discards buffered input")
	pad(JOY_BUTTON_RIGHT_STICK)
	expect(game.reduced_motion and game.active_gamepad, "controller toggles reduced motion while paused")
	keyboard(KEY_ESCAPE)
	expect(not game.paused and not game.active_gamepad, "keyboard switches prompts back")
	game.strike_buffer = 0.09
	game.go_cinder("f_dispatch", Vector2(80,140))
	expect(game.strike_buffer == 0.0, "room change discards buffered input")
	game.show_perfect_guard(Vector2(180, 135))
	expect(game.parry_time > 0 and game.tone.effects.has("parry") and game.tone.effects.has("blocked"), "parry feedback is distinct")
	game.tone.mix_ambience("rain", 1.0, false)
	game.tone.mix_ambience("rain", 1.0, false)
	expect(game.tone.current_bed == "rain" and game.tone.atmosphere.playing, "looping room tone starts independently")
	spawn()
	expect(game.reduced_motion, "motion preference persists independently of progress")
	keyboard(KEY_2)
	expect(game.room == "ironwood" and not game.campaign_saves, "chapter select cannot overwrite campaign")
	var corrupt := FileAccess.open(save, FileAccess.WRITE)
	corrupt.store_var({"version": 2500, "id": "boss"})
	corrupt.close()
	spawn()
	expect(not game.title_menu.has_checkpoint, "unsupported checkpoint ignored safely")
	game.queue_free()
	DirAccess.remove_absolute(save)
	DirAccess.remove_absolute(prefs)
	await create_timer(0.65).timeout
	print("Premium chapter polish: %d checks, %d failures" % [checks, failures])
	quit(int(failures > 0))
