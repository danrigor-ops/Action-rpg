extends Node2D

const Tone = preload("res://scripts/tone.gd")
const StoryInterlude = preload("res://scripts/story_interlude.gd")
const TapeTransfer = preload("res://scripts/tape_transfer.gd")
const TAPE_LANDING := Vector2(136, 144)
const STORY = preload("res://scripts/story.gd")
const HERO_IDLE = preload("res://art/cast/ray_idle.png")
const HERO_WALK = preload("res://art/cast/ray_walk.png")
const HERO_COMBAT = preload("res://art/cast/ray_combat.png")
const HERO_CELL := Vector2(40, 32)
const CHAPTER_ONE_PROPS = preload("res://art/chapter1/props.png")
const CHAPTER_ONE_PEOPLE = preload("res://art/chapter1/people.png")
const VARRUK_PORTRAIT = preload("res://art/chapter6/varruk_portrait.png")
const LATE_PORTRAITS = preload("res://art/story/late_portraits.png")
const LATE_FACE_INDEX := {
	"SIR GORRIN": 0, "TROLL ON THE LEFT": 1, "TROLL ON THE RIGHT": 2,
	"WELL KRAKEN": 4, "AUDITOR WYRM": 5, "SIR CRUMBS": 6, "MINUTE MOTH": 7,
}
enum Art {
	TAPE, CLOCK, FRAGMENT, IRON, CART, VALVE, FAN, HATCH,
	RECORDER, PLATE, KEY, PRESSURE_TOOL, HINGE, SCRAP, BLADDER, LUNCH_TIN,
	DOOR, SHUTTER, GAUGE_ON, GAUGE_OFF, PIPES, FURNACE, BRIDGE, POST,
	HEART, EMPTY_HEART, SHARD, CORNER, POINTER, RATIONS, MAP, DECK
}
const CHAPTER_ONE_PORTRAITS := {
	"RAY": 0, "UNCLE": 1, "UNCLE, ON TAPE": 1, "BRAKKA": 2, "BRAKKA, ON TAPE": 2,
	"RATION VENDOR": 3, "DAMA": 6, "DAMA, ON TAPE": 6, "BOILER BASILISK": 7,
}
const LOCAL_CAST = preload("res://art/cast/brakka_uncle.png")
const LOCAL_CELL := Vector2(32, 28)
const KETTLE_CAST = preload("res://art/cast/kettle_mimic.png")
const KETTLE_CELL := Vector2(36, 26)
const BASILISK_CAST = preload("res://art/cast/boiler_basilisk.png")
const BASILISK_CELL := Vector2(88, 54)
const ROOM_NAMES := {
	"shop": "MELAKA  /  1997", "lift": "GRIMHOLLOW  /  FURNACE LIFT",
	"workshop": "CINDER WARD  /  BRAKKA'S WORKSHOP",
	"works": "ROYAL FURNACE WORKS  /  SERVICE BAY",
	"boss": "ROYAL FURNACE WORKS  /  BOILER ROOM",
	"ward": "CINDER WARD  /  MARKET SHORTCUT",
}
const BACKGROUNDS := {
	"shop": preload("res://art/shop.png"), "lift": preload("res://art/lift.png"),
	"workshop": preload("res://art/workshop.png"), "works": preload("res://art/works.png"),
	"boss": preload("res://art/boss.png"), "ward": preload("res://art/ward.png"),
}
const RAY = preload("res://art/ray.png")
const BRAKKA = preload("res://art/brakka.png")
const MIMIC = preload("res://art/mimic.png")
const BASILISK = preload("res://art/basilisk.png")
const INK := Color("#211b2d")
const CREAM := Color("#ffebc0")
const GOLD := Color("#ffc878")
const MINT := Color("#85d9c0")
const SHOP_TEST_DECK := Vector2(78, 109)
const SHOP_CLOCK := Vector2(176, 106)
const SERVICE_RECORDER := Vector2(246, 122)
const WORKBENCH := Vector2(108, 109)
const BRAKKA_SPOT := Vector2(97, 108)
const WORKSHOP_DOOR := Vector2(356, 134)
const CART_HOME := Vector2(240, 126)
const WARD_CART_HOME := Vector2(284, 115)
const BOSS_HOME := Vector2(119, 117)
const FURNACE_MOUTH := Vector2(325, 117)
const VALVE := Vector2(304, 166)
const SAFE_AREA := Rect2(19, 69, 347, 118)
const MAX_HEALTH := 5
const SWING_DURATION := 0.31
const SLASH_DURATION := 0.20
const SLASH_REACH := 28.0
const STORY_PORTRAITS := {
	"RAY": RAY, "BRAKKA": BRAKKA, "BRAKKA, ON TAPE": BRAKKA,
	"UNCLE": preload("res://art/uncle.png"),
	"DAMA": preload("res://art/dama.png"), "VOICE IN THE CELL": preload("res://art/dama.png"),
	"KING VARRUK": preload("res://art/varruk.png"),
	"SIR GORRIN": preload("res://art/gorrin.png"),
	"UNCLE, ON TAPE": preload("res://art/uncle.png"), "DAMA, ON TAPE": preload("res://art/dama.png"),
	"BOILER BASILISK": BASILISK,
	"TROLL ON THE LEFT": preload("res://art/twins.png"), "TROLL ON THE RIGHT": preload("res://art/twins.png"),
	"WELL KRAKEN": preload("res://art/well_kraken.png"),
	"AUDITOR WYRM": preload("res://art/auditor_wyrm.png"), "SIR CRUMBS": preload("res://art/sir_crumbs.png"),
}
const STORY_VIEWS := {
	"first_window": preload("res://art/story/flooded_shop.png"),
	"second_window": preload("res://art/story/flooded_shop_later.png"),
}
const CHAPTER_CARDS := {
	"closing_time": "PROLOGUE  /  CLOSING TIME",
	"workshop_arrival": "CHAPTER 1  /  A STRANGER IN THE FURNACE",
	"ironwood_arrival": "CHAPTER 2  /  THE IRONWOOD ROAD",
	"capital_arrival": "CHAPTER 3  /  THE CITY OF EMPTY WELLS",
	"vault_arrival": "CHAPTER 4  /  THE DRAGON'S FINE PRINT",
	"flint_arrival": "CHAPTER 5  /  THE SIEGE OF FLINT KEEP",
	"tower_arrival": "CHAPTER 6  /  SIDE B",
}
const STORY_INSPECTIONS := {
	"shop": [Vector2(78, 109), "sample_tape", ["tape"]],
	"workshop": [Vector2(171, 118), "workshop_stamp", ["brakka", "leave_shop", "craft", "ward"]],
	"works": [Vector2(58, 169), "factory_returns", ["borrow", "cart", "enter_boss"]],
	"ironwood": [Vector2(112, 164), "freight_manifest", ["repair_tram"]],
	"empty_wells": [Vector2(77, 148), "ration_notice", ["city_bridge", "enter_waterworks"]],
	"ledger_registry": [Vector2(276, 169), "vault_invoice", ["reveal_ledger", "read_ledger", "enter_catwalk"]],
	"flint_intake": [Vector2(285, 169), "first_water", ["enter_flint_court"]],
	"clock_approach": [Vector2(61, 154), "tower_salvage", ["tower_crossing"]],
	"return_shop": [Vector2(92, 163), "return_grille", ["end_tape"]],
}
const OBJECTIVES := {
	"shop_repair": "Test the repair at the left-hand deck.",
	"shop_clock": "Set the shop clock before Uncle leaves.",
	"service_recording": "Check Brakka’s service recorder.",
	"tape": "Test the unlabelled cassette.", "iron": "Grab the tyre iron.",
	"lever": "Pull the red lever before the lift drops.",
	"brakka": "Talk to Brakka by the workbench.", "brakka_armed": "Return to Brakka’s bench.", "mimic": "Defeat Brakka's kettle mimic.",
	"hinge": "Pick up the mimic's hinge.", "leave_shop": "Head to the Royal Furnace Works.",
	"borrow": "Take the pressure tool from the service bench.",
	"cart": "Use steam to push the jammed cart sideways.",
	"enter_boss": "Enter the boiler room.", "boss": "Open the furnace valve and lure the Basilisk into the chute.",
	"bladder": "Pick up the Basilisk's pressure bladder.",
	"return": "Take the service door back to Brakka.",
	"craft": "Craft the Steam Pommel at Brakka's workbench.",
	"ward": "Follow the workshop's side passage.",
	"shortcut": "Use the Steam Pommel to clear the market shortcut.",
	"done": "CHAPTER 1 COMPLETE  /  MARKET SHORTCUT OPEN",
}

var font: Font = ThemeDB.fallback_font
var tone := Tone.new()
var room := "shop"
var step := "shop_repair"
var ray := Vector2(84, 148)
var facing := Vector2.RIGHT
var moving := false
var time := 0.0
var health := MAX_HEALTH
var bonus_hearts := 0
var scrap := 0
var hinge := false
var hinge_intact := false
var bladder := false
var forged := false
var scrap_taken: Array[bool] = [false, false]
const STRIKE_BUFFER := 0.115
var active_gamepad := false
var reduced_motion := false
var strike_buffer := 0.0
var parry_at := Vector2.ZERO
var parry_time := 0.0
var attack_time := 0.0
var swing_facing := Vector2.RIGHT
var slash_contact := 0 # 0: air, 1: hit, 2: blocked
var slash_contact_at := Vector2.ZERO
var evade_time := 0.0
var evade_recovery := 0.0
var guard_time := 0.0
var guard_recovery := 0.0
var invulnerable := 0.0
var steam_time := 0.0
var steam_recovery := 0.0
var steam_origin := Vector2.ZERO
var steam_direction := Vector2.RIGHT
var cart := CART_HOME
var ward_cart := WARD_CART_HOME
var details := ""
var details_time := 0.0
var dialogue: Array = []
var story_scene := ""
var story_page_count := 0
var tape_transfer: TapeTransfer
var story_interlude: StoryInterlude
var interludes_seen: Dictionary = {}
var title_screen := true
var paused := false
var complete := false
var mimic := Vector2(241, 133)
var mimic_health := 3
var mimic_state := "approach"
var mimic_time := 0.0
var mimic_bite := Vector2.RIGHT
var mimic_drop := Vector2.ZERO
var boss := BOSS_HOME
var boss_health := 3
var boss_state := "idle"
var boss_time := 0.0
var boss_direction := Vector2.RIGHT
var boss_aim_locked := false
var valve_open := false

func _ready() -> void:
	add_child(tone)
	bind_key("left", KEY_LEFT, KEY_A)
	bind_key("right", KEY_RIGHT, KEY_D)
	bind_key("up", KEY_UP, KEY_W)
	bind_key("down", KEY_DOWN, KEY_S)
	bind_key("strike", KEY_Z)
	bind_key("dodge", KEY_X)
	bind_key("guard", KEY_C)
	bind_key("steam", KEY_V)
	bind_key("use", KEY_E, KEY_ENTER)
	bind_key("pause_game", KEY_ESCAPE)
	bind_key("motion_setting", KEY_F8)
	bind_pad("left", JOY_BUTTON_DPAD_LEFT)
	bind_pad("right", JOY_BUTTON_DPAD_RIGHT)
	bind_pad("up", JOY_BUTTON_DPAD_UP)
	bind_pad("down", JOY_BUTTON_DPAD_DOWN)
	bind_axis("left", JOY_AXIS_LEFT_X, -1.0)
	bind_axis("right", JOY_AXIS_LEFT_X, 1.0)
	bind_axis("up", JOY_AXIS_LEFT_Y, -1.0)
	bind_axis("down", JOY_AXIS_LEFT_Y, 1.0)
	bind_pad("use", JOY_BUTTON_A)
	bind_pad("strike", JOY_BUTTON_X)
	bind_pad("dodge", JOY_BUTTON_B)
	bind_pad("guard", JOY_BUTTON_Y)
	bind_pad("steam", JOY_BUTTON_RIGHT_SHOULDER)
	bind_pad("pause_game", JOY_BUTTON_START)
	bind_pad("motion_setting", JOY_BUTTON_RIGHT_STICK)

func bind_key(action: StringName, first: Key, second: Key = KEY_NONE) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for code in [first, second]:
		if code == KEY_NONE:
			continue
		var event := InputEventKey.new()
		event.physical_keycode = code
		InputMap.action_add_event(action, event)

func bind_pad(action: StringName, button: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.device = -1
	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)

func bind_axis(action: StringName, axis: JoyAxis, direction: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = direction
	event.device = -1
	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)

func key_copy(value: String) -> String:
	if not active_gamepad:
		return value
	const PAD_WORDS := {"WASD": "Stick", "E": "A", "Z": "X", "X": "B", "C": "Y",
		"V": "RB", "M": "View", "T": "LB", "B": "RT", "G": "LT", "R": "L3"}
	var words := value.split(" ", true)
	for index in words.size():
		words[index] = PAD_WORDS.get(words[index], words[index])
	return " ".join(words)

func request_strike() -> void:
	if not arms_ready():
		return
	# Give chapter-specific attacks (e.g. the Feather Spring cancel) first refusal.
	if attack_time <= 0.0:
		strike()
		if attack_time > 0.0:
			strike_buffer = 0.0
			return
	if 0.0 < maxf(attack_time, evade_time) and maxf(attack_time, evade_time) <= STRIKE_BUFFER:
		strike_buffer = STRIKE_BUFFER

func _input(event: InputEvent) -> void:
	if is_instance_valid(story_interlude):
		story_interlude.handle_input(event)
		return
	if is_instance_valid(tape_transfer):
		tape_transfer.handle_input(event)
		return
	if event.is_echo():
		return
	if event.is_action_pressed("use"):
		if not inspect_story_prop():
			use()
	elif event.is_action_pressed("pause_game") and not title_screen and not complete:
		paused = not paused
		strike_buffer = 0.0
	elif not title_screen and not paused and not complete and dialogue.is_empty():
		if event.is_action_pressed("strike"):
			request_strike()
		elif event.is_action_pressed("dodge"):
			dodge()
		elif event.is_action_pressed("guard"):
			guard()
		elif event.is_action_pressed("steam"):
			steam()

func _physics_process(delta: float) -> void:
	queue_redraw()
	if title_screen:
		time += delta
		return
	if paused or complete or not dialogue.is_empty() or is_instance_valid(tape_transfer) or is_instance_valid(story_interlude):
		return
	time += delta
	parry_time = maxf(0, parry_time - delta)
	attack_time = maxf(0, attack_time - delta)
	evade_time = maxf(0, evade_time - delta)
	evade_recovery = maxf(0, evade_recovery - delta)
	guard_time = maxf(0, guard_time - delta)
	guard_recovery = maxf(0, guard_recovery - delta)
	invulnerable = maxf(0, invulnerable - delta)
	steam_time = maxf(0, steam_time - delta)
	steam_recovery = maxf(0, steam_recovery - delta)
	details_time = maxf(0, details_time - delta)
	var move := Input.get_vector("left", "right", "up", "down")
	if not move.is_zero_approx() and evade_time == 0 and attack_time < 0.16:
		facing = move
	moving = not move.is_zero_approx() or evade_time > 0
	var velocity := move * (49.0 if guard_time > 0 else 105.0)
	if evade_time > 0:
		velocity = facing * 217.0
	move_ray(velocity * delta)
	if strike_buffer > 0.0:
		strike_buffer = maxf(0.0, strike_buffer - delta)
		if strike_buffer > 0.0 and attack_time <= 0.0 and evade_time <= 0.0:
			strike_buffer = 0.0
			strike()
	match step:
		"mimic":
			tick_mimic(delta)
		"hinge":
			if ray.distance_to(mimic_drop) < 12:
				hinge = true
				scrap += 1
				step = "leave_shop"
				announce("Intact hinge + Scrap bronze" if hinge_intact else "Dented hinge + Scrap bronze", "loot")
		"boss":
			tick_boss(delta)
		"bladder":
			if ray.distance_to(boss) < 17:
				bladder = true
				step = "return"
				announce("Pressure bladder acquired", "loot")
	if room == "works":
		collect_scrap()

func move_ray(motion: Vector2) -> void:
	var next := ray + Vector2(motion.x, 0)
	if not blocked(next):
		ray.x = next.x
	next = ray + Vector2(0, motion.y)
	if not blocked(next):
		ray.y = next.y

func blocked(point: Vector2) -> bool:
	if not SAFE_AREA.has_point(point):
		return true
	match room:
		"shop":
			return Rect2(30, 66, 87, 34).has_point(point) or Rect2(245, 66, 103, 34).has_point(point)
		"lift":
			return not Rect2(87, 75, 210, 103).has_point(point)
		"workshop":
			return Rect2(26, 66, 126, 34).has_point(point) or Rect2(14, 148, 54, 35).has_point(point)
		"works":
			return Rect2(cart - Vector2(11, 11), Vector2(22, 21)).has_point(point) or (
				step in ["borrow", "cart"] and point.x > 257
			)
		"ward":
			return Rect2(ward_cart - Vector2(14, 11), Vector2(28, 22)).has_point(point) or (
				step == "shortcut" and point.x > 307
			)
	return false

func mark_checkpoint(_id: String) -> void:
	pass

func enter(next: String, spawn: Vector2) -> void:
	room = next
	ray = spawn
	facing = Vector2.RIGHT
	strike_buffer = 0.0
	parry_time = 0.0
	attack_time = 0.0
	evade_time = 0.0
	guard_time = 0.0
	steam_time = 0.0
	details_time = 0.0

func scene_lines(beat: String) -> Array:
	return STORY.SCENES[beat]

func say_scene(beat: String) -> void:
	story_scene = beat
	strike_buffer = 0.0
	dialogue.clear()
	for turn in scene_lines(beat):
		var wrapped := wrap_story_line(key_copy(turn[1]))
		for i in range(0, wrapped.size(), 2):
			dialogue.append([turn[0], wrapped.slice(i, i + 2)])
	story_page_count = dialogue.size()
	if StoryInterlude.CHAPTER_BEATS.has(beat) and not interludes_seen.has(beat):
		start_story_interlude(beat)
	else:
		tone.play("interact")

func start_story_interlude(beat: String) -> void:
	if is_instance_valid(story_interlude):
		return
	interludes_seen[beat] = true
	story_interlude = StoryInterlude.new()
	story_interlude.gamepad = active_gamepad
	story_interlude.shot = StoryInterlude.CHAPTER_BEATS[beat]
	story_interlude.backdrop = room_background()
	story_interlude.player_at = ray
	story_interlude.facing = ray_direction_index()
	story_interlude.apply_subject(beat)
	story_interlude.finished.connect(end_story_interlude, CONNECT_ONE_SHOT)
	story_interlude.emphasis.connect(tone.play)
	add_child(story_interlude)

func end_story_interlude() -> void:
	story_interlude.hide()
	story_interlude.queue_free()
	story_interlude = null
	tone.play("interact")

func wrap_story_line(text: String) -> PackedStringArray:
	var lines := PackedStringArray()
	var line := ""
	for word in text.split(" ", false):
		var candidate := word if line.is_empty() else line + " " + word
		if not line.is_empty() and font.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x > 295.0:
			lines.append(line)
			line = word
		else:
			line = candidate
	if not line.is_empty():
		lines.append(line)
	return lines

func nearby_story_prop() -> Array:
	if title_screen or paused or complete or not dialogue.is_empty():
		return []
	var prop: Array = STORY_INSPECTIONS.get(room, [])
	if prop.is_empty() or step not in prop[2] or ray.distance_to(prop[0]) > 20.0:
		return []
	var main_target := target()
	if main_target != Vector2.INF and ray.distance_to(main_target) <= 22.0:
		return []
	return prop

func inspect_story_prop() -> bool:
	var prop := nearby_story_prop()
	if prop.is_empty():
		return false
	say_scene(prop[1])
	return true

func announce(message: String, cue: String) -> void:
	details = message
	details_time = 2.3
	tone.play(cue)

func target() -> Vector2:
	match step:
		"shop_repair": return SHOP_TEST_DECK
		"shop_clock": return SHOP_CLOCK
		"service_recording": return SERVICE_RECORDER
		"tape": return Vector2(290, 107)
		"iron": return Vector2(180, 139)
		"lever": return Vector2(270, 102)
		"brakka", "brakka_armed", "craft": return WORKBENCH
		"leave_shop": return WORKSHOP_DOOR
		"borrow": return Vector2(81, 102)
		"enter_boss": return Vector2(355, 136)
		"boss": return VALVE if not valve_open else Vector2.INF
		"return": return Vector2(31, 161)
		"ward": return Vector2(207, 182)
	return Vector2.INF

func use() -> void:
	if title_screen:
		title_screen = false
		say_scene("closing_time")
		return
	if complete:
		get_tree().reload_current_scene()
		return
	if paused:
		paused = false
		return
	if not dialogue.is_empty():
		dialogue.pop_front()
		return
	if ray.distance_to(target()) > 22.0:
		return
	match step:
		"shop_repair":
			step = "shop_clock"
			say_scene("shop_repair")
			mark_checkpoint("shop")
		"shop_clock":
			step = "tape"
			say_scene("shop_clock")
		"tape":
			play_tape_transfer()
		"iron":
			step = "lever"
			announce("Tyre iron acquired", "loot")
		"lever":
			step = "brakka"
			enter("workshop", Vector2(116, 145))
			say_scene("workshop_arrival")
			mark_checkpoint("workshop")
		"brakka":
			step = "service_recording"
			say_scene("brakka_recorder")
		"service_recording":
			step = "brakka_armed"
			say_scene("service_recording")
		"brakka_armed":
			step = "mimic"
			say_scene("meet_mimic")
		"leave_shop":
			step = "borrow"
			enter("works", Vector2(41, 139))
			say_scene("enter_furnace")
		"borrow":
			step = "cart"
			announce("Pressure tool borrowed  /  V to fire", "loot")
		"enter_boss":
			if scrap < 2:
				announce("Pick up one glowing scrap bundle first.", "interact")
				return
			step = "boss"
			enter("boss", Vector2(76, 166))
			boss_time = 1.4
			say_scene("basilisk_intro")
		"boss":
			valve_open = true
			announce("Furnace open  /  Line up on the marked lane", "steam")
		"return":
			step = "craft"
			health = health_capacity()
			enter("workshop", Vector2(279, 142))
			say_scene("basilisk_return")
		"craft":
			if scrap < 2 or not bladder:
				return
			scrap -= 2
			bladder = false
			forged = true
			step = "ward"
			say_scene("steam_fitted")
			tone.play("craft")
		"ward":
			step = "shortcut"
			enter("ward", Vector2(211, 115))

func play_tape_transfer() -> void:
	if is_instance_valid(tape_transfer):
		return
	tape_transfer = TapeTransfer.new()
	tape_transfer.gamepad = active_gamepad
	tape_transfer.reduced_motion = reduced_motion
	tape_transfer.origin = ray
	tape_transfer.facing = ray_direction_index()
	tape_transfer.destination = TAPE_LANDING
	tape_transfer.finished.connect(finish_tape_transfer, CONNECT_ONE_SHOT)
	add_child(tape_transfer)

func finish_tape_transfer() -> void:
	tape_transfer.hide()
	tape_transfer.queue_free()
	tape_transfer = null
	step = "iron"
	enter("lift", TAPE_LANDING)
	say_scene("first_recording")

func health_capacity() -> int:
	return MAX_HEALTH + bonus_hearts

func arms_ready() -> bool:
	return room in ["workshop", "works", "boss", "ward"] and step != "brakka"

func strike() -> void:
	if not arms_ready() or attack_time > 0 or evade_time > 0:
		return
	attack_time = SWING_DURATION
	swing_facing = facing
	slash_contact = 0
	if step == "mimic" and aimed_at(mimic, 29.0, -0.10):
		show_slash_contact(mimic)
		mimic_health -= 1
		if mimic_health <= 0:
			finish_mimic()
		else:
			mimic_state = "recover"
			mimic_time = 0.38
			announce("Clang!", "hit")
	elif step == "boss" and boss_state == "stunned" and aimed_at(boss, 35.0, -0.15):
		show_slash_contact(boss)
		boss_health -= 1
		tone.play("hit")
		if boss_health == 0:
			step = "bladder"
			announce("Shift cancelled", "clear")
	else:
		if step == "boss" and aimed_at(boss, 35.0, -0.15):
			show_slash_contact(boss, true)
			tone.play("blocked")
		else:
			tone.play("swing")

func aimed_at(point: Vector2, reach: float, cone: float) -> bool:
	var offset := point - ray
	return offset.length() <= reach and (offset.length() < 3.0 or facing.dot(offset.normalized()) >= cone)

func dodge() -> void:
	if not arms_ready() or evade_recovery > 0:
		return
	evade_time = 0.15
	evade_recovery = 0.42
	invulnerable = maxf(invulnerable, 0.22)

func guard() -> void:
	if not arms_ready() or guard_recovery > 0:
		return
	guard_recovery = 0.43
	guard_time = 0.24
	if step == "mimic" and mimic_state == "tell" and aimed_at(mimic, 33.0, -0.15):
		finish_mimic(true)
		show_perfect_guard(mimic)
		announce("Perfect guard!  /  Lid snapped shut", "parry")

func finish_mimic(intact: bool = false) -> void:
	hinge_intact = intact
	step = "hinge"
	mimic_drop = mimic

func allows_steam() -> bool:
	return forged or step in ["cart", "enter_boss", "boss", "bladder", "return", "craft"]

func steam_cycle_time() -> float:
	return 0.46

func steam() -> void:
	if not allows_steam():
		return
	if steam_recovery > 0:
		return
	steam_recovery = steam_cycle_time()
	steam_time = 0.28
	steam_origin = ray
	steam_direction = facing
	tone.play("steam")
	if step == "cart" and aimed_at(cart, 58.0, 0.62):
		cart.y -= 34
		step = "enter_boss"
		announce("Service track cleared", "hit")
	elif step == "boss" and valve_open and boss_state == "tell" and aimed_at(boss, 74.0, 0.34):
		boss_direction = Vector2.RIGHT
		boss_aim_locked = true
		announce("Charge redirected down the chute", "hit")
	elif step == "shortcut" and aimed_at(ward_cart, 58.0, 0.62):
		ward_cart.y -= 36
		finish_chapter_one()

func finish_chapter_one() -> void:
	step = "done"
	announce("Cinder Ward shortcut opened", "clear")
	complete = true

func scrap_position(index: int) -> Vector2:
	return [Vector2(181, 106), Vector2(274, 151)][index]

func collect_scrap() -> void:
	for index in range(scrap_taken.size()):
		if not scrap_taken[index] and ray.distance_to(scrap_position(index)) < 13:
			scrap_taken[index] = true
			scrap += 1
			announce("Scrap bronze collected", "loot")

func tick_mimic(delta: float) -> void:
	mimic_time -= delta
	match mimic_state:
		"approach":
			if mimic.distance_to(ray) < 28.0:
				mimic_bite = mimic.direction_to(ray)
				mimic_state = "tell"
				mimic_time = 0.58
				tone.play("charge")
			else:
				mimic = mimic.move_toward(ray, 58.0 * delta)
		"tell":
			if mimic_time <= 0:
				mimic_state = "bite"
				mimic_time = 0.17
		"bite":
			mimic += mimic_bite * 110.0 * delta
			if mimic.distance_to(ray) < 14.0:
				if guard_time > 0 and aimed_at(mimic, 25.0, -0.25):
					finish_mimic(true)
					show_perfect_guard(mimic)
					announce("Perfect guard!  /  Lid snapped shut", "parry")
					return
				hurt()
			if mimic_time <= 0:
				mimic_state = "recover"
				mimic_time = 0.48
		"recover":
			if mimic_time <= 0:
				mimic_state = "approach"

func tick_boss(delta: float) -> void:
	boss_time -= delta
	match boss_state:
		"idle":
			if boss_time <= 0:
				boss_state = "tell"
				boss_time = 1.15
				boss_aim_locked = false
				boss_direction = boss.direction_to(ray)
				tone.play("charge")
		"tell":
			if not boss_aim_locked and boss_time > 0.42:
				boss_direction = boss.direction_to(ray)
				if ray.x > boss.x + 18.0 and absf(ray.y - boss.y) <= 12.0:
					boss_direction = Vector2.RIGHT
				if boss_direction.is_zero_approx():
					boss_direction = Vector2.RIGHT
			if boss_time <= 0:
				boss_state = "charge"
				boss_time = 1.12
		"charge":
			boss += boss_direction * 197.0 * delta
			if valve_open and boss.x >= FURNACE_MOUTH.x - 9 and absf(boss.y - FURNACE_MOUTH.y) < 15:
				boss = FURNACE_MOUTH
				boss_state = "stunned"
				boss_time = 3.5
				announce("Stuck!  /  Get in close and strike", "hit")
				return
			if boss.distance_to(ray) < 17.0:
				hurt()
			if boss_time <= 0 or not SAFE_AREA.grow(-9).has_point(boss):
				boss_state = "recover"
				boss_time = 0.65
		"stunned":
			if boss_time <= 0:
				boss_state = "recover"
				boss_time = 0.65
		"recover":
			boss = boss.move_toward(BOSS_HOME, 375.0 * delta)
			if boss_time <= 0:
				boss = BOSS_HOME
				boss_state = "idle"
				boss_time = 0.9

func hurt() -> void:
	if invulnerable > 0:
		return
	health -= 1
	invulnerable = 0.90
	tone.play("hurt")
	if health > 0:
		return
	health = health_capacity()
	if step == "mimic":
		enter("workshop", Vector2(138, 143))
		mimic = Vector2(241, 133)
		mimic_health = 3
		mimic_state = "approach"
		say_scene("mimic_retry")
	else:
		enter("boss", Vector2(75, 167))
		boss = BOSS_HOME
		boss_health = 3
		boss_state = "idle"
		boss_time = 1.4
		say_scene("basilisk_retry")

func _draw() -> void:
	if title_screen:
		return
	draw_texture(room_background(), Vector2.ZERO)
	draw_room_atmosphere()
	draw_room_objects()
	draw_cast()
	draw_parry_effect()
	draw_story_actor()
	draw_hud()
	if not dialogue.is_empty():
		draw_story_scene()
		draw_dialogue()
		return
	draw_story_prop_hint()
	if paused:
		draw_card("Paused", "A / Start to resume" if active_gamepad else "E / Esc to resume")
		center_at(134, ("R3" if active_gamepad else "F8") + "  Reduced motion: " + ("On" if reduced_motion else "Off"), 8, MINT)
	elif complete:
		draw_completion()

func draw_room_atmosphere() -> void:
	if reduced_motion:
		return
	if room == "shop":
		# Low-contrast amber reflections beneath the shop counters.
		for index in range(5):
			var shine := 0.035 + 0.025 * sin(time * 1.3 + float(index) * 0.8)
			box(Rect2(50 + index * 2, 97 + index * 3, 51 - index * 4, 1), Color(GOLD, shine))
			box(Rect2(257 + index * 4, 97 + index * 3, 62 - index * 6, 1), Color(GOLD, shine))
	elif room.begins_with("f_") or room == "boss":
		for index in range(9):
			var x := 25.0 + fposmod(index * 47.0 + time * (4.0 + index % 3), 333.0)
			var y := 111.0 - fposmod(index * 9.0 + time * (7.0 + index % 4), 45.0)
			var alpha := 0.14 + 0.12 * sin(time * 2.4 + index)
			box(Rect2(Vector2(x, y).round(), Vector2.ONE), Color(GOLD, alpha))
	elif room in ["ironwood", "signal", "empty_wells", "guildhall", "ledger_registry", "wyrm_auction",
			"flint_court", "clock_chamber", "clutch_room"]:
		var dust := GOLD
		if room in ["empty_wells", "guildhall"]:
			dust = Color("#8cbec5")
		elif room in ["clock_chamber", "clutch_room"]:
			dust = Color("#b098e1")
		elif room in ["ironwood", "signal"]:
			dust = MINT
		for index in range(7):
			var x := 23.0 + fposmod(index * 51.0 + time * (3.0 + index % 2), 338.0)
			var y := 176.0 - fposmod(index * 29.0 + time * (2.0 + index % 3), 108.0)
			box(Rect2(Vector2(x, y).round(), Vector2.ONE), Color(dust, 0.2 + 0.09 * sin(time + index)))


func room_background() -> Texture2D:
	return BACKGROUNDS[room]

func draw_completion() -> void:
	draw_card("Chapter 1 complete", "Market shortcut open. Press E to replay.")

func box(area: Rect2, color: Color) -> void:
	draw_rect(area, color)

func label_at(position: Vector2, value: String, size: int = 10, color: Color = CREAM) -> void:
	draw_string(font, position.round(), value, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, color)

func center_at(y: float, value: String, size: int, color: Color = CREAM) -> void:
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size).x
	label_at(Vector2((384.0 - width) * 0.5, y), value, size, color)

func chapter_one_art() -> bool:
	return BACKGROUNDS.has(room)

func chapter_one_portrait(speaker: String) -> int:
	return int(CHAPTER_ONE_PORTRAITS.get(speaker, -1))

func draw_chapter_prop(id: int, at: Vector2, size: Vector2 = Vector2(48, 48), tint: Color = Color.WHITE) -> void:
	var cell := Rect2(Vector2(float(id % 4), floorf(float(id) / 4.0)) * 48, Vector2(48, 48))
	draw_texture_rect_region(CHAPTER_ONE_PROPS, Rect2((at - size * 0.5).round(), size), cell, tint)

func draw_chapter_person(id: int, corner: Vector2) -> void:
	var piece := Vector2(float(id % 4), floorf(float(id) / 4.0)) * 36
	draw_texture_rect_region(CHAPTER_ONE_PEOPLE, Rect2(corner.round(), Vector2(36, 36)), Rect2(piece, Vector2(36, 36)))

func draw_chapter_loot(id: int, point: Vector2) -> void:
	var center := (point + Vector2(0, -2 + sin(time * 6.0) * 2.0)).round()
	draw_chapter_prop(id, center, Vector2(45, 45))
	var glint := center + Vector2(7, -3)
	box(Rect2(glint.round(), Vector2(1, 2)), Color(GOLD, 0.55 + 0.38 * sin(time * 5.0)))

func draw_tape(point: Vector2, scale_factor: float = 1.0) -> void:
	draw_chapter_prop(Art.TAPE, point, Vector2(48, 48) * scale_factor)

func draw_story_clock(at: Vector2, fragment: bool = false, scale_factor: float = 1.0) -> void:
	draw_chapter_prop(Art.FRAGMENT if fragment else Art.CLOCK, at, Vector2(48, 48) * scale_factor)

func draw_room_objects() -> void:
	var marker := target()
	match room:
		"shop":
			draw_chapter_prop(Art.DECK, Vector2(78, 82))
			draw_story_clock(Vector2(176, 82))
			draw_tape(Vector2(312, 82))
		"lift":
			if step == "iron":
				draw_chapter_loot(Art.IRON, Vector2(180, 140))
		"workshop":
			if step in ["service_recording", "brakka_armed"]:
				draw_chapter_prop(Art.RECORDER, SERVICE_RECORDER - Vector2(0, 7))
			if step in ["leave_shop", "ward"]:
				draw_door(marker)
		"works":
			draw_cart(cart)
			if step in ["borrow", "cart"]:
				draw_barrier(258, 73, 183)
			if step == "enter_boss":
				draw_door(marker)
			for index in range(scrap_taken.size()):
				if not scrap_taken[index]:
					draw_chapter_loot(Art.SCRAP, scrap_position(index))
		"boss":
			draw_chapter_prop(Art.VALVE, VALVE, Vector2(40, 40), MINT if valve_open else Color.WHITE)
			draw_chapter_prop(Art.FURNACE if valve_open else Art.SHUTTER, Vector2(345, 113))
			if step == "return" and marker == Vector2(31, 161):
				draw_door(marker)
		"ward":
			draw_cart(ward_cart)
			if step == "shortcut":
				draw_barrier(308, 76, 178)
	if step == "hinge":
		draw_chapter_loot(Art.HINGE, mimic_drop)
	if room == "boss" and step in ["bladder", "return"]:
		draw_cast_frame(BASILISK_CAST, BASILISK_CELL, frame_cell(5), boss, boss_direction.x < 0, Color("#aaa29a"), 38.0)
	if step == "bladder":
		draw_chapter_loot(Art.BLADDER, boss - Vector2(0, 15))
	draw_marker(marker)

func draw_marker(marker: Vector2) -> void:
	if marker != Vector2.INF and dialogue.is_empty():
		var bob := sin(time * 5.0) * 2.0
		var tip := (marker + Vector2(0, -18 + bob)).round()
		draw_chapter_prop(Art.POINTER, tip - Vector2(0, 3))
		if ray.distance_to(marker) <= 22.0:
			box(Rect2(marker + Vector2(-7, -39), Vector2(15, 12)), INK)
			label_at(marker + Vector2(-3, -30), "E", 9, GOLD)

func draw_barrier(x: float, y1: float, y2: float) -> void:
	draw_line(Vector2(x, y1), Vector2(x, y2), Color("#352932"), 5)
	for y in range(int(y1), int(y2), 10):
		draw_line(Vector2(x - 2, y + 3), Vector2(x + 2, y), Color("#a47858"), 2)
	if chapter_one_art():
		for y in [y1 + 4.0, (y1 + y2) * 0.5, y2 - 4.0]:
			draw_chapter_prop(Art.POST, Vector2(x, y))

func draw_door(point: Vector2) -> void:
	draw_chapter_prop(Art.DOOR, point - Vector2(0, 7), Vector2(45, 45))

func draw_cart(point: Vector2) -> void:
	draw_chapter_prop(Art.CART, point - Vector2(0, 1), Vector2(57, 44))

func draw_pickup(point: Vector2, color: Color) -> void:
	var p := (point + Vector2(0, sin(time * 6.0) * 2.0)).round()
	var diamond := PackedVector2Array([p + Vector2(-6, 0), p + Vector2(0, -6), p + Vector2(6, 0), p + Vector2(0, 6)])
	draw_colored_polygon(diamond, INK)
	box(Rect2(p - Vector2(2, 3), Vector2(4, 6)), color)
	box(Rect2(p - Vector2(3, 2), Vector2(6, 4)), color)
	box(Rect2(p - Vector2(1, 2), Vector2(2, 2)), CREAM)

func draw_cast() -> void:
	if step == "boss" and boss_state == "tell":
		for length in range(22, 205, 10):
			var point := (boss + boss_direction * length).round()
			if not SAFE_AREA.has_point(point):
				break
			box(Rect2(point - Vector2(2, 1), Vector2(4, 2)), GOLD if int(time * 12.0) % 2 == 0 else Color("#ab574c"))
	var actors: Array = [[ray, "ray"]]
	if room == "workshop":
		actors.append([BRAKKA_SPOT, "brakka"])
	if step == "mimic":
		actors.append([mimic, "mimic"])
	if step == "boss":
		actors.append([boss, "boss"])
	actors.sort_custom(func(a: Array, b: Array) -> bool: return a[0].y < b[0].y)
	for actor in actors:
		match actor[1]:
			"ray":
				draw_ray()
			"brakka":
				draw_actor(BRAKKA, BRAKKA_SPOT, false)
			"mimic":
				var flashing := mimic_state == "tell" and int(time * 18.0) % 2 == 0
				draw_cast_frame(KETTLE_CAST, KETTLE_CELL, frame_cell(mimic_sprite_pose(mimic_state)), mimic,
					ray.x < mimic.x, Color(1.0, 0.70, 0.52) if flashing else Color.WHITE, 14.0)
				if flashing:
					label_at(mimic - Vector2(2, 17), "!", 10, GOLD)
			"boss":
				var flashing := boss_state == "tell" and int(time * 18.0) % 2 == 0
				draw_cast_frame(BASILISK_CAST, BASILISK_CELL, frame_cell(basilisk_sprite_pose(boss_state)), boss,
					boss_direction.x < 0, Color(1.0, 0.72, 0.60) if flashing else Color.WHITE, 38.0)
				if boss_state == "stunned":
					label_at(boss - Vector2(16, 39), "STUCK!", 8, GOLD)
	if steam_time > 0.0:
		for index in range(8):
			var travel := index * 6.0 + (0.28 - steam_time) * 43.0
			var side := steam_direction.orthogonal() * sin(index * 2.4) * (index + 1)
			var location := (steam_origin + steam_direction * (11.0 + travel) + side).round()
			var extent := 2.0 + index % 3
			box(Rect2(location, Vector2(extent, extent)), Color((MINT if index % 2 == 0 else CREAM), minf(steam_time * 6.0, 1.0)))

func frame_cell(index: int) -> Vector2i:
	return Vector2i(index % 3, 0 if index < 3 else 1)

func mimic_sprite_pose(state: String) -> int:
	match state:
		"approach": return int(time * 9.0) % 2
		"tell": return 2
		"bite", "dash": return 3
		"recover": return 4
		"open": return 5
		_: return 0

func basilisk_sprite_pose(state: String) -> int:
	match state:
		"tell": return 1
		"charge": return 2
		"stunned": return 3
		"recover": return 4
		_: return 0

func ray_direction_index() -> int:
	var toward := swing_facing if attack_time > 0.0 and evade_time <= 0.0 and invulnerable <= 0.60 else facing
	if absf(toward.y) >= absf(toward.x):
		return 0 if toward.y >= 0.0 else 3
	return 1 if toward.x < 0.0 else 2

# x selects the sheet, y the frame within a direction, z the direction.
# This reads the existing gameplay timers without changing their durations.
func ray_sprite_pose() -> Vector3i:
	var direction := ray_direction_index()
	if evade_time > 0.0 or invulnerable > 0.60:
		return Vector3i(2, 3, direction)
	if attack_time > 0.0:
		return Vector3i(2, 0 if attack_time > 0.18 else 1, direction)
	if guard_time > 0.0:
		return Vector3i(2, 2, direction)
	if steam_time > 0.0:
		return Vector3i(2, 0, direction)
	if moving and dialogue.is_empty():
		return Vector3i(1, int(time * 9.0) % 4, direction)
	return Vector3i(0, direction, 0)

func draw_cast_frame(atlas: Texture2D, cell: Vector2, frame: Vector2i, at: Vector2, flip: bool = false,
		tint: Color = Color.WHITE, shadow_width: float = 12.0, scale_factor: float = 1.0) -> void:
	var foot := at.round()
	var size := cell * scale_factor
	box(Rect2(foot - Vector2(shadow_width * 0.5, 1), Vector2(shadow_width, 3)), Color("#322b36"))
	draw_set_transform(foot, 0.0, Vector2(-1.0 if flip else 1.0, 1.0))
	draw_texture_rect_region(atlas, Rect2(-Vector2(size.x * 0.5, size.y - 2).round(), size),
		Rect2(Vector2(frame) * cell, cell), tint, false, true)
	draw_set_transform(Vector2.ZERO)

func draw_actor(image: Texture2D, at: Vector2, flip: bool, modulate_color: Color = Color.WHITE, scale_factor: float = 1.0, bob: float = 0.0) -> void:
	if image == BRAKKA or image == STORY_PORTRAITS["UNCLE"]:
		var is_brakka := image == BRAKKA
		var pose := 0
		if not dialogue.is_empty():
			var speaker: String = dialogue.front()[0]
			if speaker == ("BRAKKA" if is_brakka else "UNCLE"):
				pose = 1 if story_scene in ["shop_repair", "service_recording", "meet_mimic", "cinder_forge"] else 2
		elif is_brakka and room == "workshop" and int(time * 2.0) % 6 == 4:
			pose = 1
		draw_cast_frame(LOCAL_CAST, LOCAL_CELL, Vector2i(pose, 0 if is_brakka else 1),
			at, flip, modulate_color, 14.0 * scale_factor, scale_factor)
		return
	var size := image.get_size() * scale_factor
	var foot := at.round()
	box(Rect2(foot - Vector2(size.x * 0.33, 2), Vector2(size.x * 0.66, 4)), Color("#322b36"))
	var corner := -Vector2(size.x * 0.5, size.y + bob - 2).round()
	draw_set_transform(foot, 0.0, Vector2(-1.0 if flip else 1.0, 1.0))
	draw_texture_rect(image, Rect2(corner, size), false, modulate_color)
	draw_set_transform(Vector2.ZERO)

func draw_ray() -> void:
	if invulnerable == 0 or int(time * 21.0) % 2 == 0:
		var pose := ray_sprite_pose()
		var atlas: Texture2D = [HERO_IDLE, HERO_WALK, HERO_COMBAT][pose.x]
		var tint := Color("#ffd0bd") if invulnerable > 0.60 else Color.WHITE
		draw_cast_frame(atlas, HERO_CELL, Vector2i(pose.y, pose.z), ray, false, tint)
	draw_slash_effect()
	if guard_time > 0:
		draw_arc(ray.round() - Vector2(0, 5), 12, facing.angle() - 1.0, facing.angle() + 1.0, 9, MINT, 3.0)

func show_perfect_guard(at: Vector2) -> void:
	parry_time = 0.24
	parry_at = at - Vector2(0, 6)

func draw_parry_effect() -> void:
	if parry_time <= 0.0:
		return
	var progress := 1.0 - parry_time / 0.24
	var at := parry_at.round()
	var reach := roundf(lerpf(7.0, 17.0, progress)) if not reduced_motion else 9.0
	var color := Color(MINT, 1.0 - progress)
	draw_polyline(PackedVector2Array([at + Vector2(-reach, 0), at + Vector2(0, -reach),
		at + Vector2(reach, 0), at + Vector2(0, reach), at + Vector2(-reach, 0)]), color)
	if not reduced_motion:
		for offset in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			box(Rect2(at + offset * (reach + 3), Vector2(2, 2)), color)

func show_slash_contact(target: Vector2, blocked: bool = false) -> void:
	slash_contact = 2 if blocked else 1
	slash_contact_at = target - Vector2(0, 6)

func slash_progress() -> float:
	var elapsed := SWING_DURATION - attack_time
	if attack_time <= 0.0 or elapsed >= SLASH_DURATION or evade_time > 0.0 or invulnerable > 0.60:
		return -1.0
	return clampf(elapsed / SLASH_DURATION, 0.0, 1.0)

# Round each point to a game pixel. A widening tapered band makes the bright
# leading edge distinct from the thinner amber trail as the blade travels.
func slash_band(center: Vector2, start: float, end: float, radius: float, thickness: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(9):
		var t := float(i) / 8.0
		points.append((center + Vector2.from_angle(lerpf(start, end, t)) *
			(radius + sin(t * PI) * thickness * 0.35)).round())
	for i in range(8, -1, -1):
		var t := float(i) / 8.0
		points.append((center + Vector2.from_angle(lerpf(start, end, t)) *
			(radius - lerpf(1.0, thickness, sin(t * PI)))).round())
	return points

func draw_slash_effect() -> void:
	var progress := slash_progress()
	if progress < 0.0:
		return
	var center := ray.round() - Vector2(0, 6)
	var angle := swing_facing.angle()
	# Mirror the sweep when the strike points left so the silhouette reads naturally.
	var handedness := -1.0 if swing_facing.x < -0.01 else 1.0
	var tip := angle + lerpf(-0.18, 1.0, minf(progress * 1.55, 1.0)) * handedness
	var tail := tip - lerpf(1.14, 1.78, minf(progress * 2.0, 1.0)) * handedness
	var fade := 1.0 - smoothstep(0.43, 1.0, progress)
	var radius := lerpf(SLASH_REACH - 6.0, SLASH_REACH, minf(progress * 2.5, 1.0))
	draw_colored_polygon(slash_band(center, tail, tip, radius, 6.0), Color("#9a583e", fade))
	draw_colored_polygon(slash_band(center, lerpf(tail, tip, 0.13), tip, radius + 0.5, 3.5), Color(GOLD, fade))
	draw_colored_polygon(slash_band(center, lerpf(tail, tip, 0.56), tip, radius + 1.5, 2.0), Color(CREAM, fade))
	if slash_contact == 0 or progress > 0.83:
		return
	var blocked := slash_contact == 2
	var tint := Color("#b4eaf2") if blocked else CREAM
	var spark_fade := 1.0 - smoothstep(0.30, 0.83, progress)
	var contact := slash_contact_at.round()
	if reduced_motion:
		box(Rect2(contact - Vector2(2, 2), Vector2(4, 4)), Color(tint, spark_fade))
		return
	if blocked:
		var side := swing_facing.orthogonal()
		var kick := 4.0 + 11.0 * progress
		for direction in [-1.0, 1.0]:
			var tip_point: Vector2 = (contact + side * direction * kick).round()
			draw_line(tip_point, tip_point - swing_facing * 5.0, Color(tint, spark_fade), 1.0)
		return
	if progress < 0.28:
		box(Rect2(contact - Vector2(1, 3), Vector2(2, 6)), Color(tint, spark_fade))
		box(Rect2(contact - Vector2(3, 1), Vector2(6, 2)), Color(tint, spark_fade))
	for i in range(5):
		var normal := swing_facing.rotated(lerpf(-1.6, 1.6, float(i) / 4.0))
		var point := contact + (normal * (4.0 + (9.0 + i % 2 * 5.0) * progress)).round()
		var size := 2.0 if i % 2 == 0 and progress < 0.45 else 1.0
		box(Rect2(point, Vector2(size, size)), Color(tint if i % 2 == 0 or blocked else GOLD, spark_fade))

func chapter_reward_icon(message: String) -> int:
	if chapter_one_art():
		if message.begins_with("Heart shard") or message.begins_with("Heart completed"):
			return Art.SHARD
		if message.begins_with("Tool-cage key"):
			return Art.KEY
		if message.begins_with("Cage keeper defeated"):
			return Art.PRESSURE_TOOL
	return -1

func draw_hud() -> void:
	box(Rect2(0, 0, 384, 29), INK)
	box(Rect2(0, 28, 384, 1), Color("#755146"))
	label_at(Vector2(11, 12), room_title(), 9, GOLD)
	label_at(Vector2(11, 11), room_title(), 7, Color("#c6b2ac"))
	var objective := key_copy(objective_text())
	var objective_width := font.get_string_size(objective, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	var objective_size := 7 if objective_width > 305.0 else 8
	label_at(Vector2(11, 24), objective, objective_size)
	for index in range(health_capacity()):
		var x := float(323 + index * 10)
		draw_chapter_prop(Art.HEART if index < health else Art.EMPTY_HEART, Vector2(x + 4, 11))
	if step == "craft":
		label_at(Vector2(263, 24), "2 Scrap + Pressure bladder", 8, MINT)
	if step == "boss":
		box(Rect2(324, 19, 45, 5), Color("#563747"))
		box(Rect2(325, 20, 14 * boss_health, 3), GOLD)
	if details_time > 0:
		var icon := chapter_reward_icon(details)
		var width := font.get_string_size(details, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + (34.0 if icon >= 0 else 16.0)
		var left := (384.0 - width) * 0.5
		box(Rect2(left, 178, width, 15), INK)
		if icon >= 0:
			draw_chapter_prop(icon, Vector2(left + 10, 185), Vector2(37, 37))
			label_at(Vector2(left + 21, 189), details, 9, MINT)
		else:
			center_at(189, details, 9, MINT)
	box(Rect2(0, 199, 384, 17), INK)
	label_at(Vector2(11, 210), key_copy(controls_text()), 8)
	var gear := gear_text()
	if not gear.is_empty():
		label_at(Vector2(304, 210), gear, 8, MINT)

func room_title() -> String:
	return ROOM_NAMES.get(room, room.capitalize())

func objective_text() -> String:
	if step == "boss" and valve_open:
		return "Stand on the lane, dodge the charge, then hit while it's stuck."
	return OBJECTIVES[step]

func controls_text() -> String:
	if step in ["shop_repair", "shop_clock", "tape", "iron", "lever", "brakka", "service_recording", "brakka_armed"]:
		return "WASD Move    E Interact"
	if step == "mimic":
		return "WASD Move    Z Swing    X Dodge    C Guard on flash"
	return "WASD Move    E Use    Z Swing    X Dodge    C Guard    V Steam"

func gear_text() -> String:
	if forged:
		return "Steam Pommel"
	return "Scrap  %d" % scrap if hinge or scrap > 0 else ""

func draw_story_actor() -> void:
	match room:
		"shop":
			if step in ["shop_repair", "shop_clock"] or story_scene == "shop_clock" and not dialogue.is_empty():
				draw_actor(STORY_PORTRAITS["UNCLE"], Vector2(257, 102), false)
		"return_shop":
			draw_actor(STORY_PORTRAITS["UNCLE"], Vector2(259, 111), false)
		"flint_intake":
			draw_actor(STORY_PORTRAITS["SIR GORRIN"], Vector2(279, 103), true)
		"clutch_room":
			if step in ["stop_clutch", "return_countdown"]:
				draw_actor(STORY_PORTRAITS["KING VARRUK"], Vector2(204, 106), true)
				draw_actor(STORY_PORTRAITS["DAMA"], Vector2(193, 95), false)

func draw_story_prop_hint() -> void:
	var prop := nearby_story_prop()
	if prop.is_empty():
		return
	var center: Vector2 = prop[0]
	box(Rect2(center - Vector2(21, 26), Vector2(44, 13)), INK)
	label_at(center - Vector2(17, 16), key_copy("E  Inspect"), 8, MINT)

func draw_story_scene() -> void:
	if CHAPTER_CARDS.has(story_scene) and dialogue.size() == story_page_count:
		box(Rect2(8, 45, 368, 25), INK)
		box(Rect2(8, 45, 368, 1), GOLD)
		center_at(61, CHAPTER_CARDS[story_scene], 10, GOLD)
	if story_scene in ["shop_clock", "cinder_clock_reveal"]:
		box(Rect2(150, 49, 84, 72), INK)
		draw_rect(Rect2(150, 49, 84, 72), GOLD, false)
		draw_story_clock(Vector2(192, 85), story_scene == "cinder_clock_reveal", 2.5)
	if STORY_VIEWS.has(story_scene):
		draw_texture_rect_region(STORY_VIEWS[story_scene], Rect2(17, 47, 350, 94), Rect2(13, 77, 358, 96))
		draw_rect(Rect2(16, 46, 352, 96), GOLD, false)
		box(Rect2(20, 49, 112, 15), INK)
		label_at(Vector2(25, 60), "INTAKE VIEW  /  MELAKA", 8, MINT)

func draw_dialogue() -> void:
	box(Rect2(10, 146, 364, 48), INK)
	draw_rect(Rect2(11, 147, 362, 46), Color("#b77759"), false, 1.0)
	box(Rect2(17, 153, 34, 34), Color("#423447"))
	draw_chapter_prop(Art.CORNER, Vector2(16, 151), Vector2(35, 35))
	var page: Array = dialogue.front()
	var speaker: String = page[0]
	var custom_portrait := chapter_one_portrait(speaker)
	var late_index := int(LATE_FACE_INDEX.get(speaker, -1))
	var portrait: Texture2D = VARRUK_PORTRAIT if speaker == "KING VARRUK" else STORY_PORTRAITS.get(speaker)
	if custom_portrait >= 0:
		draw_chapter_person(custom_portrait, Vector2(16, 152))
	elif late_index >= 0:
		var src := Vector2(late_index % 4, floorf(late_index / 4.0)) * 36
		draw_texture_rect_region(LATE_PORTRAITS, Rect2(16, 152, 36, 36), Rect2(src, Vector2(36, 36)))
	elif portrait:
		var size := portrait.get_size()
		size *= minf(28.0 / size.x, 29.0 / size.y)
		draw_texture_rect(portrait, Rect2((Vector2(34, 170) - size * 0.5).round(), size.round()), false)
	elif speaker == "VOICE ON TAPE":
		draw_tape(Vector2(34, 170), 1.5)
	label_at(Vector2(58, 160), speaker, 9, GOLD)
	label_at(Vector2(322, 160), key_copy("E") + "  %d/%d" % [story_page_count - dialogue.size() + 1, story_page_count], 8, MINT)
	var row := 174
	for line in page[1]:
		label_at(Vector2(58, row), line, 10)
		row += 11

func draw_card(title: String, prompt: String) -> void:
	box(Rect2(0, 28, 384, 171), Color("#181420aa"))
	box(Rect2(48, 77, 288, 62), INK)
	draw_rect(Rect2(49, 78, 286, 60), GOLD, false, 1.0)
	center_at(105, title, 19, GOLD)
	center_at(124, prompt, 10)
