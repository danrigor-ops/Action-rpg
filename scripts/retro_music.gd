extends Node
## A two-player music mixer independent of the existing battle/interaction SFX.
signal muted_changed(value: bool)

const TRACKS := {
	"title": preload("res://audio/music/title.ogg"),
	"opening": preload("res://audio/music/opening.ogg"),
	"transfer": preload("res://audio/music/transfer.ogg"),
	"melaka": preload("res://audio/music/melaka.ogg"),
	"cinder": preload("res://audio/music/cinder.ogg"),
	"furnace": preload("res://audio/music/furnace.ogg"),
	"boss": preload("res://audio/music/boss.ogg"),
	"coda": preload("res://audio/music/coda.ogg"),
}
const SILENT_DB := -80.0
const MIX_DB := -20.0
const FADE_SECONDS := 0.38

var primary := AudioStreamPlayer.new()
var outgoing := AudioStreamPlayer.new()
var cue := ""
var muted := false
var bed_gain := db_to_linear(MIX_DB)
var blend := 1.0
var tail_gain := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for voice in [primary, outgoing]:
		voice.volume_db = SILENT_DB
		add_child(voice)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.is_echo() and (
		event.physical_keycode == KEY_P or (event.physical_keycode == 0 and event.keycode == KEY_P)):
		set_muted(not muted)
		get_viewport().set_input_as_handled()

func set_muted(value: bool) -> void:
	if value == muted:
		return
	muted = value
	muted_changed.emit(value)

func select(track: String) -> void:
	if track == cue or not TRACKS.has(track):
		return
	outgoing.stop()
	var old := primary
	primary = outgoing
	outgoing = old
	tail_gain = db_to_linear(outgoing.volume_db)
	cue = track
	var stream: AudioStreamOggVorbis = TRACKS[cue].duplicate()
	stream.loop = cue not in ["opening", "transfer"]
	primary.stream = stream
	primary.volume_db = SILENT_DB
	blend = 0.0
	primary.play()

func mix(delta: float, duck_dialogue: bool, paused: bool) -> void:
	var level := MIX_DB - (5.0 if duck_dialogue else 0.0) - (4.0 if paused else 0.0)
	var target := 0.0 if muted else db_to_linear(level)
	bed_gain = move_toward(bed_gain, target, delta * 0.55)
	blend = minf(1.0, blend + delta / FADE_SECONDS)
	primary.volume_db = linear_to_db(maxf(db_to_linear(SILENT_DB), bed_gain * blend))
	if outgoing.playing:
		outgoing.volume_db = linear_to_db(maxf(db_to_linear(SILENT_DB), minf(tail_gain, bed_gain) * (1.0 - blend)))
		if blend >= 1.0:
			outgoing.stop()

func _exit_tree() -> void:
	for voice in [primary, outgoing]:
		voice.stop()
		voice.stream = null
