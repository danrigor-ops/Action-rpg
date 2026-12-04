extends "res://scripts/flint_keep.gd"

const TitleMenu = preload("res://scripts/title_menu.gd")
const RetroMusic = preload("res://scripts/retro_music.gd")
const OpeningIntro = preload("res://scripts/opening_intro.gd")
const TITLE_SHORTCUTS: Array[Key] = [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6]

const TOWER_ART := {
	"clock_approach": preload("res://art/clock_approach.png"),
	"clock_chamber": preload("res://art/clock_chamber.png"),
	"clutch_room": preload("res://art/clutch_room.png"),
	"return_shop": preload("res://art/shop.png"),
	"ratchet_annex": preload("res://art/clock_approach.png"),
}
const MOTH = preload("res://art/minute_moth.png")
const TOWER_DOOR := Vector2(350, 124)
const MOTH_INTRO := Vector2(66, 140)
const CLOCK_PADS: Array[Vector2] = [Vector2(99, 108), Vector2(282, 110), Vector2(190, 116)]
const CLUTCH_DOOR := Vector2(350, 148)
const CLUTCH := Vector2(174, 124)
const RETURN_PORTAL := Vector2(348, 123)
const SHOP_COUNTER := Vector2(291, 107)
const ANNEX_BENCH := Vector2(74, 143)
const ANNEX_CACHE := Vector2(320, 123)
const CLOCK_COLOR := Color("#c7b7e9")

var chapter_six := false
var past := false
var walkman_cd := 0.0
var moth_hp := 3
var moth_round := 0
var moth_state := "rest"
var moth_time := 1.05
var moth_shadow := Vector2.ZERO
var cocoon := false
var portal_time := 0.0
var ratchet := false
var annex_bridge := false
var charge_time := 0.0

var music := RetroMusic.new()
var opening_intro: OpeningIntro
@onready var title_menu: TitleMenu = $TitleMenu

func _ready() -> void:
	super._ready()
	title_menu.chapter_selected.connect(start_selected_chapter)
	title_menu.new_game_selected.connect(play_opening_intro)
	add_child(music)
	music.muted_changed.connect(title_menu.set_music_muted)
	music.select("title")
	bind_key("walkman", KEY_T)
	bind_key("open_annex", KEY_R)

func _process(delta: float) -> void:
	music.select(music_cue())
	var cinematic := is_instance_valid(opening_intro) or is_instance_valid(tape_transfer)
	music.mix(delta, not cinematic and not dialogue.is_empty(), paused)

func music_cue() -> String:
	if is_instance_valid(tape_transfer):
		return "transfer"
	if is_instance_valid(opening_intro):
		return "opening"
	if title_screen:
		return "title"
	if complete and (step == "story_complete" or step == "done"):
		return "coda"
	if step in ["boss", "toll_fight", "kraken_fight", "wyrm_fight", "crumbs_fight", "moth_fight"]:
		return "boss"
	if room in ["shop", "return_shop"]:
		return "melaka"
	if room.begins_with("f_") or room in ["lift", "boss", "works", "old_pump", "pump_steps", "clock_chamber", "clock_approach", "clutch_room", "ratchet_annex"]:
		return "furnace"
	return "cinder"

func _input(event: InputEvent) -> void:
	if is_instance_valid(opening_intro):
		opening_intro.handle_input(event)
		return
	if title_screen:
		if event is InputEventKey and event.pressed and not event.is_echo():
			var index := TITLE_SHORTCUTS.find(event.physical_keycode)
			if index >= 0:
				start_selected_chapter(index + 1)
				return
		title_menu.handle_input(event)
		return
	if chapter_six and not event.is_echo():
		if event.is_action_pressed("walkman") and not paused and not complete and dialogue.is_empty():
			toggle_walkman()
			return
		if event.is_action_pressed("open_annex") and complete and step == "story_complete" and cocoon:
			open_ratchet_annex()
			return
	super._input(event)

func play_opening_intro() -> void:
	title_menu.hide()
	title_menu.set_process(false)
	opening_intro = OpeningIntro.new()
	opening_intro.finished.connect(finish_opening_intro, CONNECT_ONE_SHOT)
	add_child(opening_intro)
	music.select("opening")

func finish_opening_intro() -> void:
	opening_intro.hide()
	opening_intro.queue_free()
	opening_intro = null
	start_selected_chapter(1)
	music.select(music_cue())

func start_selected_chapter(chapter: int) -> void:
	title_menu.hide()
	title_menu.set_process(false)
	if chapter == 1:
		use()
		return
	title_screen = false
	forged = true
	bridgehook = chapter >= 3
	ink_guard = chapter >= 4
	if chapter >= 5:
		equip_vault_fittings()
	match chapter:
		2: start_ironwood()
		3: start_empty_wells()
		4: start_ledger_vault()
		5: start_flint_keep()
		6:
			feather_spring = true
			start_side_b()

func finish_chapter_five() -> void:
	start_side_b()

func start_side_b() -> void:
	chapter_five = false
	chapter_six = true
	health = health_capacity()
	step = "tower_crossing"
	enter("clock_approach", Vector2(58, 123))
	say_scene("tower_arrival")

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if not chapter_six or paused or complete or not dialogue.is_empty():
		return
	spring_window = maxf(0.0, spring_window - delta)
	walkman_cd = maxf(0.0, walkman_cd - delta)
	match step:
		"moth_fight":
			tick_moth(delta)
		"cocoon_pickup":
			if ray.distance_to(moth_perch()) <= 17.0:
				cocoon = true
				step = "clutch_access"
				announce("Clockwork cocoon collected", "loot")
		"return_countdown":
			portal_time = maxf(0.0, portal_time - delta)
			if portal_time <= 0.0:
				step = "stop_clutch"
				enter("clutch_room", Vector2(156, 125))
				announce("The crossing closed. Pull the clutch to retry.", "interact")
		"story_complete", "annex_complete":
			complete = true
			tone.play("clear")
		"annex_charge":
			tick_ratchet_charge(delta)

func toggle_walkman() -> void:
	if room not in ["clock_approach", "clock_chamber", "clutch_room"] or walkman_cd > 0.0:
		return
	if room == "clock_approach" and past and ray.x > 152.0 and ray.x < 260.0:
		announce("Reach solid ground before changing eras", "interact")
		return
	past = not past
	walkman_cd = 0.38
	announce("Walkman: earlier tower" if past else "Walkman: present tower", "bell")

func blocked(point: Vector2) -> bool:
	if super.blocked(point):
		return true
	match room:
		"clock_approach":
			return point.x > 152.0 and point.x < 260.0 and (not past or absf(point.y - 123.0) > 14.0)
		"clutch_room":
			if step == "return_countdown" and point.x >= 224.0 and point.x <= 255.0:
				return absf(point.y - 94.0) > 14.0
			return point.x >= 224.0 and step == "stop_clutch"
		"return_shop":
			return Rect2(30, 66, 87, 34).has_point(point) or Rect2(245, 66, 103, 34).has_point(point)
		"ratchet_annex":
			return point.x > 152.0 and point.x < 260.0 and (not annex_bridge or absf(point.y - 123.0) > 14.0)
	return false

func arms_ready() -> bool:
	return chapter_six or super.arms_ready()

func target() -> Vector2:
	match step:
		"tower_crossing": return TOWER_DOOR
		"moth_intro": return MOTH_INTRO
		"clutch_access": return CLUTCH_DOOR
		"stop_clutch": return CLUTCH
		"return_countdown": return RETURN_PORTAL
		"end_tape": return SHOP_COUNTER
		"craft_ratchet": return ANNEX_BENCH
		"annex_cache": return ANNEX_CACHE
	return super.target()

func use() -> void:
	if not chapter_six or paused or complete or not dialogue.is_empty():
		super.use()
		return
	if ray.distance_to(target()) > 22.0:
		return
	match step:
		"tower_crossing":
			step = "moth_intro"
			past = false
			enter("clock_chamber", Vector2(49, 141))
		"moth_intro":
			step = "moth_fight"
			say_scene("moth_intro")
		"clutch_access":
			step = "stop_clutch"
			past = false
			enter("clutch_room", Vector2(53, 145))
			say_scene("clutch_meeting")
		"stop_clutch":
			if not past:
				announce("Play the earlier tower with T first", "interact")
				return
			step = "return_countdown"
			portal_time = 18.0
			announce("Clutch stopped. Take the upper passage home.", "clear")
		"return_countdown":
			step = "end_tape"
			past = false
			enter("return_shop", Vector2(82, 147))
			say_scene("shop_return")
		"end_tape":
			step = "story_complete"
			say_scene("last_recording")
		"craft_ratchet":
			cocoon = false
			ratchet = true
			step = "annex_charge"
			say_scene("ratchet_fitted")
		"annex_cache":
			scrap += 3
			step = "annex_complete"
			announce("Hidden clockwork cache recovered", "loot")

func strike() -> void:
	var ready := attack_time <= 0.0
	var sprung := spring_window > 0.0
	super.strike()
	if not ready or attack_time <= 0.0 or step != "moth_fight":
		return
	if moth_state != "open" or not aimed_at(moth_perch(), 45.0 if sprung else 35.0, -0.18):
		return
	if past != moth_in_past():
		show_slash_contact(moth_perch(), true)
		announce("Play the other era with T", "interact")
		return
	show_slash_contact(moth_perch())
	moth_hp -= 1
	tone.play("hit")
	if moth_hp == 0:
		step = "cocoon_pickup"
		announce("Minute Moth defeated", "clear")
	else:
		moth_round += 1
		next_moth_round()

func moth_perch() -> Vector2:
	return CLOCK_PADS[moth_round % CLOCK_PADS.size()]

func moth_in_past() -> bool:
	return moth_round % 2 == 0

func tick_moth(delta: float) -> void:
	moth_time -= delta
	if moth_time > 0.0:
		return
	match moth_state:
		"rest":
			moth_state = "tell"
			moth_time = 1.10 if moth_hp > 1 else 0.85
			moth_shadow = ray
			tone.play("charge")
		"tell":
			moth_state = "hit"
			moth_time = 0.18
			if ray.distance_to(moth_shadow) < 29.0 and guard_time <= 0.0:
				hurt()
		"hit":
			moth_state = "open"
			moth_time = 3.65
			announce("Earlier tower: press T to match" if moth_in_past() and not past else (
				"Present tower: press T to match" if not moth_in_past() and past else "Minute Moth exposed. Strike!"
			), "guard")
		"open":
			next_moth_round()

func next_moth_round() -> void:
	moth_state = "rest"
	moth_time = 0.72

func hurt() -> void:
	if step != "moth_fight":
		super.hurt()
		return
	if invulnerable > 0.0:
		return
	health -= 1
	invulnerable = 0.90
	tone.play("hurt")
	if health > 0:
		return
	health = health_capacity()
	past = false
	moth_hp = 3
	moth_round = 0
	moth_state = "rest"
	moth_time = 1.15
	enter("clock_chamber", Vector2(59, 146))
	say_scene("moth_retry")

func open_ratchet_annex() -> void:
	complete = false
	step = "craft_ratchet"
	enter("ratchet_annex", Vector2(48, 146))

func tick_ratchet_charge(delta: float) -> void:
	if not Input.is_action_pressed("strike"):
		charge_time = 0.0
		return
	charge_time += delta
	if charge_time >= 0.45 and aimed_at(Vector2(194, 124), 66.0, 0.65):
		annex_bridge = true
		step = "annex_cache"
		announce("Beam rewound. The hidden cache is across.", "clear")

func room_background() -> Texture2D:
	return TOWER_ART[room] if chapter_six else super.room_background()

func room_title() -> String:
	match room:
		"clock_approach": return "CROWN ENGINE TOWER  /  BROKEN LANDING"
		"clock_chamber": return "CROWN ENGINE TOWER  /  CLOCK CHAMBER"
		"clutch_room": return "CROWN ENGINE TOWER  /  MAIN CLUTCH"
		"return_shop": return "MELAKA  /  CLOSING TIME, 1997"
		"ratchet_annex": return "BONUS  /  CLOCKWORK ANNEX"
	return super.room_title()

func objective_text() -> String:
	match step:
		"tower_crossing": return "CHAPTER 6  /  Press T to restore the landing and cross."
		"moth_intro": return "Investigate the shadow in the clock chamber."
		"moth_fight":
			if moth_state == "open":
				return "Wrong era. Press T." if past != moth_in_past() else "Minute Moth exposed. Strike!"
			return "Dodge the shadow before it lands."
		"cocoon_pickup": return "Recover the clockwork cocoon."
		"clutch_access": return "Take the door to the clutch room."
		"stop_clutch": return "Press T for the earlier era, then pull the clutch."
		"return_countdown": return "Take the upper passage to the crossing.  %02ds" % ceili(portal_time)
		"end_tape": return "Play the cassette at the shop counter."
		"story_complete": return "THE END  /  THE LAST TAPE TO GRIMHOLLOW"
		"craft_ratchet": return "Craft the Rewind Ratchet from the clockwork cocoon."
		"annex_charge": return "Face the loose beam and hold Z to rewind it."
		"annex_cache": return "Cross the restored beam to the clockwork cache."
		"annex_complete": return "CLOCKWORK CACHE RECOVERED"
	return super.objective_text()

func controls_text() -> String:
	if chapter_six:
		return "WASD Move  E Use  Z Swing  X Dodge  C Guard  T Walkman"
	return super.controls_text()

func gear_text() -> String:
	return "Rewind Ratchet" if ratchet else super.gear_text()

func draw_completion() -> void:
	match step:
		"story_complete":
			draw_card("The End", "E  Title screen     R  Clockwork annex")
		"annex_complete":
			draw_card("Clockwork cache recovered", "Press E for the title screen.")
		_:
			super.draw_completion()

func draw_hud() -> void:
	super.draw_hud()
	if step == "moth_fight":
		box(Rect2(324, 19, 45, 5), Color("#563747"))
		box(Rect2(325, 20, 14 * moth_hp, 3), CLOCK_COLOR)
	elif room in ["clock_approach", "clock_chamber", "clutch_room"]:
		label_at(Vector2(313, 24), "EARLIER" if past else "PRESENT", 8, CLOCK_COLOR)

func draw_room_objects() -> void:
	if not chapter_six:
		super.draw_room_objects()
		return
	match room:
		"clock_approach":
			if past:
				draw_crossing(152, 260, Vector2(213, 123), true)
			else:
				for x in [164, 232]:
					box(Rect2(x, 113, 17, 20), Color("#aa89a7"))
			draw_door(TOWER_DOOR)
		"clock_chamber":
			draw_clock_chamber()
		"clutch_room":
			draw_clutch()
		"return_shop":
			draw_tape(Vector2(306, 82))
		"ratchet_annex":
			if annex_bridge:
				draw_crossing(152, 260, Vector2(194, 123), true)
			else:
				draw_line(Vector2(182, 140), Vector2(208, 99), GOLD, 5.0)
				if charge_time > 0.0:
					box(Rect2(172, 139, minf(44.0, charge_time * 98.0), 3), CLOCK_COLOR)
			if step == "annex_cache":
				draw_pickup(ANNEX_CACHE, GOLD)
	draw_marker(target())

func draw_clock_chamber() -> void:
	if step == "moth_fight":
		if moth_state in ["tell", "hit"]:
			var color := EMBER if moth_state == "hit" else CLOCK_COLOR
			draw_arc(moth_shadow, 29.0, 0.0, TAU, 20, color, 2.0)
			draw_arc(moth_shadow, 19, 0.0, TAU, 16, color, 1.0)
		if moth_state == "open":
			label_at(moth_perch() + Vector2(-15, 13), "EARLIER" if moth_in_past() else "PRESENT", 8, CLOCK_COLOR)
	elif step == "cocoon_pickup":
		draw_pickup(moth_perch(), CLOCK_COLOR)
	elif step == "clutch_access":
		draw_door(CLUTCH_DOOR)

func draw_clutch() -> void:
	draw_arc(CLUTCH, 10, 0.0, TAU, 16, GOLD if past else CLOCK_COLOR, 2.0)
	draw_line(CLUTCH - Vector2(0, 4), CLUTCH + Vector2(7, -12), GOLD, 3)
	if step == "stop_clutch":
		draw_barrier(225, 66, 187)
	else:
		draw_barrier(225, 66, 79)
		draw_barrier(225, 108, 187)
		box(Rect2(224, 82, 31, 25), Color("#695975"))
		draw_arc(RETURN_PORTAL - Vector2(0, 7), 12, 0, TAU, 16, CLOCK_COLOR, 3)

func draw_cast() -> void:
	if not chapter_six:
		super.draw_cast()
		return
	if room in ["clock_approach", "clutch_room", "ratchet_annex"]:
		draw_actor(BRAKKA, Vector2(59, 110), false)
	if step == "moth_fight" and moth_state in ["tell", "open"]:
		var aligned := past == moth_in_past()
		var shade := Color.WHITE if aligned else Color(0.70, 0.68, 0.90, 0.48)
		draw_actor(MOTH, moth_perch(), false, shade, 2.0, sin(time * 9.0) * 2.0)
	draw_ray()
