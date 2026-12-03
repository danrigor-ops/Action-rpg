extends SceneTree
## Run with godot --headless --script res://tests/opening_intro_smoke.gd.
var game
var errors := 0

func _initialize() -> void:
	run.call_deferred()

func expect(ok: bool, message: String) -> void:
	if not ok:
		printerr("FAIL: " + message)
		errors += 1

func fresh_game() -> void:
	if is_instance_valid(game):
		game.tone.player.stop()
		game.free()
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)

func tap(code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func run() -> void:
	fresh_game()
	await process_frame
	var start_at: Vector2 = game.ray
	tap(KEY_ENTER)
	expect(is_instance_valid(game.opening_intro) and not game.title_menu.visible, "Start Game opens cinematic")
	expect(game.title_screen and game.dialogue.is_empty(), "No gameplay or dialogue runs under cinematic")
	tap(KEY_Z)
	tap(KEY_M)
	expect(game.ray == start_at and not game.paused and not game.map_open, "Gameplay input blocked")
	tap(KEY_ESCAPE)
	expect(not is_instance_valid(game.opening_intro) and not game.title_screen, "Escape skips to gameplay")
	expect(game.room == "shop" and game.story_scene == "closing_time" and not game.dialogue.is_empty(),
		"Original shop and its first dialogue preserved")

	fresh_game()
	tap(KEY_ENTER)
	var intro = game.opening_intro
	intro.set_process(false)
	intro._process(4.2)
	expect(is_instance_valid(game.opening_intro), "Second shot does not prematurely end")
	await process_frame
	intro._process(4.0)
	expect(is_instance_valid(game.opening_intro), "Third shot does not prematurely end")
	await process_frame
	intro._process(4.0)
	expect(not is_instance_valid(game.opening_intro) and game.story_scene == "closing_time",
		"Natural completion reaches original opening")
	await process_frame

	fresh_game()
	tap(KEY_ENTER)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(310, 201)
	game._input(click)
	expect(not is_instance_valid(game.opening_intro) and game.story_scene == "closing_time",
		"On-screen skip button works")

	fresh_game()
	tap(KEY_2)
	expect(not is_instance_valid(game.opening_intro) and game.room == "ironwood", "Chapter 2 shortcut bypasses intro")

	fresh_game()
	tap(KEY_DOWN)
	tap(KEY_ENTER)
	tap(KEY_ENTER)
	expect(not is_instance_valid(game.opening_intro) and game.story_scene == "closing_time",
		"Chapter Select can jump directly to Chapter 1")
	game.tone.player.stop()
	game.queue_free()
	await process_frame
	await process_frame
	print("Opening intro smoke test failures: %d" % errors)
	quit(1 if errors else 0)
