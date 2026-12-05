extends Node2D
## Drawn at the game's native 384×216 resolution; no video decoder required.
signal finished

const SHOP = preload("res://art/shop.png")
const RAY_WALK = preload("res://art/cast/ray_walk.png")
const RAY_IDLE = preload("res://art/cast/ray_idle.png")
const DURATION := 11.5
const FRAME := Rect2(0, 0, 384, 216)
const SKIP := Rect2(285, 194, 89, 17)
const NIGHT := Color("#171627")
const INK := Color("#241c2c")
const CREAM := Color("#f6dfb9")
const AMBER := Color("#efc189")
const MINT := Color("#a4d9c3")

var elapsed := 0.0

var gamepad := false
var reduced_motion := false

func _ready() -> void:
	z_index = 100
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(delta: float) -> void:
	elapsed = minf(elapsed + delta, DURATION)
	if elapsed >= DURATION:
		finished.emit()
		return
	queue_redraw()

func handle_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed("pause_game") or event.is_action_pressed("use"):
		finished.emit()
	elif event is InputEventKey and event.pressed and event.physical_keycode == KEY_SPACE:
		finished.emit()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and SKIP.has_point(event.position):
		finished.emit()
	elif event is InputEventScreenTouch and event.pressed and SKIP.has_point(event.position):
		finished.emit()

func _draw() -> void:
	if elapsed < 4.1:
		draw_street()
	elif elapsed < 7.8:
		draw_shop()
	else:
		draw_cassette()
	var fade := maxf(1.0 - elapsed / 0.48, (elapsed - (DURATION - 0.48)) / 0.48)
	if not reduced_motion:
		for cut in [4.1, 7.8]:
			fade = maxf(fade, 1.0 - absf(elapsed - cut) / 0.22)
	if fade > 0.0:
		draw_rect(FRAME, Color(NIGHT, fade * 0.94))
	draw_rect(Rect2(0, 0, 384, 12), NIGHT)
	draw_rect(Rect2(0, 187, 384, 29), NIGHT)
	draw_rect(SKIP, Color("#302737"))
	draw_rect(SKIP, Color("#89685d"), false)
	caption(Vector2(293, 206), "A / START  Skip" if gamepad else "ENTER / ESC  Skip", 8, CREAM)

func draw_street() -> void:
	draw_rect(FRAME, Color("#28243b"))
	draw_rect(Rect2(0, 104, 384, 81), Color("#342e43"))
	draw_rect(Rect2(0, 158, 384, 28), Color("#271f31"))
	# Terraced shophouses with staggered rooflines, shutters and covered walkways.
	var pan := floorf(elapsed * 6.0)
	for index in range(7):
		var x := 63.0 * index - 35.0 - pan
		var roof := 49.0 + float(index % 3) * 7.0
		var lit := index == 3
		var wall := Color("#66404b") if lit else Color("#48374d")
		draw_rect(Rect2(x + 2, roof, 59, 108 - roof), wall)
		draw_rect(Rect2(x + 2, 107, 59, 44), INK)
		draw_rect(Rect2(x, roof, 63, 4), Color("#9b635a") if lit else Color("#614959"))
		draw_rect(Rect2(x + 6, roof - 3, 51, 3), NIGHT)
		draw_rect(Rect2(x + 2, 111, 5, 41), wall)
		draw_rect(Rect2(x + 56, 111, 5, 41), wall)
		for shutter in [13, 38]:
			draw_rect(Rect2(x + shutter, roof + 10, 13, 27), NIGHT)
			draw_rect(Rect2(x + shutter + 2, roof + 12, 9, 23), Color("#a77a63") if lit else Color("#5d4a5c"))
			for slat in range(3):
				draw_rect(Rect2(x + shutter + 2, roof + 17 + 5 * slat, 9, 1), INK)
		draw_rect(Rect2(x, 104, 63, 5), Color("#865650") if lit else Color("#5c4556"))
		if lit:
			draw_rect(Rect2(x + 9, 114, 44, 9), Color("#b7845b"))
			caption(Vector2(x + 13, 121), "KEDAI KASET", 6, INK)
			draw_rect(Rect2(x + 11, 126, 40, 24), Color("#b67955"))
			draw_rect(Rect2(x + 14, 129, 34, 19), Color("#d29c6d"))
			draw_rect(Rect2(x + 30, 126, 3, 24), wall)
			for i in range(7):
				var gleam := x + 12 + float((i * 19) % 40) - i
				draw_rect(Rect2(gleam, 155 + i * 4, 16 - i, 1), Color(AMBER, 0.27 - 0.027 * i))
	for i in range(66):
		var y := 13.0 + fposmod(float(i * 31) + elapsed * (77.0 + 6.0 * (i % 4)), 171.0)
		var x := fposmod(float(i * 71) - y * 0.26, 384.0)
		draw_rect(Rect2(floorf(x), floorf(y), 1, 3 + i % 2), Color("#8487a1") if i % 13 == 0 else Color("#65667d80"))
	for i in range(9):
		var p := fposmod(elapsed * 2.0 + i * 0.37, 1.0)
		draw_rect(Rect2((Vector2(29 + (53 * i) % 326, 157 + (7 * i) % 27) - Vector2(4 * p, 0)).round(), Vector2(2 + floorf(8 * p), 1)), Color(MINT, (1.0 - p) * 0.36))
	caption(Vector2(13, 205), "MELAKA, 1997", 10, AMBER)

func draw_shop() -> void:
	var t := elapsed - 4.1
	draw_texture(SHOP, Vector2.ZERO)
	draw_rect(FRAME, Color("#23172e44"))
	var walk := minf(t / 2.0, 1.0)
	var foot := Vector2(198.0 - 114.0 * walk, 148.0).round()
	var frame := int(t * 9.0) % 4
	draw_rect(Rect2(foot + Vector2(-7, -1), Vector2(14, 3)), Color("#322b36"))
	var destination := Rect2(foot - Vector2(20, 30), Vector2(40, 32))
	if walk < 1.0:
		draw_texture_rect_region(RAY_WALK, destination, Rect2(frame * 40, 32, 40, 32))
	else:
		draw_texture_rect_region(RAY_IDLE, destination, Rect2(40, 0, 40, 32))
	for i in range(8):
		var p := Vector2(212 + (i * 17) % 77, 72 + fposmod(i * 9.0 - 5.0 * t, 54.0)).round()
		draw_rect(Rect2(p, Vector2.ONE), Color(AMBER, 0.32 + 0.18 * sin(t * 3.0 + i)))
	caption(Vector2(13, 205), "One last repair before closing.", 10, CREAM)

func draw_cassette() -> void:
	var t := elapsed - 7.8
	draw_rect(FRAME, Color("#2d2535"))
	for row in range(28):
		var x := -20 + (row * 51) % 228
		draw_rect(Rect2(x, row * 7 + 10, 48 + (row * 31) % 160, 1), Color("#7050594a"))
	var travel := floorf(16.0 * (1.0 - smoothstep(0.0, 0.48, t)))
	var at := Vector2(100, 45 + travel)
	draw_rect(Rect2(at + Vector2(7, 8), Vector2(184, 103)), Color("#1b1827"))
	draw_rect(Rect2(at, Vector2(184, 103)), INK)
	draw_rect(Rect2(at + Vector2(4, 4), Vector2(176, 95)), Color("#944e55"))
	draw_rect(Rect2(at + Vector2(8, 9), Vector2(168, 55)), AMBER)
	draw_rect(Rect2(at + Vector2(8, 48), Vector2(168, 6)), Color("#e6a373"))
	caption(at + Vector2(16, 23), "SIDE A", 10, INK)
	draw_rect(Rect2(at + Vector2(38, 28), Vector2(108, 23)), INK)
	draw_rect(Rect2(at + Vector2(44, 31), Vector2(96, 17)), Color("#473442"))
	for offset in [55, 129]:
		var reel := at + Vector2(offset, 39)
		draw_circle(reel, 9.0, INK)
		var phase := floorf(t * 12.0) * 0.31
		for tooth in range(6):
			var pixel := (reel + Vector2.from_angle(phase + TAU * tooth / 6.0) * 6.0).round()
			draw_rect(Rect2(pixel - Vector2.ONE, Vector2(3, 3)), CREAM)
		draw_rect(Rect2(reel - Vector2(2, 2), Vector2(4, 4)), Color("#6f4b54"))
	draw_colored_polygon(PackedVector2Array([at + Vector2(48, 97), at + Vector2(63, 72), at + Vector2(121, 72), at + Vector2(136, 97)]), Color("#713c48"))
	for screw in [Vector2(12, 74), Vector2(172, 74), Vector2(36, 89), Vector2(148, 89)]:
		draw_rect(Rect2(at + screw, Vector2(4, 3)), INK)
		draw_rect(Rect2(at + screw + Vector2(1, 1), Vector2(2, 1)), CREAM)
	if t > 1.0:
		for i in range(34):
			var y := 165.0 - floorf(sin(i * 0.76 + t * 10.0) * 9.0 * sin(i * PI / 34.0))
			draw_rect(Rect2(124 + i * 4, y, 2, 2), Color(MINT, smoothstep(1.0, 1.6, t)))
	caption(Vector2(13, 205), "This tape was not on the repair list.", 10, CREAM)

func caption(at: Vector2, label: String, size: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, color)
