extends SceneTree
## Run after importing: godot --headless --script res://tests/campaign_polish_smoke.gd

var game
var checks := 0
var failures := 0
var file_path: String

func _initialize() -> void:
	run.call_deferred()

func expect(value: bool, detail: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL: " + detail)

func fresh() -> void:
	if is_instance_valid(game):
		game.free()
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	game.save_path = file_path
	root.add_child(game)
	game.set_physics_process(false)

func save_and_resume(id: String) -> void:
	game.save_campaign_milestone()
	expect(game.saved_checkpoint.get("id") == id, "write " + id)
	fresh()
	expect(game.title_menu.has_checkpoint, "continue visible: " + id)
	var input := InputEventKey.new()
	input.physical_keycode = KEY_ENTER
	input.pressed = true
	game._input(input)
	expect(not game.title_screen and game.room + "/" + game.step == id, "load " + id)
	expect(not game.blocked(game.ray), "safe arrival: " + id)

func scenario(chapter: int, room: String, step: String, at := Vector2(70, 145)) -> void:
	fresh()
	game.start_selected_chapter(chapter)
	game.dialogue.clear()
	game.campaign_saves = true
	game.step = step
	game.enter(room, at)

func run() -> void:
	file_path = "user://campaign-polish-%d.dat" % OS.get_process_id()
	scenario(2, "signal", "read_plans")
	game.bridge_open = true
	game.echo_cache_taken = true
	game.far_loot_collected = true
	game.scrap = 9
	game.coupling_fitted = true
	save_and_resume("signal/read_plans")
	expect(game.bridge_open and game.echo_cache_taken and game.far_loot_collected and game.scrap == 9,
		"Ironwood optional discoveries and rewards are not duplicated")
	expect(game.coupling_fitted and game.echo_until < 0.0, "fitting survives but transient echo bridge does not")

	scenario(3, "kraken_court", "kraken_fight")
	game.dama_free = true
	game.kraken_hp = 1
	game.kraken_round = 2
	save_and_resume("kraken_court/kraken_fight")
	expect(game.dama_free and game.kraken_hp == 3 and game.kraken_round == 0, "rescued Dama persists; boss cleanly restarts")

	scenario(4, "vault_drain", "drain_latch")
	game.counterweight_core = true
	game.has_regulator = true
	game.opened_latches = 1
	save_and_resume("vault_drain/drain_latch")
	expect(game.has_regulator and game.counterweight_core and game.opened_latches == 1, "first drain latch stays open")
	expect(game.target() == game.SLUICE_LATCHES[1], "resumes at the second latch")

	scenario(4, "wyrm_auction", "wyrm_fight", Vector2(148, 153))
	game.wyrm_state = "invoice"
	game.use()
	expect(game.wyrm_state == "invoice", "claim cannot be filed before a notice")
	game.wyrm_state = "notice"
	game.invoices.append(Vector2(120, 116))
	game.invoice_velocity.append(Vector2.RIGHT)
	game.use()
	expect(game.wyrm_state == "open" and game.invoices.is_empty(), "self-stamp opens Wyrm and cancels pending invoices")

	scenario(5, "flint_court", "enter_rampart")
	game.feather_spring = true
	save_and_resume("flint_court/enter_rampart")
	expect(game.feather_spring and game.crumbs_hp == 0, "Feather Spring persists and Crumbs remains defeated")

	scenario(6, "clutch_room", "stop_clutch")
	game.cocoon = true
	game.past = true
	save_and_resume("clutch_room/stop_clutch")
	expect(not game.past and game.cocoon, "crossing resumes safely before the countdown with cocoon intact")
	game.past = true
	game.step = "return_countdown"
	game.portal_time = 0.6
	game.save_campaign_milestone()
	expect(game.saved_checkpoint.get("id") == "clutch_room/stop_clutch", "no checkpoint during active countdown")

	scenario(6, "return_shop", "story_complete")
	game.cocoon = true
	game.complete = true
	save_and_resume("return_shop/story_complete")
	expect(game.complete and game.cocoon, "finished campaign reopens ending and annex")
	game.open_ratchet_annex()
	expect(game.room == "ratchet_annex" and not game.complete, "annex accessible on a continued campaign")
	game.step = "annex_cache"
	game.annex_bridge = true
	game.ratchet = true
	save_and_resume("ratchet_annex/annex_cache")
	expect(game.annex_bridge and game.ratchet and game.target() == game.ANNEX_CACHE, "annex puzzle and gear survive Continue")

	# Migrate the on-disk schema shipped by the previous build.
	var legacy := {"version": 1, "id": "departure", "rooms": ["workshop"], "scrap": 6, "pending_hearts": 1, "bonus_hearts": 0}
	for flag: String in game.LEGACY_FLAGS:
		legacy[flag] = flag in ["forged", "coupling_fitted"]
	var file := FileAccess.open(file_path, FileAccess.WRITE)
	file.store_var(legacy)
	file.close()
	fresh()
	expect(game.title_menu.has_checkpoint, "v1 save is recognized")
	game.resume_checkpoint()
	expect(game.chapter_two and game.scrap == 6 and game.pending_hearts == 1 and game.coupling_fitted, "v1 gear/currency preserved")
	game.save_campaign_milestone()
	expect(game.saved_checkpoint.get("version") == 2, "next safe checkpoint upgrades save format")

	var bed_ids := ["rail", "water", "vault", "keep", "tower"]
	var sizes: Array[PackedByteArray] = []
	for id: String in bed_ids:
		var stream: AudioStreamWAV = game.tone.beds[id]
		expect(stream.loop_mode == AudioStreamWAV.LOOP_FORWARD and stream.loop_end == stream.data.size(), "valid ambience loop: " + id)
		expect(not sizes.has(stream.data), "unique ambience: " + id)
		sizes.append(stream.data)
	game.queue_free()
	DirAccess.remove_absolute(file_path)
	await create_timer(0.7).timeout
	print("Campaign polish: %d checks, %d failures" % [checks, failures])
	quit(int(failures > 0))
