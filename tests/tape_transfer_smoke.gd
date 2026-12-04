extends SceneTree
## godot --headless --script res://tests/tape_transfer_smoke.gd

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

func check_landing(label: String) -> void:
	expect(not is_instance_valid(game.tape_transfer), label + " frees cutscene")
	expect(game.room == "lift" and game.step == "iron" and game.ray == game.TAPE_LANDING, label + " lands at the original spawn")
	expect(game.story_scene == "first_recording" and game.dialogue.size() == 4, label + " preserves all four dialogue pages")
	expect(not game.paused, label + " does not leave gameplay paused")
	game._process(0.01)
	expect(game.music.cue == "furnace", label + " resumes the room music")

func reset_to_tape() -> void:
	game.dialogue.clear()
	game.enter("shop", Vector2(290, 107))
	game.step = "tape"
	tap(KEY_E)
	if not is_instance_valid(game.tape_transfer):
		printerr("Cutscene did not start after resetting to the tape")
		quit(1)

func run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	tap(KEY_1)
	finish_dialogue()
	use_at(Vector2(78, 109))
	finish_dialogue()
	use_at(Vector2(176, 106))
	finish_dialogue()
	expect(game.step == "tape" and game.room == "shop" and not is_instance_valid(game.tape_transfer),
		"repairing the deck and setting the clock do not trigger a teleport")
	use_at(Vector2(241, 144))
	expect(not is_instance_valid(game.tape_transfer), "must stand near the unlabelled cassette")
	use_at(Vector2(290, 107))
	expect(is_instance_valid(game.tape_transfer) and game.tape_transfer.phase() == 0, "using the unlabelled cassette starts the cutscene")
	if not is_instance_valid(game.tape_transfer):
		quit(1)
		return
	var scene = game.tape_transfer
	scene.set_process(false)
	game._process(0.016)
	expect(game.music.cue == "transfer" and not game.music.primary.stream.loop, "cutscene gets a one-shot score")
	expect(absf(game.music.primary.stream.get_length() - scene.DURATION) < 0.04, "score matches cutscene timing")
	var pos: Vector2 = game.ray
	Input.action_press("right")
	game._physics_process(1.0 / 60.0)
	Input.action_release("right")
	tap(KEY_E)
	tap(KEY_Z)
	expect(game.ray == pos and game.attack_time == 0.0 and game.room == "shop" and game.dialogue.is_empty(),
		"the cutscene prevents movement, combat, and repeated interaction")
	for part in [[0.83, 0], [1.88, 1], [3.18, 2], [4.4, 3], [5.10, 3]]:
		scene.advance(part[0] - scene.elapsed)
		expect(scene.phase() == part[1], "animation reaches phase %d" % part[1])
		await process_frame
		await process_frame
	scene.advance(1.0)
	check_landing("natural completion")
	finish_dialogue()
	use_at(Vector2(180, 139))
	expect(game.step == "lever", "tyre iron remains usable after the cutscene")
	use_at(Vector2(270, 102))
	expect(game.room == "workshop", "lift lever still opens the workshop")

	reset_to_tape()
	tap(KEY_ESCAPE)
	check_landing("Escape skip")
	reset_to_tape()
	tap(KEY_SPACE)
	check_landing("Space skip")
	reset_to_tape()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(250, 181)
	game._input(click)
	expect(is_instance_valid(game.tape_transfer), "clicking outside Skip leaves the cutscene playing")
	click.position = Vector2(320, 198)
	game._input(click)
	check_landing("Skip button")

	game.queue_free()
	await create_timer(0.42).timeout
	print("Tape transfer checks: %d, failures: %d" % [checks, failures])
	quit(int(failures > 0))
