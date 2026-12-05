extends SceneTree
## godot --headless --script res://tests/retro_music_smoke.gd

var checks := 0
var failures := 0
var game
var music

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
	music = game.music
	await process_frame
	expect(music.cue == "title" and music.primary.playing and music.primary.stream.loop, "title starts a loop")
	tap(KEY_ENTER)
	expect(music.cue == "opening" and not music.primary.stream.loop, "intro starts its own one-shot")
	expect(absf(music.primary.stream.get_length() - game.opening_intro.DURATION) < 0.05, "one-shot matches the animation length")
	tap(KEY_ESCAPE)
	expect(music.cue == "melaka" and not game.title_screen, "skip moves immediately from intro to shop track")
	expect(music.primary.stream.loop, "shop score loops")
	music.mix(1.0, false, false)
	expect(not music.outgoing.playing, "the crossfade cleans up its outgoing player")
	music.mix(1.0, true, false)
	expect(music.primary.volume_db < music.MIX_DB - 4.0, "dialogue ducks music")
	tap(KEY_P)
	music.mix(1.0, false, false)
	expect(music.muted and game.title_menu.music_muted and music.primary.volume_db <= -70, "P mutes music and title indicator updates")
	game.tone.play("hit")
	expect(game.tone.voices.any(func(voice: AudioStreamPlayer) -> bool: return voice.playing and voice.volume_db > -70), "sound effects still sound while music is muted")
	tap(KEY_P)
	music.mix(1.0, false, false)
	expect(not music.muted and music.primary.volume_db > -30, "P restores the music")
	game.dialogue.clear()
	game.begin_cinder_adventure()
	game.dialogue.clear()
	game._process(0.1)
	expect(music.cue == "cinder", "market begins the exploration theme")
	game.go_cinder("f_hall", Vector2(60, 154))
	game._process(0.1)
	var loop_player: AudioStreamPlayer = music.primary
	var loop_stream: AudioStream = music.primary.stream
	game.go_cinder("f_cooling", Vector2(60, 154))
	game._process(0.1)
	expect(music.cue == "furnace" and music.primary == loop_player and music.primary.stream == loop_stream,
		"adjacent rooms share the music without restarting")
	game.go_cinder("boss", Vector2(60, 154))
	game.step = "boss"
	game._process(0.1)
	expect(music.cue == "boss" and music.primary.stream.loop, "Basilisk activates battle theme")
	game.enter("kraken_court", Vector2(100, 120))
	game.step = "kraken_fight"
	game._process(0.1)
	expect(music.cue == "boss", "later boss reuses the battle score")
	game.complete = true
	game.step = "story_complete"
	game._process(0.1)
	expect(music.cue == "coda", "campaign completion plays the coda")
	for track: String in music.TRACKS:
		expect(music.TRACKS[track].get_length() >= (5.5 if track == "transfer" else 10.0), track + " decodes and has full duration")
	game.queue_free()
	await create_timer(0.50).timeout
	print("Retro music checks: %d, failures: %d" % [checks, failures])
	quit(int(failures > 0))
