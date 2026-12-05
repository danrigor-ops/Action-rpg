extends "res://scripts/ledger_vault.gd"

const FLINT_ART := {
	"flint_intake": preload("res://art/chapter5/flint_intake.png"),
	"flint_court": preload("res://art/chapter5/flint_court.png"),
	"flint_rampart": preload("res://art/chapter5/flint_rampart.png"),
}
const CRUMBS_ATLAS = preload("res://art/chapter5/crumbs.png")
const CRUMBS_CELL := Vector2i(80, 64)
const FLINT_PROPS = preload("res://art/chapter5/props.png")
const FLINT_PROP_CELL := Vector2(36, 32)
const FLINT_GORRIN = preload("res://art/chapter5/gorrin.png")
const FLINT_CRATE = preload("res://art/props/spritecook/crate_intact.png")
const FLINT_BARREL = preload("res://art/props/spritecook/barrel.png")
const FLINT_STORY := {
	"flint_arrival": [
		["DAMA", "Put the regulator in that open socket, Ray. A steady needle means it will hold."],
		["RAY", "What's the second needle for?"],
		["DAMA", "It announces the first needle to management."],
		["DAMA", "Hold G to anchor in the flow. Then press E at the sluice. The first district is waiting."],
		["SIR GORRIN", "I'll see to the other guards. The captain won't so much as sneeze before breakfast."],
		["RAY", "You have a captain who waits for toast?"],
		["SIR GORRIN", "We have a captain who can put you on report for calling it toast."],
	],
	"crumbs_intro": [
		["SIR CRUMBS", "Halt! You face Sir Crumbs, Captain of the Morning Watch. No one passes until I've been relieved."],
		["RAY", "Who are we waiting for?"],
		["SIR CRUMBS", "Two rounds of toast. Lightly buttered. You may address the second slice as Corporal."],
		["RAY", "We've opened the sluice. People are waiting for drinking water."],
		["SIR CRUMBS", "Then I'm going to need tea as well."],
		["BRAKKA", "The launcher is by your left boot. When his shadow stops, press E to send breakfast."],
		["BRAKKA", "That's when his wings are tucked in. Get a swing in while he's eating."],
	],
	"feather_fitted": [
		["BRAKKA", "He left a pinion feather and a written request for jam. I can work with the feather."],
		["RAY", "Can you work with 'a stern marmalade'?"],
		["BRAKKA", "I can work with anything if you stop reading it aloud."],
		["BRAKKA", "Get to the east rampart. Face the switch, dodge with X, then swing with Z before your step is over."],
	],
	"second_window": [
		["DAMA", "Listen. That's the first district's pipes filling. It sounds like a kettle in every kitchen."],
		["RAY", "That's Uncle's repair counter. The water's halfway up his clock."],
		["KING VARRUK", "One district is not six more. I ordered the intake reopened. Bring the cassette and I can send you home."],
		["RAY", "It doesn't count as sending me home if you flood it first."],
		["KING VARRUK", "My engineers offered me a plan that took twenty years. Try explaining twenty years to someone with an empty cup."],
		["BRAKKA", "The regulator is already filling the reservoir faster. Go down to the first district. Ask anyone holding a kettle."],
		["DAMA", "We can close the intake without leaving the city dry. First, we have to reach the tower."],
		["RAY", "Then that's where we take the cassette. Not to him."],
	],
	"crumbs_retry": [
		["BRAKKA", "Wait by the launcher until his shadow settles. What deflects a knight? An official breakfast."],
	],
}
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

func scene_lines(beat: String) -> Array:
	if FLINT_STORY.has(beat):
		return FLINT_STORY[beat]
	return super.scene_lines(beat)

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
	health = health_capacity()
	step = "fit_regulator"
	enter("flint_intake", Vector2(58, 91))
	say_scene("flint_arrival")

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
			say_scene("crumbs_intro")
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
			say_scene("feather_fitted")
		"enter_rampart":
			step = "spring_switch"
			enter("flint_rampart", Vector2(61, 124))
		"flint_window":
			step = "flint_clear"
			say_scene("second_window")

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
		show_slash_contact(TOAST_SPOT)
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
			tone.play("crumbs_cluck")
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
	health = health_capacity()
	enter("flint_court", Vector2(109, 147))
	crumbs_hp = 3
	reset_crumbs_pass()
	say_scene("crumbs_retry")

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
			match crumbs_state:
				"tell": return "Sir Crumbs is lining up. Press E at the toaster!"
				"bait": return "The toast is up. Get beside the perch."
				"landed": return "Hit Sir Crumbs while he eats!"
				_: return "Get to the toaster before Sir Crumbs lines up a dive."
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
			draw_intake_flow()
			draw_flint_prop(2, FITTING - Vector2(0, 9), Color.WHITE if regulator_fitted else Color("#997988"))
			draw_chapter_prop(Art.VALVE, FLINT_GATE - Vector2(0, 12), Vector2(48, 48), MINT if keep_gate_open else Color.WHITE)
			if keep_gate_open:
				draw_door(FLINT_COURT_DOOR)
		"flint_court":
			draw_flint_decor(FLINT_CRATE, Vector2(38, 67))
			draw_flint_decor(FLINT_BARREL, Vector2(345, 68))
			draw_flint_prop(0, LAUNCHER - Vector2(0, 9))
			if step == "crumbs_fight" and crumbs_state in ["tell", "dive"]:
				var warmup := 1.0 - clampf(crumbs_time / 1.55, 0.0, 1.0)
				draw_arc(dive_target, 29.0, 0.0, TAU, 24, EMBER, 2.0)
				draw_arc(dive_target, lerpf(22.0, 29.0, warmup), time * 3.0, time * 3.0 + 3.4, 20, GOLD, 1.0)
				draw_flint_prop(1, LAUNCHER - Vector2(0, 19 + roundf(sin(time * 8.0) * 2.0)))
			if step == "crumbs_fight" and crumbs_state == "bait":
				var flight := clampf(1.0 - crumbs_time / 0.35, 0.0, 1.0)
				var toast := LAUNCHER.lerp(TOAST_SPOT, flight) - Vector2(0, 10.0 + 16.0 * sin(PI * flight))
				draw_flint_prop(1, toast.round())
			if step == "feather_loot":
				draw_flint_prop(3, TOAST_SPOT - Vector2(0, 8 + roundf(sin(time * 6.0) * 2.0)))
			if step == "enter_rampart": draw_door(RAMPART_DOOR)
		"flint_rampart":
			draw_crossing(162, 237, SPRING_SWITCH, rampart_open)
			if rampart_open:
				for plank in range(5):
					draw_chapter_prop(Art.BRIDGE, Vector2(170 + plank * 15, 124), Vector2(43, 48))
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
			draw_dama_actor(Vector2(100, 93), false)
		"flint_court":
			if step in ["crumbs_intro", "crumbs_fight", "feather_loot"]:
				var at := PERCH
				if crumbs_state == "landed" or step == "feather_loot":
					at = TOAST_SPOT
				elif crumbs_state == "dive":
					var dive := smoothstep(0.0, 1.0, 1.0 - crumbs_time / 0.27)
					at = PERCH.lerp(dive_target, dive)
				elif crumbs_state == "bait":
					var bait := smoothstep(0.0, 1.0, 1.0 - crumbs_time / 0.35)
					at = PERCH.lerp(TOAST_SPOT, bait)
				draw_crumbs(at, crumbs_pose())
			if step in ["craft_feather", "enter_rampart"]:
				draw_actor(BRAKKA, FEATHER_BENCH - Vector2(8, 6), false)
	draw_ray()
	if anchored():
		draw_arc(ray.round(), 10.0, 0, PI, 10, MINT, 1.0)

func crumbs_pose() -> int:
	if step == "feather_loot" or crumbs_state == "landed":
		return 3
	match crumbs_state:
		"tell": return 1
		"dive", "bait": return 2
	return 0

func draw_crumbs(at: Vector2, pose: int) -> void:
	var foot := at.round()
	draw_ellipse_pixels(foot + Vector2(0, 1))
	var bob := 0.0
	if pose == 0 or pose == 1:
		bob = roundf(sin(time * (9.0 if pose == 1 else 3.0)))
	elif pose == 3 and step == "crumbs_fight":
		bob = roundf(sin(time * 15.0))
	var size := Vector2(CRUMBS_CELL)
	var destination := foot - Vector2(size.x * 0.5, size.y - 3.0) + Vector2(0, bob)
	draw_texture_rect_region(CRUMBS_ATLAS, Rect2(destination, size),
		Rect2(Vector2(float(pose) * size.x, 0.0), size), Color.WHITE, false, true)
	if pose == 3 and step == "crumbs_fight":
		for index in range(6):
			var progress := fposmod(time * 2.1 + float(index) * 0.23, 1.0)
			var crumb := foot + Vector2(-17.0 - progress * (5.0 + index), -4.0 - sin(progress * PI) * (3.0 + index))
			box(Rect2(crumb.round(), Vector2(2, 1)), Color(GOLD, 0.95 - progress * 0.80))

func draw_ellipse_pixels(at: Vector2) -> void:
	box(Rect2(at - Vector2(18, 1), Vector2(36, 3)), Color("#211a2d88"))
	box(Rect2(at - Vector2(12, 3), Vector2(24, 7)), Color("#211a2d77"))

func draw_flint_decor(texture: Texture2D, foot: Vector2) -> void:
	var size := texture.get_size()
	draw_texture(texture, (foot - Vector2(size.x * 0.5, size.y - 1)).round())

func draw_flint_prop(index: int, center: Vector2, shade: Color = Color.WHITE) -> void:
	draw_texture_rect_region(FLINT_PROPS,
		Rect2((center - FLINT_PROP_CELL / 2.0).round(), FLINT_PROP_CELL),
		Rect2(Vector2(index * FLINT_PROP_CELL.x, 0.0), FLINT_PROP_CELL), shade, false, true)

func draw_intake_flow() -> void:
	for index in range(22):
		var speed := 43.0 if keep_gate_open else -100.0
		var x := 14.0 + fposmod(index * 37.0 + time * speed, 352.0)
		var y := 111 + (index * 7) % 34
		var width := 4 + index % 8
		var tint := Color("#a3eacf88") if keep_gate_open else Color("#81c5c77a")
		box(Rect2(roundf(x), y, width, 1), tint)
		if index % 5 == 0:
			box(Rect2(roundf(x + 3.0), y + 1, 2, 1), tint)
	if regulator_fitted:
		var lamp := Color("#a6edd7") if int(time * 3.0) % 4 != 0 else Color("#416a66")
		box(Rect2(FITTING - Vector2(3, 16), Vector2(4, 2)), lamp)

func draw_story_actor() -> void:
	if chapter_five and room == "flint_intake":
		draw_actor(FLINT_GORRIN, Vector2(279, 103), true)
		return
	super.draw_story_actor()

func draw_dialogue() -> void:
	super.draw_dialogue()
	if room == "flint_court" and not dialogue.is_empty() and dialogue.front()[0] == "SIR CRUMBS":
		box(Rect2(18, 154, 32, 30), Color("#423447"))
		draw_texture_rect_region(CRUMBS_ATLAS, Rect2(20, 156, 28, 27), Rect2(20, 9, 40, 38))
