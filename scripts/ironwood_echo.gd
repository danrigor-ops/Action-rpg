extends RefCounted
## Three short wooden transients, with the same timing as the on-screen glints.
const RATE := 22050
const BEAT := 0.162
const BURST := 0.11

static func make_knocks() -> AudioStreamWAV:
	var length := int(float(RATE) * 0.48)
	var pcm := PackedByteArray()
	pcm.resize(length * 2)
	for index in length:
		var elapsed := float(index) / float(RATE)
		var hit := floori(elapsed / BEAT)
		var age := elapsed - float(hit) * BEAT
		if hit > 2 or age > BURST:
			continue
		var pitch := 238.0 + float(hit) * 13.0
		var grain := float((index * 127 + 39) % 251) / 125.0 - 1.0
		var click := sin(age * pitch * TAU) * 0.70 + sin(age * 580.0 * TAU) * 0.18 + grain * 0.12
		var fade := minf(age / 0.0025, 1.0) * exp(-age * 43.0) * (1.0 - age / BURST)
		pcm.encode_s16(index * 2, roundi(click * fade * 22000.0))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = pcm
	return clip
