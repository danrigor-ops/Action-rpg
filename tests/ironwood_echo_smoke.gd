extends SceneTree
## godot --headless --script res://tests/ironwood_echo_smoke.gd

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

func frames(count: int) -> void:
	for i in count:
		game._physics_process(1.0 / 60.0)

func dialogue() -> void:
	for i in 30:
		if game.dialogue.is_empty():
			return
		tap(KEY_E)
	expect(false, "dialogue can finish")

func walk(key: String, count: int) -> void:
	Input.action_press(key)
	frames(count)
	Input.action_release(key)

func run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	tap(KEY_2)
	dialogue()
	# Open the gorge via its normal door; the main Ironwood integration test earns this fitting.
	game.bridgehook = true
	game.step = "leave_depot"
	game.enter("depot", game.SIGNAL_DOOR)
	tap(KEY_E)
	dialogue()
	expect(game.room == "signal" and game.step == "bridge", "the original door opens the gorge")
	expect(game.target() == Vector2.INF and game.blocked(Vector2(180, 92)), "no objective pin and no invisible floor before discovery")
	game.ray = Vector2(59, 134)
	tap(KEY_T)
	frames(3)
	expect(not game.echo_listened and game.echo_knock_at < 0.0, "the clue does not trigger across the room")
	game.ray = Vector2(108, 102)
	frames(1)
	expect(game.echo_audio.playing and game.echo_knock_at >= 0, "entering the west bank plays the local clue")
	var clip: AudioStreamWAV = game.echo_audio.stream
	var bursts := 0
	var active := false
	for bucket in range(48):
		var audible := false
		for i in range(220):
			if abs(clip.data.decode_s16((bucket * 220 + i) * 2)) > 140:
				audible = true
				break
		if audible and not active:
			bursts += 1
		active = audible
	expect(bursts == 3, "the audio actually contains three distinct knocks")
	tap(KEY_T)
	expect(game.story_scene == "signal_echo_knocks" and game.echo_listened, "Walkman plays Dama's maintenance clue")
	dialogue()
	frames(1)
	expect(not game.has_signal_echo(), "the crossing is not restored when listening far from the post")
	game.ray = game.ECHO_POST
	tap(KEY_T)
	expect(game.has_signal_echo() and game.blocked(Vector2(185, 92)), "restoration begins without phantom collision")
	frames(28)
	expect(not game.blocked(Vector2(185, 92)) and not game.blocked(game.ECHO_CACHE), "animated crossing and shelf open")
	expect(game.blocked(Vector2(255, 92)) and game.blocked(Vector2(218, 125)) and not game.bridge_open,
		"echo cannot reach the east bank or unlock the main bridge")
	walk("right", 45)
	expect(game.ray.x > 216 and game.ray.x < 244, "real movement reaches the shelf")
	tap(KEY_ESCAPE)
	var until: float = game.echo_until
	var t: float = game.time
	frames(100)
	expect(game.time == t and game.echo_until == until, "pause freezes the echo timer")
	tap(KEY_ESCAPE)
	frames(440)
	expect(game.has_signal_echo() and not game.blocked(game.ray), "the timer cannot strand Ray on the shelf")
	var scrap: int = game.scrap
	tap(KEY_E)
	expect(game.echo_cache_taken and game.scrap == scrap + 3 and game.story_scene == "signal_echo_cache",
		"the chest gives scrap and the slice of Dama's backstory")
	dialogue()
	tap(KEY_E)
	expect(game.scrap == scrap + 3, "chest cannot be farmed")
	walk("left", 48)
	expect(game.ray.x <= 162 and not game.has_signal_echo() and game.blocked(Vector2(185, 92)),
		"expired echo closes safely on return to the bank")
	game.ray = Vector2(144, 125)
	game.facing = Vector2.RIGHT
	tap(KEY_B)
	expect(game.bridge_open and game.step == "read_plans" and not game.blocked(Vector2(219, 125)), "Bridgehook remains the main way across")
	expect(game.blocked(Vector2(219, 92)) and game.blocked(Vector2(219, 105)), "main bridge does not open alternate lane")
	walk("right", 84)
	expect(game.ray.x >= 277.0, "real movement reaches the east bank using only the Bridgehook")

	game.chapter_two = false
	game.begin_cinder_adventure()
	dialogue()
	for close_key in [KEY_M, KEY_E, KEY_ESCAPE]:
		expect(not game.paused, "starts unpaused")
		tap(KEY_M)
		expect(game.map_open and game.paused, "map freezes the game")
		tap(close_key)
		expect(not game.map_open and not game.paused, "map opened while playing returns to play")
		tap(KEY_ESCAPE)
		tap(KEY_M)
		tap(close_key)
		expect(not game.map_open and game.paused, "map opened while paused returns to pause")
		var before: Vector2 = game.ray
		walk("right", 5)
		expect(game.ray == before, "movement remains frozen after closing the map")
		tap(KEY_ESCAPE)
	game.ray = Vector2(222, 104)
	tap(KEY_E)
	expect(game.map_open and game.paused, "route board uses the same pause protection")
	tap(KEY_E)
	expect(not game.map_open and not game.paused, "route board closes back to gameplay")
	game.queue_free()
	await create_timer(0.55).timeout
	print("Ironwood echo and map checks: %d, failures: %d" % [checks, failures])
	quit(int(failures > 0))
