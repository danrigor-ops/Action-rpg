extends "res://scripts/campaign.gd"

const DAMA = preload("res://art/dama.png")
const WELL_STORY = preload("res://scripts/empty_wells_story.gd")
const WELL_SHEET = preload("res://art/chapter3/well_atlas.png")
const WELL_CRATE = preload("res://art/props/spritecook/crate_intact.png")
const WELL_BARREL = preload("res://art/props/spritecook/barrel.png")
const WELL_TORCH = preload("res://art/props/spritecook/torch_stand.png")
const WELL_TILE := Vector2(64, 64)
const RATION_RECEIPT := Vector2(82, 150)
enum WellAsset { DAMA_IDLE, DAMA_WORK, KRAKEN_HEAD, KRAKEN_ARM, PEARL, WISP, PORTHOLE, HATCH, CAGE, BENCH, WELL_RIM, MEDALLION }

const WELL_ART := {
	"empty_wells": preload("res://art/chapter3/empty_wells.png"),
	"old_waterworks": preload("res://art/chapter3/old_waterworks.png"),
	"guildhall": preload("res://art/chapter3/guildhall.png"),
	"kraken_court": preload("res://art/chapter3/kraken_court.png"),
	"memory_cistern": preload("res://art/chapter3/memory_cistern.png"),
}
const WELL_TITLES := {
	"empty_wells": "THE CAPITAL  /  EMPTY WELLS DISTRICT",
	"old_waterworks": "THE CAPITAL  /  OLD WATERWORKS",
	"guildhall": "DROWNED GUILDHALL  /  HOLDING CELLS",
	"kraken_court": "DROWNED GUILDHALL  /  THREE-WELL COURT",
	"memory_cistern": "DROWNED GUILDHALL  /  MEMORY CISTERN",
}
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

func scene_lines(beat: String) -> Array:
	if WELL_STORY.LINES.has(beat):
		return WELL_STORY.LINES[beat]
	return super.scene_lines(beat)

func nearby_story_prop() -> Array:
	if chapter_three and room == "empty_wells" and not title_screen and not paused and not complete and dialogue.is_empty() and ray.distance_to(RATION_RECEIPT) <= 18.0:
		return [RATION_RECEIPT, "well_ration_receipt", []]
	return super.nearby_story_prop()

func finish_chapter_two() -> void:
	start_empty_wells()

func start_empty_wells() -> void:
	chapter_two = false
	chapter_three = true
	health = health_capacity()
	hook_time = 0.0
	step = "city_bridge"
	enter("empty_wells", Vector2(68, 125))
	say_scene("capital_arrival")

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
			say_scene("waterworks_arrival")
		"enter_guild":
			step = "free_dama"
			enter("guildhall", Vector2(52, 131))
			say_scene("voice_in_cell")
		"free_dama":
			dama_free = true
			step = "enter_court"
			say_scene("dama_freed")
		"enter_court":
			step = "kraken_intro"
			health = health_capacity()
			enter("kraken_court", Vector2(49, 143))
		"kraken_intro":
			step = "kraken_fight"
			say_scene("kraken_intro")
		"leave_court":
			step = "craft_ink"
			health = health_capacity()
			enter("memory_cistern", Vector2(49, 141))
			say_scene("cistern_arrival")
		"craft_ink":
			if not pearl:
				return
			pearl = false
			ink_guard = true
			spawn_imp(Vector2(178, 109), 2, 0.0)
			step = "reveal_mark"
			say_scene("ink_fitted")
			tone.play("craft")
		"read_memory":
			step = "wells_complete"
			say_scene("first_window")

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
		show_slash_contact(imp)
		hit_imp(1)
		return
	if step != "kraken_fight" or not aimed_at(active_well(), 34.0, -0.25):
		return
	if kraken_state != "open":
		show_slash_contact(active_well(), true)
		announce("Watch for the arm to land first", "interact")
		return
	show_slash_contact(active_well())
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
			tone.play("well_ripple")
		"ripple":
			kraken_state = "slap"
			kraken_time = 0.20
			if ray.distance_to(active_well()) < 38.0:
				if guard_time > 0.0:
					expose_kraken(2.35)
					show_perfect_guard(active_well())
					announce("Perfect guard! The arm is open.", "parry")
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
	health = health_capacity()
	if room == "memory_cistern":
		enter("memory_cistern", Vector2(49, 141))
		spawn_imp(Vector2(178, 109), 2, 0.0)
		say_scene("wisp_retry")
		return
	enter("kraken_court", Vector2(64, 154))
	kraken_hp = 3
	kraken_round = 0
	kraken_state = "rest"
	kraken_time = 1.15
	say_scene("kraken_retry")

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
			if kraken_state == "ripple":
				return "A well is rippling. Guard or move clear!"
			return "Watch the wells for the next ripple."
		"kraken_loot": return "Pick up the Kraken's ink pearl."
		"leave_court": return "Take the pearl to Dama's workbench."
		"craft_ink": return "Fit the Ink Guard at the cistern bench."
		"reveal_mark": return "Press C near the seal. Time a guard to repel the wisp."
		"read_memory": return "Look through the crown engine's test window."
		"wells_complete": return "CHAPTER 3 COMPLETE  /  THE RESERVOIR NEEDS A REGULATOR"
	return super.objective_text()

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

func draw_well_piece(piece: int, at: Vector2, tint: Color = Color.WHITE, scale_factor: float = 1.0, flip: bool = false, angle: float = 0.0) -> void:
	var size := WELL_TILE * scale_factor
	var cell_at := Vector2(piece % 4, floori(float(piece) / 4.0)) * WELL_TILE
	draw_set_transform(at.round(), angle, Vector2(-1, 1) if flip else Vector2.ONE)
	draw_texture_rect_region(WELL_SHEET, Rect2(-size * 0.5, size), Rect2(cell_at, WELL_TILE), tint, false, true)
	draw_set_transform(Vector2.ZERO)

func draw_well_scenery(texture: Texture2D, foot: Vector2, tint: Color = Color.WHITE) -> void:
	draw_texture(texture, (foot - Vector2(texture.get_width() * 0.5, texture.get_height())).round(), tint)

func draw_channel(left: float, right: float) -> void:
	for i in range(16):
		var x := left + 7.0 + fposmod(i * 23.0, right - left - 20.0)
		var y := 64.0 + fposmod(i * 31.0 + time * (4.0 + i % 3), 127.0)
		box(Rect2(roundf(x), roundf(y), 3 + i % 5, 1), Color(0.54, 0.75, 0.76, 0.16 + sin(i + time * 1.8) * 0.07))

func draw_room_objects() -> void:
	if not chapter_three:
		super.draw_room_objects()
		return
	match room:
		"empty_wells":
			draw_channel(167.0, 238.0)
			draw_waterworks_crossing(162, 239, CITY_RING, city_bridge)
			draw_well_scenery(WELL_BARREL, Vector2(120, 71), Color("#b4ae9d"))
			draw_well_scenery(WELL_CRATE, Vector2(315, 70), Color("#b4ae9d"))
			box(Rect2(RATION_RECEIPT - Vector2(6, 7), Vector2(13, 9)), Color("#342e36"))
			box(Rect2(RATION_RECEIPT - Vector2(5, 6), Vector2(11, 7)), Color("#debf8e"))
			for row in range(2):
				box(Rect2(RATION_RECEIPT + Vector2(-3, -4 + row * 2), Vector2(5 + row * 2, 1)), Color("#837071"))
		"old_waterworks":
			draw_channel(186.0, 247.0)
			draw_well_scenery(WELL_BARREL, Vector2(119, 74), Color("#a3b8ae"))
			draw_well_scenery(WELL_CRATE, Vector2(140, 73), Color("#a3b8ae"))
			var painted_cart := PIPE_CART - Vector2(0, 34) if pipe_clear else PIPE_CART
			draw_chapter_prop(Art.CART, painted_cart - Vector2(0, 7), Vector2(54, 54), Color("#bcb6b8"))
			if not pipe_clear and aimed_at(PIPE_CART, 58.0, 0.62):
				draw_action_hint(PIPE_CART, "V")
			if pipe_clear:
				draw_waterworks_crossing(181, 251, SLUICE_RING, sluice_bridge)
		"guildhall":
			draw_well_scenery(WELL_TORCH, Vector2(247, 71))
			draw_well_scenery(WELL_CRATE, Vector2(62, 73), Color("#aca2ac"))
			draw_well_piece(WellAsset.HATCH, Vector2(303, 65), Color("#b9b3b0"), 1.0)
		"kraken_court":
			for at in WELLS:
				draw_well_piece(WellAsset.WELL_RIM, at, Color("#cebecf"))
				var water := at + Vector2(0, -1)
				for i in range(3):
					box(Rect2((water + Vector2(-9 + i * 6, sin(time * 2.5 + i) * 1.4)).round(), Vector2(4, 1)), Color(0.50, 0.79, 0.85, 0.35))
			draw_kraken_well()
		"memory_cistern":
			draw_well_piece(WellAsset.BENCH, INK_BENCH - Vector2(0, 5))
			draw_well_scenery(WELL_CRATE, Vector2(122, 72), Color("#b59da8"))
			draw_well_scenery(WELL_TORCH, Vector2(242, 72))
			draw_cistern()
	if step in ["enter_waterworks", "enter_guild", "enter_court", "leave_court"]:
		draw_well_piece(WellAsset.HATCH, target() - Vector2(0, 7), Color.WHITE, 0.76)
	draw_marker(target())

func draw_waterworks_crossing(left: int, right: int, ring: Vector2, is_open: bool) -> void:
	if not is_open:
		draw_crossing(left, right, ring, false)
		return
	var height := 27.0
	var origin := Vector2(left - 2, ring.y - 13)
	draw_rect(Rect2(origin, Vector2(right - left + 4, height)), Color("#252330"))
	for x in range(left, right, 8):
		var width := minf(right - x, 7.0)
		draw_rect(Rect2(x, ring.y - 11, width, 22), Color("#615d61").lerp(Color("#8a8178"), float(x % 5) / 6.0))
		draw_rect(Rect2(x, ring.y - 11, 1, 22), Color("#afa09a"))
		for y in [-9, 8]:
			draw_rect(Rect2(x + 2, ring.y + y, 2, 2), Color("#c5a779"))
	draw_line(origin, Vector2(right + 2, origin.y), Color("#d5a870"), 2)
	draw_line(origin + Vector2(0, height - 2), Vector2(right + 2, origin.y + height - 2), Color("#8d6e60"), 2)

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
		draw_well_piece(WellAsset.PEARL, position + Vector2(0, roundf(sin(time * 6.0) * 3.0)), Color.WHITE, 1.12)
		return
	if step != "kraken_fight":
		return
	match kraken_state:
		"ripple", "slap":
			var radius := 38.0 if kraken_state == "slap" else 32.0 + sin(time * 11.0) * 6.0
			draw_arc(position, radius, 0.0, TAU, 24, GOLD, 2.0)
			draw_arc(position, radius - 7.0, 0.0, TAU, 20, Color("#b99ccd"), 1.0)
			if kraken_state == "slap":
				var hit := clampf((0.20 - kraken_time) * 5.0, 0.0, 1.0)
				for i in range(10):
					var droplet := position + Vector2.from_angle(i * TAU / 10.0) * (8.0 + hit * 30.0)
					box(Rect2(droplet.round(), Vector2(2, 2)), Color(0.64, 0.83, 0.91, 1.0 - hit))
		"open":
			draw_well_piece(WellAsset.PEARL, position + Vector2(0, 18), Color(1, 1, 1, 0.65), 0.72)

func draw_cistern() -> void:
	if mark_revealed:
		var opening := Rect2(279, 102, 72, 37)
		box(opening, Color("#263a52"))
		box(Rect2(286, 108, 56, 17), Color("#6c6b82"))
		box(Rect2(292, 109, 49, 13), Color("#ad8885"))
		draw_texture_rect_region(STORY_VIEWS["first_window"], Rect2(291, 107, 51, 18), Rect2(258, 106, 85, 34), Color("#b2c1d3"))
		draw_well_piece(WellAsset.PORTHOLE, Vector2(318, 121), Color(0.96, 0.92, 1.0, 0.55), 0.96)
		for i in range(5):
			var x := 280.0 + fposmod(time * 13.0 + i * 17.0, 55.0)
			box(Rect2(roundf(x), 128 + i % 3 * 3, 13, 1), Color("#7bafb8"))
		draw_well_piece(WellAsset.MEDALLION, INK_MARK, Color(1, 1, 1, 0.78 + 0.16 * sin(time * 9.0)), 1.08)
	else:
		draw_barrier(258, 77, 179)
		draw_arc(INK_MARK, 12, 0.0, TAU, 12, Color("#888193"), 1)
		if ink_guard and ray.distance_to(INK_MARK) <= MARK_REACH:
			draw_action_hint(INK_MARK, "C")

func chapter_one_portrait(speaker: String) -> int:
	if chapter_three:
		if speaker == "VOICE IN THE CELL":
			return 6
		return int(CHAPTER_ONE_PORTRAITS.get(speaker, -1))
	return super.chapter_one_portrait(speaker)

func draw_dama_actor(at: Vector2, flip: bool = false) -> void:
	var speaking := not dialogue.is_empty() and String(dialogue.front()[0]) in ["DAMA", "VOICE IN THE CELL"]
	var studying := room == "memory_cistern" and int(time * 2.0) % 7 < 2
	draw_well_piece(WellAsset.DAMA_WORK if speaking or studying else WellAsset.DAMA_IDLE,
		at - Vector2(0, 11), Color.WHITE, 1.0, flip)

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
	if step == "kraken_fight" and kraken_state in ["ripple", "slap", "open"]:
		actors.append([active_well(), "kraken"])
	actors.sort_custom(func(a: Array, b: Array) -> bool: return a[0].y < b[0].y)
	for actor in actors:
		match actor[1]:
			"ray": draw_ray()
			"brakka": draw_actor(BRAKKA, actor[0], false)
			"dama":
				var at: Vector2 = actor[0]
				draw_dama_actor(at, ray.x < at.x)
				if room == "guildhall" and not dama_free:
					draw_well_piece(WellAsset.CAGE, Vector2(303, 73), Color.WHITE, 1.0)
			"kraken":
				var at: Vector2 = actor[0]
				var rise := 0.0
				if kraken_state == "ripple":
					rise = smoothstep(1.1, 0.0, kraken_time)
				else:
					rise = 1.0
				draw_well_piece(WellAsset.KRAKEN_HEAD, at - Vector2(0, 4 + 10 * rise), Color(1, 1, 1, rise),
					0.80 + 0.20 * rise, ray.x < at.x)
				if kraken_state == "slap" or kraken_state == "open":
					var angle := -0.16 + 0.24 * kraken_time if kraken_state == "slap" else 0.0
					draw_well_piece(WellAsset.KRAKEN_ARM, at + Vector2(13, 9), Color.WHITE, 1.0, false, angle)
			"wisp":
				var tint := GOLD if imp_state == "tell" and int(time * 18.0) % 2 == 0 else Color.WHITE
				draw_well_piece(WellAsset.WISP, imp - Vector2(0, 9 + roundf(sin(time * 7.0) * 2.0)), tint, 1.0, ray.x < imp.x)
	draw_hook_line()
	draw_ink_burst()

func draw_ink_burst() -> void:
	if ink_timer > 0.0:
		for index in range(10):
			var offset := Vector2.from_angle(index * TAU / 10.0) * (7.0 + (0.55 - ink_timer) * 25)
			box(Rect2((ink_origin + offset).round(), Vector2(3, 3)), Color(INK_COLOR, ink_timer / 0.55))
