extends "res://scripts/game.gd"

const IRONWOOD_BACKGROUNDS := {
	"ironwood": preload("res://art/chapter2/ironwood.png"),
	"tram": preload("res://art/chapter2/tram.png"),
	"depot": preload("res://art/chapter2/depot.png"),
	"signal": preload("res://art/chapter2/signal.png"),
}
const IRONWOOD_TITLES := {
	"ironwood": "IRONWOOD ROAD  /  FREIGHT SIDING",
	"tram": "IRONWOOD ROAD  /  MOVING FREIGHT TRAM",
	"depot": "SPLITRAIL DEPOT  /  TOLL PLATFORM",
	"signal": "SPLITRAIL DEPOT  /  SIGNAL GORGE",
}
const BRAMBLE = preload("res://art/bramble.png")
const IRONWOOD_CAST = preload("res://art/chapter2/cast.png")
const IRONWOOD_PROPS = preload("res://art/chapter2/props.png")
const IRONWOOD_STORY = preload("res://scripts/ironwood_story.gd")
const IronwoodEcho = preload("res://scripts/ironwood_echo.gd")
const ECHO_CHEST = preload("res://art/props/spritecook/chest_closed.png")
const ECHO_CHEST_OPEN = preload("res://art/props/spritecook/chest_open.png")
const IRONWOOD_CAST_CELL := Vector2(56, 53)
const IRONWOOD_PROP_CELL := Vector2(38, 34)
const IRONWOOD_CRATE = preload("res://art/props/spritecook/crate_intact.png")
const IRONWOOD_BARREL = preload("res://art/props/spritecook/barrel.png")
const IRONWOOD_PROPS_ORDER := {
	"bell": 0, "belt": 1, "valve": 2, "hook": 3, "winch": 4, "signal_box": 5, "plans": 6, "bench": 7,
}
const IRONWOOD_PORTRAITS := {
	"SIR GORRIN": 9, "TROLL ON THE LEFT": 10, "TROLL ON THE RIGHT": 11,
}
const GORRIN = preload("res://art/gorrin.png")
const ROAD_EXIT := Vector2(353, 115)
const TRAM_BENCH := Vector2(78, 107)
const TRAM_CART := Vector2(272, 149)
const TRAM_DECK := Rect2(49, 90, 286, 80)
const TOLL_START := Vector2(113, 130)
const TOLL_BELL := Vector2(179, 141)
const TWIN_HOME := Vector2(226, 128)
const DEPOT_BENCH := Vector2(46, 145)
const SIGNAL_DOOR := Vector2(352, 132)
const WINCH := Vector2(232, 125)
const FAR_LOOT := Vector2(261, 158)
const PLANS := Vector2(313, 115)
const KNIGHT := Vector2(315, 151)
const HOOK_RANGE := 108.0
const ECHO_POST := Vector2(145, 92)
const ECHO_CACHE := Vector2(227, 91)
const ECHO_HEAR := 65.0
const ECHO_MATCH := 25.0
const ECHO_DECK := Rect2(159, 82, 63, 20)
const ECHO_SHELF := Rect2(214, 79, 30, 26)
const ECHO_BUILD := 0.42
const ECHO_DURATION := 6.5

var chapter_two := false
var belt := false
var valve_wheel := false
var cart_pushed := false
var hook_part := false
var bridgehook := false
var bridge_open := false
var far_loot_collected := false
var hook_time := 0.0
var hook_start := Vector2.ZERO
var hook_end := Vector2.ZERO
var imp := Vector2(214, 108)
var imp_state := "idle"
var imp_time := 0.0
var imp_hp := 0
var imp_direction := Vector2.LEFT
var tram_boarders := 0
var twins := TWIN_HOME
var twins_hp := 4
var twins_hits := 0
var twins_state := "rest"
var twins_time := 1.2
var twins_target := Vector2.ZERO
var twins_swing := 0
var bell_ring_at := -10.0
var bridge_lowered_at := -10.0
var echo_listened := false
var echo_cache_taken := false
var echo_start_after_dialogue := false
var echo_started := -10.0
var echo_until := -10.0
var echo_knock_at := -10.0
var echo_next_knock := 0.0
var echo_audio := AudioStreamPlayer.new()

func _ready() -> void:
	super._ready()
	bind_key("hook", KEY_B)
	bind_axis("hook", JOY_AXIS_TRIGGER_RIGHT, 1.0)
	add_child(echo_audio)
	echo_audio.stream = IronwoodEcho.make_knocks()
	echo_audio.volume_db = -34.0

func _input(event: InputEvent) -> void:
	if chapter_two and room == "signal" and event.is_action_pressed("walkman") and not event.is_echo() and not paused and not complete and dialogue.is_empty():
		listen_to_signal()
		return
	if event.is_action_pressed("hook") and not event.is_echo() and not paused and not complete and dialogue.is_empty():
		throw_hook()
		return
	super._input(event)

func scene_lines(beat: String) -> Array:
	if IRONWOOD_STORY.SCENES.has(beat):
		return IRONWOOD_STORY.SCENES[beat]
	return super.scene_lines(beat)

func finish_chapter_one() -> void:
	step = "ironwood_gate"
	say_scene("cinder_departure")

func start_ironwood() -> void:
	chapter_two = true
	step = "tram_parts"
	enter("ironwood", Vector2(39, 125))
	spawn_imp(Vector2(211, 111), 3)
	say_scene("ironwood_arrival")

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if not chapter_two or paused or complete or not dialogue.is_empty():
		return
	hook_time = maxf(0.0, hook_time - delta)
	if room == "signal":
		tick_signal_echo()
	elif echo_audio.playing:
		echo_audio.stop()
	if step == "ironwood_clear":
		finish_chapter_two()
		return
	match step:
		"tram_parts":
			if imp_hp > 0:
				tick_imp(delta)
			elif imp_state == "down":
				imp_time = maxf(0.0, imp_time - delta)
			if not valve_wheel and imp_state == "down" and ray.distance_to(imp) < 15:
				valve_wheel = true
				announce("Valve wheel recovered", "loot")
			if cart_pushed and not belt and ray.distance_to(TRAM_CART) < 15:
				belt = true
				announce("Drive belt recovered", "loot")
			if belt and valve_wheel:
				step = "repair_tram"
		"ride_tram":
			tick_tram(delta)
		"toll_fight":
			tick_twins(delta)
		"toll_loot":
			if ray.distance_to(twins) < 16:
				hook_part = true
				step = "forge_hook"
				announce("Bent toll-bar hook collected", "loot")
		"read_plans":
			if not far_loot_collected and ray.distance_to(FAR_LOOT) < 14:
				claim_signal_scrap()

func finish_chapter_two() -> void:
	complete = true
	tone.play("clear")

func blocked(point: Vector2) -> bool:
	if super.blocked(point):
		return true
	match room:
		"ironwood":
			var cart_at := TRAM_CART - Vector2(0, 36) if cart_pushed else TRAM_CART
			return Rect2(cart_at - Vector2(13, 10), Vector2(26, 20)).has_point(point)
		"tram":
			return not TRAM_DECK.has_point(point)
		"signal":
			if point.x <= 162.0 or point.x >= 278.0:
				return false
			if bridge_open and absf(point.y - WINCH.y) <= 13.0:
				return false
			return not (has_signal_echo() and time - echo_started >= ECHO_BUILD and on_signal_echo(point))
	return false

func target() -> Vector2:
	match step:
		"ironwood_gate": return ROAD_EXIT
		"repair_tram": return TRAM_BENCH
		"toll_intro": return TOLL_START
		"toll_fight": return TOLL_BELL if twins_state == "tell" else Vector2.INF
		"forge_hook": return DEPOT_BENCH
		"leave_depot": return SIGNAL_DOOR
		"read_plans": return PLANS
		"gorrin": return KNIGHT
	return super.target()

func use() -> void:
	if title_screen or paused or complete or not dialogue.is_empty():
		super.use()
		return
	if not chapter_two and step != "ironwood_gate":
		super.use()
		return
	if room == "signal" and not echo_cache_taken and has_signal_echo() and on_signal_echo(ray) and ray.distance_to(ECHO_CACHE) <= 14.0:
		echo_cache_taken = true
		scrap += 3
		say_scene("signal_echo_cache")
		return
	if ray.distance_to(target()) > 22.0:
		return
	match step:
		"ironwood_gate":
			start_ironwood()
		"repair_tram":
			step = "ride_tram"
			health = health_capacity()
			enter("tram", Vector2(132, 133))
			spawn_imp(Vector2(300, 128), 2, 1.0)
			say_scene("tram_boarding")
			tone.play("craft")
		"toll_intro":
			step = "toll_fight"
			twins_time = 1.35
			say_scene("twins_intro")
		"toll_fight":
			bell_ring_at = time
			twins_state = "open"
			twins_time = 2.65
			twins_hits = 0
			announce("Both heads looked! Strike the toll buckle.", "bell")
		"forge_hook":
			if not hook_part:
				return
			bridgehook = true
			hook_part = false
			step = "leave_depot"
			say_scene("bridgehook_fitted")
			tone.play("craft")
		"leave_depot":
			step = "bridge"
			enter("signal", Vector2(97, 125))
			say_scene("gorge_arrival")
		"read_plans":
			step = "gorrin"
			say_scene("reservoir_plans")
		"gorrin":
			step = "ironwood_clear"
			say_scene("gorrin_meeting")

func arms_ready() -> bool:
	return chapter_two or super.arms_ready()

func strike() -> void:
	var was_ready := attack_time == 0 and evade_time == 0
	super.strike()
	if not chapter_two or not was_ready or attack_time == 0:
		return
	if step in ["tram_parts", "ride_tram"] and imp_hp > 0 and imp_state != "boarding" and aimed_at(imp, 29.0, -0.10):
		show_slash_contact(imp)
		hit_imp(1)
	elif step == "toll_fight" and aimed_at(twins, 35.0, -0.12):
		if twins_state != "open" or twins_hits >= 2:
			show_slash_contact(twins, true)
			announce("Buckle covered. Watch for the bell.", "guard")
			return
		show_slash_contact(twins)
		twins_hp -= 1
		twins_hits += 1
		tone.play("hit")
		if twins_hp == 0:
			step = "toll_loot"
			announce("Fare waived", "clear")
		elif twins_hits >= 2:
			twins_state = "rest"
			twins_time = 0.85
			announce("The Twins switch who's driving.", "interact")

func guard() -> void:
	var was_ready := guard_recovery == 0
	super.guard()
	if chapter_two and was_ready and step in ["tram_parts", "ride_tram"] and imp_state == "tell":
		if aimed_at(imp, 36.0, -0.2):
			hit_imp(2)
			announce("Perfect guard!", "guard")

func steam() -> void:
	var was_ready := steam_recovery == 0
	super.steam()
	if not chapter_two or not was_ready or steam_recovery == 0:
		return
	if step == "tram_parts" and not cart_pushed and aimed_at(TRAM_CART, 58.0, 0.62):
		cart_pushed = true
		announce("Drive belt uncovered", "hit")
	elif step in ["tram_parts", "ride_tram"] and imp_hp > 0 and imp_state != "boarding" and aimed_at(imp, 50.0, 0.54):
		hit_imp(1)

func throw_hook() -> void:
	if not bridgehook or hook_time > 0.0:
		return
	hook_start = ray - Vector2(0, 4)
	hook_time = 0.32
	hook_end = hook_start + facing * HOOK_RANGE
	tone.play("swing")
	if step == "bridge" and aimed_at(WINCH, HOOK_RANGE, 0.76):
		hook_end = WINCH
		bridge_open = true
		bridge_lowered_at = time
		step = "read_plans"
		announce("Bridge lowered", "clear")
	elif step == "read_plans" and not far_loot_collected and aimed_at(FAR_LOOT, HOOK_RANGE, 0.76):
		hook_end = FAR_LOOT
		claim_signal_scrap()

func claim_signal_scrap() -> void:
	far_loot_collected = true
	scrap += 1
	announce("Signal box scrap +1", "loot")

func spawn_imp(point: Vector2, hp: int, arrival: float = 0.0) -> void:
	imp = point
	imp_hp = hp
	imp_time = arrival
	imp_state = "boarding" if arrival > 0 else "idle"

func hit_imp(damage: int) -> void:
	imp_hp = maxi(0, imp_hp - damage)
	imp_state = "down" if imp_hp == 0 else "idle"
	imp_time = 0.39
	tone.play("hit")

func tick_imp(delta: float) -> void:
	imp_time -= delta
	match imp_state:
		"idle":
			if imp_time > 0.0:
				return
			if imp.distance_to(ray) < 31:
				imp_direction = imp.direction_to(ray)
				imp_state = "tell"
				imp_time = 0.54
				tone.play("charge")
			else:
				imp = imp.move_toward(ray, 69.0 * delta)
		"tell":
			if imp_time <= 0.0:
				imp_state = "dash"
				imp_time = 0.18
		"dash":
			var boundary := TRAM_DECK.grow(-4) if room == "tram" else SAFE_AREA.grow(-4)
			imp = (imp + imp_direction * 155.0 * delta).clamp(boundary.position, boundary.end)
			if imp.distance_to(ray) < 15:
				if guard_time > 0 and aimed_at(imp, 24.0, -0.2):
					hit_imp(2)
					announce("Perfect guard!", "guard")
					return
				hurt()
			if imp_time <= 0.0:
				imp_state = "idle"
				imp_time = 0.61

func tick_tram(delta: float) -> void:
	if imp_state == "boarding":
		imp_time -= delta
		if imp_time <= 0.0:
			imp_state = "idle"
		return
	if imp_hp > 0:
		tick_imp(delta)
		return
	imp_time -= delta
	if imp_time > 0.0:
		return
	tram_boarders += 1
	if tram_boarders == 1:
		spawn_imp(Vector2(103, 153), 3, 1.1)
		announce("Another passenger has boarded", "charge")
	else:
		step = "toll_intro"
		health = health_capacity()
		enter("depot", Vector2(74, 130))
		say_scene("tram_arrival")

func tick_twins(delta: float) -> void:
	twins_time -= delta
	match twins_state:
		"rest":
			twins = twins.move_toward(TWIN_HOME, delta * 170.0)
			if twins_time <= 0.0:
				twins = TWIN_HOME
				twins_state = "tell"
				twins_target = ray
				twins_time = 1.85 if twins_hp > 2 else 1.4
				tone.play("twin_knock")
		"tell":
			if twins_time <= 0.0:
				twins_state = "swing"
				twins_time = 0.24
		"swing":
			var in_strike := ray.distance_to(twins_target) < 23.0 if twins_swing % 2 == 0 else twins.distance_to(ray) < 45.0
			if in_strike and guard_time == 0:
				hurt()
			if twins_time <= 0.0:
				twins_swing += 1
				twins_state = "rest"
				twins_time = 0.8
		"open":
			if twins_time <= 0.0:
				twins_state = "rest"
				twins_time = 0.7

func hurt() -> void:
	if not chapter_two:
		super.hurt()
		return
	if invulnerable > 0:
		return
	health -= 1
	invulnerable = 0.9
	tone.play("hurt")
	if health > 0:
		return
	health = health_capacity()
	match step:
		"tram_parts":
			enter("ironwood", Vector2(49, 123))
			spawn_imp(Vector2(211, 111), 3)
			say_scene("siding_retry")
		"ride_tram":
			enter("tram", Vector2(132, 133))
			tram_boarders = 0
			spawn_imp(Vector2(300, 128), 2, 1.15)
			say_scene("tram_retry")
		"toll_fight":
			enter("depot", Vector2(162, 145))
			twins = TWIN_HOME
			twins_state = "rest"
			twins_hp = 4
			twins_hits = 0
			twins_time = 1.6
			say_scene("twins_retry")

func room_background() -> Texture2D:
	return IRONWOOD_BACKGROUNDS[room] if chapter_two else super.room_background()

func room_title() -> String:
	return IRONWOOD_TITLES[room] if chapter_two else super.room_title()

func objective_text() -> String:
	match step:
		"ironwood_gate": return "CHAPTER 2  /  Go east to the Ironwood freight siding."
		"tram_parts":
			if valve_wheel:
				return "Use steam on the freight cart and collect the drive belt."
			if belt:
				return "Take back Brakka's valve wheel from the bramble imp."
			return "Find the drive belt under the cart and the imp's valve wheel."
		"repair_tram": return "E at the bench: fit the drive belt and valve wheel."
		"ride_tram": return "Keep the bramble imps off the freight tram.  %d / 2" % tram_boarders
		"toll_intro": return "Speak to the tollkeepers on the platform."
		"toll_fight":
			if twins_state == "open":
				return "Strike the exposed toll buckle."
			if twins_state == "tell":
				return "They're winding up. Ring the carriage bell now!"
			return "Get to the carriage bell before the Twins wind up."
		"toll_loot": return "Collect the bent toll-bar hook."
		"forge_hook": return "Craft the Bridgehook at Brakka's depot bench."
		"leave_depot": return "Follow the east tracks to the signal gorge."
		"bridge": return "Face the brass ring across the gorge and press B."
		"read_plans": return "Cross the bridge and inspect the reservoir plans."
		"gorrin": return "Speak to the knight by the survey marker."
		"ironwood_clear": return "CHAPTER 2 COMPLETE  /  RESERVOIR PLANS FOUND"
	return super.objective_text()

func controls_text() -> String:
	if chapter_two and room == "signal":
		return "WASD Move   E Use   B Hook   T Walkman"
	if bridgehook:
		return "WASD Move    E Use    Z Swing    X Dodge    C Guard    V Steam    B Hook"
	return super.controls_text()

func gear_text() -> String:
	return "Bridgehook" if bridgehook else super.gear_text()

func draw_completion() -> void:
	if chapter_two:
		draw_card("Chapter 2 complete", "Reservoir plans recovered. Press E for the title.")
	else:
		super.draw_completion()

func draw_hud() -> void:
	super.draw_hud()
	if step == "toll_fight":
		box(Rect2(324, 19, 45, 5), Color("#563747"))
		box(Rect2(325, 20, 11 * twins_hp, 3), GOLD)

func draw_room_objects() -> void:
	if not chapter_two:
		super.draw_room_objects()
		if step == "ironwood_gate":
			draw_door(ROAD_EXIT)
		return
	match room:
		"ironwood":
			draw_ironwood_scenery(IRONWOOD_CRATE, Vector2(42, 73))
			draw_ironwood_scenery(IRONWOOD_BARREL, Vector2(62, 72))
			draw_ironwood_prop("bench", TRAM_BENCH, 1.0)
			draw_chapter_prop(Art.CART, TRAM_CART - Vector2(0, 36) if cart_pushed else TRAM_CART, Vector2(55, 44))
			draw_rail_air(0.5)
			if step == "tram_parts" and not cart_pushed and aimed_at(TRAM_CART, 58.0, 0.62):
				draw_action_hint(TRAM_CART, "V")
			if cart_pushed and not belt:
				draw_ironwood_prop("belt", TRAM_CART, 0.92, true)
			if imp_state == "down" and not valve_wheel:
				draw_ironwood_prop("valve", imp, 0.96, true)
		"tram":
			draw_tram_motion()
		"depot":
			draw_ironwood_scenery(IRONWOOD_CRATE, Vector2(27, 73))
			draw_ironwood_scenery(IRONWOOD_BARREL, Vector2(355, 73))
			draw_toll_bell()
			if step == "toll_loot":
				draw_ironwood_prop("hook", twins, 0.90, true)
			if step == "leave_depot":
				draw_chapter_prop(Art.DOOR, SIGNAL_DOOR - Vector2(0, 7), Vector2(45, 45))
		"signal":
			draw_signal()
	draw_marker(target())

func draw_ironwood_scenery(sprite: Texture2D, foot: Vector2) -> void:
	draw_texture(sprite, (foot - Vector2(sprite.get_width() * 0.5, sprite.get_height())).round())

func draw_ironwood_prop(prop: String, at: Vector2, scale_factor: float = 1.0, bob: bool = false, tilt: float = 0.0) -> void:
	var index: int = IRONWOOD_PROPS_ORDER[prop]
	var source := Rect2(Vector2(index % 4, floori(index / 4.0)) * IRONWOOD_PROP_CELL, IRONWOOD_PROP_CELL)
	var offset := Vector2(0, roundf(2.0 * sin(time * 5.8))) if bob else Vector2.ZERO
	var size := (IRONWOOD_PROP_CELL * scale_factor).round()
	draw_set_transform((at + offset).round(), tilt)
	draw_texture_rect_region(IRONWOOD_PROPS, Rect2((-size * 0.5).round(), size), source)
	draw_set_transform(Vector2.ZERO)

func draw_toll_bell() -> void:
	var age := time - bell_ring_at
	var rock := sin(age * 30.0) * (1.0 - age / 0.70) * 0.23 if age < 0.70 else 0.0
	draw_ironwood_prop("bell", TOLL_BELL - Vector2(0, 7), 0.97, false, rock)
	if step == "toll_fight" and twins_state == "tell":
		draw_arc(TOLL_BELL, 12 + sin(time * 8) * 2.0, 0.0, TAU, 14, GOLD, 1.0)
	if age < 0.72:
		for ring in range(3):
			var grow := clampf((age - ring * 0.12) / 0.48, 0.0, 1.0)
			if grow > 0:
				draw_arc(TOLL_BELL - Vector2(0, 6), 10 + 27 * grow, -2.86, -0.29, 12, Color(CREAM, 1.0 - grow), 1.0)

func draw_rail_air(speed: float) -> void:
	for i in range(14):
		var x := fposmod(i * 81.0 - time * speed * (9.0 + (i % 3) * 3.0), 348.0) + 18.0
		var y := float([70, 73, 176, 186][i % 4]) + sin(time + i) * 4.0
		box(Rect2(Vector2(x, y).round(), Vector2(2 + i % 3, 1)), Color("#d69b5b80"))

func draw_tram_motion() -> void:
	draw_rail_air(11.0)
	for i in range(16):
		var x := fposmod(i * 61.0 - time * (112.0 + i % 3 * 19.0), 356.0) + 13.0
		var y: int = [69, 74, 180, 188][i % 4]
		box(Rect2(Vector2(x, y).round(), Vector2(4 + i % 6, 1)), Color("#9caa79"))
	if imp_state == "boarding":
		var position := imp.round()
		draw_arc(position, 11 + sin(time * 10) * 3.0, 0, TAU, 12, GOLD, 1)
		label_at(position - Vector2(8, 13), "!", 10, GOLD)

func on_signal_echo(at: Vector2) -> bool:
	return ECHO_DECK.has_point(at) or ECHO_SHELF.has_point(at)

func has_signal_echo() -> bool:
	return echo_started >= 0.0 and (time < echo_until or (ray.x > 162 and on_signal_echo(ray)))

func can_hear_signal() -> bool:
	return ray.x <= 162 and ray.distance_to(ECHO_POST) <= ECHO_HEAR

func tick_signal_echo() -> void:
	if echo_start_after_dialogue:
		echo_start_after_dialogue = false
		restore_signal_echo()
	if echo_started >= 0.0 and not has_signal_echo():
		# Never remove the floor under Ray; expire it only after he reaches the bank.
		echo_started = -10.0
	if echo_cache_taken or has_signal_echo() or not can_hear_signal():
		return
	if time >= echo_next_knock:
		echo_knock_at = time
		echo_next_knock = time + 3.0
		var distance := clampf(ray.distance_to(ECHO_POST) / ECHO_HEAR, 0.0, 1.0)
		echo_audio.volume_db = lerpf(-16.0, -34.0, distance)
		echo_audio.play()

func listen_to_signal() -> void:
	if not can_hear_signal():
		return
	var close := ray.distance_to(ECHO_POST) <= ECHO_MATCH
	if not echo_listened:
		echo_listened = true
		echo_start_after_dialogue = close
		echo_audio.stop()
		say_scene("signal_echo_knocks")
	elif close:
		restore_signal_echo()
	else:
		announce("The knocks are louder near the north bank.", "interact")

func restore_signal_echo() -> void:
	echo_started = time
	echo_until = time + ECHO_DURATION
	echo_audio.stop()
	echo_audio.volume_db = -19.0
	echo_audio.play()

func draw_signal_echo() -> void:
	var post := ECHO_POST - Vector2(0, 4)
	# A chipped post is the only fixed landmark; no quest arrow or map pin.
	box(Rect2(post - Vector2(4, 8), Vector2(9, 15)), Color("#282331"))
	box(Rect2(post - Vector2(2, 6), Vector2(5, 11)), Color("#6c5c58"))
	box(Rect2(post + Vector2(-2, 0), Vector2(4, 2)), Color("#9a7f66"))
	draw_line(Vector2(150, 94), Vector2(166, 96), Color("#5a595b"), 2)
	draw_line(Vector2(156, 98), Vector2(163, 98), Color("#6a6363"), 1)
	var knock_age := time - echo_knock_at
	if not echo_cache_taken and can_hear_signal() and knock_age >= 0 and knock_age < IronwoodEcho.BEAT * 2.0 + 0.09:
		var beat := fposmod(knock_age, IronwoodEcho.BEAT)
		if beat < 0.09:
			var a := (1.0 - beat / 0.09) * (1.0 - ray.distance_to(ECHO_POST) / (ECHO_HEAR + 9))
			box(Rect2(post - Vector2(1, 10), Vector2(3, 3)), Color(CREAM, a))
			draw_arc(post, 7 + floorf(beat * 65), -2.8, -0.38, 9, Color(MINT, a), 1.0)
	if echo_listened and not has_signal_echo() and can_hear_signal() and ray.distance_to(ECHO_POST) <= ECHO_MATCH:
		draw_action_hint(ECHO_POST, "T")
	if not has_signal_echo():
		return
	var open := smoothstep(0.0, ECHO_BUILD, time - echo_started)
	for n in range(3):
		var part := clampf(open * 1.4 - float(n) * 0.20, 0, 1)
		var center := Vector2(170 + n * 21, 91 + 5.0 * (1.0 - part))
		draw_chapter_prop(Art.BRIDGE, center, Vector2(44, 48), Color(0.76, 0.94, 0.91, part))
	var shelf := Color("#284a4a", open)
	box(Rect2(214, 80, 30, 23), shelf)
	draw_rect(Rect2(214, 80, 30, 23), Color(MINT, 0.54 * open), false)
	var box_sprite := ECHO_CHEST_OPEN if echo_cache_taken else ECHO_CHEST
	var size: Vector2 = box_sprite.get_size()
	draw_texture(box_sprite, (ECHO_CACHE - Vector2(size.x * 0.5, size.y - 2)).round(), Color(0.86, 1, 0.94, open))
	if not echo_cache_taken and on_signal_echo(ray) and ray.distance_to(ECHO_CACHE) <= 14.0:
		draw_action_hint(ECHO_CACHE, "E")

func draw_signal() -> void:
	for n in range(19):
		var x := 168 + (n * 29) % 103
		var y := fposmod(float(n * 43) + time * (7 + n % 4), 142) + 55
		box(Rect2(Vector2(x, y).round(), Vector2(5 + n % 5, 1)), Color("#7fb7bf53"))
	draw_signal_echo()
	if bridge_open:
		for x in [173, 200, 227, 254, 273]:
			draw_chapter_prop(Art.BRIDGE, Vector2(x, WINCH.y), Vector2(48, 52))
		var age := time - bridge_lowered_at
		for i in range(9):
			var drift := age - i * 0.05
			if drift > 0 and drift < 0.45:
				var at := Vector2(162 + i * 14, 136 + fmod(i * 13.0, 7.0) + drift * 21.0)
				box(Rect2(at.round(), Vector2(4 - floori(drift * 6.0), 2)), Color(MINT, (0.45 - drift) * 1.7))
	else:
		draw_line(Vector2(161, 112), Vector2(220, 114), Color("#70574d"), 2.0)
		draw_ironwood_prop("winch", WINCH, 0.90, true)
		draw_arc(WINCH, 8, 0, TAU, 12, GOLD, 1)
		if aimed_at(WINCH, HOOK_RANGE, 0.76):
			draw_action_hint(WINCH, "B")
	if not far_loot_collected:
		draw_ironwood_prop("signal_box", FAR_LOOT, 0.87, true)
	if step == "read_plans":
		draw_ironwood_prop("plans", PLANS - Vector2(0, 7), 0.88, true)

func draw_action_hint(location: Vector2, key: String) -> void:
	box(Rect2(location - Vector2(7, 27), Vector2(15, 12)), INK)
	label_at(location - Vector2(3, 18), key, 9, MINT)

func draw_cast() -> void:
	if not chapter_two:
		super.draw_cast()
		return
	if step == "toll_fight" and twins_state in ["tell", "swing"]:
		var position := twins_target if twins_swing % 2 == 0 else twins
		var radius := 23.0 if twins_swing % 2 == 0 else 45.0
		var circle_color := Color("#ee946077") if twins_state == "tell" else Color("#ffe398cc")
		draw_arc(position, radius, 0.0, TAU, 20, circle_color, 2.0)
	var cast: Array = [[ray, "ray"]]
	if room == "ironwood":
		cast.append([Vector2(63, 102), "brakka"])
	elif step in ["forge_hook", "leave_depot"]:
		cast.append([Vector2(40, 143), "brakka"])
	if step in ["tram_parts", "ride_tram"] and imp_state != "boarding":
		if imp_hp > 0 or (imp_state == "down" and imp_time > 0.0):
			cast.append([imp, "imp"])
	if room == "depot" and step in ["toll_intro", "toll_fight"]:
		cast.append([twins, "twins"])
	if step in ["gorrin", "ironwood_clear"]:
		cast.append([KNIGHT, "gorrin"])
	cast.sort_custom(func(a: Array, b: Array) -> bool: return a[0].y < b[0].y)
	for actor in cast:
		match actor[1]:
			"ray": draw_ray()
			"brakka": draw_actor(BRAKKA, actor[0], false)
			"gorrin":
				draw_cast_frame(IRONWOOD_CAST, IRONWOOD_CAST_CELL, Vector2i(0, 2), KNIGHT, ray.x < KNIGHT.x, Color.WHITE, 18.0)
			"imp":
				var tint := Color("#ffc78d") if imp_state == "tell" and int(time * 18) % 2 == 0 else Color.WHITE
				var pose := ironwood_imp_frame(imp_state)
				var dot := floorf(sin(time * 14.0) * 1.5) if imp_state == "idle" else 0.0
				draw_cast_frame(IRONWOOD_CAST, IRONWOOD_CAST_CELL, Vector2i(pose, 0), imp + Vector2(0, dot), ray.x < imp.x, tint, 16.0)
				if imp_state == "tell":
					label_at(imp - Vector2(2, 25), "!", 9, GOLD)
			"twins":
				var tint := Color("#ffd2aa") if twins_state == "tell" and int(time * 18) % 2 == 0 else Color.WHITE
				var pose := ironwood_twins_frame(twins_state)
				draw_cast_frame(IRONWOOD_CAST, IRONWOOD_CAST_CELL, Vector2i(pose, 1), twins, false, tint, 35.0)
				if twins_state == "open":
					label_at(twins - Vector2(16, 46), "OPEN!", 9, GOLD)
	draw_hook_line()

func draw_hook_line() -> void:
	if hook_time > 0.0:
		var visible_end := hook_start.lerp(hook_end, minf(1.0, (0.32 - hook_time) * 15.0))
		draw_line(hook_start.round(), visible_end.round(), MINT, 2.0)
		draw_arc(visible_end, 4, 0.0, 4.8, 8, GOLD, 2.0)

func ironwood_imp_frame(state: String) -> int:
	match state:
		"tell": return 1
		"dash": return 2
		"down": return 3
		_: return 0

func ironwood_twins_frame(state: String) -> int:
	match state:
		"tell": return 1
		"swing": return 2
		"open": return 3
		_: return 0

func draw_dialogue() -> void:
	super.draw_dialogue()
	if dialogue.is_empty():
		return
	var speaker: String = dialogue.front()[0]
	if not IRONWOOD_PORTRAITS.has(speaker):
		return
	var index: int = IRONWOOD_PORTRAITS[speaker]
	var start := Vector2(index % 4, floori(index / 4.0)) * IRONWOOD_CAST_CELL
	box(Rect2(17, 153, 34, 34), Color("#423447"))
	draw_texture_rect_region(IRONWOOD_CAST, Rect2(17, 153, 34, 34), Rect2(start, IRONWOOD_CAST_CELL))
