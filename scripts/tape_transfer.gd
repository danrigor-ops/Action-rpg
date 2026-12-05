extends Node2D
## A native-resolution transition. Nothing in the room simulation runs behind it.
signal finished

const SHOP = preload("res://art/shop.png")
const LIFT = preload("res://art/lift.png")
const WALK = preload("res://art/cast/ray_walk.png")
const IDLE = preload("res://art/cast/ray_idle.png")
const PROPS = preload("res://art/chapter1/props.png")
const CASSETTE_CELL := 0
const DECK_CELL := 31
const FRAME := Rect2(0, 0, 384, 216)
const SKIP := Rect2(284, 190, 90, 18)
const INK := Color("#20192b")
const AMBER := Color("#efbc7f")
const MINT := Color("#98eed2")
const VIOLET := Color("#6d577d")
const LEADER := 1.42
const CROSSING := 2.46
const ARRIVAL := 4.05
const LAND := 4.61
const DURATION := 5.65

var elapsed := 0.0
var origin := Vector2(290, 107)
var facing := 2
var destination := Vector2(136, 144)
var ended := false

var gamepad := false
var reduced_motion := false

func _ready() -> void:
	z_index = 100
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(delta: float) -> void:
	advance(delta)

func advance(delta: float) -> void:
	if ended:
		return
	elapsed = minf(elapsed + delta, DURATION)
	if elapsed >= DURATION:
		end_scene()
		return
	queue_redraw()

func phase() -> int:
	if elapsed < LEADER:
		return 0
	if elapsed < CROSSING:
		return 1
	if elapsed < ARRIVAL:
		return 2
	return 3

func handle_input(event: InputEvent) -> void:
	if ended or event.is_echo():
		return
	if event.is_action_pressed("pause_game"):
		end_scene()
	elif event is InputEventKey and event.pressed and event.physical_keycode == KEY_SPACE:
		end_scene()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and SKIP.has_point(event.position):
		end_scene()
	elif event is InputEventScreenTouch and event.pressed and SKIP.has_point(event.position):
		end_scene()

func end_scene() -> void:
	if ended:
		return
	ended = true
	finished.emit()

func _draw() -> void:
	draw_rect(FRAME, INK)
	match phase():
		0: draw_deck()
		1:
			if reduced_motion:
				draw_waveform(Vector2(81, 119), 37, 6.0, 0.5)
			else:
				draw_desync()
		2:
			if reduced_motion:
				draw_waveform(Vector2(81, 119), 37, 6.0, 0.8)
			else:
				draw_crossing()
		3: draw_lift()
	if elapsed < 0.20:
		draw_rect(FRAME, Color(INK, 1.0 - elapsed / 0.20))
	draw_rect(Rect2(0, 0, 384, 10), INK)
	draw_rect(Rect2(0, 210, 384, 6), INK)
	draw_rect(SKIP, Color("#261e30ee"))
	draw_rect(SKIP, Color("#695265"), false)
	draw_string(ThemeDB.fallback_font, Vector2(297, 202), "START   Skip" if gamepad else "ESC   Skip", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 9, Color("#f6dfbe"))

func draw_deck() -> void:
	draw_texture(SHOP, Vector2.ZERO)
	draw_rect(FRAME, Color(INK, 0.20))
	draw_ray(origin.round(), 1.0, -1, Color.WHITE)
	# Inset: the red cassette slides into the deck as the reels catch.
	var window := Rect2(76, 42, 156, 120)
	draw_rect(window, Color("#261e2e"))
	draw_rect(window, Color("#826358"), false)
	var inner := Rect2(82, 48, 144, 108)
	draw_texture_rect_region(SHOP, inner, Rect2(220, 61, 140, 105), Color("#885e64"))
	draw_rect(inner, Color(INK, 0.3))
	draw_prop(DECK_CELL, Vector2(154, 108), 3.15)
	var entry := smoothstep(0.10, 0.81, elapsed)
	var tape_at := (Vector2(154, 85).lerp(Vector2(154, 100), entry)).round()
	draw_prop(CASSETTE_CELL, tape_at, 3.4)
	if elapsed > 0.77:
		draw_rect(Rect2(120, 109, 68, 2), Color("#221b28"))
		for offset in [-10, 10]:
			var t := floorf(elapsed * 14.0) * 0.62
			var at := (tape_at + Vector2(offset, 0) + Vector2.from_angle(t) * 3.0).round()
			draw_rect(Rect2(at, Vector2(2, 2)), AMBER)
		draw_rect(Rect2(92, 59, 3, 3), MINT)
		draw_string(ThemeDB.fallback_font, Vector2(100, 63), "PLAY / SIDE A", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 7, MINT)
	draw_waveform(Vector2(105, 139), 33, 3, 1.4 + 4.6 * entry)

func draw_desync() -> void:
	var progress := smoothstep(LEADER, CROSSING, elapsed)
	var tick := floorf(elapsed * 18.0)
	for y in range(0, 216, 6):
		var offset := roundf(sin(float(y) * 0.19 + tick) * (1.0 + 37.0 * progress))
		draw_texture_rect_region(SHOP, Rect2(offset, y, 384, 6), Rect2(0, y, 384, 6), Color(1, 1.0 - 0.26 * progress, 1))
	draw_rect(FRAME, Color(INK, 0.20 + 0.53 * progress))
	var at := origin.lerp(Vector2(221, 112), progress).round()
	draw_ray(at, 1.0 + progress, 1, Color(1, 1, 1, 1.0 - progress * 0.38), facing, 0.14 * progress)
	for i in range(5):
		var bar_y := fposmod(i * 37 + tick * 9, 208)
		draw_rect(Rect2(22 + (63 * i) % 151, bar_y, 22 + float(i) * 13.0, 1), Color(MINT, 0.34 * progress))
	draw_waveform(Vector2(132, 168), 43, 3, 6.0 + 11.0 * progress)

func draw_crossing() -> void:
	var t := (elapsed - CROSSING) / (ARRIVAL - CROSSING)
	var at := Vector2(221, 98).lerp(Vector2(136, 83), smoothstep(0.35, 1.0, t))
	draw_rect(FRAME, Color("#211a30"))
	for i in range(56):
		var angle := float(i) * 2.39996 + t * 4.0
		var distance := 8.0 + fposmod(i * 31.0 - t * 158.0, 175.0)
		var radial := Vector2.from_angle(angle) * Vector2(1.26, 0.70)
		var point := (at + radial * distance).round()
		var end := (at + radial * (distance + 6 + i % 7)).round()
		draw_line(point, end, Color(MINT if i % 7 == 0 else VIOLET, 0.49 + 0.35 * sin(i)), 1.0)
	var steps := int(elapsed * 12.0)
	var size := lerpf(1.9, 0.5, smoothstep(0.20, 0.82, t))
	for band in range(7):
		var gap := float(band - 3)
		var radius := 25.0 + t * 65.0 + gap * 7.0
		var phase_offset := t * 7.0 + band * 0.87
		draw_arc(at.round(), radius, phase_offset, phase_offset + 0.9 + float(band) * 0.14, 12,
			Color(MINT if band in [1, 5] else VIOLET, 0.64 - t * 0.36), 2.0)
	if t < 0.88:
		draw_ray(at.round() + Vector2(0, 12), size, steps % 4, Color(1, 0.90, 1, 1.0 - t * 0.44), 0, sin(t * 6.0) * 0.64)
	draw_waveform(Vector2(123, 169), 48, 3, 17.0 * (1.0 - t))

func draw_lift() -> void:
	var settling := smoothstep(LAND, LAND + 0.30, elapsed)
	var thud := sin(settling * PI * 3.0) * (1.0 - settling) * 3.0
	var shift := Vector2(0, roundf(thud))
	var fall := clampf((elapsed - ARRIVAL) / (LAND - ARRIVAL), 0.0, 1.0)
	draw_texture(LIFT, shift)
	var dark := 1.0 - smoothstep(ARRIVAL, ARRIVAL + 0.27, elapsed)
	draw_rect(FRAME, Color(INK, dark))
	var foot := (destination - Vector2(0, 96.0 * (1.0 - fall * fall))).round()
	if fall > 0.28:
		draw_rect(Rect2(destination + Vector2(-7, 0) + shift, Vector2(14, 3)), Color(INK, fall * 0.65))
	draw_ray(foot + shift, 1.0, 1 if elapsed < LAND + 0.18 else -1, Color(1, 1, 1, 1.0 - dark * 0.8), 2, 0.19 * (1.0 - settling))
	if elapsed >= LAND:
		var dust := clampf((elapsed - LAND) / 0.62, 0.0, 1.0)
		for i in range(12):
			var point := (destination + Vector2((i - 6) * (2.0 + dust * 3.0), -3 - dust * 13.0 + float(i % 3) * 3)).round()
			draw_rect(Rect2(point, Vector2(2, 2 if i % 3 == 0 else 1)), Color(AMBER, 0.62 * (1.0 - dust)))

func draw_waveform(at: Vector2, ticks: int, spacing: float, strength: float) -> void:
	for i in range(ticks):
		var edge := sin(float(i) / (ticks - 1) * PI)
		var height := roundf(strength * edge * sin(i * 0.64 + elapsed * 17.0) * cos(i * 1.42 - elapsed * 10))
		draw_rect(Rect2((at + Vector2(i * spacing, height)).round(), Vector2(2, 1)), Color(MINT, 0.64))

func draw_prop(id: int, at: Vector2, scale_factor: float) -> void:
	var cell := Rect2(Vector2(id % 4, floorf(id / 4.0)) * 48, Vector2(48, 48))
	var size := (Vector2(48, 48) * scale_factor).round()
	draw_texture_rect_region(PROPS, Rect2((at - size * 0.5).round(), size), cell)

func draw_ray(foot: Vector2, scale_factor: float, pose: int, tint: Color, fixed_direction: int = -1, roll: float = 0.0) -> void:
	var direction := fixed_direction if fixed_direction >= 0 else facing
	var size := Vector2(40, 32) * scale_factor
	var region := Rect2(direction * 40, 0, 40, 32) if pose < 0 else Rect2(pose * 40, direction * 32, 40, 32)
	var corner := -Vector2(size.x * 0.5, size.y - 2.0 * scale_factor).round()
	draw_set_transform(foot.round(), roll)
	draw_texture_rect_region(IDLE if pose < 0 else WALK, Rect2(corner, size.round()), region, tint)
	draw_set_transform(Vector2.ZERO)
