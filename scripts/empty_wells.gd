extends "res://scripts/campaign.gd"

const WELL_ART := {
	"empty_wells": preload("res://art/empty_wells.png"),
	"old_waterworks": preload("res://art/old_waterworks.png"),
	"guildhall": preload("res://art/guildhall.png"),
	"kraken_court": preload("res://art/kraken_court.png"),
	"memory_cistern": preload("res://art/memory_cistern.png"),
}
const WELL_TITLES := {
	"empty_wells": "THE CAPITAL  /  EMPTY WELLS DISTRICT",
	"old_waterworks": "THE CAPITAL  /  OLD WATERWORKS",
	"guildhall": "DROWNED GUILDHALL  /  HOLDING CELLS",
	"kraken_court": "DROWNED GUILDHALL  /  THREE-WELL COURT",
	"memory_cistern": "DROWNED GUILDHALL  /  MEMORY CISTERN",
}
const KRAKEN = preload("res://art/well_kraken.png")
const DAMA = preload("res://art/dama.png")
const CAPITAL_EXIT := Vector2(351, 124)
const CITY_RING := Vector2(214, 123)
const PIPE_CART := Vector2(109, 139)
const SLUICE_RING := Vector2(224, 122)
const GUILD_EXIT := Vector2(353, 121)
const CELL := Vector2(303, 109)
const COURT_EXIT := Vector2(347, 163)
const WELLS: Array[Vector2] = [Vector2(98, 118), Vector2(192, 102), Vector2(288, 124)]
const WELL_ORDER: Array[int] = [0, 2, 1]
const KRAKEN_INTRO := Vector2(63, 135)
const CISTERN_EXIT := Vector2(353, 132)
const INK_BENCH := Vector2(76, 139)
const INK_MARK := Vector2(224, 125)
const MARK_REACH := 32.0
const VIEWPORT := Vector2(318, 123)
const INK_COLOR := Color("#b7a5df")

var chapter_three := false
var city_bridge := false
var pipe_clear := false
var sluice_bridge := false
var dama_free := false
var pearl := false
var ink_guard := false
var mark_revealed := false
var ink_timer := 0.0
var ink_origin := Vector2.ZERO
var kraken_hp := 3
var kraken_round := 0
var kraken_state := "rest"
var kraken_time := 0.8

func _ready() -> void:
	super._ready()
	bind_key("start_empty_wells", KEY_3)

func _input(event: InputEvent) -> void:
	if title_screen and event.is_action_pressed("start_empty_wells") and not event.is_echo():
		title_screen = false
		forged = true
		bridgehook = true
		start_empty_wells()
		return
	super._input(event)

func finish_chapter_two() -> void:
	start_empty_wells()

func start_empty_wells() -> void:
	chapter_two = false
	chapter_three = true
	health = MAX_HEALTH
	hook_time = 0.0
	step = "city_bridge"
	enter("empty_wells", Vector2(68, 125))
	say([
		["BRAKKA", "The king locked the main gate. That ring across\nthe channel opens an old service crossing."],
		["RAY", "Those people are queueing at a dry well."],
		["BRAKKA", "My mum told the crown where its water was going.\nThey put her in the guild prison for it."],
	])

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if not chapter_three or paused or complete or not dialogue.is_empty():
		return
	hook_time = maxf(0.0, hook_time - delta)
	ink_timer = maxf(0.0, ink_timer - delta)
	if room == "memory_cistern" and ink_guard and imp_hp > 0 and step != "wells_complete":
		tick_imp(delta)
	match step:
		"kraken_fight":
			tick_kraken(delta)
		"kraken_loot":
			if ray.distance_to(active_well()) < 17.0:
				pearl = true
				step = "leave_court"
				announce("Ink pearl collected", "loot")
		"wells_complete":
			finish_chapter_three()

func finish_chapter_three() -> void:
	complete = true
	tone.play("clear")

func blocked(point: Vector2) -> bool:
	if super.blocked(point):
		return true
	match room:
		"empty_wells":
			return point.x > 162.0 and point.x < 239.0 and (not city_bridge or absf(point.y - CITY_RING.y) > 14.0)
		"old_waterworks":
			var cart_at := PIPE_CART - Vector2(0, 34) if pipe_clear else PIPE_CART
			return Rect2(cart_at - Vector2(13, 10), Vector2(26, 20)).has_point(point) or (
				point.x > 181.0 and point.x < 251.0 and (not sluice_bridge or absf(point.y - SLUICE_RING.y) > 14.0)
			)
		"memory_cistern":
			return point.x > 259.0 and not mark_revealed
	return false

func arms_ready() -> bool:
	return chapter_three or super.arms_ready()

func target() -> Vector2:
	match step:
		"enter_waterworks": return CAPITAL_EXIT
		"enter_guild": return GUILD_EXIT
		"free_dama": return CELL
		"enter_court": return COURT_EXIT
		"kraken_intro": return KRAKEN_INTRO
		"leave_court": return CISTERN_EXIT
		"craft_ink": return INK_BENCH
		"read_memory": return VIEWPORT
	return super.target()

func use() -> void:
	if not chapter_three or title_screen or paused or complete or not dialogue.is_empty():
		super.use()
		return
	if ray.distance_to(target()) > 22.0:
		return
	match step:
		"enter_waterworks":
			step = "waterworks_cart"
			enter("old_waterworks", Vector2(46, 139))
			say([["BRAKKA", "A supply cart's wedged against the flow valve.\nSteam it clear, then hook the sluice ring."]])
		"enter_guild":
			step = "free_dama"
			enter("guildhall", Vector2(52, 131))
			say([["VOICE IN THE CELL", "If that sound is Brakka's steam fitting,\nyou've scratched the paint on another valve."]])
		"free_dama":
			dama_free = true
			step = "enter_court"
			say([
				["BRAKKA", "Mum? I've got the plans you drew."],
				["DAMA", "Good. There was a drought. I signed off on the\nengine because the wells were already failing."],
				["DAMA", "Now it pulls water through time. If the king\nlocks it onto your tape, Ray, he'll drain your river."],
				["RAY", "Then we should probably keep my tape away from him."],
			])
		"enter_court":
			step = "kraken_intro"
			health = MAX_HEALTH
			enter("kraken_court", Vector2(49, 143))
		"kraken_intro":
			step = "kraken_fight"
			say([
				["WELL KRAKEN", "The bucket stays on. It is a crown."],
				["DAMA", "Watch the rippling well. Guard the slap or dodge\naside. Hit the arm when it lands."],
			])
		"leave_court":
			step = "craft_ink"
			health = MAX_HEALTH
			enter("memory_cistern", Vector2(49, 141))
			say([["DAMA", "Bring the pearl to the bench. Its ink will show\nus the survey marks through the grime."]])
		"craft_ink":
			if not pearl:
				return
			pearl = false
			ink_guard = true
			spawn_imp(Vector2(178, 109), 2, 0.0)
			step = "reveal_mark"
			say([
				["DAMA", "Ink Guard fitted. A timed block releases a puff.\nTry a guard by that spot on the floor."],
				["RAY", "The ink goes on the floor and not my shoes?"],
				["BRAKKA", "You have very optimistic shoes."],
			])
			tone.play("craft")
		"read_memory":
			step = "wells_complete"
			say([
				["RAY", "That's the shop. Uncle's standing in floodwater."],
				["DAMA", "That was a test opening. We can shut it, but we\nneed to get the reservoir running first."],
				["BRAKKA", "We need a regulator. I know a dragon with one.\nHe's going to want receipts."],
			])

func throw_hook() -> void:
	var ready := hook_time <= 0.0
	super.throw_hook()
	if not chapter_three or not ready or hook_time <= 0.0:
		return
	if step == "city_bridge" and aimed_at(CITY_RING, HOOK_RANGE, 0.76):
		hook_end = CITY_RING
		city_bridge = true
		step = "enter_waterworks"
		announce("Service bridge lowered", "clear")
	elif step == "waterworks_ring" and aimed_at(SLUICE_RING, HOOK_RANGE, 0.76):
		hook_end = SLUICE_RING
		sluice_bridge = true
		step = "enter_guild"
		announce("Sluice grate lowered", "clear")

func steam() -> void:
	var ready := steam_recovery <= 0.0
	super.steam()
	if ready and steam_recovery > 0.0 and step == "waterworks_cart" and aimed_at(PIPE_CART, 58.0, 0.62):
		pipe_clear = true
		step = "waterworks_ring"
		announce("Valve cleared. Hook the sluice ring.", "hit")

func active_well() -> Vector2:
	return WELLS[WELL_ORDER[kraken_round % WELL_ORDER.size()]]

func strike() -> void:
	var ready := attack_time <= 0.0 and evade_time <= 0.0
	super.strike()
	if not ready or attack_time <= 0.0:
		return
	if room == "memory_cistern" and ink_guard and imp_hp > 0 and aimed_at(imp, 30.0, -0.1):
		hit_imp(1)
		return
	if step != "kraken_fight" or not aimed_at(active_well(), 34.0, -0.25):
		return
	if kraken_state != "open":
		announce("Watch for the arm to land first", "interact")
		return
	kraken_hp -= 1
	tone.play("hit")
	if kraken_hp == 0:
		step = "kraken_loot"
		announce("Bucket crown dislodged", "clear")
	else:
		advance_well()

func guard() -> void:
	var ready := guard_recovery <= 0.0
	super.guard()
	if not chapter_three or not ready or guard_time <= 0.0:
		return
	if room == "memory_cistern" and ink_guard and imp_hp > 0 and imp_state == "tell" and aimed_at(imp, 36.0, -0.25):
		ink_burst(imp)
		hit_imp(2)
		announce("Ink Guard interrupted the wisp", "guard")
	if step == "reveal_mark" and ray.distance_to(INK_MARK) <= MARK_REACH:
		ink_burst(INK_MARK)
		mark_revealed = true
		step = "read_memory"
		announce("Hidden survey mark revealed", "loot")

func ink_burst(at: Vector2) -> void:
	ink_origin = at
	ink_timer = 0.55

func tick_kraken(delta: float) -> void:
	kraken_time -= delta
	if kraken_time > 0.0:
		return
	match kraken_state:
		"rest":
			kraken_state = "ripple"
			kraken_time = 1.85 if kraken_hp > 1 else 1.35
			tone.play("charge")
		"ripple":
			kraken_state = "slap"
			kraken_time = 0.20
			if ray.distance_to(active_well()) < 38.0:
				if guard_time > 0.0:
					expose_kraken(2.35)
					announce("Perfect guard! The arm is open.", "guard")
				else:
					hurt()
		"slap":
			expose_kraken(1.70)
		"open":
			advance_well()

func expose_kraken(duration: float) -> void:
	kraken_state = "open"
	kraken_time = duration

func advance_well() -> void:
	kraken_round += 1
	kraken_state = "rest"
	kraken_time = 0.65

func hurt() -> void:
	if not chapter_three:
		super.hurt()
		return
	if invulnerable > 0.0:
		return
	health -= 1
	invulnerable = 0.9
	tone.play("hurt")
	if health > 0:
		return
	health = MAX_HEALTH
	if room == "memory_cistern":
		enter("memory_cistern", Vector2(49, 141))
		spawn_imp(Vector2(178, 109), 2, 0.0)
		say([["DAMA", "Wait for the wisp to flash, then guard."]])
		return
	enter("kraken_court", Vector2(64, 154))
	kraken_hp = 3
	kraken_round = 0
	kraken_state = "rest"
	kraken_time = 1.15
	say([["DAMA", "The well ripples first. Stay outside the ring\nuntil the arm lands."]])

func room_background() -> Texture2D:
	return WELL_ART[room] if chapter_three else super.room_background()

func room_title() -> String:
	return WELL_TITLES[room] if chapter_three else super.room_title()

func objective_text() -> String:
	match step:
		"city_bridge": return "CHAPTER 3  /  Hook the brass ring across the channel."
		"enter_waterworks": return "Cross the service bridge to the old waterworks."
		"waterworks_cart": return "Face the supply cart and push it with steam."
		"waterworks_ring": return "Hook the sluice ring to lower the grate."
		"enter_guild": return "Cross the sluice grate to the Drowned Guildhall."
		"free_dama": return "Free Dama from the holding cell."
		"enter_court": return "Lead Dama through the three-well court."
		"kraken_intro": return "Investigate the noise from the wells."
		"kraken_fight":
			if kraken_state == "open":
				return "The arm is down. Move in and swing!"
			return "Watch the ripples. Guard or dodge the slap."
		"kraken_loot": return "Pick up the Kraken's ink pearl."
		"leave_court": return "Take the pearl to Dama's workbench."
		"craft_ink": return "Fit the Ink Guard at the cistern bench."
		"reveal_mark": return "Press C near the seal. Time a guard to repel the wisp."
		"read_memory": return "Look through the crown engine's test window."
		"wells_complete": return "CHAPTER 3 COMPLETE  /  THE RESERVOIR NEEDS A REGULATOR"
	return super.objective_text()

func draw_title() -> void:
	super.draw_title()
	box(Rect2(53, 122, 278, 45), Color("#251e2d"))
	center_at(134, "Chapters 1–3", 10, MINT)
	center_at(157, "E  Start at Melaka    2  Ironwood Road    3  Empty Wells", 10)

func draw_completion() -> void:
	if chapter_three:
		draw_card("Chapter 3 complete", "Next stop: the dragon's vault. Press E for the title.")
	else:
		super.draw_completion()

func gear_text() -> String:
	return "Ink Guard" if ink_guard else super.gear_text()

func draw_hud() -> void:
	super.draw_hud()
	if step == "kraken_fight":
		box(Rect2(324, 19, 45, 5), Color("#563747"))
		box(Rect2(325, 20, 14 * kraken_hp, 3), INK_COLOR)

func draw_room_objects() -> void:
	if not chapter_three:
		super.draw_room_objects()
		return
	match room:
		"empty_wells":
			draw_crossing(162, 239, CITY_RING, city_bridge)
		"old_waterworks":
			draw_cart(PIPE_CART - Vector2(0, 34) if pipe_clear else PIPE_CART)
			if not pipe_clear and aimed_at(PIPE_CART, 58.0, 0.62):
				draw_action_hint(PIPE_CART, "V")
			if pipe_clear:
				draw_crossing(181, 251, SLUICE_RING, sluice_bridge)
		"guildhall":
			if not dama_free:
				for x in range(279, 331, 8):
					box(Rect2(x, 65, 2, 26), Color("#9c9e9c"))
		"kraken_court":
			draw_kraken_well()
		"memory_cistern":
			draw_cistern()
	if step in ["enter_waterworks", "enter_guild", "enter_court", "leave_court"]:
		draw_door(target())
	draw_marker(target())

func draw_crossing(left: int, right: int, ring: Vector2, is_open: bool) -> void:
	if is_open:
		box(Rect2(left - 2, ring.y - 13, right - left + 4, 27), INK)
		box(Rect2(left - 1, ring.y - 11, right - left + 2, 23), Color("#72716f"))
		for x in range(left, right, 7):
			box(Rect2(x, ring.y - 10, 1, 21), Color("#474b55"))
		box(Rect2(left - 2, ring.y - 13, right - left + 4, 2), GOLD)
		box(Rect2(left - 2, ring.y + 11, right - left + 4, 2), GOLD)
	else:
		draw_pickup(ring, GOLD)
		draw_arc(ring, 8.0, 0.0, TAU, 14, GOLD, 1.0)
		if aimed_at(ring, HOOK_RANGE, 0.76):
			draw_action_hint(ring, "B")

func draw_kraken_well() -> void:
	var position := active_well().round()
	if step == "kraken_loot":
		draw_pickup(position, INK_COLOR)
		return
	if step != "kraken_fight":
		return
	match kraken_state:
		"ripple", "slap":
			var radius := 38.0 if kraken_state == "slap" else 32.0 + sin(time * 11.0) * 6.0
			draw_arc(position, radius, 0.0, TAU, 24, GOLD, 2.0)
			draw_arc(position, radius - 7.0, 0.0, TAU, 20, Color("#b99ccd"), 1.0)
			if kraken_state == "slap":
				draw_line(position - Vector2(23, 10), position + Vector2(25, 14), INK_COLOR, 5)
		"open":
			draw_pickup(position + Vector2(0, 13), INK_COLOR)

func draw_cistern() -> void:
	if mark_revealed:
		var opening := Rect2(279, 102, 72, 37)
		box(opening, Color("#263a52"))
		box(Rect2(286, 108, 56, 17), Color("#6c6b82"))
		box(Rect2(292, 109, 49, 13), Color("#ad8885"))
		draw_tape(Vector2(301, 118))
		box(Rect2(328, 111, 6, 13), CREAM)
		for i in range(5):
			var x := 280.0 + fposmod(time * 13.0 + i * 17.0, 55.0)
			box(Rect2(roundf(x), 128 + i % 3 * 3, 13, 1), Color("#7bafb8"))
		draw_arc(INK_MARK, 12, 0.0, TAU, 12, INK_COLOR, 2)
		draw_line(INK_MARK - Vector2(8, 0), INK_MARK + Vector2(8, 0), INK_COLOR, 2)
	else:
		draw_barrier(258, 77, 179)
		draw_arc(INK_MARK, 12, 0.0, TAU, 12, Color("#888193"), 1)
		if ink_guard and ray.distance_to(INK_MARK) <= MARK_REACH:
			draw_action_hint(INK_MARK, "C")

func draw_cast() -> void:
	if not chapter_three:
		super.draw_cast()
		return
	var actors: Array = [[ray, "ray"]]
	match room:
		"empty_wells": actors.append([Vector2(52, 115), "brakka"])
		"guildhall":
			var position := Vector2(289, 120) if dama_free else Vector2(305, 87)
			actors.append([position, "dama"])
		"memory_cistern":
			actors.append([Vector2(70, 134), "dama"])
			if ink_guard and imp_hp > 0 and step != "wells_complete":
				actors.append([imp, "wisp"])
	if step == "kraken_fight" and kraken_state in ["slap", "open"]:
		actors.append([active_well(), "kraken"])
	actors.sort_custom(func(a: Array, b: Array) -> bool: return a[0].y < b[0].y)
	for actor in actors:
		match actor[1]:
			"ray": draw_ray()
			"brakka": draw_actor(BRAKKA, actor[0], false)
			"dama": draw_actor(DAMA, actor[0], ray.x < actor[0].x)
			"kraken": draw_actor(KRAKEN, actor[0], ray.x < actor[0].x, Color.WHITE, 2)
			"wisp":
				var tint := GOLD if imp_state == "tell" and int(time * 18.0) % 2 == 0 else INK_COLOR
				draw_actor(KRAKEN, imp, ray.x < imp.x, tint, 0.75, 3 + sin(time * 7.0) * 2.0)
	draw_hook_line()
	draw_ink_burst()

func draw_ink_burst() -> void:
	if ink_timer > 0.0:
		for index in range(10):
			var offset := Vector2.from_angle(index * TAU / 10.0) * (7.0 + (0.55 - ink_timer) * 25)
			box(Rect2((ink_origin + offset).round(), Vector2(3, 3)), Color(INK_COLOR, ink_timer / 0.55))
