extends Node2D

signal chapter_selected(chapter: int)
signal new_game_selected
signal continue_selected
signal menu_feedback(cue: String)

const BACKDROP = preload("res://art/title_scene.png")
const LOGO = preload("res://art/title_logo_generated.png")
const CHAPTERS := [
	"A Stranger in the Furnace",
	"The Ironwood Road",
	"The City of Empty Wells",
	"The Dragon's Fine Print",
	"The Siege of Flint Keep",
	"Side B",
]
const MENU_OPTIONS := ["Start Game", "Chapter Select"]
const GOLD := Color("#efc189")
const LIGHT := Color("#f6dfb9")
const MINT := Color("#a4d9c3")
const MUTED := Color("#bdb3a7")
const PANEL := Color("#1c1928ee")
const OUTLINE := Color("#86604f")
const MENU_AREA := Rect2(24, 113, 151, 22)
const CHAPTER_AREA := Rect2(22, 50, 189, 19)

var selecting_chapter := false
var choice := 0
var chapter_choice := 0
var elapsed := 0.0
var music_muted := false
var gamepad := false
var reduced_motion := false
var has_checkpoint := false
var confirming_restart := false
var stick_moved := false
var checkpoint_label := ""

func set_checkpoint(value: String) -> void:
	checkpoint_label = value
	has_checkpoint = not value.is_empty()
	choice = 0
	queue_redraw()

func options() -> Array:
	return ["Continue", "New Game", "Chapter Select"] if has_checkpoint else MENU_OPTIONS

func set_music_muted(value: bool) -> void:
	music_muted = value
	queue_redraw()

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func handle_input(event: InputEvent) -> bool:
	if event.is_echo():
		return false
	if event is InputEventJoypadMotion:
		if event.axis != JOY_AXIS_LEFT_Y:
			return false
		if absf(event.axis_value) < 0.35:
			stick_moved = false
			return false
		if stick_moved or absf(event.axis_value) < 0.65:
			return false
		stick_moved = true
	if confirming_restart:
		var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
		if event.is_action_pressed("use") or (click and Rect2(36, 112, 102, 17).has_point(event.position)):
			confirming_restart = false
			menu_feedback.emit("menu_ok")
			new_game_selected.emit()
		elif event.is_action_pressed("pause_game") or event.is_action_pressed("dodge") or (click and Rect2(138, 112, 80, 17).has_point(event.position)):
			confirming_restart = false
			menu_feedback.emit("menu_move")
		return true
	if event.is_action_pressed("up") or event.is_action_pressed("down"):
		var direction := -1 if event.is_action_pressed("up") else 1
		if selecting_chapter:
			chapter_choice = posmod(chapter_choice + direction, CHAPTERS.size())
		else:
			choice = posmod(choice + direction, options().size())
		menu_feedback.emit("menu_move")
		return true
	if event.is_action_pressed("use"):
		activate_selection()
		return true
	if (event.is_action_pressed("pause_game") or event.is_action_pressed("dodge")) and selecting_chapter:
		selecting_chapter = false
		return true
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		var pressed: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
		if selecting_chapter and pressed and Rect2(22, 179, 75, 17).has_point(event.position):
			selecting_chapter = false
			return true
		for index in range(CHAPTERS.size() if selecting_chapter else options().size()):
			if not row_area(index).has_point(event.position):
				continue
			if selecting_chapter:
				chapter_choice = index
			else:
				choice = index
			if pressed:
				activate_selection()
			return true
	return false

func activate_selection() -> void:
	menu_feedback.emit("menu_ok")
	if selecting_chapter:
		chapter_selected.emit(chapter_choice + 1)
	else:
		match options()[choice]:
			"Continue": continue_selected.emit()
			"New Game": confirming_restart = true
			"Start Game": new_game_selected.emit()
			"Chapter Select": selecting_chapter = true

func row_area(index: int) -> Rect2:
	var rect := CHAPTER_AREA if selecting_chapter else MENU_AREA
	rect.position.y += index * (21 if selecting_chapter else (24 if has_checkpoint else 27))
	return rect

func _draw() -> void:
	draw_texture(BACKDROP, Vector2.ZERO)
	if not reduced_motion:
		draw_embers()
	if confirming_restart:
		draw_rect(Rect2(28, 70, 328, 64), PANEL)
		draw_rect(Rect2(28, 70, 328, 64), GOLD, false)
		write_label(Vector2(44, 91), "Start a new tape?", 13, GOLD)
		write_label(Vector2(44, 108), "Your existing checkpoint will be replaced.", 10, LIGHT)
		write_label(Vector2(44, 123), "A  Start over" if gamepad else "ENTER  Start over", 8, MINT)
		write_label(Vector2(146, 123), "B  Back" if gamepad else "ESC  Back", 8, MINT)
	elif selecting_chapter:
		draw_chapters()
	else:
		draw_texture(LOGO, Vector2(18, 27))
		var entries := options()
		for index in entries.size():
			draw_option(row_area(index), entries[index], index == choice)
		if has_checkpoint:
			write_label(Vector2(25, 194), checkpoint_label, 8, MINT)
		write_label(Vector2(24, 210), "D-PAD   A Select   R3 Motion" if gamepad else "ARROWS   ENTER Select   F8 Motion", 8, LIGHT)
		write_label(Vector2(294, 210), "Less motion ON" if reduced_motion else "P  Music " + ("Off" if music_muted else "On"), 8, MINT)

func draw_chapters() -> void:
	draw_rect(Rect2(15, 19, 203, 181), PANEL)
	draw_rect(Rect2(15, 19, 203, 181), OUTLINE, false)
	draw_rect(Rect2(23, 41, 185, 1), Color("#725141"))
	write_label(Vector2(24, 34), "Chapter Select", 12, GOLD)
	for index in range(CHAPTERS.size()):
		draw_option(row_area(index), "%02d   %s" % [index + 1, CHAPTERS[index]], index == chapter_choice)
	write_label(Vector2(24, 191), "B  Back" if gamepad else "ESC  Back", 8, MINT)
	write_label(Vector2(120, 191), "A  Select" if gamepad else "ENTER  Select", 8, MUTED)

func draw_option(rect: Rect2, label: String, is_selected: bool) -> void:
	draw_rect(rect, Color("#483242") if is_selected else PANEL)
	draw_rect(rect, GOLD if is_selected else OUTLINE, false)
	if is_selected:
		draw_rect(Rect2(rect.position + Vector2(1, 1), Vector2(2, rect.size.y - 2)), MINT)
		draw_colored_polygon(PackedVector2Array([
			rect.position + Vector2(7, 6), rect.position + Vector2(7, 12), rect.position + Vector2(11, 9)
		]), GOLD)
	write_label(rect.position + Vector2(17, 13 if selecting_chapter else 15), label, 9 if selecting_chapter else 11, LIGHT if is_selected else MUTED)

func write_label(at: Vector2, label: String, size: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func draw_embers() -> void:
	for index in range(11):
		var position_x := 177.0 + fposmod(index * 33.0 + elapsed * (3.0 + index % 3), 204.0)
		var position_y := 192.0 - fposmod(index * 21.0 + elapsed * (5.0 + index % 4), 146.0)
		var opacity := 0.25 + 0.22 * sin(elapsed * 1.9 + index)
		draw_rect(Rect2(Vector2(position_x, position_y).round(), Vector2.ONE), Color(GOLD, opacity))
