extends SceneTree
## Smoke the actual automatic chapter transitions with the prior milestone reached.

var game
var failed := 0

func _initialize() -> void:
	run.call_deferred()

func expect(ok: bool, message: String) -> void:
	if not ok:
		failed += 1
		printerr("FAIL: " + message)

func complete_milestone(state: String) -> void:
	game.dialogue.clear()
	game.step = state
	game._physics_process(1.0 / 60.0)

func run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	game.start_selected_chapter(2)
	expect(game.chapter_two and game.room == "ironwood", "start Chapter 2")
	game.bridgehook = true
	complete_milestone("ironwood_clear")
	expect(not game.chapter_two and game.chapter_three and game.room == "empty_wells" and game.bridgehook, "2 to 3 with Bridgehook")
	game.ink_guard = true
	complete_milestone("wells_complete")
	expect(not game.chapter_three and game.chapter_four and game.room == "ledger_registry" and game.ink_guard, "3 to 4 with Ink Guard")
	game.counterweight_core = true
	game.has_regulator = true
	complete_milestone("vault_clear")
	expect(not game.chapter_four and game.chapter_five and game.room == "flint_intake" and game.counterweight_core and game.has_regulator,
		"4 to 5 with a regulator and Counterweight Core")
	game.feather_spring = true
	complete_milestone("flint_clear")
	expect(not game.chapter_five and game.chapter_six and game.room == "clock_approach" and game.feather_spring, "5 to 6 with Feather Spring")
	game.queue_free()
	await create_timer(0.55).timeout
	print("Campaign handoff failures: %d" % failed)
	quit(int(failed > 0))
