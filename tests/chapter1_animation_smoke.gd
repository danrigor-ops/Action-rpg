extends SceneTree
## Run from the project directory: godot --headless --script res://tests/chapter1_animation_smoke.gd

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
	event.physical_keycode = code
	event.keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func dialogue() -> void:
	for page in range(40):
		if game.dialogue.is_empty():
			return
		tap(KEY_E)
	expect(false, "dialogue cleared")

func interact(at: Vector2) -> void:
	game.ray = at
	tap(KEY_E)
	dialogue()

func step_frames(count: int) -> void:
	for i in range(count):
		game._physics_process(1.0 / 60.0)

func exercise_atlas(asset: Texture2D, cell: Vector2i, grid: Vector2i) -> void:
	var image := asset.get_image()
	expect(image.get_size() == cell * grid, asset.resource_path + " exact grid")
	for row in grid.y:
		for col in grid.x:
			var frame := image.get_region(Rect2i(Vector2i(col, row) * cell, cell))
			var used := frame.get_used_rect()
			expect(used.has_area() and used.position.x > 0 and used.end.x < cell.x,
				"%s nonempty padded cell %d,%d" % [asset.resource_path, col, row])
			expect(used.end.y == cell.y, asset.resource_path + " feet anchor")

func exercise_slash() -> void:
	var old_step: String = game.step
	game.step = "brakka_armed"
	var dirs := [Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2(1, -1).normalized()]
	for i in dirs.size():
		game.attack_time = 0.0
		game.facing = dirs[i]
		tap(KEY_Z)
		expect(game.slash_progress() == 0.0 and game.slash_contact == 0, "dry slash starts immediately")
		var locked: int = game.ray_direction_index()
		if i < 4:
			expect(locked == i, "swing sprite faces the correct cardinal direction")
		step_frames(10)
		game.facing = -dirs[i]
		expect(game.slash_progress() > 0.7 and game.ray_direction_index() == locked,
			"follow-through direction stays locked when Ray turns")
		step_frames(3)
		expect(game.slash_progress() < 0.0 and game.attack_time > 0.0, "trail fades before attack recovery")
		expect(game.swing_facing == dirs[i], "effect retains original strike vector")
	var limit := 0
	for angle_index in range(32):
		var dir := Vector2.from_angle(TAU * angle_index / 32.0)
		for i in range(12):
			var progress := float(i) / 12.0
			for offset in [Vector2.ZERO, Vector2(121, 97)]:
				var angle: float = dir.angle()
				var sign_x := -1.0 if dir.x < -0.01 else 1.0
				var tip := angle + lerpf(-0.18, 1.0, minf(progress * 1.55, 1.0)) * sign_x
				var tail := tip - lerpf(1.14, 1.78, minf(progress * 2.0, 1.0)) * sign_x
				var radius := lerpf(22.0, 28.0, minf(progress * 2.5, 1.0))
				for layer in [[0.0, 0.0, 6.0], [0.13, 0.5, 3.5], [0.56, 1.5, 2.0]]:
					var shape: PackedVector2Array = game.slash_band(offset, lerpf(tail, tip, layer[0]), tip, radius + layer[1], layer[2])
					if Geometry2D.triangulate_polygon(shape).is_empty():
						limit += 1
	expect(limit == 0, "every slash band can render as a polygon (%d failed)" % limit)
	game.attack_time = 0.0
	game.step = old_step

func run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	exercise_atlas(game.HERO_IDLE, Vector2i(40, 32), Vector2i(4, 1))
	exercise_atlas(game.HERO_WALK, Vector2i(40, 32), Vector2i(4, 4))
	exercise_atlas(game.HERO_COMBAT, Vector2i(40, 32), Vector2i(4, 4))
	exercise_atlas(game.LOCAL_CAST, Vector2i(32, 28), Vector2i(3, 2))
	exercise_atlas(game.KETTLE_CAST, Vector2i(36, 26), Vector2i(3, 2))
	exercise_atlas(game.BASILISK_CAST, Vector2i(88, 54), Vector2i(3, 2))

	tap(KEY_ENTER)
	tap(KEY_ESCAPE)
	expect(game.room == "shop" and not game.title_screen, "Start Game still opens Melaka")
	dialogue()
	interact(Vector2(78, 109))
	interact(Vector2(176, 106))
	game.ray = Vector2(290, 107)
	tap(KEY_E)
	tap(KEY_ESCAPE)
	dialogue()
	expect(game.room == "lift", "Repair and cassette sequence works")
	interact(Vector2(180, 139))
	interact(Vector2(270, 102))
	expect(game.room == "workshop", "Lift takes Ray to Brakka")
	interact(Vector2(108, 109))
	interact(Vector2(246, 122))
	interact(Vector2(108, 109))
	expect(game.step == "mimic", "Recording and training dialogue lead to combat")

	# Drive keyboard actions without depending on rendering or wall-clock timing.
	var directions := ["down", "left", "right", "up"]
	for i in directions.size():
		game.ray = Vector2(180, 145)
		Input.action_press(directions[i])
		step_frames(1)
		var pose: Vector3i = game.ray_sprite_pose()
		expect(pose.x == 1 and pose.z == i, "walk direction " + directions[i])
		var different_steps := {}
		var walk_image: Image = game.HERO_WALK.get_image()
		for col in 4:
			var skin := walk_image.get_region(Rect2i(col * 40, i * 32, 40, 32))
			different_steps[hash(skin.get_data())] = true
		expect(different_steps.size() >= 3, "distinct walk drawings: " + directions[i])
		Input.action_release(directions[i])
		step_frames(1)
		expect(game.ray_sprite_pose() == Vector3i(0, i, 0), "idle " + directions[i])

	exercise_slash()
	game.ray = Vector2(165, 137)
	game.facing = Vector2.RIGHT
	game.mimic = Vector2(189, 137)
	game.mimic_state = "approach"
	var hp: int = game.mimic_health
	tap(KEY_Z)
	expect(game.mimic_health == hp - 1, "swing still applies its original immediate hit")
	expect(game.slash_contact == 1 and game.slash_contact_at == game.mimic - Vector2(0, 6), "sparks land on the mimic")
	game.queue_redraw()
	await process_frame
	await process_frame
	expect(game.ray_sprite_pose() == Vector3i(2, 0, 2), "strike sprite")
	step_frames(10)
	expect(game.ray_sprite_pose() == Vector3i(2, 1, 2), "follow-through sprite")
	step_frames(12)
	tap(KEY_X)
	expect(game.evade_time > 0.0 and game.ray_sprite_pose() == Vector3i(2, 3, 2), "dodge sprite")
	step_frames(16)
	game.ray = Vector2(165, 137)
	game.mimic = Vector2(187, 137)
	game.mimic_state = "tell"
	tap(KEY_C)
	expect(game.step == "hinge" and game.hinge_intact, "original perfect guard still works")
	expect(game.ray_sprite_pose() == Vector3i(2, 2, 2), "guard sprite")

	expect(game.mimic_sprite_pose("tell") == 2, "kettle telegraph")
	expect(game.mimic_sprite_pose("bite") == 3, "kettle bite")
	expect(game.mimic_sprite_pose("dash") == 3 and game.mimic_sprite_pose("open") == 5, "cage variant attack and vulnerability")
	expect(game.mimic_sprite_pose("recover") == 4, "kettle recovery")
	expect(game.basilisk_sprite_pose("idle") == 0, "basilisk idle")
	expect(game.basilisk_sprite_pose("tell") == 1 and game.basilisk_sprite_pose("charge") == 2, "basilisk wind-up and charge")
	expect(game.basilisk_sprite_pose("stunned") == 3 and game.basilisk_sprite_pose("recover") == 4, "basilisk stun and recovery")
	game.begin_cinder_adventure()
	dialogue()
	game.go_cinder("boss", Vector2(175, 127))
	game.step = "boss"
	game.boss = Vector2(200, 127)
	game.facing = Vector2.RIGHT
	game.attack_time = 0.0
	game.guard_time = 0.0
	game.boss_state = "idle"
	var boss_hp: int = game.boss_health
	tap(KEY_Z)
	expect(game.boss_health == boss_hp, "Basilisk still resists hits outside stun")
	expect(game.slash_contact == 2, "armoured Basilisk gives block feedback")
	game.attack_time = 0.0
	game.boss_state = "stunned"
	tap(KEY_Z)
	expect(game.boss_health == boss_hp - 1 and game.slash_contact == 1, "Basilisk stunned hit gives damage and true hit feedback")
	game.attack_time = 0.0
	game.forged = true
	tap(KEY_V)
	expect(game.steam_time > 0.0 and game.ray_sprite_pose() == Vector3i(2, 0, 2), "steam action and visual pose")
	game.go_cinder("f_pressure", Vector2(180, 127))
	game.steam_time = 0.0
	game.facing = Vector2.RIGHT
	game.cage_guard = Vector2(203, 127)
	game.cage_state = "sleep"
	tap(KEY_Z)
	expect(game.cage_hp == 3 and game.slash_contact == 2, "closed cage keeper deflects a swing")
	game.attack_time = 0.0
	game.cage_state = "open"
	tap(KEY_Z)
	expect(game.cage_hp == 2 and game.slash_contact == 1, "open cage keeper takes the same damage and sparks")
	game.queue_free()
	await create_timer(0.20).timeout
	print("Chapter 1 animation checks: %d, failures: %d" % [checks, failures])
	quit(1 if failures else 0)
