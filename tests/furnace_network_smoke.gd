extends SceneTree
## godot --headless --script res://tests/furnace_network_smoke.gd

var game
var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func expect(ok: bool, reason: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + reason)

func tap(code: Key) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	for held in [true, false]:
		key.pressed = held
		Input.parse_input_event(key)
		Input.flush_buffered_events()
		key = key.duplicate()

func use_at(point: Vector2) -> void:
	game.ray = point
	tap(KEY_E)

func dialogue_done() -> void:
	for index in range(40):
		if game.dialogue.is_empty():
			break
		tap(KEY_E)

func steam_at(point: Vector2) -> void:
	game.steam_recovery = 0.0
	game.ray = point - Vector2(33, 0)
	game.facing = Vector2.RIGHT
	tap(KEY_V)

func run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	tap(KEY_1)
	dialogue_done()
	game.begin_cinder_adventure()
	dialogue_done()

	game.go_cinder("f_cooling", game.FEED_LINK)
	use_at(game.FEED_LINK)
	expect(game.room == "f_cooling" and not game.cooling_valve, "feed walk starts locked")
	use_at(Vector2(137, 141))
	use_at(Vector2(280, 104))
	expect(game.cooling_valve and game.feed_opened_at >= 0.0, "cooling opens and animates feed walk")
	use_at(game.FEED_LINK)
	expect(game.room == "f_dispatch" and not game.blocked(game.ray), "walk reaches bulkhead on walkable western landing")
	use_at(game.FEED_EXIT)
	expect(game.room == "f_cooling" and not game.blocked(game.ray), "walk is bidirectional")
	use_at(game.FEED_LINK)
	use_at(game.LIFT_DISPATCH)
	expect(game.room == "f_dispatch" and not game.furnace_lift_ready(), "supply alone cannot run lift")
	use_at(Vector2(345, 123))
	expect(game.room == "f_dispatch", "boss gate still checks return line and trolley")
	dialogue_done()

	game.tool_loan = true
	game.go_cinder("f_gantry", Vector2(110, 100))
	steam_at(game.GANTRY_CART)
	use_at(game.GANTRY_COUPLING)
	expect(not game.coupling_found, "unpowered salvage locker cannot be looted")
	game.go_cinder("f_dispatch", game.FEED_EXIT)
	steam_at(Vector2(158, 101))
	expect(game.dispatch_valve and not game.furnace_lift_ready(), "return alone cannot operate lift while track is blocked")
	steam_at(game.DISPATCH_CART)
	expect(game.bulkhead_clear and game.furnace_lift_ready() and game.lift_opened_at >= 0.0, "two lines and clear track power lift")
	use_at(game.LIFT_DISPATCH)
	expect(game.room == "f_gantry" and not game.blocked(game.ray), "lift arrives on walkable gantry landing")
	use_at(game.GANTRY_COUPLING)
	expect(game.coupling_found and not game.coupling_fitted, "salvage awards a fitting, not automatic upgrade")
	dialogue_done()
	use_at(game.GANTRY_COUPLING)
	expect(game.dialogue.is_empty(), "salvage can only be collected once")
	use_at(Vector2(299, 124))
	expect(game.pending_hearts == 1, "original gantry reward remains separate")
	use_at(game.LIFT_GANTRY)
	expect(game.room == "f_dispatch" and not game.blocked(game.ray), "freight lift provides a return shortcut")

	use_at(Vector2(345, 123))
	expect(game.room == "boss" and not game.valve_open and not game.bypass_used, "clean boss start")
	dialogue_done()
	steam_at(game.BOSS_BYPASS)
	expect(not game.valve_open and not game.bypass_used, "bypass does not spend shot before tell")
	game.boss_time = 0.0
	game.tick_boss(0.016)
	expect(game.boss_state == "tell", "real boss wind-up triggers")
	steam_at(game.BOSS_BYPASS)
	expect(game.valve_open and game.bypass_used and game.boss_aim_locked, "steam bypass redirects wind-up")
	for index in range(130):
		if game.boss_state == "stunned":
			break
		game.tick_boss(1.0 / 60.0)
	expect(game.boss_state == "stunned" and game.boss == game.FURNACE_MOUTH, "redirect uses the normal vulnerable state")
	game.boss_state = "tell"
	game.boss_aim_locked = false
	steam_at(game.BOSS_BYPASS)
	expect(not game.boss_aim_locked, "bypass cannot be spammed")
	game.health = 1
	game.invulnerable = 0.0
	game.hurt()
	expect(not game.bypass_used and not game.valve_open, "boss retry resets both methods")
	dialogue_done()
	use_at(game.VALVE)
	expect(game.valve_open and not game.bypass_used, "old valve route works without using bypass")

	game.step = "cinder_explore"
	game.go_cinder("workshop", game.WORKBENCH)
	use_at(game.WORKBENCH)
	expect(not game.coupling_fitted, "loaner cannot take permanent fitting")
	dialogue_done()
	game.bladder = true
	game.scrap = 2
	use_at(game.WORKBENCH)
	expect(game.forged and not game.coupling_fitted and game.scrap == 0, "normal forge is separate")
	dialogue_done()
	use_at(game.WORKBENCH)
	expect(game.coupling_fitted and game.scrap == 0, "optional fit needs no extra bronze")
	dialogue_done()
	game.cinder_active = false
	steam_at(Vector2(200, 130))
	expect(is_equal_approx(game.steam_recovery, 0.32), "upgraded cooldown applies outside Chapter 1")
	game.coupling_fitted = false
	steam_at(Vector2(200, 130))
	expect(is_equal_approx(game.steam_recovery, 0.46), "basic pommel unchanged")
	game.queue_free()
	await process_frame
	await create_timer(0.6).timeout
	print("Furnace network: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
