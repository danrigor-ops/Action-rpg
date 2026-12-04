extends SceneTree
## godot --headless --script res://tests/story_interlude_smoke.gd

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

func run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	var cases := [
		[KEY_2, "signal", "read_plans", "reservoir_plans", Vector2(313, 115)],
		[KEY_3, "guildhall", "free_dama", "dama_freed", Vector2(303, 109)],
		[KEY_3, "memory_cistern", "read_memory", "first_window", Vector2(318, 123)],
		[KEY_4, "wyrm_auction", "wyrm_intro", "wyrm_intro", Vector2(102, 140)],
		[KEY_5, "flint_court", "crumbs_intro", "crumbs_intro", Vector2(84, 140)],
		[KEY_5, "flint_rampart", "flint_window", "second_window", Vector2(329, 123)],
		[KEY_6, "return_shop", "end_tape", "last_recording", Vector2(291, 107)],
	]
	for i in cases.size():
		for flag in ["chapter_two", "chapter_three", "chapter_four", "chapter_five", "chapter_six"]:
			game.set(flag, false)
		game.title_screen = true
		game.complete = false
		tap(cases[i][0])
		game.dialogue.clear()
		game.enter(cases[i][1], cases[i][4])
		game.step = cases[i][2]
		tap(KEY_E)
		var movie = game.story_interlude
		var scene: String = cases[i][3]
		expect(is_instance_valid(movie) and game.story_scene == scene, scene + " starts on interaction")
		if not is_instance_valid(movie):
			continue
		movie.set_process(false)
		var duration: float = movie.duration()
		var saved_step: String = game.step
		var pages: int = game.dialogue.size()
		var snapshot: Vector2 = game.ray
		expect(pages > 0 and movie.backdrop != null, scene + " has dialogue and a backdrop")
		expect(duration >= 3.0 and duration < 6.0, scene + " uses a brief vignette")
		if scene in ["reservoir_plans", "dama_freed", "wyrm_intro", "crumbs_intro"]:
			expect(movie.subject != null and movie.subject_region.has_area(), scene + " loads the original custom subject")
		tap(KEY_E)
		tap(KEY_Z)
		game._physics_process(0.2)
		expect(game.dialogue.size() == pages and game.step == saved_step and game.ray == snapshot,
			scene + " locks gameplay and prevents advancing dialogue under the cinematic")
		for t in [0.06, 0.21, 0.52, 0.80]:
			movie.advance(t * duration - movie.elapsed)
			await process_frame
			await process_frame
		expect(movie.sounded, scene + " fires its timed sound cue")
		match i % 3:
			0: movie.advance(duration)
			1: tap(KEY_ESCAPE)
			2:
				var click := InputEventMouseButton.new()
				click.button_index = MOUSE_BUTTON_LEFT
				click.pressed = true
				click.position = Vector2(327, 199)
				game._input(click)
		expect(not is_instance_valid(game.story_interlude) and game.dialogue.size() == pages and not game.paused,
			scene + " hands back to original dialogue and does not leave the game paused")
		game.say_scene(scene)
		expect(not is_instance_valid(game.story_interlude), scene + " only plays once per run")
	game.queue_free()
	await create_timer(0.55).timeout
	print("Story interlude checks: %d, failures: %d" % [checks, failures])
	quit(int(failures > 0))
