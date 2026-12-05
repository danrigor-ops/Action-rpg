extends Node2D
## Native-resolution, coded vignettes; never change the world's gameplay state.
signal finished
signal emphasis(cue: String)

const FRAME := Rect2(0, 0, 384, 216)
const SKIP := Rect2(305, 192, 66, 15)
const INK := Color("#201a2c")
const CREAM := Color("#ffe4b7")
const GOLD := Color("#e7ae71")
const MINT := Color("#96d4cb")
const ROSE := Color("#eaaa9d")
const PROPS = preload("res://art/chapter1/props.png")
const FLOODED_MELAKA = preload("res://art/story/flooded_shop.png")
const HIGH_WATER = preload("res://art/story/flooded_shop_later.png")
const IDLE = preload("res://art/cast/ray_idle.png")
# Referenced resources are included even in selective Godot exports.
const SUBJECTS := {
	"reservoir_plans": [preload("res://art/chapter2/reservoir_plan.png"), Rect2()],
	"dama_freed": [preload("res://art/chapter3/well_atlas.png"), Rect2(0, 0, 64, 64)],
	"wyrm_intro": [preload("res://art/chapter4/vault_cast.png"), Rect2(0, 0, 72, 52)],
	"crumbs_intro": [preload("res://art/chapter5/crumbs.png"), Rect2(0, 0, 80, 64)],
}
const CHAPTER_BEATS := {
	"reservoir_plans": {"style": "plan", "focus": Vector2(313, 114), "duration": 4.2, "caption": "THE RESERVOIR PLAN"},
	"dama_freed": {"style": "reunion", "focus": Vector2(302, 110), "duration": 3.4, "caption": "DROWNED GUILDHALL / CELL FOUR"},
	"first_window": {"style": "window", "focus": Vector2(312, 115), "duration": 4.3, "caption": "THE VIEW ON SIDE A"},
	"wyrm_intro": {"style": "auction", "focus": Vector2(189, 113), "duration": 3.6, "caption": "LOT SEVEN / ONE PRESSURE REGULATOR"},
	"crumbs_intro": {"style": "toast", "focus": Vector2(260, 105), "duration": 3.7, "caption": "SIR CRUMBS / BREAKFAST DIVISION"},
	"second_window": {"style": "window_rising", "focus": Vector2(321, 121), "duration": 4.0, "caption": "ONE DISTRICT HAS WATER. SO DOES MELAKA."},
	"clutch_evidence": {"style": "window_rising", "focus": Vector2(104, 96), "duration": 2.6, "caption": "INTAKE VIEW / MELAKA, 1997"},
	"last_recording": {"style": "tape", "focus": Vector2(304, 95), "duration": 4.6, "caption": "MELAKA / ONE LAST TAPE"},
}

var shot: Dictionary
var backdrop: Texture2D
var subject: Texture2D
var subject_region := Rect2()
var player_at := Vector2.ZERO
var facing := 2
var elapsed := 0.0
var done := false
var sounded := false

var gamepad := false

func apply_subject(beat: String) -> void:
	var entry: Array = SUBJECTS.get(beat, [])
	if entry.is_empty():
		return
	subject = entry[0] as Texture2D
	if subject != null:
		subject_region = entry[1] if entry[1].has_area() else Rect2(Vector2.ZERO, subject.get_size())

func _ready() -> void:
	z_index = 101
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func duration() -> float:
	return float(shot["duration"])

func _process(delta: float) -> void:
	advance(delta)

func advance(delta: float) -> void:
	if done:
		return
	elapsed = minf(elapsed + delta, duration())
	if elapsed >= duration():
		finish()
	else:
		var style: String = shot["style"]
		var moment := 0.76 if style == "plan" else 0.48
		if not sounded and elapsed / duration() >= moment:
			sounded = true
			emphasis.emit({
				"plan": "hit", "reunion": "bell", "window": "steam", "window_rising": "steam",
				"auction": "hit", "toast": "bell", "tape": "interact",
			}[style])
		queue_redraw()

func handle_input(event: InputEvent) -> void:
	if done or event.is_echo():
		return
	if event.is_action_pressed("pause_game"):
		finish()
	elif event is InputEventKey and event.pressed and event.physical_keycode == KEY_SPACE:
		finish()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and SKIP.has_point(event.position):
		finish()
	elif event is InputEventScreenTouch and event.pressed and SKIP.has_point(event.position):
		finish()

func finish() -> void:
	if done:
		return
	done = true
	finished.emit()

func _draw() -> void:
	var t := elapsed / duration()
	var focus: Vector2 = shot["focus"]
	var zoom := lerpf(1.0, 1.65, smoothstep(0.0, 0.48, t))
	match String(shot["style"]):
		"plan":
			draw_camera(focus, zoom)
			draw_plan(t)
		"reunion":
			draw_camera(focus, zoom)
			draw_reunion(t)
		"window", "window_rising":
			draw_camera(focus, zoom)
			draw_window(t, shot["style"] == "window_rising")
		"auction":
			var drift := smoothstep(0.53, 0.9, t)
			draw_camera(focus.lerp(Vector2(291, 110), drift * 0.82), zoom)
			draw_subject(Vector2(171, 116).lerp(Vector2(119, 112), drift), 1.8, t)
			draw_auction(t)
		"toast":
			draw_camera(focus.lerp(Vector2(159, 130), (1.0 - smoothstep(0.05, 0.64, t)) * 0.67), zoom)
			draw_toast(t)
		"tape":
			draw_camera(focus, zoom)
			draw_tape_echo(t)
	var fade := maxf(1.0 - elapsed / 0.23, (elapsed - (duration() - 0.29)) / 0.29)
	if fade > 0:
		draw_rect(FRAME, Color(INK, fade))
	draw_rect(Rect2(0, 0, 384, 10), INK)
	draw_rect(Rect2(0, 185, 384, 31), INK)
	draw_rect(Rect2(13, 185, 358, 1), Color("#754f53"))
	caption(Vector2(14, 203), shot["caption"], 9, CREAM)
	draw_rect(SKIP, Color("#322639"))
	draw_rect(SKIP, Color("#765964"), false)
	caption(Vector2(316, 203), "START Skip" if gamepad else "ESC Skip", 8, CREAM)

func draw_camera(at: Vector2, zoom: float) -> void:
	draw_rect(FRAME, INK)
	if backdrop == null:
		return
	var size := FRAME.size / zoom
	var origin := (at - size * 0.5).clamp(Vector2.ZERO, FRAME.size - size).round()
	draw_texture_rect_region(backdrop, FRAME, Rect2(origin, size))
	var screen_at := (player_at - origin) * zoom
	if Rect2(0, 32, 384, 160).has_point(screen_at):
		var sprite_size := (Vector2(40, 32) * zoom).round()
		draw_rect(Rect2((screen_at + Vector2(-6.0 * zoom, -1)).round(), Vector2(12.0 * zoom, 4)), Color(INK, 0.85))
		draw_texture_rect_region(IDLE, Rect2((screen_at - Vector2(sprite_size.x * 0.5, sprite_size.y - 2)).round(), sprite_size),
			Rect2(facing * 40, 0, 40, 32))
	draw_rect(FRAME, Color(INK, 0.32))

func draw_plan(t: float) -> void:
	var show := smoothstep(0.13, 0.28, t)
	var at := Vector2(192, 110 + 27 * (1.0 - show)).round()
	if show <= 0.0:
		return
	draw_rect(Rect2(at - Vector2(99, 63), Vector2(198, 126)), Color("#21182b"))
	draw_rect(Rect2(at - Vector2(95, 59), Vector2(190, 118)), Color("#a9775a"))
	if subject != null:
		draw_subject(at, minf(174.0 / subject_region.size.x, 98.0 / subject_region.size.y), t)
	else:
		draw_prop(30, at, 5.0)
	var line := PackedVector2Array([at + Vector2(-68, -21), at + Vector2(-37, 7), at + Vector2(4, 7), at + Vector2(45, -18)])
	var traced := clampf((t - 0.26) * 5.2, 0.0, 3.0)
	for i in range(3):
		if traced > i:
			draw_line(line[i], line[i].lerp(line[i + 1], minf(1.0, traced - i)), MINT, 2)
	for i in range(4):
		if traced >= i:
			draw_rect(Rect2(line[i].round() - Vector2(2, 2), Vector2(5, 5)), CREAM)
	if t > 0.75:
		var stamp := Rect2(at + Vector2(19, 19), Vector2(67, 19))
		draw_rect(stamp, Color("#833f4b"))
		draw_rect(stamp, ROSE, false)
		caption(stamp.position + Vector2(10, 13), "CANCELLED", 8, CREAM)

func draw_reunion(t: float) -> void:
	var lifted := smoothstep(0.22, 0.64, t)
	var at := Vector2(276, 110)
	draw_rect(Rect2(at - Vector2(39, 41), Vector2(80, 76)), Color("#312b3a"))
	for i in range(6):
		var stripe := 1.0 - float(i) / 6.0
		draw_rect(Rect2(at - Vector2(33 - i * 5, 35 - i * 5), Vector2(66 - i * 10, 64 - i * 9)),
			Color(GOLD, lifted * 0.13 * stripe))
	if subject != null:
		draw_subject(at + Vector2(-10.0 * lifted, 4), 1.55, t)
	for i in range(7):
		var x := at.x - 32 + i * 10
		var y := at.y - 43 - floorf(62.0 * lifted) + i % 2 * 2
		draw_rect(Rect2(x, y, 3, 68), Color("#665263"))
		draw_rect(Rect2(x, y, 1, 68), Color("#a27268"))
	for i in range(10):
		var x := at.x - 31.0 + fposmod(i * 13.0 + t * 48.0, 64.0)
		var y := at.y + 23.0 - fposmod(i * 17.0 + t * 55.0, 53.0)
		draw_rect(Rect2(Vector2(x, y).round(), Vector2.ONE), Color(GOLD, lifted * 0.56))

func draw_window(t: float, rising: bool) -> void:
	var reveal := smoothstep(0.20, 0.41, t)
	if reveal <= 0.0:
		return
	var pane := Rect2(31, 42, 322, 120)
	draw_rect(pane.grow(5), Color("#342534"))
	draw_rect(pane.grow(3), Color(MINT, 0.76), false)
	draw_texture_rect_region(HIGH_WATER if rising else FLOODED_MELAKA, pane, Rect2(13, 40 + floorf(t * 8.0), 358, 135), Color(1, 1, 1, reveal))
	for i in range(14):
		var y := 94.0 + i * 4.0
		var x := 47.0 + fposmod(elapsed * 22.0 + i * 53, 256.0)
		draw_line(Vector2(x, y).round(), Vector2(x + float(i % 4) * 4.0 + 3.0, y).round(), Color(ROSE if rising else MINT, reveal * 0.44), 1)
	var sweep := 44.0 + fposmod(elapsed * 49.0, 112.0)
	draw_rect(Rect2(34, roundf(sweep), 316, 2), Color(MINT, reveal * 0.24))

func draw_auction(t: float) -> void:
	for i in range(17):
		var x := 40.0 + fposmod(i * 43.0 + 15.0 * elapsed, 307.0)
		var y := 28.0 + fposmod(i * 71.0 + (10 + i % 3) * elapsed * 3.0, 137.0)
		draw_rect(Rect2(Vector2(x + sin(elapsed * 2 + i) * 6, y).round(), Vector2(4, 2 + i % 3)), Color(CREAM, 0.37))
	var drop := smoothstep(0.34, 0.50, t)
	var at := Vector2(267, 70 + drop * 44).round()
	draw_rect(Rect2(at - Vector2(5, 18), Vector2(10, 19)), Color("#493247"))
	draw_rect(Rect2(at - Vector2(12, 0), Vector2(24, 7)), GOLD)
	if t > 0.50:
		var slip := Rect2(245, 123, 88, 22)
		draw_rect(slip, Color("#613840"))
		draw_rect(slip, ROSE, false)
		caption(slip.position + Vector2(8, 15), "BID OR BE FINED", 8, CREAM)

func draw_toast(t: float) -> void:
	var reveal := smoothstep(0.21, 0.52, t)
	if reveal > 0.0:
		draw_subject(Vector2(216, 109).round(), 1.8, t, reveal)
	for i in range(9):
		var at := Vector2(131 + float(i % 5) * 5, 151.0 - fposmod(i * 11.0 + elapsed * 22.0, 39.0)).round()
		draw_rect(Rect2(at, Vector2(2, 2)), Color(GOLD, 0.45 - i * 0.026))
	if t > 0.63:
		var shine := sin((t - 0.63) / 0.37 * PI) * 0.8
		draw_line(Vector2(129, 134), Vector2(144, 134), Color(CREAM, shine), 1)
		draw_line(Vector2(137, 128), Vector2(137, 143), Color(CREAM, shine), 1)

func draw_tape_echo(t: float) -> void:
	var show := smoothstep(0.17, 0.32, t)
	draw_prop(0, Vector2(192, 105), 6.5 + show)
	var gain := sin(clampf((t - 0.25) / 0.67, 0.0, 1.0) * PI)
	for i in range(73):
		var edge := sin(i * PI / 73.0)
		var val := sin(i * 0.65 + elapsed * 9.2) * cos(i + elapsed * 6.5)
		draw_rect(Rect2(Vector2(82 + i * 3, 155.0 + val * 14.0 * edge * gain).round(), Vector2(2, 2)),
			Color(MINT.lerp(GOLD, t), 0.25 + gain * 0.59))

func draw_subject(at: Vector2, scale_factor: float, t: float, opacity: float = 1.0) -> void:
	if subject == null:
		return
	var size := (subject_region.size * scale_factor).round()
	var hover := Vector2(0, floorf(sin(t * TAU) * 2.0))
	draw_texture_rect_region(subject, Rect2((at - size * 0.5 + hover).round(), size), subject_region, Color(1, 1, 1, opacity))

func draw_prop(id: int, at: Vector2, scale_factor: float) -> void:
	var base := Vector2(id % 4, floorf(id / 4.0)) * 48
	var size := (Vector2(48, 48) * scale_factor).round()
	draw_texture_rect_region(PROPS, Rect2((at - size * 0.5).round(), size), Rect2(base, Vector2(48, 48)))

func caption(at: Vector2, value: String, size: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, color)
