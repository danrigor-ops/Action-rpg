extends "res://scripts/side_b.gd"

const ROOM_LABELS := {
	"cinder_square": "CINDER WARD / MARKET SQUARE",
	"pump_steps": "CINDER WARD / COLLAPSED STAIR",
	"old_pump": "CINDER WARD / OLD PUMP HOUSE",
	"f_hall": "FURNACE WORKS / PRESSURE HALL",
	"f_stores": "FURNACE WORKS / STORES",
	"f_cooling": "FURNACE WORKS / COOLING GALLERY",
	"f_pressure": "FURNACE WORKS / TOOL CAGE",
	"f_gantry": "FURNACE WORKS / SALVAGE GANTRY",
	"f_dispatch": "FURNACE WORKS / BOILER BULKHEAD",
}
const ROOM_MAP := {
	"workshop": Vector2(28, 69), "cinder_square": Vector2(28, 115),
	"pump_steps": Vector2(28, 161), "old_pump": Vector2(140, 161),
	"f_hall": Vector2(140, 69), "f_stores": Vector2(140, 23),
	"f_cooling": Vector2(252, 23), "f_pressure": Vector2(252, 69),
	"f_gantry": Vector2(252, 115), "f_dispatch": Vector2(140, 115),
	"boss": Vector2(140, 207),
}
const MAP_CONNECTIONS := [
	["workshop", "cinder_square"], ["cinder_square", "pump_steps"], ["pump_steps", "old_pump"],
	["cinder_square", "f_hall"], ["f_hall", "f_stores"], ["f_hall", "f_cooling"],
	["f_hall", "f_pressure"], ["f_hall", "f_gantry"], ["f_hall", "f_dispatch"],
	["f_pressure", "f_cooling"], ["f_dispatch", "boss"],
]
const ROOM_LINKS := {
	"cinder_square": [
		[Vector2(47, 81), "workshop", Vector2(180, 163), "Workshop"],
		[Vector2(337, 82), "f_hall", Vector2(55, 159), "Furnace"],
		[Vector2(46, 172), "pump_steps", Vector2(65, 125), "Old stair"],
		[Vector2(338, 171), "tram", Vector2.ZERO, "Tram depot"],
	],
	"f_hall": [
		[Vector2(35, 171), "cinder_square", Vector2(311, 93), "Cinder Ward"],
		[Vector2(43, 82), "f_stores", Vector2(70, 166), "Stores"],
		[Vector2(185, 80), "f_cooling", Vector2(62, 164), "Cooling"],
		[Vector2(341, 82), "f_pressure", Vector2(50, 155), "Tool cage"],
		[Vector2(340, 170), "f_gantry", Vector2(60, 160), "Gantry"],
		[Vector2(186, 175), "f_dispatch", Vector2(61, 157), "Boiler"],
	],
	"f_stores": [[Vector2(54, 174), "f_hall", Vector2(65, 102), "Pressure Hall"]],
	"f_cooling": [
		[Vector2(40, 173), "f_hall", Vector2(185, 101), "Pressure Hall"],
		[Vector2(345, 173), "f_pressure", Vector2(314, 155), "Service hatch"],
	],
	"f_pressure": [
		[Vector2(35, 174), "f_hall", Vector2(318, 101), "Pressure Hall"],
		[Vector2(343, 173), "f_cooling", Vector2(318, 154), "Service hatch"],
	],
	"f_gantry": [[Vector2(40, 175), "f_hall", Vector2(314, 160), "Pressure Hall"]],
	"f_dispatch": [
		[Vector2(35, 174), "f_hall", Vector2(185, 157), "Pressure Hall"],
		[Vector2(345, 123), "boss", Vector2(76, 166), "Boiler room"],
	],
	"pump_steps": [
		[Vector2(35, 125), "cinder_square", Vector2(69, 164), "Market Square"],
		[Vector2(339, 125), "old_pump", Vector2(62, 137), "Pump house"],
	],
	"old_pump": [[Vector2(35, 173), "pump_steps", Vector2(312, 125), "Old stair"]],
}
const FEED_LINK := Vector2(345, 119)
const FEED_EXIT := Vector2(49, 101)
const LIFT_GANTRY := Vector2(338, 163)
const LIFT_DISPATCH := Vector2(338, 165)
const GANTRY_COUPLING := Vector2(307, 83)
const BOSS_BYPASS := Vector2(157, 121)
const PLATE := Vector2(218, 139)
const COOL_CART := Vector2(159, 139)
const GANTRY_CART := Vector2(224, 126)
const DISPATCH_CART := Vector2(234, 125)
const GUARD_START := Vector2(230, 123)
const GUARD_BOUNDS := Rect2(132, 86, 181, 75)

const PROP_CHEST_CLOSED = preload("res://art/props/spritecook/chest_closed.png")
const PROP_CHEST_OPEN = preload("res://art/props/spritecook/chest_open.png")
const PROP_CRATE = preload("res://art/props/spritecook/crate_intact.png")
const PROP_BARREL = preload("res://art/props/spritecook/barrel.png")
const PROP_TORCH = preload("res://art/props/spritecook/torch_stand.png")

# Feet sit north of the walkable area; these are scenery, not obstacles.
const FURNACE_DECOR := {
	"f_hall": [[PROP_TORCH, Vector2(120, 67)], [PROP_TORCH, Vector2(264, 67)]],
	"f_stores": [[PROP_CRATE, Vector2(82, 67)], [PROP_CRATE, Vector2(98, 67)],
		[PROP_BARREL, Vector2(128, 67)], [PROP_TORCH, Vector2(265, 67)]],
	"f_cooling": [[PROP_BARREL, Vector2(94, 67)], [PROP_TORCH, Vector2(215, 67)]],
	"f_pressure": [[PROP_TORCH, Vector2(253, 67)], [PROP_CRATE, Vector2(316, 67)]],
	"f_gantry": [[PROP_CRATE, Vector2(94, 67)], [PROP_BARREL, Vector2(111, 67)],
		[PROP_TORCH, Vector2(206, 67)]],
	"f_dispatch": [[PROP_TORCH, Vector2(107, 67)], [PROP_TORCH, Vector2(222, 67)]],
}

const ADVENTURE_BACKDROPS := {
	"cinder_square": preload("res://art/cinder_square.png"),
	"pump_steps": preload("res://art/pump_steps.png"),
	"old_pump": preload("res://art/cinder_pump.png"),
	"f_hall": preload("res://art/furnace_hall.png"),
	"f_stores": preload("res://art/furnace_stores.png"),
	"f_cooling": preload("res://art/furnace_cooling.png"),
	"f_pressure": preload("res://art/furnace_pressure.png"),
	"f_gantry": preload("res://art/furnace_gantry.png"),
	"f_dispatch": preload("res://art/furnace_dispatch.png"),
}

var cinder_active := false
var map_open := false
var paused_before_map := false
var visited: Dictionary = {}
var stores_key := false
var cooling_blocked := false
var cooling_valve := false
var dispatch_valve := false
var bulkhead_clear := false
var tool_loan := false
var coupling_found := false
var coupling_fitted := false
var bypass_used := false
var feed_opened_at := -10.0
var lift_opened_at := -10.0
var cage_cleared := false
var service_hatch := false
var gantry_clear := false
var gantry_reward := false
var pump_running := false
var pump_reward := false
var spring_repaired := false
var pending_hearts := 0
var depot_clear := false
var foreman_defeated := false
var clock_identified := false
var departure_discussed := false
var merchant_met := false
var lunch_returned := false
var hub_past := false
var hub_walkman_ready := false
var saved_siding_step := ""
var cage_guard := GUARD_START
var cage_hp := 3
var cage_state := "sleep"
var cage_timer := 0.0
var cage_aim := Vector2.ZERO
var canteen_loot := false
const SAVE_VERSION := 2
const CHECKPOINTS := {
	"shop": ["shop", "shop_clock", Vector2(90, 143), "shop_repair", "Melaka / Cassette Shop"],
	"workshop": ["workshop", "brakka", Vector2(116, 145), "workshop_arrival", "Grimhollow / Workshop"],
	"market": ["cinder_square", "cinder_explore", Vector2(80, 105), "cinder_hub_intro", "Cinder Ward / Market"],
	"tool": ["f_pressure", "cinder_explore", Vector2(294, 111), "cinder_loan_tool", "Furnace / Tool Cage"],
	"boss": ["boss", "boss", Vector2(76, 166), "cinder_basilisk_intro", "Furnace / Boiler Basilisk"],
	"aftermath": ["boss", "return", Vector2(290, 152), "", "Furnace / After the Basilisk"],
	"pommel": ["workshop", "cinder_explore", WORKBENCH, "", "Cinder Ward / Workshop"],
	"departure": ["ironwood", "tram_parts", Vector2(0, 0), "", "Chapter 2 / Ironwood Arrival"],
}
const LEGACY_FLAGS := ["cinder_active", "hinge", "hinge_intact", "bladder", "forged", "stores_key",
	"cooling_blocked", "cooling_valve", "dispatch_valve", "bulkhead_clear", "tool_loan", "cage_cleared",
	"service_hatch", "gantry_clear", "gantry_reward", "pump_running", "pump_reward", "spring_repaired",
	"depot_clear", "foreman_defeated", "clock_identified", "departure_discussed", "merchant_met",
	"lunch_returned", "hub_past", "hub_walkman_ready", "canteen_loot", "coupling_found", "coupling_fitted"]
const SAVE_FLAGS := LEGACY_FLAGS + [
	"chapter_two", "belt", "valve_wheel", "cart_pushed", "hook_part", "bridgehook", "bridge_open",
	"far_loot_collected", "echo_listened", "echo_cache_taken",
	"chapter_three", "city_bridge", "pipe_clear", "sluice_bridge", "dama_free", "pearl", "ink_guard", "mark_revealed",
	"chapter_four", "ledger_visible", "auction_bridge", "weight_loot", "has_regulator", "counterweight_core",
	"chapter_five", "regulator_fitted", "keep_gate_open", "feather", "feather_spring", "rampart_open",
	"chapter_six", "cocoon", "ratchet", "annex_bridge",
]
const LEGACY_NUMBERS := {"scrap": 9999, "pending_hearts": 1, "bonus_hearts": 2}
const SAVE_NUMBERS := {"scrap": 9999, "pending_hearts": 1, "bonus_hearts": 2, "opened_latches": 2}
const CampaignCheckpoints = preload("res://scripts/campaign_checkpoints.gd")

const FEED_PIPE := [Vector2(280, 99), Vector2(280, 85), Vector2(345, 85), Vector2(345, 109)]
var save_path := "user://chapter_checkpoint.dat"
var prefs_path := "user://presentation.cfg"
var campaign_saves := false
var saved_checkpoint: Dictionary = {}
var feed_clank_pending := false

func _ready() -> void:
	super._ready()
	bind_key("cinder_map", KEY_M)
	bind_pad("cinder_map", JOY_BUTTON_BACK)
	saved_checkpoint = read_checkpoint()
	title_menu.set_checkpoint(checkpoint_name())
	title_menu.continue_selected.connect(resume_checkpoint)
	title_menu.menu_feedback.connect(tone.play)
	var prefs := ConfigFile.new()
	if prefs.load(prefs_path) == OK:
		reduced_motion = prefs.get_value("presentation", "reduced_motion", false) == true
	title_menu.reduced_motion = reduced_motion

func checkpoint_name() -> String:
	return "" if saved_checkpoint.is_empty() else checkpoint_anchor(saved_checkpoint["id"])[4]

func checkpoint_anchor(id: String) -> Array:
	return CHECKPOINTS.get(id, CampaignCheckpoints.ANCHORS.get(id, []))

func play_opening_intro() -> void:
	# Commit the replacement at the first actual gameplay checkpoint, not on menu selection.
	campaign_saves = true
	super.play_opening_intro()

func read_checkpoint() -> Dictionary:
	if not FileAccess.file_exists(save_path):
		return {}
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null or file.get_length() > 32768:
		return {}
	var data = file.get_var(false)
	if not data is Dictionary or not data.get("id") is String or not data.get("rooms") is Array:
		return {}
	var version = data.get("version")
	if version not in [1, SAVE_VERSION] or checkpoint_anchor(data["id"]).is_empty():
		return {}
	if version == 1 and not CHECKPOINTS.has(data["id"]):
		return {}
	for flag: String in (LEGACY_FLAGS if version == 1 else SAVE_FLAGS):
		if not data.get(flag) is bool:
			return {}
	for key: String in (LEGACY_NUMBERS if version == 1 else SAVE_NUMBERS):
		if not data.get(key) is int:
			return {}
	return data

func mark_checkpoint(id: String) -> void:
	if not campaign_saves or checkpoint_anchor(id).is_empty() or not saved_siding_step.is_empty():
		return
	var data := {"version": SAVE_VERSION, "id": id, "rooms": visited.keys()}
	for flag: String in SAVE_FLAGS:
		data[flag] = get(flag)
	for key: String in SAVE_NUMBERS:
		data[key] = get(key)
	var temp := save_path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		push_warning("Could not write Grimhollow checkpoint.")
		return
	file.store_var(data)
	var error := file.get_error()
	file.close()
	if error != OK or DirAccess.rename_absolute(temp, save_path) != OK:
		push_warning("Could not commit Grimhollow checkpoint.")
		return
	saved_checkpoint = data
	unseen_save_label = 1.6

func resume_checkpoint() -> void:
	if saved_checkpoint.is_empty():
		return
	campaign_saves = true
	var id: String = saved_checkpoint["id"]
	var anchor := checkpoint_anchor(id)
	for flag: String in SAVE_FLAGS:
		set(flag, saved_checkpoint.get(flag, false) == true)
	for key: String in SAVE_NUMBERS:
		var value = saved_checkpoint.get(key, 0)
		if value is int:
			set(key, clampi(value, 0, SAVE_NUMBERS[key]))
	var rooms = saved_checkpoint.get("rooms", [])
	if rooms is Array:
		for key in rooms:
			if key is String and ROOM_MAP.has(key):
				visited[key] = true
	title_menu.hide()
	title_menu.set_process(false)
	title_screen = false
	health = health_capacity()
	if id == "departure":
		start_ironwood()
		return
	step = anchor[1]
	if cinder_active:
		go_cinder(anchor[0], anchor[2])
	else:
		enter(anchor[0], anchor[2])
	if CampaignCheckpoints.ANCHORS.has(id):
		restore_campaign_encounter()
	if id == "boss":
		boss_time = 1.4
	if id == "aftermath":
		boss_health = 0
		boss_state = "stunned"
		boss = FURNACE_MOUTH
	if not anchor[3].is_empty():
		say_scene(anchor[3])

func restore_campaign_encounter() -> void:
	match step:
		"tram_parts":
			if not valve_wheel:
				spawn_imp(Vector2(211, 111), 3)
		"ride_tram":
			spawn_imp(Vector2(300, 128), 2, 1.0)
		"reveal_mark":
			spawn_imp(Vector2(178, 109), 2, 0.0)
		"leave_depot", "forge_hook":
			twins_hp = 0
			twins_state = "down"
		"leave_court":
			kraken_hp = 0
		"take_regulator", "craft_counterweight", "enter_drain":
			wyrm_hp = 0
			wyrm_state = "down"
		"craft_feather", "enter_rampart":
			crumbs_hp = 0
			crumbs_state = "landed"
		"clutch_access":
			moth_hp = 0
		"story_complete", "annex_complete":
			complete = true
	# A hand-edited save should never place Ray inside room geometry.
	if blocked(ray) and step not in ["story_complete", "annex_complete"]:
		for y in [145, 125, 155, 105, 172]:
			for x in [60, 85, 120, 301]:
				var candidate := Vector2(x, y)
				if not blocked(candidate):
					ray = candidate
					return

func save_campaign_milestone() -> void:
	if title_screen or not campaign_saves or cinder_active or not saved_siding_step.is_empty():
		return
	var id := room + "/" + step
	if not CampaignCheckpoints.ANCHORS.has(id):
		return
	# Do not save a finale before its last exchange is read.
	if step == "story_complete" and not complete:
		return
	var latches := opened_latches if room == "vault_drain" else 0
	var fingerprint := "%s/%s/%s/%d" % [id, belt, echo_cache_taken, latches]
	fingerprint += "/%s/%s/%s" % [cart_pushed, valve_wheel, far_loot_collected]
	if fingerprint != latest_milestone:
		latest_milestone = fingerprint
		mark_checkpoint(id)

var latest_milestone := ""
var unseen_save_label := 0.0

func _process(delta: float) -> void:
	super._process(delta)
	save_campaign_milestone()
	if dialogue.is_empty() and not paused:
		unseen_save_label = maxf(0.0, unseen_save_label - delta)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed or event is InputEventMouseButton and event.pressed:
		active_gamepad = false
	elif event is InputEventJoypadButton and event.pressed or event is InputEventJoypadMotion and absf(event.axis_value) > 0.5:
		active_gamepad = true
	title_menu.gamepad = active_gamepad
	if is_instance_valid(opening_intro):
		opening_intro.gamepad = active_gamepad
		opening_intro.reduced_motion = reduced_motion
	if is_instance_valid(tape_transfer):
		tape_transfer.gamepad = active_gamepad
	if is_instance_valid(story_interlude):
		story_interlude.gamepad = active_gamepad
	if event.is_action_pressed("motion_setting") and not event.is_echo() and (paused or title_screen or is_instance_valid(tape_transfer)):
		reduced_motion = not reduced_motion
		title_menu.reduced_motion = reduced_motion
		if is_instance_valid(tape_transfer):
			tape_transfer.reduced_motion = reduced_motion
		var prefs := ConfigFile.new()
		prefs.set_value("presentation", "reduced_motion", reduced_motion)
		prefs.save(prefs_path)
		tone.play("menu_ok")
		return
	if map_open:
		if not event.is_echo() and (event.is_action_pressed("cinder_map") or event.is_action_pressed("use") or event.is_action_pressed("pause_game")):
			map_open = false
			paused = paused_before_map
		return
	if cinder_active and not title_screen and not event.is_echo():
		if event.is_action_pressed("cinder_map") and dialogue.is_empty():
			open_cinder_map()
			return
		if event.is_action_pressed("walkman") and not paused and dialogue.is_empty():
			if room == "pump_steps":
				shift_old_stair()
			else:
				announce("The tape catches an echo by the old stair.", "interact")
			return
	super._input(event)

func open_cinder_map() -> void:
	if map_open:
		return
	paused_before_map = paused
	strike_buffer = 0.0
	map_open = true
	paused = true

func _draw() -> void:
	super._draw()
	if unseen_save_label > 0.0 and not title_screen and dialogue.is_empty() and not paused:
		box(Rect2(289, 33, 82, 13), Color("#241e2de6"))
		label_at(Vector2(297, 42), "Tape checkpoint", 8, MINT)
	if map_open:
		draw_cinder_map()

func start_selected_chapter(chapter: int) -> void:
	cinder_active = false
	super.start_selected_chapter(chapter)

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if cinder_active and not paused and dialogue.is_empty():
		if room == "f_pressure" and not cage_cleared:
			tick_cage_guard(delta)
		if room == "boss" and step == "return" and not foreman_defeated:
			foreman_defeated = true
			mark_checkpoint("aftermath")
		if feed_clank_pending and time - feed_opened_at >= 0.49:
			feed_clank_pending = false
			if room in ["f_cooling", "f_dispatch"]:
				tone.play("pressure_clank")

func begin_cinder_adventure() -> void:
	cinder_active = true
	step = "cinder_explore"
	visited["workshop"] = true
	go_cinder("cinder_square", Vector2(80, 105))
	say_scene("cinder_hub_intro")
	mark_checkpoint("market")

func go_cinder(next_room: String, spawn: Vector2) -> void:
	enter(next_room, spawn)
	visited[next_room] = true
	if next_room == "f_pressure" and not cage_cleared:
		cage_guard = GUARD_START
		cage_hp = 3
		cage_state = "sleep"
		cage_timer = 0.6

func links_here() -> Array:
	if room == "workshop":
		return [[Vector2(205, 177), "cinder_square", Vector2(72, 103), "Market Square"]]
	if room == "boss":
		if step == "return" and not clock_identified:
			return []
		return [[Vector2(31, 161), "f_dispatch", Vector2(317, 123), "Bulkhead"]]
	var links: Array = ROOM_LINKS.get(room, []).duplicate()
	match room:
		"f_cooling":
			links.append([FEED_LINK, "f_dispatch", FEED_EXIT + Vector2(27, 0), "Feed walk"])
		"f_dispatch":
			links.append([FEED_EXIT, "f_cooling", FEED_LINK + Vector2(-23, 0), "Feed walk"])
			links.append([LIFT_DISPATCH, "f_gantry", LIFT_GANTRY + Vector2(-20, 0), "Freight lift"])
		"f_gantry":
			links.append([LIFT_GANTRY, "f_dispatch", LIFT_DISPATCH + Vector2(-20, 0), "Freight lift"])
	return links

func actions_here() -> Array:
	match room:
		"boss":
			if step == "return" and not clock_identified:
				return [[Vector2(308, 140), "clock_fragment", "Painted fragment"]]
		"cinder_square":
			return [[Vector2(145, 111), "merchant", "Ration vendor"],
				[Vector2(222, 104), "notice", "Route board"]]
		"f_stores":
			return [[Vector2(294, 105), "stores_key", "Stores chest"]]
		"f_cooling":
			return [[Vector2(137, 141), "crate_push", "Push trolley"],
				[Vector2(280, 104), "cool_valve", "Supply valve"]]
		"f_pressure":
			return [[Vector2(311, 100), "loan", "Pressure tool"],
				[Vector2(296, 167), "hatch", "Unbolt hatch"]]
		"f_gantry":
			var actions := [[Vector2(299, 124), "gantry_chest", "Heart shard"]]
			if gantry_clear and not coupling_found:
				actions.append([GANTRY_COUPLING, "coupling", "Salvage locker"])
			return actions
		"f_dispatch":
			return [[Vector2(158, 101), "return_valve", "Return valve"]]
		"pump_steps":
			return [[Vector2(145, 124), "broken_stair", "Walkman echo"]]
		"old_pump":
			return [[Vector2(178, 125), "pump", "Seized impeller"],
				[Vector2(292, 117), "pump_chest", "Heart shard"]]
		"workshop":
			return [[WORKBENCH, "bench", "Brakka's bench"]]
	return []

func near_cinder_action() -> Array:
	var result: Array = []
	var distance := 23.0
	for action in actions_here():
		var gap := ray.distance_to(action[0])
		if gap < distance:
			result = action
			distance = gap
	for link in links_here():
		var gap := ray.distance_to(link[0])
		if gap < distance:
			result = [link[0], "travel", link[3], link]
			distance = gap
	return result

func target() -> Vector2:
	if cinder_active:
		if room == "boss" and step in ["boss", "bladder"]:
			return super.target()
		var action := near_cinder_action()
		return action[0] if not action.is_empty() else Vector2.INF
	if room == "ironwood" and visited.has("cinder_square") and saved_siding_step.is_empty() and ray.distance_to(Vector2(32, 177)) < 24.0:
		return Vector2(32, 177)
	return super.target()

func inspect_story_prop() -> bool:
	return false if cinder_active else super.inspect_story_prop()

func use() -> void:
	if not title_screen and not paused and dialogue.is_empty():
		if room == "ironwood" and visited.has("cinder_square") and ray.distance_to(Vector2(32, 177)) <= 22.0:
			saved_siding_step = step
			chapter_two = false
			cinder_active = true
			step = "cinder_explore"
			go_cinder("cinder_square", Vector2(312, 168))
			return
		if step == "leave_shop" and not cinder_active and room == "workshop" and ray.distance_to(WORKSHOP_DOOR) <= 22.0:
			begin_cinder_adventure()
			return
	if not cinder_active or paused or complete or not dialogue.is_empty():
		super.use()
		return
	if room == "boss" and step in ["boss", "bladder"]:
		super.use()
		return
	var action := near_cinder_action()
	if action.is_empty():
		return
	if action[1] == "travel":
		take_cinder_link(action[3])
	else:
		perform_cinder_action(action[1])

func take_cinder_link(link: Array) -> void:
	var destination: String = link[1]
	match link[3]:
		"Feed walk":
			if not cooling_valve:
				announce("Supply pressure raises this shutter.", "interact")
				return
		"Freight lift":
			if not furnace_lift_ready():
				announce("Freight lift needs both pressure lines and a clear track.", "interact")
				return
	if destination == "f_pressure" and room == "f_hall" and not stores_key:
		say_scene("cinder_locked_cage")
		return
	if (room == "f_pressure" and destination == "f_cooling") or (room == "f_cooling" and destination == "f_pressure"):
		if not service_hatch:
			announce("Bolted from the tool-cage side", "interact")
			return
	if destination == "old_pump" and not spring_repaired:
		announce("Stair collapsed. The cassette crackles nearby.", "interact")
		return
	if destination == "boss":
		if not (cooling_valve and dispatch_valve and bulkhead_clear):
			say_scene("cinder_bulkhead_locked")
			return
		if foreman_defeated:
			announce("Boiler safe. Bring the bladder to Brakka.", "interact")
			return
		step = "boss"
		boss = BOSS_HOME
		boss_health = 3
		valve_open = false
		bypass_used = false
		boss_state = "idle"
		boss_time = 1.4
		go_cinder(destination, link[2])
		say_scene("cinder_basilisk_intro")
		mark_checkpoint("boss")
		return
	if destination == "tram":
		if not forged or not depot_clear:
			say_scene("cinder_depot_locked")
			return
		if not departure_discussed:
			departure_discussed = true
			say_scene("cinder_departure")
			return
		cinder_active = false
		if saved_siding_step.is_empty():
			start_ironwood()
			mark_checkpoint("departure")
		else:
			chapter_two = true
			step = saved_siding_step
			saved_siding_step = ""
			enter("ironwood", Vector2(43, 158))
		return
	if room == "boss":
		step = "cinder_explore"
	go_cinder(destination, link[2])

func perform_cinder_action(action: String) -> void:
	match action:
		"clock_fragment":
			clock_identified = true
			say_scene("cinder_clock_reveal")
		"merchant":
			merchant_met = true
			if canteen_loot and not lunch_returned:
				lunch_returned = true
				scrap += 3
				health = health_capacity()
				say_scene("cinder_lunch_return")
			else:
				say_scene("cinder_vendor" if not lunch_returned else "cinder_vendor_after")
		"notice":
			open_cinder_map()
		"stores_key":
			if not stores_key:
				stores_key = true
				scrap += 1
				canteen_loot = true
				announce("Tool-cage key, bronze scrap, and a lunch tin", "loot")
			else:
				announce("The chest is empty.", "interact")
		"crate_push":
			if not cooling_blocked:
				cooling_blocked = true
				announce("Trolley on plate. Cooling fan stopped.", "hit")
		"cool_valve":
			if not cooling_blocked:
				say_scene("cinder_fan_hint")
			elif not cooling_valve:
				cooling_valve = true
				feed_opened_at = time
				note_lift_change()
				feed_clank_pending = true
				announce("Supply line pressurized", "pressure_release")
		"loan":
			if not cage_cleared:
				announce("The cage keeper is still guarding it.", "interact")
			elif not tool_loan:
				tool_loan = true
				say_scene("cinder_loan_tool")
				mark_checkpoint("tool")
		"hatch":
			if cage_cleared:
				service_hatch = true
				announce("Service loop open to the cooling gallery", "loot")
			else:
				announce("Clear the keeper before unbolting the hatch.", "interact")
		"return_valve":
			if not tool_loan:
				say_scene("cinder_tool_hint")
			elif not dispatch_valve:
				announce("The return wheel is seized. Try steam.", "interact")
		"gantry_chest":
			if not gantry_clear:
				announce("The chest is beyond the jammed trolley.", "interact")
			elif not gantry_reward:
				gantry_reward = true
				collect_heart_shard()
		"coupling":
			if not gantry_clear or coupling_found:
				return
			if not furnace_lift_ready():
				announce("The locker latch shares the freight lift's pressure line.", "interact")
				return
			coupling_found = true
			say_scene("cinder_coupling_found")
		"broken_stair":
			say_scene("cinder_stair_hint")
		"pump":
			say_scene("cinder_pump_hint" if not pump_running else "cinder_pump_running")
		"pump_chest":
			if not pump_running:
				announce("The shutter is locked by the seized impeller.", "interact")
			elif not pump_reward:
				pump_reward = true
				collect_heart_shard()
		"bench":
			if bladder and not forged and scrap >= 2:
				scrap -= 2
				bladder = false
				forged = true
				hub_walkman_ready = true
				health = health_capacity()
				say_scene("cinder_forge")
				mark_checkpoint("pommel")
				if coupling_found:
					announce("Optional: use the bench again to fit your coupling.", "craft")
			elif forged and coupling_found and not coupling_fitted:
				coupling_fitted = true
				say_scene("cinder_coupling_fitted")
				mark_checkpoint("pommel")
			elif tool_loan and not hub_walkman_ready:
				say_scene("cinder_walkman_repair")
				hub_walkman_ready = true
			else:
				health = health_capacity()
				say_scene("cinder_bench_hint")

func collect_heart_shard() -> void:
	pending_hearts += 1
	if pending_hearts == 2:
		bonus_hearts += 1
		pending_hearts = 0
		health = health_capacity()
		announce("Heart completed! Maximum health +1", "clear")
	else:
		announce("Heart shard 1 / 2. Find its other half.", "loot")

func shift_old_stair() -> void:
	if not hub_walkman_ready:
		say_scene("cinder_stair_unready")
		return
	if ray.x > 154.0 and ray.x < 260.0 and hub_past:
		announce("Reach a landing before changing eras.", "interact")
		return
	hub_past = not hub_past
	if hub_past:
		spring_repaired = true
		announce("Earlier stair restored. The beam has caught.", "bell")
	else:
		announce("Present stair. The restored beam remains.", "bell")

func furnace_lift_ready() -> bool:
	return cooling_valve and dispatch_valve and bulkhead_clear

func note_lift_change() -> void:
	if furnace_lift_ready():
		lift_opened_at = time

func steam_cycle_time() -> float:
	return 0.32 if coupling_fitted else super.steam_cycle_time()

func allows_steam() -> bool:
	return tool_loan or super.allows_steam()

func steam() -> void:
	var ready := steam_recovery <= 0.0
	super.steam()
	if not cinder_active or not ready or steam_recovery <= 0.0:
		return
	match room:
		"f_dispatch":
			if not dispatch_valve and aimed_at(Vector2(158, 101), 55.0, 0.65):
				dispatch_valve = true
				note_lift_change()
				announce("Return pressurized. Check the freight lift.", "steam")
			elif not bulkhead_clear and aimed_at(DISPATCH_CART, 58.0, 0.62):
				bulkhead_clear = true
				note_lift_change()
				announce("Bulkhead track cleared", "hit")
		"boss":
			if step == "boss" and furnace_lift_ready() and not bypass_used and aimed_at(BOSS_BYPASS, 57.0, 0.57):
				if boss_state == "tell":
					bypass_used = true
					valve_open = true
					boss_direction = Vector2.RIGHT
					boss_aim_locked = true
					announce("Bypass fired! The firing lane is open.", "steam")
				else:
					announce("Fire at the bypass when the foreman winds up.", "interact")
		"f_gantry":
			if aimed_at(GANTRY_CART, 58.0, 0.62):
				gantry_clear = true
				announce("Salvage trolley cleared", "hit")
		"cinder_square":
			if forged and aimed_at(Vector2(285, 170), 58.0, 0.62):
				depot_clear = true
				announce("Tram depot shortcut opened", "clear")
			elif not forged and aimed_at(Vector2(285, 170), 58.0, 0.62):
				announce("The borrowed tool lacks the pressure to move it.", "interact")
		"old_pump":
			if forged and aimed_at(Vector2(178, 125), 58.0, 0.62):
				pump_running = true
				announce("Pump restarted. The reward shutter opened.", "clear")
			elif not forged:
				announce("Needs a permanent high-pressure fitting.", "interact")

func arms_ready() -> bool:
	return cinder_active or super.arms_ready()

func blocked(point: Vector2) -> bool:
	if not cinder_active:
		return super.blocked(point)
	if not SAFE_AREA.has_point(point):
		return true
	match room:
		"workshop":
			return super.blocked(point)
		"f_cooling":
			var at := PLATE if cooling_blocked else COOL_CART
			return Rect2(at - Vector2(13, 10), Vector2(26, 20)).has_point(point) or (
				not cooling_blocked and point.x > 245.0 and point.y < 127.0)
		"f_gantry":
			var at := GANTRY_CART - Vector2(0, 38) if gantry_clear else GANTRY_CART
			return Rect2(at - Vector2(13, 10), Vector2(26, 20)).has_point(point) or (
				not gantry_clear and point.x > 247.0)
		"f_dispatch":
			var at := DISPATCH_CART - Vector2(0, 35) if bulkhead_clear else DISPATCH_CART
			return Rect2(at - Vector2(13, 10), Vector2(26, 20)).has_point(point) or (
				not bulkhead_clear and point.x > 257.0)
		"pump_steps":
			return not spring_repaired and point.x > 153.0 and point.x < 261.0
		"old_pump":
			return not pump_running and point.x > 249.0
		"cinder_square":
			return (not depot_clear and point.x > 306.0 and point.y > 148.0) or Rect2(111, 84, 64, 18).has_point(point)
	return false

func strike() -> void:
	var ready := attack_time <= 0.0 and evade_time <= 0.0
	super.strike()
	if cinder_active and room == "f_pressure" and not cage_cleared and ready and attack_time > 0.0 and aimed_at(cage_guard, 31.0, -0.1):
		if cage_state == "open":
			show_slash_contact(cage_guard)
			cage_hp -= 1
			tone.play("hit")
			if cage_hp == 0:
				cage_cleared = true
				announce("Cage keeper defeated. Pressure tool released.", "clear")
			else:
				cage_state = "sleep"
				cage_timer = 0.75
		else:
			show_slash_contact(cage_guard, true)
			announce("Armoured lid. Wait for the lunge, or parry.", "blocked")

func guard() -> void:
	var ready := guard_recovery <= 0.0
	super.guard()
	if cinder_active and room == "f_pressure" and not cage_cleared and ready and guard_time > 0.0 and cage_state == "tell" and aimed_at(cage_guard, 37.0, -0.2):
		cage_state = "open"
		cage_timer = 1.8
		show_perfect_guard(cage_guard)
		announce("Parry! The keeper's belly is exposed.", "parry")

func tick_cage_guard(delta: float) -> void:
	cage_timer -= delta
	match cage_state:
		"sleep":
			if cage_timer <= 0.0:
				cage_guard = cage_guard.move_toward(ray.clamp(GUARD_BOUNDS.position, GUARD_BOUNDS.end), delta * 46.0)
				if cage_guard.distance_to(ray) < 37.0:
					cage_state = "tell"
					cage_timer = 0.65
					cage_aim = cage_guard.direction_to(ray)
		"tell":
			if cage_timer <= 0.0:
				cage_state = "dash"
				cage_timer = 0.2
		"dash":
			cage_guard = (cage_guard + cage_aim * delta * 125.0).clamp(GUARD_BOUNDS.position, GUARD_BOUNDS.end)
			if cage_guard.distance_to(ray) < 15.0:
				if guard_time > 0.0:
					cage_state = "open"
					cage_timer = 1.8
					show_perfect_guard(cage_guard)
					tone.play("parry")
					return
				hurt()
			if cage_timer <= 0.0:
				cage_state = "open"
				cage_timer = 1.35
		"open":
			if cage_timer <= 0.0:
				cage_state = "sleep"
				cage_timer = 0.7

func hurt() -> void:
	if not cinder_active or room == "boss":
		var retry_basilisk := cinder_active and step == "boss" and health == 1 and invulnerable <= 0.0
		super.hurt()
		if retry_basilisk:
			bypass_used = false
			valve_open = false
		return
	if invulnerable > 0.0:
		return
	health -= 1
	invulnerable = 0.9
	tone.play("hurt")
	if health <= 0:
		health = health_capacity()
		go_cinder(room, Vector2(65, 157))
		announce("Back at the room entrance. Puzzle progress kept.", "interact")

func room_background() -> Texture2D:
	if ROOM_LABELS.has(room):
		return ADVENTURE_BACKDROPS[room]
	return super.room_background()

func room_title() -> String:
	return ROOM_LABELS[room] if ROOM_LABELS.has(room) else super.room_title()

func objective_text() -> String:
	if not cinder_active:
		return super.objective_text()
	if room == "boss" and step in ["boss", "bladder"]:
		return super.objective_text()
	if room == "boss" and step == "return" and not clock_identified:
		return "Look at the painted fragment beside the furnace."
	if forged:
		return "Take the tram when you’re ready." if departure_discussed else "Follow the freight route. Clear the tram depot."
	if bladder:
		return "Bring the pressure bladder to Brakka's workshop. M Map"
	if tool_loan:
		if not cooling_valve:
			return "Get supply pressure from Cooling to open the feed walk. M Map"
		if not dispatch_valve or not bulkhead_clear:
			return "At the Bulkhead: pressurize Return and clear the track. M Map"
		return "The boiler door and freight lift are open. M Map"
	return "Find a way to the borrowed pressure tool. M Map"

func controls_text() -> String:
	if cinder_active:
		return "WASD Move  E Use  Z Swing  X Dodge  C Guard  V Steam  T Tape  M Map"
	return super.controls_text()

func chapter_one_art() -> bool:
	return ADVENTURE_BACKDROPS.has(room) or super.chapter_one_art()

func draw_room_objects() -> void:
	if cinder_active and room == "boss" and step == "return" and not clock_identified:
		draw_story_clock(Vector2(308, 140), true)
	if not cinder_active:
		super.draw_room_objects()
		if room == "ironwood" and visited.has("cinder_square"):
			draw_door(Vector2(32, 177))
			label_at(Vector2(24, 189), "Cinder Ward", 8, MINT)
		return
	if room == "boss":
		super.draw_room_objects()
		if step == "boss" and furnace_lift_ready():
			draw_wheel(BOSS_BYPASS, not bypass_used, 0.8)
			label_at(BOSS_BYPASS + Vector2(-19, -18), "BYPASS", 7, MINT if not bypass_used else CREAM)
			if boss_state == "tell" and not bypass_used:
				draw_arc(BOSS_BYPASS + Vector2(0, -6), 12.0, 0, TAU, 16, MINT, 1.0)
		if step == "return":
			draw_door(Vector2(31, 161))
		return
	for entry in FURNACE_DECOR.get(room, []):
		draw_furnace_prop(entry[0], entry[1])
	for link in links_here():
		if link[3] == "Feed walk" or link[3] == "Freight lift":
			var feed: bool = link[3] == "Feed walk"
			draw_pressure_door(link[0], cooling_valve if feed else furnace_lift_ready(),
				feed_opened_at if feed else lift_opened_at)
		elif link[1] == "tram" and not depot_clear:
			draw_chapter_prop(Art.SHUTTER, link[0] - Vector2(0, 7), Vector2(45, 45))
		else:
			draw_door(link[0])
		label_at(link[0] + Vector2(-16, 13), link[3], 7, CREAM)
	match room:
		"cinder_square":
			draw_market()
		"f_hall":
			for index in range(2):
				var on := cooling_valve if index == 0 else dispatch_valve
				draw_chapter_prop(Art.GAUGE_ON if on else Art.GAUGE_OFF, Vector2(169 + index * 40, 122), Vector2(40, 40))
			label_at(Vector2(155, 115), "SUPPLY   RETURN", 7, GOLD)
		"f_stores":
			draw_chest(Vector2(294, 105), stores_key)
			draw_chapter_prop(Art.PIPES, Vector2(350, 65), Vector2(40, 40))
		"f_cooling":
			draw_chapter_prop(Art.PLATE, PLATE, Vector2(52, 47), MINT if cooling_blocked else Color.WHITE)
			draw_cart(PLATE if cooling_blocked else COOL_CART)
			draw_chapter_prop(Art.FAN, Vector2(298, 96), Vector2(42, 42), Color("#ad9ca8") if cooling_blocked else Color.WHITE)
			draw_wheel(Vector2(280, 105), cooling_valve, 0.85)
			draw_feed_trace()
			if not cooling_blocked:
				draw_barrier(245, 71, 127)
				draw_arc(Vector2(298, 96), 11.0, time * 7, time * 7 + 4, 12, Color("#a4b9ba"), 2)
		"f_pressure":
			draw_chest(Vector2(311, 100), tool_loan)
			draw_chapter_prop(Art.HATCH, Vector2(296, 165), Vector2(49, 38),
				MINT if service_hatch else Color.WHITE)
		"f_dispatch":
			draw_wheel(Vector2(158, 101), dispatch_valve)
			draw_cart(DISPATCH_CART - Vector2(0, 35) if bulkhead_clear else DISPATCH_CART)
			if not bulkhead_clear:
				draw_barrier(257, 74, 183)
				draw_chapter_prop(Art.SHUTTER, Vector2(257, 124), Vector2(36, 47))
		"f_gantry":
			draw_cart(GANTRY_CART - Vector2(0, 38) if gantry_clear else GANTRY_CART)
			draw_chest(Vector2(299, 124), gantry_reward)
			draw_furnace_prop(PROP_CRATE, GANTRY_COUPLING, CREAM if coupling_found else GOLD)
			if gantry_clear and furnace_lift_ready() and not coupling_found:
				box(Rect2(GANTRY_COUPLING + Vector2(-1, -15 + roundf(sin(time * 7.0))), Vector2(3, 2)), MINT)
		"pump_steps":
			if spring_repaired:
				for at in [166, 192, 218, 244]:
					draw_chapter_prop(Art.BRIDGE, Vector2(at, 125), Vector2(48, 45))
			else:
				draw_crossing(153, 261, Vector2(205, 125), false)
				for at in [Vector2(172, 148), Vector2(223, 99)]:
					draw_chapter_prop(Art.BRIDGE, at, Vector2(27, 17), Color("#a39496"))
				draw_tape(Vector2(180, 117))
			if hub_past:
				box(Rect2(13, 64, 358, 130), Color("#a4cbb019"))
		"old_pump":
			draw_wheel(Vector2(178, 125), pump_running)
			if not pump_running:
				draw_barrier(250, 72, 183)
			draw_chest(Vector2(292, 117), pump_reward)
	draw_marker(target())

func draw_feed_trace() -> void:
	var progress := 1.0 if reduced_motion else clampf((time - feed_opened_at) / 0.55, 0.0, 1.0)
	var pipe := PackedVector2Array(FEED_PIPE)
	draw_polyline(pipe, Color("#463444"), 5.0)
	draw_polyline(pipe, Color("#568c83") if cooling_valve else Color("#725853"), 2.0)
	if cooling_valve:
		for index in range(3):
			var begin: Vector2 = pipe[index]
			var end: Vector2 = pipe[index + 1]
			var passed := clampf(progress * 3.0 - index, 0.0, 1.0)
			if passed > 0.0:
				var head := begin.lerp(end, passed).round()
				draw_line(begin, head, MINT, 1.0)
				if not reduced_motion and passed < 1.0:
					box(Rect2(head - Vector2(2, 2), Vector2(4, 4)), CREAM)
		label_at(Vector2(311, 78), "FEED", 7, MINT)

func draw_pressure_door(at: Vector2, opened: bool, opened_at: float) -> void:
	draw_door(at)
	var slide := clampf((time - opened_at) * 1.8, 0.0, 1.0) if opened else 0.0
	if reduced_motion and opened:
		slide = 1.0
	if slide < 1.0:
		draw_chapter_prop(Art.SHUTTER, at - Vector2(0, 5 + 24 * slide), Vector2(33, 37))
	if opened and slide < 1.0 and not reduced_motion:
		for index in range(6):
			var x := (index * 13) % 27 - 13
			box(Rect2(at + Vector2(x, -7 - roundf(slide * (8 + index * 2))), Vector2(2, 2)), MINT)
	box(Rect2(at + Vector2(12, -13), Vector2(3, 3)), MINT if opened else Color("#e28a5c"))

func draw_market() -> void:
	var speaking: bool = not dialogue.is_empty() and dialogue.front()[0] == "RATION VENDOR"
	var portrait_frame := 5 if speaking else 4
	draw_chapter_prop(Art.RATIONS, Vector2(126, 79), Vector2(38, 34))
	draw_chapter_person(portrait_frame, Vector2(127, 77))
	label_at(Vector2(116, 61), "RATIONS", 8, GOLD)
	draw_chapter_prop(Art.MAP, Vector2(222, 100))
	if canteen_loot and lunch_returned:
		draw_chapter_prop(Art.LUNCH_TIN, Vector2(118, 100), Vector2(35, 35))
	if not depot_clear:
		draw_cart(Vector2(285, 170))
		draw_barrier(306, 149, 188)
	if not merchant_met:
		draw_marker(Vector2(145, 111))

func draw_wheel(at: Vector2, is_on: bool, scale_factor: float = 1.0) -> void:
	draw_chapter_prop(Art.VALVE, at, Vector2(48, 48) * scale_factor, MINT if is_on else Color.WHITE)

func draw_furnace_prop(texture: Texture2D, foot: Vector2, tint: Color = Color.WHITE) -> void:
	var size := texture.get_size()
	draw_texture(texture, (foot - Vector2(size.x * 0.5, size.y - 1)).round(), tint)

func chest_texture(opened: bool) -> Texture2D:
	return PROP_CHEST_OPEN if opened else PROP_CHEST_CLOSED

func draw_chest(at: Vector2, opened: bool) -> void:
	draw_furnace_prop(chest_texture(opened), at + Vector2(0, 3),
		Color("#958a8d") if opened else Color.WHITE)

func draw_cast() -> void:
	if not cinder_active or room in ["boss", "workshop"]:
		super.draw_cast()
		return
	if room == "f_pressure" and not cage_cleared:
		var flashing := cage_state == "tell" and int(time * 18.0) % 2 == 0
		var visible_state := "approach" if cage_state == "sleep" and cage_timer <= 0.0 else cage_state
		var tint := MINT if cage_state == "open" else (Color("#ffd1a3") if flashing else Color.WHITE)
		draw_cast_frame(KETTLE_CAST, KETTLE_CELL, frame_cell(mimic_sprite_pose(visible_state)), cage_guard,
			ray.x < cage_guard.x, tint, 20.0, 1.5)
		if cage_state == "tell":
			label_at(cage_guard - Vector2(2, 25), "!", 11, GOLD)
	if room == "cinder_square" and merchant_met:
		draw_actor(BRAKKA, Vector2(90, 92), false)
	draw_ray()
	if steam_time > 0.0:
		for index in range(8):
			var at := steam_origin + steam_direction * (12 + index * 6) + steam_direction.orthogonal() * sin(index * 2.1) * index
			box(Rect2(at.round(), Vector2(3, 3)), Color(MINT, minf(1.0, steam_time * 5.0)))

func draw_hud() -> void:
	super.draw_hud()
	if cinder_active and room == "f_pressure" and not cage_cleared:
		box(Rect2(324, 19, 45, 5), Color("#563747"))
		box(Rect2(325, 20, cage_hp * 14, 3), GOLD)

func draw_cinder_map() -> void:
	box(Rect2(8, 33, 368, 164), INK)
	draw_rect(Rect2(9, 34, 366, 162), GOLD, false)
	label_at(Vector2(17, 46), "CINDER WARD & FURNACE WORKS", 10, GOLD)
	label_at(Vector2(230, 46), "View / A / Start  Close" if active_gamepad else "M / E / ESC  Close", 8, MINT)
	var edges := MAP_CONNECTIONS.duplicate()
	if cooling_valve and visited.has("f_cooling"):
		edges.append(["f_cooling", "f_dispatch"])
	if furnace_lift_ready() and visited.has("f_dispatch"):
		edges.append(["f_dispatch", "f_gantry"])
	for edge in edges:
		var from: Vector2 = ROOM_MAP[edge[0]] * Vector2(1, 0.59) + Vector2(0, 49)
		var to: Vector2 = ROOM_MAP[edge[1]] * Vector2(1, 0.59) + Vector2(0, 49)
		draw_line(from + Vector2(45, 9), to + Vector2(45, 9), Color("#66535f") if MAP_CONNECTIONS.has(edge) else MINT, 1)
	for key in ROOM_MAP:
		var top: Vector2 = ROOM_MAP[key] * Vector2(1, 0.59) + Vector2(0, 49)
		var is_current: bool = room == key
		var known := visited.has(key)
		box(Rect2(top, Vector2(94, 20)), Color("#514551") if known else Color("#2f2938"))
		draw_rect(Rect2(top, Vector2(94, 20)), MINT if is_current else Color("#8e6a5c"), false)
		var title: String = short_room_name(key) if known else "?"
		label_at(top + Vector2(4, 13), title, 8, MINT if is_current else CREAM)
	label_at(Vector2(20, 190), "Supply %s  Return %s  /  Shards %d/2  /  Hearts %d" % [
		"ON" if cooling_valve else "OFF", "ON" if dispatch_valve else "OFF", pending_hearts, health_capacity()], 8, GOLD)

func short_room_name(key: String) -> String:
	match key:
		"workshop": return "Brakka's Workshop"
		"boss": return "Boiler Room"
		"cinder_square": return "Market Square"
		"pump_steps": return "Collapsed Stair"
		"old_pump": return "Old Pump House"
		"f_hall": return "Pressure Hall"
		"f_stores": return "Stores"
		"f_cooling": return "Cooling Gallery"
		"f_pressure": return "Tool Cage"
		"f_gantry": return "Salvage Gantry"
		"f_dispatch": return "Bulkhead"
	return key
