extends Node

const SAMPLE_RATE := 22050
const NOTES := {
	"interact": [440.0, 587.0], "swing": [235.0, 126.0],
	"guard": [678.0, 548.0], "hit": [170.0, 102.0],
	"hurt": [207.0, 127.0], "loot": [523.0, 659.0, 784.0],
	"steam": [208.0, 293.0, 156.0], "craft": [330.0, 440.0, 659.0, 880.0],
	"bell": [1047.0, 784.0, 523.0], "charge": [130.0, 130.0, 175.0], "clear": [392.0, 494.0, 587.0, 784.0],
}

var effects: Dictionary = {}
var player := AudioStreamPlayer.new()

func _ready() -> void:
	add_child(player)
	player.volume_db = -22.0
	for cue in NOTES:
		effects[cue] = make_stream(NOTES[cue])

func play(cue: String) -> void:
	player.stream = effects[cue]
	player.play()

func make_stream(notes: Array) -> AudioStreamWAV:
	var frames_per_note := int(SAMPLE_RATE * 0.063)
	var data := PackedByteArray()
	data.resize(frames_per_note * notes.size())
	for number in range(notes.size()):
		var frequency := float(notes[number])
		for index in range(frames_per_note):
			var phase := float(index) * frequency / SAMPLE_RATE
			var envelope := minf(float(index) / 80.0, 1.0) * pow(1.0 - float(index) / frames_per_note, 0.75)
			var wave := 1.0 if fposmod(phase, 1.0) < 0.33 else -1.0
			data[number * frames_per_note + index] = int(128.0 + wave * envelope * 80.0)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.data = data
	return stream
