extends SceneTree
## godot --headless --script res://tests/chapter6_smoke.gd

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

func tap(key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.keycode = key
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tick(frames: int) -> void:
	for i in frames:
		game._physics_process(1.0 / 60.0)

func settle_dialogue() -> String:
	if is_instance_valid(game.story_interlude):
		tap(KEY_ESCAPE)
	var lines := PackedStringArray()
	for i in range(40):
		if game.dialogue.is_empty():
			break
		var page: Array = game.dialogue[0]
		lines.append_array(page[1])
		expect(page[1].size() <= 2, "Dialogue stays within two lines")
		for line in page[1]:
			expect(game.font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x <= 295.0,
				"Dialogue stays within width")
		tap(KEY_E)
	expect(game.dialogue.is_empty(), "Dialogue advances using E")
	return " ".join(lines)

func approach(at: Vector2, facing := Vector2.RIGHT) -> void:
	game.ray = at
	game.facing = facing
	tap(KEY_E)

func run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	tap(KEY_6)
	expect(game.room == "clock_approach" and game.chapter_six, "Chapter 6 launches from the real title screen")
	expect(settle_dialogue().contains("before you fell"), "New arrival dialogue")
	for map in ["clock_approach", "clock_chamber", "clutch_room", "ratchet_annex"]:
		var tex: Texture2D = game.TOWER_ART[map]
		expect(tex.get_size() == Vector2(384, 216) and tex.resource_path.contains("/chapter6/"),
			"Native resolution tower art, " + map)
	var atlas: Image = game.MOTH_FRAMES.get_image()
	expect(atlas.get_size() == Vector2i(224, 44), "Moth atlas dimensions")
	for i in range(4):
		var cell := atlas.get_region(Rect2i(i * 56, 0, 56, 44))
		var used := cell.get_used_rect()
		expect(used.has_area() and used.position.x > 0 and used.end.x < 56 and used.end.y == 44,
			"Aligned nonempty Moth pose")
	expect(game.blocked(Vector2(202, 123)), "Present bridge remains broken")
	tap(KEY_T)
	expect(game.past and not game.blocked(Vector2(202, 123)) and game.blocked(Vector2(202, 100)),
		"Walkman restores only the real crossing")
	game.ray = Vector2(202, 123)
	tick(25)
	tap(KEY_T)
	expect(game.past, "Cannot change era while on the crossing")
	approach(game.TOWER_DOOR)
	expect(game.room == "clock_chamber" and not game.past, "Enter Clock Chamber")
	approach(game.MOTH_INTRO)
	expect(settle_dialogue().contains("yesterday's paperwork"), "New comedic miniboss setup")
	game.ray = Vector2(65, 146)
	tick(65)
	expect(game.moth_state == "tell" and game.moth_pose() == 1, "Moth animates the telegraph")
	game.ray = Vector2(142, 155)
	tick(66)
	expect(game.moth_state == "hit" and game.moth_pose() == 2, "Moth dives, original state preserved")
	tick(12)
	expect(game.moth_state == "open" and game.moth_pose() == 3, "Moth recovery sprite")
	for index in range(3):
		game.ray = game.moth_perch() - Vector2(22, 0)
		game.facing = Vector2.RIGHT
		if index == 0:
			tap(KEY_Z)
			expect(game.moth_hp == 3, "Wrong-era attack does not damage Moth")
			tick(20)
		tap(KEY_T)
		expect(game.past == game.moth_in_past(), "Walkman matches active Moth era")
		tap(KEY_Z)
		expect(game.moth_hp == 2 - index, "Correct era hit")
		if index < 2:
			tick(44)
			game.ray = Vector2(245, 156)
			tick(82)
			expect(game.moth_state == "open", "Subsequent Moth round opens")
	game.ray = game.moth_perch()
	tick(1)
	expect(game.cocoon and game.step == "clutch_access", "Cocoon remains available")
	approach(game.CLUTCH_DOOR)
	expect(settle_dialogue().contains("Open it.") and game.step == "verify_melaka", "Varruk conversation leads to playable evidence")
	expect(game.blocked(Vector2(240, 94)), "Crossing blocked before using the viewer")
	approach(game.FLOOD_GAUGE)
	expect(is_instance_valid(game.story_interlude), "Using the viewer shows Melaka")
	expect(settle_dialogue().contains("the gauge"), "Varruk agrees to see the water system operate")
	approach(game.CLUTCH)
	expect(game.step == "stop_clutch", "Present clutch remains blocked")
	tick(25)
	tap(KEY_T)
	approach(game.CLUTCH)
	expect(game.step == "return_countdown" and game.portal_time == 18.0, "Earlier clutch opens original countdown")
	tick(30)
	expect(game.portal_time == 18.0, "Farewell never costs crossing time")
	expect(settle_dialogue().contains("kingdom together"), "Farewell plays at the clutch")
	expect(not game.blocked(Vector2(240, 94)) and game.blocked(Vector2(240, 124)), "Gate opens upper route only")
	approach(game.RETURN_PORTAL)
	expect(game.room == "return_shop" and settle_dialogue().contains("one more minute"), "Melaka coda after crossing")
	approach(game.SHOP_COUNTER)
	var final_tape := settle_dialogue()
	expect(final_tape.contains("all seven gates") and final_tape.contains("Give her the whole side"),
		"Paid off reservoir and Brakka’s friendship")
	tick(1)
	expect(game.complete and game.step == "story_complete", "Ending completes after final recording")
	tap(KEY_R)
	expect(game.room == "ratchet_annex" and not game.complete, "Bonus annex still opens from ending")
	approach(game.ANNEX_BENCH)
	settle_dialogue()
	game.ray = Vector2(138, 124)
	game.facing = Vector2.RIGHT
	Input.action_press("strike")
	tick(28)
	Input.action_release("strike")
	expect(game.annex_bridge, "Hold Z still rewinds bonus bridge")
	approach(game.ANNEX_CACHE)
	tick(1)
	expect(game.complete and game.step == "annex_complete", "Optional cache remains collectible")
	game.set_process(false)
	for player in [game.tone.player, game.music.primary, game.music.outgoing]:
		player.stop()
		player.stream = null
	game.queue_free()
	await create_timer(0.22).timeout
	print("Chapter 6 checks: %d, failures: %d" % [checks, failures])
	quit(1 if failures else 0)
