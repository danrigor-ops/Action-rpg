extends "res://scripts/game.gd"

const IRONWOOD_BACKGROUNDS := {
	"ironwood": preload("res://art/ironwood.png"),
	"tram": preload("res://art/tram.png"),
	"depot": preload("res://art/depot.png"),
	"signal": preload("res://art/signal.png"),
}
const IRONWOOD_TITLES := {
	"ironwood": "IRONWOOD ROAD  /  FREIGHT SIDING",
	"tram": "IRONWOOD ROAD  /  MOVING FREIGHT TRAM",
	"depot": "SPLITRAIL DEPOT  /  TOLL PLATFORM",
	"signal": "SPLITRAIL DEPOT  /  SIGNAL GORGE",
}
const BRAMBLE = preload("res://art/bramble.png")
const TWINS = preload("res://art/twins.png")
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

func _ready() -> void:
	super._ready()
	bind_key("hook", KEY_B)
	bind_key("start_ironwood", KEY_2)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("start_ironwood") and title_screen and not event.is_echo():
		title_screen = false
		step = "ironwood_gate"
		forged = true
		ward_cart.y -= 36
		enter("ward", Vector2(303, 115))
		start_ironwood()
		return
	if event.is_action_pressed("hook") and not event.is_echo() and not paused and not complete and dialogue.is_empty():
		throw_hook()
		return
	super._input(event)

func finish_chapter_one() -> void:
	step = "ironwood_gate"
	say([
		["BRAKKA", "Shortcut open. Also, the city gates just slammed shut."],
		["RAY", "Was that the foreman's doing?"],
		["BRAKKA", "Royal orders. We'll take the freight tram through\nIronwood. It only needs two small repairs."],
		["RAY", "You said that about the lift."],
	])

func start_ironwood() -> void:
	chapter_two = true
	step = "tram_parts"
	enter("ironwood", Vector2(39, 125))
	spawn_imp(Vector2(211, 111), 3)
	say([
		["BRAKKA", "The drive belt's under that freight cart. Give it\na shove with the Steam Pommel."],
		["BRAKKA", "As for the valve wheel, the bramble imp has it.\nTold me it needed a steering wheel for its tree."],
	])

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if not chapter_two or paused or complete or not dialogue.is_empty():
		return
	hook_time = maxf(0.0, hook_time - delta)
	if step == "ironwood_clear":
		finish_chapter_two()
		return
	match step:
		"tram_parts":
			if imp_hp > 0:
				tick_imp(delta)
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
			return point.x > 162 and point.x < 278 and (not bridge_open or absf(point.y - WINCH.y) > 13)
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
	if ray.distance_to(target()) > 22.0:
		return
	match step:
		"ironwood_gate":
			start_ironwood()
		"repair_tram":
			step = "ride_tram"
			health = MAX_HEALTH
			enter("tram", Vector2(132, 133))
			spawn_imp(Vector2(300, 128), 2, 1.0)
			say([
				["BRAKKA", "New belt, new valve. That's all it took."],
				["RAY", "What about brakes?"],
				["BRAKKA", "I'm testing those when we get there. Keep the\nbramble imps off the deck!"],
			])
			tone.play("craft")
		"toll_intro":
			step = "toll_fight"
			twins_time = 1.35
			say([
				["TROLL ON THE LEFT", "Passenger fare. One ogre, one very small ogre."],
				["TROLL ON THE RIGHT", "And a second fare for listening to him explain it."],
				["BRAKKA", "Ring that bell when they're winding up. They'll\nboth turn to see who's skipping the queue."],
			])
		"toll_fight":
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
			say([
				["BRAKKA", "I fitted the toll hook to your blade. Press B to\ngrab a distant handle or pull light loot."],
				["RAY", "Did they charge us for the hook?"],
				["BRAKKA", "They charged each other."],
			])
			tone.play("craft")
		"leave_depot":
			step = "bridge"
			enter("signal", Vector2(97, 125))
			say([["BRAKKA", "Aim across the gorge and hook the brass ring.\nThat should release the footbridge."]])
		"read_plans":
			step = "gorrin"
			say([
				["RAY", "Reservoir plan. This could supply the wells."],
				["BRAKKA", "That's Mum's handwriting. It says the crown\ncancelled it to pay for the engine."],
				["VOICE", "You're standing on my survey line."],
			])
		"gorrin":
			step = "ironwood_clear"
			say([
				["SIR GORRIN", "Sir Gorrin Vale. I marked that line twenty years\nago. The king sent me to bring you to the palace."],
				["RAY", "If you knew the reservoir was here, why didn't\nyou finish it?"],
				["SIR GORRIN", "Because I followed orders. Keep the plans.\nI never saw you at this crossing."],
			])

func arms_ready() -> bool:
	return chapter_two or super.arms_ready()

func strike() -> void:
	var was_ready := attack_time == 0 and evade_time == 0
	super.strike()
	if not chapter_two or not was_ready or attack_time == 0:
		return
	if step in ["tram_parts", "ride_tram"] and imp_hp > 0 and imp_state != "boarding" and aimed_at(imp, 29.0, -0.10):
		hit_imp(1)
	elif step == "toll_fight" and aimed_at(twins, 35.0, -0.12):
		if twins_state != "open" or twins_hits >= 2:
			announce("Buckle covered. Watch for the bell.", "guard")
			return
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
		health = MAX_HEALTH
		enter("depot", Vector2(74, 130))
		say([["RAY", "Those brakes work quite well."], ["BRAKKA", "That was the uphill bit."]])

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
				tone.play("charge")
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
	health = MAX_HEALTH
	match step:
		"tram_parts":
			enter("ironwood", Vector2(49, 123))
			spawn_imp(Vector2(211, 111), 3)
			say([["BRAKKA", "Get up, Ray. That imp's still charging for parking."]])
		"ride_tram":
			enter("tram", Vector2(132, 133))
			tram_boarders = 0
			spawn_imp(Vector2(300, 128), 2, 1.15)
			say([["BRAKKA", "Try again. They'll flash before they lunge."]])
		"toll_fight":
			enter("depot", Vector2(162, 145))
			twins = TWIN_HOME
			twins_state = "rest"
			twins_hp = 4
			twins_hits = 0
			twins_time = 1.6
			say([["BRAKKA", "Stay near the bell. Ring it while they wind up."]])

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
			return "Go to the carriage bell. Ring it when the Twins wind up."
		"toll_loot": return "Collect the bent toll-bar hook."
		"forge_hook": return "Craft the Bridgehook at Brakka's depot bench."
		"leave_depot": return "Follow the east tracks to the signal gorge."
		"bridge": return "Face the brass ring across the gorge and press B."
		"read_plans": return "Cross the bridge and inspect the reservoir plans."
		"gorrin": return "Speak to the knight by the survey marker."
		"ironwood_clear": return "CHAPTER 2 COMPLETE  /  RESERVOIR PLANS FOUND"
	return super.objective_text()

func controls_text() -> String:
	if bridgehook:
		return "WASD Move    E Use    Z Swing    X Dodge    C Guard    V Steam    B Hook"
	return super.controls_text()

func gear_text() -> String:
	return "Bridgehook" if bridgehook else super.gear_text()

func draw_title() -> void:
	super.draw_title()
	box(Rect2(65, 121, 254, 47), Color("#251e2d"))
	center_at(133, "A Stranger in the Furnace  /  The Ironwood Road", 9, MINT)
	center_at(158, "E  Start at Melaka       2  Play Chapter 2", 11)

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
			draw_cart(TRAM_CART - Vector2(0, 36) if cart_pushed else TRAM_CART)
			if step == "tram_parts" and not cart_pushed and aimed_at(TRAM_CART, 58.0, 0.62):
				draw_action_hint(TRAM_CART, "V")
			if cart_pushed and not belt:
				draw_pickup(TRAM_CART, GOLD)
			if imp_state == "down" and not valve_wheel:
				draw_pickup(imp, MINT)
		"tram":
			draw_tram_motion()
		"depot":
			draw_toll_bell()
			if step == "toll_loot":
				draw_pickup(twins, GOLD)
			if step == "leave_depot":
				draw_door(SIGNAL_DOOR)
		"signal":
			draw_signal()
	draw_marker(target())

func draw_toll_bell() -> void:
	box(Rect2(TOLL_BELL - Vector2(7, 5), Vector2(14, 10)), INK)
	box(Rect2(TOLL_BELL - Vector2(5, 9), Vector2(10, 9)), Color("#b88157"))
	box(Rect2(TOLL_BELL - Vector2(8, 2), Vector2(16, 3)), GOLD)
	box(Rect2(TOLL_BELL - Vector2(1, -1), Vector2(3, 3)), CREAM)
	if step == "toll_fight" and twins_state == "tell":
		draw_arc(TOLL_BELL, 12 + sin(time * 8) * 2.0, 0.0, TAU, 14, GOLD, 1.0)

func draw_tram_motion() -> void:
	for i in range(16):
		var x := fposmod(i * 61.0 - time * (112.0 + i % 3 * 19.0), 356.0) + 13.0
		var y: int = [69, 74, 180, 188][i % 4]
		box(Rect2(Vector2(x, y).round(), Vector2(4 + i % 6, 1)), Color("#9caa79"))
	if imp_state == "boarding":
		var position := imp.round()
		draw_arc(position, 11 + sin(time * 10) * 3.0, 0, TAU, 12, GOLD, 1)
		label_at(position - Vector2(8, 13), "!", 10, GOLD)

func draw_signal() -> void:
	if bridge_open:
		box(Rect2(159, 111, 123, 28), INK)
		box(Rect2(160, 113, 121, 24), Color("#74554b"))
		for x in range(161, 282, 7):
			box(Rect2(x, 115, 1, 20), Color("#493943"))
			box(Rect2(x + 1, 115, 1, 20), Color("#a67b61"))
		box(Rect2(159, 111, 123, 2), GOLD)
		box(Rect2(159, 137, 123, 2), GOLD)
	else:
		draw_line(Vector2(161, 112), Vector2(220, 114), Color("#70574d"), 2.0)
		draw_pickup(WINCH, GOLD)
		draw_arc(WINCH, 8, 0, TAU, 12, GOLD, 1)
		if aimed_at(WINCH, HOOK_RANGE, 0.76):
			draw_action_hint(WINCH, "B")
	if not far_loot_collected:
		draw_pickup(FAR_LOOT, MINT)
	if step == "read_plans":
		box(Rect2(PLANS - Vector2(5, 8), Vector2(11, 8)), INK)
		box(Rect2(PLANS - Vector2(4, 7), Vector2(9, 6)), CREAM)
		box(Rect2(PLANS - Vector2(2, 5), Vector2(4, 1)), Color("#a88268"))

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
	if step in ["tram_parts", "ride_tram"] and imp_hp > 0 and imp_state != "boarding":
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
			"gorrin": draw_actor(GORRIN, KNIGHT, ray.x < KNIGHT.x)
			"imp":
				var tint := Color("#ffd2a3") if imp_state == "tell" and int(time * 18) % 2 == 0 else Color.WHITE
				draw_actor(BRAMBLE, imp, ray.x < imp.x, tint, 1.25)
				if imp_state == "tell":
					label_at(imp - Vector2(2, 21), "!", 9, GOLD)
			"twins":
				var tint := Color("#ffd2aa") if twins_state == "tell" and int(time * 18) % 2 == 0 else Color.WHITE
				draw_actor(TWINS, twins, false, tint, 2.0)
				if twins_state == "open":
					label_at(twins - Vector2(16, 42), "OPEN!", 9, GOLD)
	draw_hook_line()

func draw_hook_line() -> void:
	if hook_time > 0.0:
		var visible_end := hook_start.lerp(hook_end, minf(1.0, (0.32 - hook_time) * 15.0))
		draw_line(hook_start.round(), visible_end.round(), MINT, 2.0)
		draw_arc(visible_end, 4, 0.0, 4.8, 8, GOLD, 2.0)
