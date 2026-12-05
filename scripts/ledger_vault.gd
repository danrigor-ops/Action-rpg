extends "res://scripts/empty_wells.gd"

const VAULT_ART := {
	"ledger_registry": preload("res://art/chapter4/ledger_registry.png"),
	"vault_catwalk": preload("res://art/chapter4/vault_catwalk.png"),
	"wyrm_auction": preload("res://art/chapter4/wyrm_auction.png"),
	"vault_drain": preload("res://art/chapter4/vault_drain.png"),
}
const VAULT_TITLES := {
	"ledger_registry": "GILDED LEDGER VAULT  /  REGISTRY",
	"vault_catwalk": "GILDED LEDGER VAULT  /  SERVICE CATWALK",
	"wyrm_auction": "GILDED LEDGER VAULT  /  AUCTION FLOOR",
	"vault_drain": "GILDED LEDGER VAULT  /  DRAINAGE CHANNEL",
}
const VAULT_CAST = preload("res://art/chapter4/vault_cast.png")
const VAULT_CELL := Vector2(72, 52)
const VAULT_CRATE = preload("res://art/props/spritecook/crate_intact.png")
const VAULT_BARREL = preload("res://art/props/spritecook/barrel.png")
const VAULT_TORCH = preload("res://art/props/spritecook/torch_stand.png")
const VAULT_SCENES := {
	"vault_arrival": [
		["RAY", "They put a velvet rope around the emergency exit."],
		["BRAKKA", "Once the city paid for both. Now the rope belongs to the vault and the exit is Lot Two."],
		["RAY", "Please tell me the pressure regulator isn't on that list."],
		["BRAKKA", "Lot Seven. Mum said there's an erased entry under the sale. Try your Ink Guard on the ledger."],
	],
	"read_emergency_clause": [
		["RAY", "Section Seven. In a water emergency, the district gets the regulator. No sale, no auction."],
		["BRAKKA", "Mum used to read that line out loud at inspections. She said it was the only line anybody would ever need."],
		["RAY", "Who's the signature under the bit where they crossed it out?"],
		["BRAKKA", "The Auditor's. Bring it. He can hardly object to his own handwriting."],
		["RAY", "A dragon who can repossess the floor? I reckon he'll find a way."],
	],
	"vault_catwalk_arrival": [
		["BRAKKA", "Next time Mum asks what we did with the Bridgehook, we took the stairs."],
		["RAY", "There aren't any stairs."],
		["BRAKKA", "Exactly. Hook the brass ring. We'll reach the auction under the balcony."],
	],
	"wyrm_intro": [
		["AUDITOR WYRM", "Lot Seven. One pressure regulator. Lightly used, rarely in the public interest. Do I hear a hundred crowns?"],
		["RAY", "Section Seven. The well queues go round the block. You signed the rule that gives them this regulator."],
		["AUDITOR WYRM", "An objection! Please file one original and three copies. Also, the floor you're standing on is mine now."],
		["BRAKKA", "Move off the marked lots. When the stamp jams, hit the clasp under his chin."],
	],
	"regulator_released": [
		["AUDITOR WYRM", "Fine. Released under Section Seven. I keep the receipt."],
		["RAY", "Can you stamp my copy? In case the next person wants me to fight the floor."],
		["AUDITOR WYRM", "No. Someone appears to have damaged my stamp."],
		["BRAKKA", "Bring his counterweight to the bench. We'll get the regulator out through the drain."],
	],
	"counterweight_fitted": [
		["BRAKKA", "Counterweight Core fitted. Hold G to stand firm in the flow. Press E beside a latch."],
		["RAY", "A sword with a parking brake. Finally."],
	],
	"drain_arrival": [
		["RAY", "How do you know where the drain goes?"],
		["BRAKKA", "Mum used to leave the gate open when those men came to auction off her tools. Follow the dry bank. Step in beside each latch, hold G, then press E."],
	],
	"regulator_handover": [
		["DAMA", "You got it. This can feed the first district, if we reopen the sluice at Flint Keep."],
		["BRAKKA", "The Auditor put it in a sale. Your old rule was still there under the ink, though."],
		["DAMA", "You left him the receipt, I hope. He used to keep those in his socks."],
		["SIR GORRIN", "Varruk sent knights to close the keep. They have my old orders."],
		["RAY", "Can you get them to listen?"],
		["SIR GORRIN", "I'll give them a new order in person. I'll meet you at the intake."],
	],
	"wyrm_retry": [
		["BRAKKA", "The middle aisle stays put. No idea why. Let's not give him a chance to look it up."],
	],
	"vault_invoice": [
		["RAY", "Lot Seven. Pay in full. No coins showing unusual wear or signs of empathy."],
		["BRAKKA", "That last bit is new. Someone crossed out 'tin'."],
	],
}
const LEDGER := Vector2(178, 124)
const REGISTRY_DOOR := Vector2(344, 119)
const AUCTION_RING := Vector2(228, 123)
const AUCTION_DOOR := Vector2(351, 122)
const WYRM_INTRO := Vector2(102, 140)
const COUNTER_CLAIM := Vector2(148, 153)
const WYRM_SEAT := Vector2(192, 116)
const COUNTERWEIGHT_DROP := Vector2(207, 132)
const REGULATOR := Vector2(327, 105)
const VAULT_BENCH := Vector2(301, 152)
const DRAIN_DOOR := Vector2(352, 166)
const DRAIN_EXIT := Vector2(350, 166)
const DRAIN_SPAWN := Vector2(47, 165)
const SLUICE_LATCHES: Array[Vector2] = [Vector2(139, 129), Vector2(267, 129)]
const LEFT_LOT := Rect2(19, 69, 149, 118)
const RIGHT_LOT := Rect2(216, 69, 151, 118)
const EMBER := Color("#f5a272")

var chapter_four := false
var ledger_visible := false
var auction_bridge := false
var vault_bridge_reveal_at := -10.0
var vault_last_latch_at := -10.0
var weight_loot := false
var has_regulator := false
var counterweight_core := false
var opened_latches := 0
var wyrm_hp := 3
var wyrm_round := 0
var wyrm_state := "rest"
var wyrm_timer := 1.1
var invoices: Array[Vector2] = []
var invoice_velocity: Array[Vector2] = []
var invoice_target := Vector2.DOWN

func scene_lines(beat: String) -> Array:
	if VAULT_SCENES.has(beat):
		return VAULT_SCENES[beat]
	return super.scene_lines(beat)

func _ready() -> void:
	super._ready()
	bind_key("anchor", KEY_G)
	bind_axis("anchor", JOY_AXIS_TRIGGER_LEFT, 1.0)

func finish_chapter_three() -> void:
	start_ledger_vault()

func start_ledger_vault() -> void:
	chapter_three = false
	chapter_four = true
	health = health_capacity()
	hook_time = 0.0
	ink_timer = 0.0
	step = "reveal_ledger"
	enter("ledger_registry", Vector2(64, 128))
	say_scene("vault_arrival")

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if not chapter_four or paused or complete or not dialogue.is_empty():
		return
	hook_time = maxf(0.0, hook_time - delta)
	ink_timer = maxf(0.0, ink_timer - delta)
	match step:
		"wyrm_fight":
			tick_wyrm(delta)
		"collect_weight":
			if ray.distance_to(COUNTERWEIGHT_DROP) < 16.0:
				weight_loot = true
				step = "take_regulator"
				announce("Wyrm counterweight recovered", "loot")
		"drain_latch":
			if in_current() and not anchored():
				move_ray(Vector2(-120.0 * delta, 0))
		"vault_clear":
			finish_chapter_four()

func finish_chapter_four() -> void:
	complete = true
	tone.play("clear")

func blocked(point: Vector2) -> bool:
	if super.blocked(point):
		return true
	if room == "vault_catwalk":
		return point.x > 151.0 and point.x < 260.0 and (not auction_bridge or absf(point.y - AUCTION_RING.y) > 14.0)
	return false

func arms_ready() -> bool:
	return chapter_four or super.arms_ready()

func anchored() -> bool:
	return room == "vault_drain" and counterweight_core and Input.is_action_pressed("anchor")

func in_current() -> bool:
	return ray.y >= 111.0 and ray.y <= 144.0

func move_ray(motion: Vector2) -> void:
	if not anchored():
		super.move_ray(motion)

func target() -> Vector2:
	match step:
		"read_ledger": return LEDGER
		"enter_catwalk": return REGISTRY_DOOR
		"enter_auction": return AUCTION_DOOR
		"wyrm_intro": return WYRM_INTRO
		"wyrm_fight":
			if wyrm_state == "notice":
				return COUNTER_CLAIM
		"take_regulator": return REGULATOR
		"craft_counterweight": return VAULT_BENCH
		"enter_drain": return DRAIN_DOOR
		"drain_latch": return SLUICE_LATCHES[opened_latches]
		"deliver_regulator": return DRAIN_EXIT
	return super.target()

func use() -> void:
	if not chapter_four or paused or complete or not dialogue.is_empty():
		super.use()
		return
	var reach := 17.0 if step == "drain_latch" else 22.0
	if ray.distance_to(target()) > reach:
		return
	match step:
		"read_ledger":
			step = "enter_catwalk"
			say_scene("read_emergency_clause")
		"enter_catwalk":
			step = "vault_ring"
			enter("vault_catwalk", Vector2(61, 123))
			say_scene("vault_catwalk_arrival")
		"enter_auction":
			step = "wyrm_intro"
			enter("wyrm_auction", Vector2(70, 143))
		"wyrm_intro":
			step = "wyrm_fight"
			say_scene("wyrm_intro")
		"wyrm_fight":
			if wyrm_state == "notice":
				wyrm_state = "open"
				wyrm_timer = 2.6
				invoices.clear()
				invoice_velocity.clear()
				announce("Self-stamped! The Wyrm just repossessed its own desk.", "stamp_jam")
		"take_regulator":
			has_regulator = true
			step = "craft_counterweight"
			say_scene("regulator_released")
		"craft_counterweight":
			if not weight_loot:
				return
			counterweight_core = true
			weight_loot = false
			step = "enter_drain"
			say_scene("counterweight_fitted")
			tone.play("craft")
		"enter_drain":
			step = "drain_latch"
			enter("vault_drain", DRAIN_SPAWN)
			say_scene("drain_arrival")
		"drain_latch":
			if not in_current() or not anchored():
				announce("Step into the flow, hold G, then press E", "interact")
				return
			opened_latches += 1
			vault_last_latch_at = time
			if opened_latches == SLUICE_LATCHES.size():
				step = "deliver_regulator"
				announce("Both latches open. The channel is draining.", "clear")
			else:
				announce("First latch released", "loot")
		"deliver_regulator":
			step = "vault_clear"
			say_scene("regulator_handover")

func throw_hook() -> void:
	var ready := hook_time <= 0.0
	super.throw_hook()
	if step == "vault_ring" and ready and hook_time > 0.0 and aimed_at(AUCTION_RING, HOOK_RANGE, 0.76):
		hook_end = AUCTION_RING
		auction_bridge = true
		vault_bridge_reveal_at = time
		step = "enter_auction"
		announce("Service catwalk lowered", "clear")

func guard() -> void:
	var ready := guard_recovery <= 0.0
	super.guard()
	if step == "reveal_ledger" and ready and guard_time > 0.0 and ink_guard and ray.distance_to(LEDGER) <= MARK_REACH:
		ledger_visible = true
		ink_burst(LEDGER)
		step = "read_ledger"
		announce("The erased ledger entry appeared", "loot")

func strike() -> void:
	var ready := attack_time <= 0.0 and evade_time <= 0.0
	super.strike()
	if not ready or attack_time <= 0.0 or step != "wyrm_fight" or not aimed_at(WYRM_SEAT, 36.0, -0.18):
		return
	if wyrm_state != "open":
		show_slash_contact(WYRM_SEAT, true)
		announce("Wait for the stamp to jam", "interact")
		return
	show_slash_contact(WYRM_SEAT)
	wyrm_hp -= 1
	tone.play("hit")
	if wyrm_hp == 0:
		invoices.clear()
		invoice_velocity.clear()
		step = "collect_weight"
		announce("Auction adjourned", "clear")
	else:
		next_wyrm_round()

func seizure_lots() -> Array[Rect2]:
	if wyrm_round % 3 == 2:
		return [LEFT_LOT, RIGHT_LOT]
	if wyrm_round % 3 == 1:
		return [RIGHT_LOT]
	return [LEFT_LOT]

func tick_wyrm(delta: float) -> void:
	tick_invoices(delta)
	if not dialogue.is_empty():
		return
	if wyrm_state == "seized":
		for lot in seizure_lots():
			if lot.has_point(ray):
				hurt()
				break
		if not dialogue.is_empty():
			return
	wyrm_timer -= delta
	if wyrm_timer > 0.0:
		return
	match wyrm_state:
		"rest":
			wyrm_state = "invoice"
			wyrm_timer = 0.85
			invoice_target = WYRM_SEAT.direction_to(ray)
			if invoice_target.is_zero_approx():
				invoice_target = Vector2.DOWN
			tone.play("paper_warning")
		"invoice":
			for offset in [-0.34, 0.0, 0.34]:
				invoices.append(WYRM_SEAT + invoice_target * 17.0)
				invoice_velocity.append(invoice_target.rotated(offset) * 132.0)
			wyrm_state = "notice"
			wyrm_timer = 1.30
			announce("Repossession notice! Clear the marked floor.", "interact")
		"notice":
			wyrm_state = "seized"
			wyrm_timer = 0.72
			tone.play("hit")
		"seized":
			wyrm_state = "open"
			wyrm_timer = 2.6
			announce("The stamp jammed. Strike the clasp!", "stamp_jam")
		"open":
			next_wyrm_round()

func tick_invoices(delta: float) -> void:
	for index in range(invoices.size() - 1, -1, -1):
		invoices[index] += invoice_velocity[index] * delta
		if not SAFE_AREA.grow(4).has_point(invoices[index]):
			invoices.remove_at(index)
			invoice_velocity.remove_at(index)
			continue
		if ray.distance_to(invoices[index]) >= 10.0:
			continue
		invoices.remove_at(index)
		invoice_velocity.remove_at(index)
		if guard_time > 0.0:
			ink_burst(ray)
			announce("Ink Guard smothered the invoice", "guard")
		else:
			hurt()
			if not dialogue.is_empty():
				return

func next_wyrm_round() -> void:
	wyrm_round += 1
	wyrm_state = "rest"
	wyrm_timer = 0.80

func hurt() -> void:
	if not chapter_four:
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
	enter("wyrm_auction", Vector2(178, 157))
	wyrm_hp = 3
	wyrm_round = 0
	wyrm_state = "rest"
	wyrm_timer = 1.25
	invoices.clear()
	invoice_velocity.clear()
	say_scene("wyrm_retry")

func room_title() -> String:
	return VAULT_TITLES[room] if chapter_four else super.room_title()

func room_background() -> Texture2D:
	return VAULT_ART[room] if chapter_four else super.room_background()

func objective_text() -> String:
	match step:
		"reveal_ledger": return "CHAPTER 4  /  Use Ink Guard near the erased ledger."
		"read_ledger": return "Read the emergency clause in the ledger."
		"enter_catwalk": return "Take the service door to the catwalk."
		"vault_ring": return "Hook the brass ring across the vault shaft."
		"enter_auction": return "Cross the lowered catwalk to the auction."
		"wyrm_intro": return "Show the ledger to the Auditor Wyrm."
		"wyrm_fight":
			match wyrm_state:
				"notice": return "Clear the marked lots, or file a claim at the desk."
				"seized": return "Repossession! Keep off the stamped floor."
				"open": return "Stamp jammed! Strike the clasp."
				_: return "Dodge flaming invoices or block with Ink Guard."
		"collect_weight": return "Collect the Wyrm's counterweight."
		"take_regulator": return "Recover the pressure regulator from Lot Seven."
		"craft_counterweight": return "Fit the Counterweight Core at Brakka's bench."
		"enter_drain": return "Use the service exit to reach the drainage channel."
		"drain_latch": return "Step beside latch %d / 2, hold G, and press E." % (opened_latches + 1)
		"deliver_regulator": return "Take the regulator to Dama at the exit."
		"vault_clear": return "CHAPTER 4 COMPLETE  /  PRESSURE REGULATOR RECOVERED"
	return super.objective_text()

func draw_completion() -> void:
	if chapter_four:
		draw_card("Chapter 4 complete", "The road to Flint Keep is open. Press E for the title.")
	else:
		super.draw_completion()

func controls_text() -> String:
	if counterweight_core:
		return "WASD Move  E Use  Z Swing  X Dodge  C Guard  V Steam  B Hook  G Anchor"
	return super.controls_text()

func gear_text() -> String:
	return "Counterweight" if counterweight_core else super.gear_text()

func draw_hud() -> void:
	super.draw_hud()
	if step == "wyrm_fight":
		box(Rect2(324, 19, 45, 5), Color("#563747"))
		box(Rect2(325, 20, 14 * wyrm_hp, 3), EMBER)

func draw_room_objects() -> void:
	if not chapter_four:
		super.draw_room_objects()
		return
	match room:
		"ledger_registry":
			draw_vault_decor(VAULT_CRATE, Vector2(82, 61))
			draw_ledger()
		"vault_catwalk":
			draw_vault_decor(VAULT_TORCH, Vector2(45, 62))
			draw_crossing(151, 260, AUCTION_RING, auction_bridge)
			if auction_bridge:
				draw_vault_bridge_glint()
		"wyrm_auction":
			draw_auction()
		"vault_drain":
			draw_vault_decor(VAULT_BARREL, Vector2(74, 65))
			draw_drain()
	if step in ["enter_catwalk", "enter_auction", "enter_drain", "deliver_regulator"]:
		draw_door(target())
	draw_marker(target())

func draw_vault_decor(texture: Texture2D, foot: Vector2) -> void:
	draw_texture(texture, (foot - Vector2(texture.get_width() * 0.5, texture.get_height())).round())

func draw_vault_prop(index: int, position: Vector2, visible_size: Vector2, tint: Color = Color.WHITE) -> void:
	var origin := Vector2(index * 72, 52)
	var padding := Vector2(14, 8)
	var size := VAULT_CELL - padding * 2.0
	draw_texture_rect_region(VAULT_CAST, Rect2((position - visible_size * 0.5).round(), visible_size),
		Rect2(origin + padding, size), tint)

func draw_vault_bridge_glint() -> void:
	var age := time - vault_bridge_reveal_at
	if age > 0.6:
		return
	var at := Vector2(roundf(151.0 + 106.0 * age / 0.6), AUCTION_RING.y)
	for y in [-11, 10]:
		box(Rect2(at + Vector2(-6, y), Vector2(8, 2)), Color(CREAM, 1.0 - age / 0.6))
		box(Rect2(at + Vector2(-12, y), Vector2(3, 1)), Color(EMBER, 0.8 - age))

func draw_ledger() -> void:
	draw_vault_prop(0, LEDGER, Vector2(32, 25), Color.WHITE if ledger_visible else Color("#6a5665"))
	if ledger_visible:
		for x in [-7, 2]:
			box(Rect2(LEDGER + Vector2(x, -3), Vector2(5, 1)), INK_COLOR)
			box(Rect2(LEDGER + Vector2(x, 0), Vector2(4, 1)), CREAM)
	elif ray.distance_to(LEDGER) <= MARK_REACH:
		draw_action_hint(LEDGER, "C")

func draw_auction() -> void:
	if not has_regulator:
		draw_vault_prop(1, REGULATOR - Vector2(0, 5), Vector2(24, 22))
		var glint := int(time * 6.0) % 11
		if glint < 3:
			box(Rect2(REGULATOR + Vector2(5, -10), Vector2(1, 2)), CREAM)
	if step == "collect_weight":
		var height := roundf(sin(time * 5.0) * 2.0)
		draw_vault_prop(2, COUNTERWEIGHT_DROP + Vector2(0, height), Vector2(20, 17))
	if step != "wyrm_fight":
		return
	if wyrm_state in ["notice", "seized"]:
		for lot in seizure_lots():
			var color := Color("#392536") if wyrm_state == "seized" else Color("#d8756277")
			box(lot, color)
			draw_rect(lot, EMBER, false, 2.0)
			if wyrm_state == "seized":
				for y in range(76, 182, 12):
					for x in range(int(lot.position.x) + 5, int(lot.end.x) - 5, 15):
						draw_line(Vector2(x, y), Vector2(x + 8, y + 4), Color("#624154"), 1.0)
			label_at(lot.get_center() - Vector2(42, 0), "REPOSSESSED" if wyrm_state == "seized" else "SEIZURE NOTICE", 9, CREAM)
	if wyrm_state == "notice":
		box(Rect2(COUNTER_CLAIM - Vector2(11, 14), Vector2(22, 13)), Color("#402936"))
		draw_rect(Rect2(COUNTER_CLAIM - Vector2(11, 14), Vector2(22, 13)), GOLD, false)
		label_at(COUNTER_CLAIM + Vector2(-21, 7), key_copy("E  File claim"), 7, GOLD)
	if wyrm_state == "invoice":
		for i in range(3):
			var dot := (WYRM_SEAT + invoice_target * (28 + i * 10)).round()
			box(Rect2(dot - Vector2(1, 1), Vector2(3, 3)), EMBER)
	for i in range(invoices.size()):
		var point := invoices[i].round()
		var tilt := roundf(sin(time * 22.0 + i * 1.6) * 2.0)
		for trail in range(3):
			var drag := invoice_velocity[i].normalized() * float(3 + trail * 2)
			box(Rect2((point - drag + Vector2(0, trail - 1)).round(), Vector2(2, 1)),
				Color(EMBER, 0.9 - trail * 0.24))
		var sheet := PackedVector2Array([point + Vector2(-4, -5), point + Vector2(3, -4 + tilt),
			point + Vector2(4, 4 + tilt), point + Vector2(-3, 4)])
		draw_colored_polygon(sheet, CREAM)
		box(Rect2(point - Vector2(2, 1), Vector2(4, 1)), EMBER)
		box(Rect2(point + Vector2(-1, 2), Vector2(2, 1)), Color("#945659"))

func draw_drain() -> void:
	if opened_latches < SLUICE_LATCHES.size():
		for i in range(26):
			var x := 15.0 + fposmod(343.0 + i * 27.0 - time * (84.0 + i % 3 * 9.0), 343.0)
			var y := 113.0 + i % 5 * 6.0
			box(Rect2(roundf(x), y, 8 + i % 5, 1), Color("#8aadb2"))
	for i in range(SLUICE_LATCHES.size()):
		var latch := SLUICE_LATCHES[i]
		var color := MINT if opened_latches > i else GOLD
		box(Rect2(latch - Vector2(7, 7), Vector2(14, 13)), INK)
		draw_arc(latch, 5.0, 0, TAU, 10, color, 2.0)
		var phase := PI * 0.5 if opened_latches > i else 0.0
		if i == opened_latches - 1:
			var age := time - vault_last_latch_at
			phase *= smoothstep(0.0, 0.3, age)
			if age < 0.55:
				for k in range(6):
					var spray := (latch + Vector2.from_angle(k * TAU / 6.0) * (7.0 + age * 25.0)).round()
					box(Rect2(spray, Vector2(2, 1)), Color(MINT, 0.8 - age))
		var lever := (Vector2.from_angle(phase) * 4.0).round()
		draw_line(latch - lever, latch + lever, color, 1.0)

func draw_cast() -> void:
	if not chapter_four:
		super.draw_cast()
		return
	match room:
		"ledger_registry":
			draw_actor(BRAKKA, Vector2(59, 114), false)
		"wyrm_auction":
			var tint := Color("#ffcc95") if step == "wyrm_fight" and wyrm_state == "invoice" else Color.WHITE
			var stamp_pose := 0
			var settle := roundf(sin(time * 3.5))
			if wyrm_hp <= 0 or (step == "wyrm_fight" and wyrm_state == "open"):
				stamp_pose = 2
				settle = 0
			elif step == "wyrm_fight" and wyrm_state in ["invoice", "notice"]:
				stamp_pose = 1
				settle = roundf(sin(time * 16.0))
			draw_cast_frame(VAULT_CAST, VAULT_CELL, Vector2i(stamp_pose, 0), WYRM_SEAT + Vector2(0, settle),
				ray.x > WYRM_SEAT.x, tint, 36.0)
			if step == "wyrm_fight" and wyrm_state == "open":
				label_at(WYRM_SEAT - Vector2(17, 39), "OPEN!", 9, MINT)
			if step in ["craft_counterweight", "enter_drain"]:
				draw_actor(BRAKKA, VAULT_BENCH - Vector2(12, 3), false)
		"vault_drain":
			if step in ["deliver_regulator", "vault_clear"]:
				draw_dama_actor(DRAIN_EXIT - Vector2(22, 4), false)
	draw_ray()
	draw_hook_line()
	draw_ink_burst()
	if anchored():
		draw_line(ray.round() - Vector2(9, 1), ray.round() + Vector2(9, 1), GOLD, 2.0)
		draw_arc(ray.round() + Vector2(0, 3), 10.0, 0, PI, 10, MINT, 1.0)

func draw_dialogue() -> void:
	super.draw_dialogue()
	if chapter_four and dialogue[0][0] == "AUDITOR WYRM":
		box(Rect2(17, 153, 34, 34), Color("#423447"))
		draw_texture_rect_region(VAULT_CAST, Rect2(18, 155, 32, 30), Rect2(3, 2, 66, 50))
