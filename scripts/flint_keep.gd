extends "res://scripts/ledger_vault.gd"

const FLINT_ART := {
	"flint_intake": preload("res://art/flint_intake.png"),
	"flint_court": preload("res://art/flint_court.png"),
	"flint_rampart": preload("res://art/flint_rampart.png"),
}
const CRUMBS = preload("res://art/sir_crumbs.png")
const FITTING := Vector2(102, 101)
const FLINT_GATE := Vector2(235, 132)
const FLINT_COURT_DOOR := Vector2(350, 164)
const CRUMBS_INTRO := Vector2(84, 140)
const LAUNCHER := Vector2(133, 139)
const PERCH := Vector2(260, 105)
const TOAST_SPOT := Vector2(172, 130)
const FEATHER_BENCH := Vector2(316, 153)
const RAMPART_DOOR := Vector2(350, 131)
const SPRING_SWITCH := Vector2(201, 124)
const FLINT_WINDOW := Vector2(329, 123)

var chapter_five := false
var regulator_fitted := false
var keep_gate_open := false
var crumbs_hp := 3
var crumbs_state := "rest"
var crumbs_time := 0.9
var dive_target := PERCH
var feather := false
var feather_spring := false
var spring_window := 0.0
var rampart_open := false

func _ready() -> void:
	super._ready()
	bind_key("start_flint_keep", KEY_5)

func _input(event: InputEvent) -> void:
	if title_screen and event.is_action_pressed("start_flint_keep") and not event.is_echo():
		title_screen = false
		equip_vault_fittings()
		start_flint_keep()
		return
	super._input(event)

func equip_vault_fittings() -> void:
	forged = true
	bridgehook = true
	ink_guard = true
	counterweight_core = true
	has_regulator = true

func finish_chapter_four() -> void:
	start_flint_keep()

func start_flint_keep() -> void:
	chapter_four = false
	chapter_five = true
	health = MAX_HEALTH
	step = "fit_regulator"
	enter("flint_intake", Vector2(58, 91))
	say([
		["DAMA", "Fit the regulator at the intake, then open\nthe sluice. I'll watch the pressure."],
		["SIR GORRIN", "The crown's knights are ahead. The one guarding\nthe courtyard is partial to toast."],
	])

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if not chapter_five or paused or complete or not dialogue.is_empty():
		return
	spring_window = maxf(0.0, spring_window - delta)
	match step:
		"flint_sluice":
			if flint_current() and not anchored():
				move_ray(Vector2(-118.0 * delta, 0.0))
		"crumbs_fight":
			tick_crumbs(delta)
		"feather_loot":
			if ray.distance_to(TOAST_SPOT) <= 16.0:
				feather = true
				step = "craft_feather"
				announce("Sir Crumbs' pinion feather recovered", "loot")
		"flint_clear":
			finish_chapter_five()

func finish_chapter_five() -> void:
	complete = true
	tone.play("clear")

func anchored() -> bool:
	if step == "flint_sluice":
		return counterweight_core and Input.is_action_pressed("anchor")
	return super.anchored()

func flint_current() -> bool:
	return ray.y >= 108.0 and ray.y <= 147.0

func blocked(point: Vector2) -> bool:
	if super.blocked(point):
		return true
	if room == "flint_rampart":
		return point.x > 162.0 and point.x < 237.0 and (not rampart_open or absf(point.y - SPRING_SWITCH.y) > 14.0)
	return false

func arms_ready() -> bool:
	return chapter_five or super.arms_ready()

func target() -> Vector2:
	match step:
		"fit_regulator": return FITTING
		"flint_sluice": return FLINT_GATE
		"enter_flint_court": return FLINT_COURT_DOOR
		"crumbs_intro": return CRUMBS_INTRO
		"crumbs_fight": return LAUNCHER if crumbs_state == "tell" else Vector2.INF
		"craft_feather": return FEATHER_BENCH
		"enter_rampart": return RAMPART_DOOR
		"flint_window": return FLINT_WINDOW
	return super.target()

func use() -> void:
	if not chapter_five or paused or complete or not dialogue.is_empty():
		super.use()
		return
	if ray.distance_to(target()) > 22.0:
		return
	match step:
		"fit_regulator":
			if not has_regulator:
				return
			regulator_fitted = true
			step = "flint_sluice"
			announce("Regulator installed. Anchor beside the sluice.", "craft")
		"flint_sluice":
			if not anchored() or not flint_current():
				announce("Step into the flow, hold G, then press E", "interact")
				return
			keep_gate_open = true
			step = "enter_flint_court"
			announce("Sluice raised. Water is reaching the first district.", "clear")
		"enter_flint_court":
			step = "crumbs_intro"
			enter("flint_court", Vector2(60, 137))
		"crumbs_intro":
			step = "crumbs_fight"
			say([
				["SIR CRUMBS", "The king asked me to guard these gates. Breakfast first."],
				["BRAKKA", "Ring the toast launcher when he winds up.\nHe'll land to catch it."],
			])
		"crumbs_fight":
			crumbs_state = "bait"
			crumbs_time = 0.35
			tone.play("bell")
		"craft_feather":
			if not feather:
				return
			feather = false
			feather_spring = true
			step = "enter_rampart"
			say([["BRAKKA", "Feather Spring fitted. Dodge, then swing right\naway to reach across the gap."]])
		"enter_rampart":
			step = "spring_switch"
			enter("flint_rampart", Vector2(61, 124))
		"flint_window":
			step = "flint_clear"
			say([
				["DAMA", "The king has reopened the feed from 1997."],
				["RAY", "That's Uncle in the shop. The water's higher."],
				["BRAKKA", "The tower next. We have to stop the clutch."],
			])

func dodge() -> void:
	var ready := evade_recovery <= 0.0
	super.dodge()
	if ready and evade_time > 0.0 and feather_spring:
		spring_window = 0.48

func strike() -> void:
	var ready := attack_time <= 0.0
	var sprung := ready and spring_window > 0.0 and feather_spring
	if sprung:
		spring_window = 0.0
		evade_time = 0.0
	super.strike()
	if not ready or attack_time <= 0.0 or not chapter_five:
		return
	if step == "spring_switch" and sprung and aimed_at(SPRING_SWITCH, 65.0, 0.70):
		rampart_open = true
		step = "flint_window"
		announce("Rampart bridge released", "clear")
	elif step == "crumbs_fight" and crumbs_state == "landed" and aimed_at(TOAST_SPOT, 35.0, -0.15):
		crumbs_hp -= 1
		tone.play("hit")
		if crumbs_hp == 0:
			step = "feather_loot"
			announce("Sir Crumbs yields the rampart", "clear")
		else:
			reset_crumbs_pass()

func reset_crumbs_pass() -> void:
	crumbs_state = "rest"
	crumbs_time = 1.05

func tick_crumbs(delta: float) -> void:
	crumbs_time -= delta
	if crumbs_time > 0.0:
		return
	match crumbs_state:
		"rest":
			crumbs_state = "tell"
			crumbs_time = 1.55
			dive_target = ray
			tone.play("charge")
		"tell":
			crumbs_state = "dive"
			crumbs_time = 0.27
			if ray.distance_to(dive_target) < 29.0 and guard_time <= 0.0:
				hurt()
		"dive", "landed":
			reset_crumbs_pass()
		"bait":
			crumbs_state = "landed"
			crumbs_time = 2.25
			announce("Sir Crumbs landed. Strike while he's eating!", "guard")

func hurt() -> void:
	if not chapter_five:
		super.hurt()
		return
	if invulnerable > 0.0:
		return
	health -= 1
	invulnerable = 0.90
	tone.play("hurt")
	if health > 0:
		return
	health = MAX_HEALTH
	enter("flint_court", Vector2(109, 147))
	crumbs_hp = 3
	reset_crumbs_pass()
	say([["BRAKKA", "Stay near the launcher and wait for the dive."]])

func room_background() -> Texture2D:
	return FLINT_ART[room] if chapter_five else super.room_background()

func room_title() -> String:
	match room:
		"flint_intake": return "FLINT KEEP  /  RESERVOIR INTAKE"
		"flint_court": return "FLINT KEEP  /  BREAKFAST COURTYARD"
		"flint_rampart": return "FLINT KEEP  /  EAST RAMPART"
	return super.room_title()

func gear_text() -> String:
	return "Feather Spring" if feather_spring else super.gear_text()

func objective_text() -> String:
	match step:
		"fit_regulator": return "CHAPTER 5  /  Install the reservoir regulator."
		"flint_sluice": return "Anchor with G beside the sluice and press E."
		"enter_flint_court": return "Proceed to the courtyard."
		"crumbs_intro": return "Approach Sir Crumbs."
		"crumbs_fight":
			return "Hit Sir Crumbs while he eats!" if crumbs_state == "landed" else "Press E at the toaster when Sir Crumbs winds up."
		"feather_loot": return "Collect the feather."
		"craft_feather": return "Fit the Feather Spring at Brakka's bench."
		"enter_rampart": return "Take the east rampart exit."
		"spring_switch": return "Face the distant switch, dodge with X and swing with Z."
		"flint_window": return "Cross to the viewing window."
		"flint_clear": return "FLINT KEEP SECURED  /  THE CROWN ENGINE IS STILL RUNNING"
	return super.objective_text()

func draw_hud() -> void:
	super.draw_hud()
	if step == "crumbs_fight":
		box(Rect2(324, 19, 45, 5), Color("#563747"))
		box(Rect2(325, 20, 14 * crumbs_hp, 3), GOLD)

func draw_room_objects() -> void:
	if not chapter_five:
		super.draw_room_objects()
		return
	match room:
		"flint_intake":
			draw_pickup(FITTING, MINT if regulator_fitted else GOLD)
			draw_pickup(FLINT_GATE, MINT if keep_gate_open else GOLD)
			if not keep_gate_open:
				for index in range(18):
					var x := 14.0 + fposmod(index * 37.0 - time * 100.0, 345.0)
					box(Rect2(roundf(x), 111 + index % 4 * 8, 10, 1), MINT)
			else:
				draw_door(FLINT_COURT_DOOR)
		"flint_court":
			box(Rect2(LAUNCHER - Vector2(9, 9), Vector2(18, 13)), Color("#ad7159"))
			if step == "crumbs_fight" and crumbs_state in ["tell", "dive"]:
				draw_arc(dive_target, 29.0, 0.0, TAU, 20, EMBER, 2.0)
			if step == "crumbs_fight" and crumbs_state == "bait":
				var toast := LAUNCHER.lerp(TOAST_SPOT, 1.0 - crumbs_time / 0.35)
				box(Rect2(toast.round() - Vector2(3, 8), Vector2(6, 5)), GOLD)
			if step == "feather_loot": draw_pickup(TOAST_SPOT, GOLD)
			if step == "enter_rampart": draw_door(RAMPART_DOOR)
		"flint_rampart":
			draw_crossing(162, 237, SPRING_SWITCH, rampart_open)
			if rampart_open:
				draw_door(FLINT_WINDOW)
			elif ray.distance_to(SPRING_SWITCH) <= 68.0:
				draw_action_hint(SPRING_SWITCH, "X Z")
	draw_marker(target())

func draw_cast() -> void:
	if not chapter_five:
		super.draw_cast()
		return
	match room:
		"flint_intake":
			draw_actor(DAMA, Vector2(100, 93), false)
		"flint_court":
			if step in ["crumbs_intro", "crumbs_fight"]:
				var at := PERCH
				if crumbs_state == "landed": at = TOAST_SPOT
				elif crumbs_state == "dive": at = dive_target
				draw_actor(CRUMBS, at, false, Color.WHITE, 2.0)
			if step in ["craft_feather", "enter_rampart"]:
				draw_actor(BRAKKA, FEATHER_BENCH - Vector2(8, 6), false)
	draw_ray()
	if anchored():
		draw_arc(ray.round(), 10.0, 0, PI, 10, MINT, 1.0)
