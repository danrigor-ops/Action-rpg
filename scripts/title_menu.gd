extends Node2D

signal chapter_selected(chapter: int)
signal new_game_selected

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
	if event.is_action_pressed("up") or event.is_action_pressed("down"):
		var direction := -1 if event.is_action_pressed("up") else 1
		if selecting_chapter:
			chapter_choice = posmod(chapter_choice + direction, CHAPTERS.size())
		else:
			choice = posmod(choice + direction, MENU_OPTIONS.size())
		return true
	if event.is_action_pressed("use"):
		activate_selection()
		return true
	if event.is_action_pressed("pause_game") and selecting_chapter:
		selecting_chapter = false
		return true
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		var pressed: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
		if selecting_chapter and pressed and Rect2(22, 179, 75, 17).has_point(event.position):
			selecting_chapter = false
			return true
		for index in range(CHAPTERS.size() if selecting_chapter else MENU_OPTIONS.size()):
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
	if selecting_chapter:
		chapter_selected.emit(chapter_choice + 1)
	elif choice == 0:
		new_game_selected.emit()
	else:
		selecting_chapter = true

func row_area(index: int) -> Rect2:
	var rect := CHAPTER_AREA if selecting_chapter else MENU_AREA
	rect.position.y += index * (21 if selecting_chapter else 27)
	return rect

func _draw() -> void:
	draw_texture(BACKDROP, Vector2.ZERO)
	draw_embers()
	if selecting_chapter:
		draw_chapters()
	else:
		draw_texture(LOGO, Vector2(18, 27))
		for index in range(MENU_OPTIONS.size()):
			draw_option(row_area(index), MENU_OPTIONS[index], index == choice)
		write_label(Vector2(24, 198), "ARROWS  Move    ENTER  Select", 8, MUTED)
		write_label(Vector2(24, 210), "P  Music " + ("Off" if music_muted else "On"), 8, MINT)

func draw_chapters() -> void:
	draw_rect(Rect2(15, 19, 203, 181), PANEL)
	draw_rect(Rect2(15, 19, 203, 181), OUTLINE, false)
	draw_rect(Rect2(23, 41, 185, 1), Color("#725141"))
	write_label(Vector2(24, 34), "Chapter Select", 12, GOLD)
	for index in range(CHAPTERS.size()):
		draw_option(row_area(index), "%02d   %s" % [index + 1, CHAPTERS[index]], index == chapter_choice)
	write_label(Vector2(24, 191), "ESC  Back", 8, MINT)
	write_label(Vector2(120, 191), "ENTER  Select", 8, MUTED)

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
