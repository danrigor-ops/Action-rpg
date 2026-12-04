extends SceneTree
## Run after import: godot --headless --script res://tests/chapter4_vault_smoke.gd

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
	if is_instance_valid(game.story_interlude):
		tap(KEY_ESCAPE)
	for i in range(40):
		if game.dialogue.is_empty():
			return
		tap(KEY_E)
	expect(false, "dialogue cleared")

func run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	tap(KEY_4)
	expect(game.room == "ledger_registry" and game.chapter_four, "chapter shortcut enters registry")
	for background: Texture2D in game.VAULT_ART.values():
		expect(background.get_size() == Vector2(384, 216), background.resource_path + " native dimensions")
	var image: Image = game.VAULT_CAST.get_image()
	expect(image.get_size() == Vector2i(216, 104), "chapter atlas dimensions")
	for i in range(6):
		var cell := image.get_region(Rect2i((i % 3) * 72, 0 if i < 3 else 52, 72, 52))
		expect(cell.get_used_rect().has_area(), "atlas cell %d populated" % i)
	expect(str(game.scene_lines("wyrm_intro")).contains("three copies"), "uses local comedy dialogue")
	finish_dialogue()
	game.ray = game.LEDGER - Vector2(20, 0)
	tap(KEY_C)
	expect(game.ledger_visible and game.step == "read_ledger", "hidden clause still revealed by Ink Guard")
	use_at(game.LEDGER)
	finish_dialogue()
	use_at(game.REGISTRY_DOOR)
	finish_dialogue()
	expect(game.room == "vault_catwalk" and game.blocked(Vector2(201, 123)), "unlowered catwalk blocks shaft")
	game.ray = Vector2(140, 123)
	game.facing = Vector2.RIGHT
	tap(KEY_B)
	expect(game.auction_bridge and not game.blocked(Vector2(201, 123)), "hook opens crossing")
	expect(game.blocked(Vector2(201, 155)), "unbridged shaft still blocked on sides")
	use_at(game.AUCTION_DOOR)
	use_at(game.WYRM_INTRO)
	expect(game.step == "wyrm_fight" and game.story_scene == "wyrm_intro", "confrontation starts properly")
	finish_dialogue()
	game.ray = game.WYRM_SEAT - Vector2(0, -25)
	game.facing = Vector2.UP
	tap(KEY_Z)
	expect(game.wyrm_hp == 3, "closed clasp blocks damage")
	for i in range(3):
		game.attack_time = 0.0
		game.wyrm_state = "open"
		tap(KEY_Z)
	expect(game.step == "collect_weight" and game.wyrm_hp == 0, "jammed clasp takes damage")
	game.ray = game.COUNTERWEIGHT_DROP
	game._physics_process(0.0)
	expect(game.weight_loot, "counterweight spawns at its original position")
	use_at(game.REGULATOR)
	finish_dialogue()
	use_at(game.VAULT_BENCH)
	finish_dialogue()
	expect(game.has_regulator and game.counterweight_core, "regulator pickup and crafting work")
	use_at(game.DRAIN_DOOR)
	finish_dialogue()
	use_at(game.SLUICE_LATCHES[0])
	expect(game.opened_latches == 0, "latch requires anchoring")
	Input.action_press("anchor")
	use_at(game.SLUICE_LATCHES[0])
	use_at(game.SLUICE_LATCHES[1])
	Input.action_release("anchor")
	expect(game.opened_latches == 2, "both latches open under anchor")
	use_at(game.DRAIN_EXIT)
	finish_dialogue()
	game._physics_process(0.0)
	expect(game.chapter_five and not game.chapter_four, "chapter hands off to Flint Keep")
	game.queue_free()
	await create_timer(0.55).timeout
	print("Chapter 4 vault checks: %d, failures: %d" % [checks, failures])
	quit(int(failures > 0))
