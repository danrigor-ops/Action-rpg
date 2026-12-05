extends Node

const SAMPLE_RATE := 22050
const NOTES := {
	"twin_knock": [96.0, 94.0, 173.0], "well_ripple": [294.0, 215.0, 160.0],
	"paper_warning": [322.0, 263.0, 180.0], "stamp_jam": [98.0, 410.0],
	"crumbs_cluck": [393.0, 486.0, 271.0], "moth_shadow": [740.0, 445.0, 221.0],
	"menu_move": [494.0], "menu_ok": [494.0, 659.0],
	"blocked": [308.0, 233.0], "parry": [520.0, 782.0, 1174.0],
	"pressure_clank": [92.0, 142.0, 96.0], "pressure_release": [120.0, 89.0],
	"interact": [440.0, 587.0], "swing": [235.0, 126.0],
	"guard": [678.0, 548.0], "hit": [170.0, 102.0],
	"hurt": [207.0, 127.0], "loot": [523.0, 659.0, 784.0],
	"steam": [208.0, 293.0, 156.0], "craft": [330.0, 440.0, 659.0, 880.0],
	"bell": [1047.0, 784.0, 523.0], "charge": [130.0, 130.0, 175.0], "clear": [392.0, 494.0, 587.0, 784.0],
}

var effects: Dictionary = {}
var player := AudioStreamPlayer.new()
var voices: Array[AudioStreamPlayer] = []
var next_voice := 0
var atmosphere := AudioStreamPlayer.new()
var current_bed := ""
var beds: Dictionary = {}

func _ready() -> void:
	for index in range(4):
		var voice := player if index == 0 else AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
	add_child(atmosphere)
	atmosphere.volume_db = -60.0
	for cue in NOTES:
		effects[cue] = make_stream(NOTES[cue], cue)
	beds["rain"] = make_bed(true)
	beds["furnace"] = make_bed(false)
	beds["rail"] = make_region_bed(98.0, 3, 3)
	beds["water"] = make_region_bed(58.0, 2, 7)
	beds["vault"] = make_region_bed(71.0, 6, 11)
	beds["keep"] = make_region_bed(89.0, 4, 17)
	beds["tower"] = make_region_bed(44.0, 8, 31)

func play(cue: String) -> void:
	if not effects.has(cue):
		return
	var voice := voices[next_voice]
	next_voice = (next_voice + 1) % voices.size()
	voice.volume_db = -30.0 if cue.begins_with("menu_") else -22.0
	voice.stream = effects[cue]
	voice.play()

func mix_ambience(bed: String, delta: float, quiet: bool) -> void:
	if bed != current_bed:
		atmosphere.volume_db = move_toward(atmosphere.volume_db, -60.0, delta * 90.0)
		if atmosphere.volume_db <= -59.0:
			atmosphere.stop()
			current_bed = bed
			if beds.has(bed):
				atmosphere.stream = beds[bed]
				atmosphere.play()
		return
	if not bed.is_empty():
		atmosphere.volume_db = move_toward(atmosphere.volume_db, -42.0 if quiet else -34.0, delta * 50.0)

func make_bed(rain: bool) -> AudioStreamWAV:
	const RATE := 11025
	var frames := RATE * 2
	var data := PackedByteArray()
	data.resize(frames)
	# Use circular neighbors, so the texture remains continuous at the loop seam.
	var rng := RandomNumberGenerator.new()
	rng.seed = 1997 if rain else 677
	var noise := PackedFloat32Array()
	for index in frames:
		noise.append(rng.randf_range(-1.0, 1.0))
	for index in frames:
		var sweep := TAU * index / float(frames)
		var hiss := (noise[index] + noise[(index + 1) % frames] + noise[(index + 3) % frames]) / 3.0
		var hum := sin(116.0 * sweep) * (0.44 + 0.14 * sin(2.0 * sweep))
		var sample := hiss * 0.52 if rain else hum + hiss * 0.16 + sin(174.0 * sweep) * 0.13
		data[index] = int(clampf(128.0 + sample * 80.0, 0.0, 255.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = RATE
	stream.data = data
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = frames
	return stream

func make_region_bed(pitch: float, rhythm: int, seed_value: int) -> AudioStreamWAV:
	const RATE := 11025
	const FRAMES := RATE * 2
	var data := PackedByteArray()
	data.resize(FRAMES)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var partial := roundf(pitch * 2.0)
	for i in range(FRAMES):
		var angle := TAU * i / float(FRAMES)
		var pulse := pow(0.5 + 0.5 * cos(angle * rhythm), 5.0)
		var undercurrent := sin(angle * partial) * 0.18 + sin(angle * (partial * 1.0 + 2.0)) * 0.14
		var tick := (rng.randf_range(-1.0, 1.0) * 0.25 + sin(angle * partial * 3.0) * 0.14) * pulse
		data[i] = int(128.0 + 85.0 * (undercurrent + tick))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = RATE
	stream.data = data
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = FRAMES
	return stream

func make_stream(notes: Array, cue: String) -> AudioStreamWAV:
	var frames_per_note := int(SAMPLE_RATE * 0.063)
	var data := PackedByteArray()
	data.resize(frames_per_note * notes.size())
	for number in range(notes.size()):
		var frequency := float(notes[number])
		for index in range(frames_per_note):
			var phase := float(index) * frequency / SAMPLE_RATE
			var envelope := minf(float(index) / 80.0, 1.0) * pow(1.0 - float(index) / frames_per_note, 0.75)
			var wave := 1.0 if fposmod(phase, 1.0) < 0.33 else -1.0
			if cue in ["blocked", "hit", "pressure_clank", "pressure_release", "paper_warning", "stamp_jam", "twin_knock"]:
				var grit := (float((index * 73 + index * index * 29) % 127) / 63.0 - 1.0)
				wave = 0.46 * wave + 0.25 * sin(TAU * phase * 2.76) + 0.29 * grit * (1.0 - float(index) / frames_per_note)
			elif cue in ["parry", "well_ripple", "moth_shadow"]:
				wave = 0.67 * sin(TAU * phase) + 0.33 * sin(TAU * phase * 3.0)
			data[number * frames_per_note + index] = int(128.0 + wave * envelope * 80.0)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.data = data
	return stream
